# blast-flake

A Nix flake that installs [blast](https://github.com/hostyourai/blast), the HostYourAI
command line: a coding agent in your terminal, on open-weights models served
from the EU.

Upstream ships the CLI as a tarball on their own website, installed with a
`curl | sh` script that calls `npm install -g`. This flake packages that same
tarball so it lands in the Nix store and in a profile instead.

The current version is recorded in [`pkgs/sources.json`](pkgs/sources.json).

## Install

Run it once, without installing anything:

```bash
nix run github:mipmip/blast-flake -- --version
```

Install it into your profile:

```bash
nix profile add github:mipmip/blast-flake#blast
```

Use it as a flake input, with the overlay:

```nix
{
  inputs.blast-flake.url = "github:mipmip/blast-flake";

  outputs = { nixpkgs, blast-flake, ... }:
    let
      pkgs = import nixpkgs {
        system = "x86_64-linux";
        overlays = [ blast-flake.overlays.default ];
      };
    in
    {
      # pkgs.blast is now available
    };
}
```

For NixOS, add the flake input and install the package in a module:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    blast-flake.url = "github:mipmip/blast-flake";
  };

  outputs = { nixpkgs, blast-flake, ... }: {
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ({ pkgs, ... }: {
          environment.systemPackages = [
            blast-flake.packages.${pkgs.stdenv.hostPlatform.system}.blast
          ];
        })
      ];
    };
  };
}
```

For home-manager, install it with `home.packages`:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    blast-flake.url = "github:mipmip/blast-flake";
  };

  outputs = { nixpkgs, home-manager, blast-flake, ... }: {
    homeConfigurations.pim = home-manager.lib.homeManagerConfiguration {
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      modules = [
        ({ pkgs, ... }: {
          home.username = "pim";
          home.homeDirectory = "/home/pim";
          home.stateVersion = "26.11";
          home.packages = [
            blast-flake.packages.${pkgs.stdenv.hostPlatform.system}.blast
          ];
        })
      ];
    };
  };
}
```

Supported systems: `x86_64-linux`, `aarch64-linux`, `aarch64-darwin`.
`x86_64-darwin` is not supported, because nixpkgs 26.11 dropped it.

Node.js comes with the package. You do not need `node` or `npm` installed.

## A coding agent is not included

`blast` does not contain a coding agent. It configures one and launches it, so
you install the agent yourself. It works with OpenCode, Codex and Claude Code:

```bash
nix profile add nixpkgs#opencode      # or nixpkgs#codex, nixpkgs#claude-code
```

Until you do, `blast doctor` reports the agent as missing and exits non-zero.
That is expected, not a defect in this flake. This is deliberate: upstream tests
against OpenCode 1.18.31 and 2.0.20, while nixpkgs currently carries 1.15.10, so
bundling a version would mean shipping a pairing nobody has tested. Yours is the
one that gets used.

Then point it at a router key and start it:

```bash
blast login
cd your-project && blast
```

One thing to ignore: when a newer release exists, `blast doctor` suggests
`npm install -g https://hostyourai.com/cli/blast-latest.tgz`. That is the
upstream instruction and it does not apply here. Update by updating this flake
input instead.

## Updating the pinned version

`scripts/update.sh` reads upstream's release manifest, downloads the artifact,
verifies its sha256 and the version inside it, and only then rewrites
`pkgs/sources.json`:

```bash
./scripts/update.sh           # refresh the pin, or report it is current
./scripts/update.sh --check   # exit non-zero if a newer release exists
```

Review the diff and commit it. Nothing is written when the hash or the version
disagrees with the manifest.

You usually do not have to run this by hand: the scheduled `update-pin` job in
CI runs it weekly and opens a pull request from `auto/update-blast-pin` when
upstream has published a newer release. Review and merge that PR.

## Continuous integration

`.github/workflows/ci.yml` runs two jobs:

- **check** (`nix flake check`) on every push and pull request, scoped to
  `x86_64-linux`. `aarch64-linux` and `aarch64-darwin` are not built in CI; they
  are validated by building on those systems.
- **update-pin** weekly and on demand. It runs `./scripts/update.sh` and opens a
  pull request from `auto/update-blast-pin` when upstream has published a newer
  version; when the pin is current it does nothing. The job has `contents: write`
  and `pull-requests: write`; every other job keeps the default read-only token.
  Bump PRs are reviewed and merged by a human, never auto-merged.

## Development

```bash
nix develop        # shell with nixfmt, shellcheck, jq, node
nix flake check    # build, version check, formatting, shellcheck
nix fmt            # format the nix files
```

## Licence

The packaged CLI is MIT, copyright HostYourAI B.V.; see their LICENSE inside
the packaged tarball. The packaging in this repository is MIT as well, see
[LICENSE](LICENSE).
