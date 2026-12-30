{
  description = "Nix flake that installs the HostYourAI (blast) CLI";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      source = builtins.fromJSON (builtins.readFile ./pkgs/sources.json);
    in
    {
      overlays.default = final: _prev: {
        blast = final.callPackage ./pkgs/blast.nix { };
      };

      packages = forAllSystems (pkgs: rec {
        blast = pkgs.callPackage ./pkgs/blast.nix { };
        default = blast;
      });

      apps = forAllSystems (pkgs: rec {
        blast = {
          type = "app";
          program = "${self.packages.${pkgs.stdenv.hostPlatform.system}.blast}/bin/blast";
        };
        default = blast;
      });

      formatter = forAllSystems (
        pkgs:
        pkgs.writeShellApplication {
          name = "fmt";
          runtimeInputs = [
            pkgs.findutils
            pkgs.nixfmt
          ];
          text = ''
            find "''${1:-.}" -name '*.nix' -not -path '*/.git/*' -exec nixfmt {} +
          '';
        }
      );

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.nixfmt
            pkgs.nix-prefetch
            pkgs.shellcheck
            pkgs.jq
            pkgs.nodejs
          ];
        };
      });

      checks = forAllSystems (
        pkgs:
        let
          blast = self.packages.${pkgs.stdenv.hostPlatform.system}.blast;
        in
        {
          package = blast;

          version = pkgs.runCommand "check-blast-version" { } ''
            export HOME="$TMPDIR/home"
            mkdir -p "$HOME"

            reported="$(${blast}/bin/blast --version)"
            if [ "$reported" != "${source.version}" ]; then
              echo "blast --version printed '$reported', the pin records '${source.version}'" >&2
              exit 1
            fi

            ${blast}/bin/blast help > /dev/null

            touch $out
          '';

          format = pkgs.runCommand "check-format" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
            nixfmt --check ${./flake.nix} ${./pkgs/blast.nix}
            touch $out
          '';

          shellcheck = pkgs.runCommand "check-shellcheck" { nativeBuildInputs = [ pkgs.shellcheck ]; } ''
            shellcheck ${./scripts/ship-change.sh} ${./scripts/update.sh}
            touch $out
          '';
        }
      );
    };
}
