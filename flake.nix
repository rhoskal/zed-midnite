{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { self, nixpkgs }:
    let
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
          # The CLI compiles the sibling parser natively for query tests.
          default = pkgs.mkShell {
            packages = with pkgs; [
              gitMinimal
              just
              nixd
              nixfmt
              python3
              tree-sitter
            ];

            shellHook = ''
              export PATH="$PWD/../midnite/_build/install/default/bin:$PATH"
            '';
          };
        }
      );
    };
}
