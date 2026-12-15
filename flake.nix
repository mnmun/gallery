{
  description = "gallery";

  inputs = {
    nixpkgs.url = "nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    git-hooks.url = "github:cachix/git-hooks.nix";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      git-hooks,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };

        check = git-hooks.lib.${system}.run {
          src = ./.;

          hooks = {
            build = {
              enable = true;
              name = "build";
              stages = [ "pre-commit" ];
              entry = toString (
                pkgs.writeShellScript "build" ''
                  set -euo pipefail
                  nix build .#default --no-link --print-build-logs
                ''
              );
              files = "(\\.(cpp|cc|cxx|h|hpp)$|CMakeLists\\.txt$|\\.cmake$|flake\\.nix$|flake\\.lock$)";
              pass_filenames = false;
            };
          };
        };

        gallery =
          let
            lastModifiedDate = self.lastModifiedDate or self.lastModified or "19700101";
            version = "${builtins.substring 0 8 lastModifiedDate}-${self.shortRev or "dirty"}";
          in
          pkgs.stdenv.mkDerivation {
            pname = "gallery";
            inherit version;

            src = ./.;

            nativeBuildInputs = with pkgs; [
              cmake
              gettext
              kdePackages.extra-cmake-modules
              kdePackages.wrapQtAppsHook
            ];

            buildInputs = with pkgs.kdePackages; [
              qtbase
              qtdeclarative
              qtsvg
              kirigami
              kcoreaddons
              kconfig
              ki18n
              qqc2-desktop-style
              kio
            ];

            propagatedBuildInputs = [ pkgs.kdePackages.breeze-icons ];

            meta.mainProgram = "gallery";
          };

        devShell = pkgs.mkShell {
          inputsFrom = [ gallery ];
          packages = [ pkgs.lazygit ] ++ check.enabledPackages;
          shellHook = check.shellHook;
        };
      in
      {
        checks = {
          pre-commit-check = gallery;
        };

        packages.default = gallery;
        devShells.default = devShell;
      }
    );
}
