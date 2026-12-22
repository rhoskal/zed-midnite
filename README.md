# Midnite for Zed

Declarative language support for `.nite`: highlighting, four-space indentation,
matching brackets, `#` comment toggling, the symbol outline and Vim text objects.
No language server, Rust extension or Midnite installation is needed for editing.

## Install locally

Clone this repository. In Zed run **zed: install dev extension** and select the
**repository root** containing [extension.toml](extension.toml). No preparation
command or sibling checkout is needed.

Zed fetches the pinned [Tree-sitter grammar](https://github.com/rhoskal/tree-sitter-midnite)
with Git and compiles its C parser to WebAssembly. It downloads the WASI SDK if
needed, or uses `WASI_SDK_PATH` pointing to the SDK root. For build errors see
**zed: open log**. After editing the extension, use **Rebuild** in Zed.

## Formatting (optional)

Merge [settings.example.json](settings.example.json) into your project or user
settings. Its `languages.Midnite` section enables format on save using
`midnite fmt --stdin`, with spaces, a tab size of four and an 88-column target.
Keep `remove_trailing_whitespace_on_save` **false**: stripping spaces inside a
multiline string can change its value. Set `format_on_save` to `"off"` for
manual formatting only.

Zed must be able to find `midnite` on its `PATH`. If necessary, set `command`
in your local settings to the absolute path printed by `command -v midnite`
in the compiler's development shell. The extension doesn't change any settings.

## Develop and test

Run `nix develop`, or copy `.envrc.example` to `.envrc` if absent and run
`direnv allow`. The shell reads the grammar URL and revision from `extension.toml`.

- `just test` checks the configuration, settings and queries against that revision.
- `just check` also type-checks [test/Editor.nite](test/Editor.nite), checks its
  formatter output and verifies that trailing spaces in a string survive. The
  shell adds `../midnite/_build/install/default/bin` to `PATH` for local builds.
- Zed requires a complete `languages/midnite/highlights.scm`. To refresh it,
  update `rev` in `extension.toml` and re-enter the shell, or edit the Zed-only
  captures in [queries/zed.scm](queries/zed.scm). Run `just sync-highlights`,
  then `just test`, and commit the updated query with your changes.

In Zed, open `test/Editor.nite`. Check the **Midnite** language mode, jump to
`inside?` in the outline, toggle a comment and match `Option<Box<Int>>`. Try a
newline after `let` or `->`; `in` should align with `let` and arms with `match`.
With the settings above, **Format Document** should restore spacing.
