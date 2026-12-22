# Midnite for Zed

Local, declarative language support for `.nite`: highlighting, four-space
indentation, matching brackets, `#` comment toggling, the symbol outline and
Vim text objects. No language server or Rust extension is involved.

## Install locally

1. Check out `tree-sitter-midnite` beside this repository, or set
   `MIDNITE_GRAMMAR` to its path. **The parser and shared queries must be
   committed locally.** Zed fetches Git revisions, not working-tree edits.
2. In `zed-midnite`, run `nix develop` (or copy `.envrc.example` to `.envrc`
   if absent and run `direnv allow`). Then run `just local`.
3. In Zed, run **zed: install dev extension** and choose the printed **`dev/`
   directory**, not the repository root. Zed uses Git and compiles the C parser
   to WebAssembly. It downloads the WASI SDK if needed, or uses `WASI_SDK_PATH`
   pointing to the SDK root. For build errors see **zed: open log**.

`just local` builds an ignored `dev/extension.toml` with the grammar's absolute
`file://` URL and full `HEAD` commit. It copies `languages/midnite/`, prepending
`tree-sitter-midnite/queries/highlights.scm` to the Zed-specific highlights.
Edit the sources, not `dev/`. Rerun `just local` after edits, then **Rebuild**
the dev extension in Zed. If the grammar checkout moves, remove the generated
`dev/grammars/` cache before rebuilding. No push or publication is needed.

## Formatting (optional)

Merge [settings.example.json](settings.example.json) into your project or user
settings under `languages.Midnite`. This enables format on save using
`midnite fmt --stdin`, with spaces, a tab size of four and an 88-column target.
Keep `remove_trailing_whitespace_on_save` **false**: stripping spaces inside a
multiline string can change its value. Set `format_on_save` to `"off"` for
manual formatting only.

Zed must be able to find `midnite` on its `PATH`. If necessary, set `command`
in your local settings to the absolute path printed by `command -v midnite`
in the compiler's development shell. The extension doesn't change any settings.

## Verify

- `just test` assembles a temporary extension and tests the config, settings
  and queries against the grammar working tree, even before a commit.
- `just check` also type-checks [test/Editor.nite](test/Editor.nite), checks its
  formatter output and verifies that trailing spaces in a string survive. The
  Nix shell includes `../midnite/_build/install/default/bin` on `PATH` if the
  sibling compiler has been built.
- In Zed, open `test/Editor.nite`. Check the **Midnite** language mode, use
  the outline to jump to `inside?`, toggle a comment and match `Option<Box<Int>>`.
  Try a newline after `let` or `->`; `in` should align with `let` and arms with
  `match`. With the settings above, **Format Document** should restore spacing.
