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
          default = pkgs.mkShellNoCC {
            packages =
              with pkgs;
              [
                just
                nixd
                nixfmt
              ]
              ++ (
                if stdenv.hostPlatform.isLinux then
                  [
                    inotify-tools
                    libnotify
                  ]
                else if stdenv.hostPlatform.isDarwin then
                  [
                    terminal-notifier
                    apple-sdk
                  ]
                else
                  [ ]
              );

            shellHook = ''
              export LC_ALL=en_US.UTF-8
            '';
          };
        }
      );
    };
}
