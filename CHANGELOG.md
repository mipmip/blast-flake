# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Install the blast CLI from this flake, pinned at version 0.39.3. Available as
  `packages.<system>.blast`, as `overlays.default`, and through `nix run` on
  x86_64-linux, aarch64-linux and aarch64-darwin.
- Node.js ships with the package, so `node` and `npm` are not needed on the
  host.
- `scripts/update.sh` bumps the pinned version from upstream's release manifest
  in one command, verifying the published sha256 and version against the
  downloaded artifact before writing anything.
- README documenting installation, that no coding agent is bundled, and how to
  update the pin.
- A CI workflow running `nix flake check` on every push and pull request, scoped
  to `x86_64-linux`, and a scheduled `update-pin` job that runs
  `scripts/update.sh` and opens a pull request when upstream has published a
  newer release. When the pin is current the job changes nothing.

### Changed

- Renamed from hyai-flake to blast-flake after upstream renamed the hyai CLI to
  blast. The flake now exposes `packages.<system>.blast`, `overlays.default`
  attr `blast`, and installs `bin/blast` instead of `bin/hyai`. This is breaking
  for existing flake inputs: switch `github:mipmip/hyai-flake#hyai` to
  `github:mipmip/blast-flake#blast`.
- The pin moved from 0.18.0 to 0.39.3 (hash and tarball version verified by
  `scripts/update.sh`).
- `nix flake check` now builds the package and verifies that it reports the
  pinned version, replacing the placeholder coverage check from project setup.

### Fixed

- `blast run opencode` no longer fails with
  `EACCES ... /home/pim/.cache/hyai/opencode/brand/themes` on the second launch.
  blast re-copies its `opencode-brand` plugin into the user cache on every
  launch with `fs.cpSync`, which copies the source modes; Nix store files are
  read-only, so the second launch could not overwrite the first launch's
  read-only cache copy. The package now patches `copyOf` (see
  `pkgs/patches/copyof-staging.patch`) to copy through a staging dir and
  rename into place.
