# Midnite for Zed

Open a `.nite` file to get compiler errors, lint warnings and **Format Document**
through `midnite lsp`. Highlighting, four-space indentation, matching brackets,
`#` comment toggling, the outline and Vim text objects work without a server.
Typing `<<` opens a binary pattern or construction and inserts `>>` outside
strings and comments. A single `<` stays unpaired for comparisons and `<-`.

## Install locally

Clone this repository. Zed needs Git and a stable Rust toolchain with the
`wasm32-wasip2` target to build the dev extension. With rustup, run
`rustup target add wasm32-wasip2`. In Zed, run **zed: install dev extension**
and select the **repository root** containing [extension.toml](extension.toml).
If the dev extension is already installed, use **Rebuild** after pulling updates.

Zed fetches the pinned [Tree-sitter grammar](https://github.com/rhoskal/tree-sitter-midnite)
and compiles its C parsers to WebAssembly. It downloads the WASI SDK if needed,
or uses `WASI_SDK_PATH` pointing to the SDK root. For build errors see
**zed: open log**. The extension never downloads Midnite.

## Language server

Make sure `midnite lsp --help` works in your project's shell. For a local
[compiler](https://github.com/rhoskal/midnite) build, try this from the
compiler repository in its development shell:

```sh
just build
command -v midnite
zed test/testing.t
```

Open `src/Main.nite` in the trusted project. Zed runs `midnite lsp` from the
project's `PATH`. Opening, saving or closing a `.nite` file checks the open
files, including unsaved imports. After rebuilding the compiler, restart the
language server in Zed. Rebuild the extension only for extension changes.

`midnite lsp` uses `midnite doc` Markdown fences for signatures, examples
and the types of numeric literals and binary fields. Zed uses a hidden
**Midnite Doc** language with the same colours as normal Midnite code. It
doesn't claim any files or start another server. Explicitly labelled
`midnite` blocks are still programs.

If Zed can't find the compiler, merge this into your Zed settings using the
absolute path from `command -v midnite`. Set **both** fields: an explicit path
replaces the entire launch command, including its arguments.

```json
{
  "lsp": {
    "midnite": {
      "binary": { "path": "/absolute/path/to/midnite", "arguments": ["lsp"] }
    }
  }
}
```

For syntax editing only, set `languages.Midnite.enable_language_server` to
`false`. The extension doesn't change your settings.

## Formatting

Merge [settings.example.json](settings.example.json) into your project or user
settings for format on save through the language server. Set `format_on_save`
to `"off"` for manual formatting only. Keep `remove_trailing_whitespace_on_save`
**false**: stripping spaces inside a multiline string can change its value.

To use `midnite fmt --stdin` without the server, set
`languages.Midnite.formatter` to this object **instead** of `"language_server"`:

```json
{
  "external": { "command": "midnite", "arguments": ["fmt", "--stdin"] }
}
```

## Develop and test

Run `nix develop`, or copy `.envrc.example` to `.envrc` if absent and run
`direnv allow`. The shell provides rustup and reads the grammar URL and revision
from `extension.toml`. If Rust is only available in this shell, quit Zed and
launch it from here with `zed --foreground .` before installing or rebuilding.

- `just test` checks the configuration, formatter settings and queries against
  the pinned grammar, checks Rust formatting and builds the Wasm launcher.
- `just check` also type-checks [test/Editor.nite](test/Editor.nite), checks its
  formatter output and verifies that trailing spaces in a string survive. The
  shell adds `../midnite/_build/install/default/bin` to `PATH` for local builds.
- Keep both grammar revisions in `extension.toml` identical and re-enter the
  shell after updating them. If the grammar or the Zed-only captures in
  [queries/zed.scm](queries/zed.scm) change, run `just sync-highlights`, then
  `just test`. Commit both generated `highlights.scm` files.

In Zed, open `test/Editor.nite` in **Midnite** language mode. `midpoint` and
`unit_vector?` should have the same color in the module header, as should `close?`
and `hypot` in the import. Check that the whole `1.0e-6f64` is one number.

Jump to `inside?` in the outline, toggle a comment and match `Option<Box<Int>>`.
Try a newline after `let` or `->`; `in` should align with `let` and arms with `match`.
With the server running, change `parse("42")` to `parse(42)` and save. Look
for a type error on `42`. Undo the change and save to clear the error. Remove
some spaces and use **Format Document** to restore them before saving.

In `round_trip?`, match `<<` with `>>` in both the construction and the pattern.
Check that `flag : flag` shows a variable then a format, and that the `size` in
`bytes(size)` has the same colour as the name before `: u16_be`. Hover over
`u16_be` to see `Int`, the field number and the range.

Hover over `round` in `Dec.round` in a Midnite program. Check that `round`
is a function in the signature and both examples, and that `~places`, `~mode`
and `==` have the same colours in both calls. Hover over a number and check
that its type has the same colour as it does in a signature.
