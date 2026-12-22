"""Exercise the assembled Zed files against the grammar working tree."""

import json
import re
import subprocess
import tempfile
import tomllib
from collections import defaultdict
from pathlib import Path

from prepare import GRAMMAR, LANGUAGE, prepare

FIXTURE = "test/Editor.nite"


def captures(query):
    output = subprocess.check_output(
        ["tree-sitter", "query", "-p", GRAMMAR, "--captures", query, FIXTURE], text=True
    )
    # The CLI's --test checks only the first overlapping capture. We need
    # nested @name / @item and @start / @indent captures independently.
    result = defaultdict(list)
    for name, text in re.findall(r"capture: \d+ - ([\w.]+), start: .+?text: `([^`]*)`", output):
        result[name].append(text)
    return result


with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    prepare(root)
    language = root / LANGUAGE
    manifest = tomllib.loads((root / "extension.toml").read_text())
    config = tomllib.loads((language / "config.toml").read_text())
    grammar = manifest["grammars"][config["grammar"]]
    assert grammar["repository"] == GRAMMAR.as_uri()
    assert re.fullmatch(r"[a-f0-9]{40}", grammar["rev"])
    assert config["path_suffixes"] == ["nite"] and config["line_comments"][0] == "# "
    assert re.search(config["increase_indent_pattern"], "fun test() = # comment")
    assert re.search(config["decrease_indent_pattern"], "    else")

    example = json.loads(Path("settings.example.json").read_text())
    settings = example["languages"][config["name"]]
    assert settings["tab_size"] == config["tab_size"] == 4
    assert settings["hard_tabs"] is config["hard_tabs"] is False
    assert settings["preferred_line_length"] == 88
    assert settings["remove_trailing_whitespace_on_save"] is False
    assert settings["formatter"]["external"] == {
        "command": "midnite", "arguments": ["fmt", "--stdin"]
    }

    subprocess.run(["tree-sitter", "parse", "-p", GRAMMAR, "--quiet", FIXTURE], check=True)
    queries = {path.stem: captures(path) for path in language.glob("*.scm")}
    colors = queries["highlights"]
    assert "inside?" in colors["function"] and "value" in colors["property"]
    assert colors["boolean"] == ["True", "False"]
    assert colors["comment.doc"] == ["## Editor smoke test."]
    assert len(queries["overrides"]["comment.inclusive"]) == 2
    assert "n > 0 and n < 3" in queries["textobjects"]["function.inside"]
    outline = queries["outline"]
    assert outline["annotation"] == colors["comment.doc"]
    assert "implement Show for Int = render" in outline["item"]
    assert outline["name"] == [
        "Editor", "Box", "Box", "Show", "show", "Show", "Int", "render", "Clock", "now",
        "live?", "inside?", "simulate", "parse", "describe", "letter", "message", "example",
    ]
    brackets = queries["brackets"]
    assert brackets["open"].count("<") == brackets["close"].count(">") == 4  # not comparisons
    assert {"let", "handle", "match", '"""', "[", "("} <= set(brackets["open"])
    indents = queries["indents"]
    assert {"=", "<-", "->", "let", "then", "else"} <= set(indents["start"])
    assert {"in", "else", "with", "end"} <= set(indents["end"])
    assert "instant = now()" in indents["indent"]
    assert "|>" not in indents["start"]
    print(f"Midnite: config, settings and {len(queries)} queries passed")
