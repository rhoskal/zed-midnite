use zed_extension_api as zed;

struct Midnite;

impl zed::Extension for Midnite {
    fn new() -> Self {
        Self
    }

    fn language_server_command(
        &mut self,
        _language_server_id: &zed::LanguageServerId,
        worktree: &zed::Worktree,
    ) -> zed::Result<zed::Command> {
        // Zed handles explicit lsp.midnite.binary paths before calling us.
        let command = worktree.which("midnite").ok_or(
            "Could not find `midnite` on PATH. Add it to PATH or set \
             `lsp.midnite.binary` with its path and arguments [\"lsp\"].",
        )?;
        Ok(zed::Command {
            command,
            args: vec!["lsp".into()],
            env: vec![],
        })
    }
}

zed::register_extension!(Midnite);
