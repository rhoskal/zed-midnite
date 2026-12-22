{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { self, nixpkgs }:
    let
      manifest = builtins.fromTOML (builtins.readFile ./extension.toml);
      grammar = manifest.grammars.midnite;

      supportedSystems = [
        "x86_64-darwin"
        "x86_64-linux"
        "aarch64-darwin"
        "aarch64-linux"
      ];

      forEachSupportedSystem =
        f:
        nixpkgs.lib.genAttrs supportedSystems (
          system:
          f {
            pkgs = import nixpkgs { inherit system; };
          }
        );
    in
    {
      devShells = forEachSupportedSystem (
        { pkgs }:
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              just
              nixd
              nixfmt
              rustup
              tree-sitter
              yq-go
            ];

            # Compile and test the exact parser that Zed will fetch.
            MIDNITE_GRAMMAR = builtins.fetchGit {
              url = grammar.repository;
              inherit (grammar) rev;
              ref = "main";
              shallow = true;
            };

            shellHook = ''
              export RUSTUP_HOME="$PWD/.nix-rustup"
              export PATH="$PWD/../midnite/_build/install/default/bin:$PATH"
            '';
          };
        }
      );
    };
}
