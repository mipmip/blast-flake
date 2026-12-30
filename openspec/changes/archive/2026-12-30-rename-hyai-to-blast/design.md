# Design

## Context

Upstream renamed the `hyai` CLI to `blast`; the tarball at
`hostyourai.com/cli/hostyourai-code-<version>.tgz` now ships both
`bin/hyai.js` and `bin/blast.js` (the same program), and the GitHub repo is
`mipmip/blast-flake`. The flake still names everything `hyai`. See proposal.md
for the why. The pin in `pkgs/sources.json` needs no change: the versioned
tarball URL pattern is unchanged upstream.

## Goals / Non-Goals

- Goal: every in-repo reference to the old name becomes `blast` / `blast-flake`.
- Goal: `nix flake check` passes after the rename.
- Non-goal: keeping a `hyai` alias anywhere (attributes, binary, CI branch).
- Non-goal: touching the openspec archive or upstream's own backwards
  compatibility (`HYAI_API_KEY`, `~/.config/hyai`).

## Decisions

### D1: Clean cut, no `hyai` alias

The flake exposes only `blast` attributes and installs only `bin/blast`.
Alternative considered: keep `hyai` as an alias attribute and ship both
binaries so existing `github:mipmip/hyai-flake#hyai` inputs keep working without
edits. Rejected: upstream itself treats `hyai` as the earlier name, and a
single name keeps the repo unambiguous. Users of the old input switch the
attribute to `#blast`; the repo name itself keeps working through the GitHub
redirect.

### D2: Wrap only `bin/blast.js`, not `bin/hyai.js`

The derivation installs `$out/bin/blast` via a wrapper around
`lib/blast/bin/blast.js` and sets `mainProgram = "blast"`. The unlinked
`bin/hyai.js` inside `lib/` is left in place because it costs nothing and the
tarball ships it anyway. Alternative considered: delete `bin/hyai.js` from
the installed tree. Rejected: extra `rm` in the install phase for no functional
gain, and the file is not on PATH.

### D3: Rename files and identifiers, keep history via git

`pkgs/hyai.nix` becomes `pkgs/blast.nix` with `git mv`,
`openspec/specs/hyai-package` becomes `openspec/specs/blast-package`, and the
bean files keep their ids with a `blast-flake-` prefix. The archived change
`2026-10-12-package-hyai-cli` is left untouched as a historical record; its
references to old bean ids are stale by design.

### D4: CI identifiers follow the new name

The scheduled job is `auto-bump blast pin`, PR title/commit message are
`Update blast pin to <version>`, branch `auto/update-blast-pin`. The branch
is created and deleted by the automation, so renaming it breaks nothing.

### D5: Env var in update.sh

`HYAI_MANIFEST_URL` becomes `BLAST_MANIFEST_URL`. It is an internal override
for the manifest URL; nobody external is expected to set it, so no fallback
for the old name is kept.

## Risks / Trade-offs

- [Risk] Existing users with `github:mipmip/hyai-flake#hyai` in their flake
  inputs break after the rename (redirect works, attribute does not).
  → Mitigation: this is accepted per D1; the CHANGELOG entry names the new
  attribute explicitly.
- [Risk] The README states "Current version: 0.6.3" while the pin is 0.39.3.
  → Mitigation: fixed as a drive-by in the same rewrite, called out in the
  CHANGELOG.
- [Risk] Active changes `auto-bump-pin` and `add-ci-workflows` reference the
  old branch name and bean ids. → Mitigation: their text is updated in this
  change; the archive keeps the old wording as history.

## Migration Plan

No runtime migration; this is a repo rename. Order of work: rename
derivation and flake first, then CI/docs, then verify with
`nix flake check`. Rollback is a revert commit; nothing external depends on
the intermediate states.

## Open Questions

None.
