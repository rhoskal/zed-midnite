"""Assemble a local Zed extension. Run from the checkout root via just."""

import os
import shutil
import subprocess
from pathlib import Path

GRAMMAR = Path(os.environ.get("MIDNITE_GRAMMAR", "../tree-sitter-midnite")).resolve()
LANGUAGE = Path("languages/midnite")


def git(*args):
    return subprocess.check_output(["git", "-C", GRAMMAR, *args], text=True).strip()


def prepare(destination):
    revision = git("rev-parse", "--verify", "HEAD")
    manifest = Path("extension.toml").read_text()
    manifest += f'''
[grammars.midnite]
repository = "{GRAMMAR.as_uri()}"
rev = "{revision}"
'''

    shutil.copytree(LANGUAGE, destination / LANGUAGE, dirs_exist_ok=True)
    highlights = LANGUAGE / "highlights.scm"
    shared = (GRAMMAR / "queries/highlights.scm").read_text()
    (destination / highlights).write_text(shared + "\n" + highlights.read_text())
    (destination / "extension.toml").write_text(manifest)


if __name__ == "__main__":
    # Zed fetches a commit, not the working tree tested by `just test`.
    changes = git(
        "status", "--porcelain", "--untracked-files=all", "--",
        "grammar.js", "tree-sitter.json", "src", "queries",
    )
    if changes or not (GRAMMAR / "src/parser.c").is_file():
        raise SystemExit(
            f"Zed needs a committed parser and queries in {GRAMMAR}. "
            "Run `just generate` there and commit the grammar changes first."
        )
    output = Path("dev")
    prepare(output)
    print(f"Install Dev Extension: {output.resolve()}")
