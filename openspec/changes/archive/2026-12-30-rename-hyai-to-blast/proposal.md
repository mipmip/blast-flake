# Proposal

## Why

Upstream renamed the `hyai` CLI to `blast` (github.com/hostyourai/blast) and
this repository was renamed to `mipmip/blast-flake` to match. Everything inside
the repo still says `hyai`: the flake attributes, the derivation file, the CI
branch, the docs, the spec id and the bean prefix. The flake must expose the
CLI under its new name so the repo and the tool tell the same story.

## What Changes

- **BREAKING**: the flake exposes the CLI as `packages.<system>.blast`,
  `overlays.default` attr `blast`, and `apps.<system>.blast` running
  `bin/blast`. The `hyai` attribute and binary are removed; no alias is kept.
  Existing `github:mipmip/hyai-flake#hyai` inputs keep working through the
  GitHub redirect but must switch to `#blast`.
- `pkgs/hyai.nix` is renamed to `pkgs/blast.nix`: `pname = "blast"`, the
  wrapper installs `bin/blast` from the tarball's `bin/blast.js`, and
  `meta.mainProgram` is `blast`.
- `.github/workflows/ci.yml`: the scheduled job is renamed to
  `auto-bump blast pin`, the pull request title and commit message say
  `Update blast pin to <version>`, and the branch is `auto/update-blast-pin`.
- `scripts/update.sh`: the manifest URL override env var becomes
  `BLAST_MANIFEST_URL`.
- `README.md`, `AGENTS.md`, `CHANGELOG.md`: all `hyai` / `hyai-flake`
  references become `blast` / `blast-flake`, including
  `github:mipmip/blast-flake` flake-input examples and the upstream
  `blast-latest.tgz` note.
- The openspec spec id `hyai-package` is renamed to `blast-package` and its
  requirements name the `blast` attributes and binary.
- The bean prefix changes from `hyai-flake-` to `blast-flake-`; existing bean
  files are renamed and their link fields updated.
- Link this change to bean `blast-flake-xedu` and move that bean to
  in-progress.

Out of scope: the historical openspec archive
(`openspec/changes/archive/2026-10-12-package-hyai-cli`), upstream's own
backwards compatibility (`HYAI_API_KEY`, `~/.config/hyai`), and
`pkgs/sources.json` (the `hostyourai-code-<version>.tgz` URL pattern is
unchanged upstream).

## Capabilities

### New Capabilities

- `blast-package`: the renamed `hyai-package` capability. The flake exposes
  the blast CLI as `packages.<system>.blast` / `overlays.default` /
  `apps.<system>.blast`, the package installs `bin/blast` with
  `mainProgram = "blast"`, and the docs describe installation under the new
  names.

### Modified Capabilities

<!-- None. version-pin behaviour is unchanged; only the word "hyai" in its
     purpose text is updated as part of the rename sweep. -->

## Impact

- `flake.nix`, `pkgs/blast.nix` (renamed from `pkgs/hyai.nix`),
  `scripts/update.sh`, `.github/workflows/ci.yml`, `README.md`, `AGENTS.md`,
  `CHANGELOG.md`, `.beans.yml`, `.beans/`,
  `openspec/specs/blast-package/` (renamed from `openspec/specs/hyai-package`),
  `openspec/specs/version-pin/spec.md` (wording), and the two active changes
  `auto-bump-pin` and `add-ci-workflows` that reference the old names.
- Bean `blast-flake-xedu` (epic "Rename hyai-flake to blast-flake").
- Gate: `nix flake check` must pass after the rename.
