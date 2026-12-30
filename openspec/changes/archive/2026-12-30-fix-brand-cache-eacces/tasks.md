# Tasks

## 1. Derivation fix

- [x] 1.1 In `pkgs/blast.nix` installPhase, apply
      `pkgs/patches/copyof-staging.patch` (`patch -p0 -d $out/lib/blast`) so the
      per-launch brand copy in `copyOf` goes through a staging dir, a
      chmod-writable old copy, and a rename, instead of an unconditional
      `cpSync` onto the existing cache copy (the store canonicalizes files and
      dirs to read-only, so a plain chmod in installPhase does not survive into
      the store). Verify: `nix-instantiate --parse pkgs/blast.nix` succeeds and
      the built package's `opencode.js` contains `staging`.

## 2. Spec and bean

- [x] 2.1 The delta spec `specs/blast-package/spec.md` (MODIFIED requirement
      with the owner-writable brand tree) is written; verify
      `openspec validate fix-brand-cache-eacces --strict` passes.
- [x] 2.2 Link the change to bean `blast-flake-htqy` in proposal.md and set
      the bean to in-progress. Verify: `beans show blast-flake-htqy` shows
      in-progress.

## 3. Gate

- [x] 3.1 Run `nix flake check --system x86_64-linux`; verify it exits 0
      (package builds, version check, format, shellcheck).
- [x] 3.2 Verify the patch in the built package: `grep staging
      <pkg>/lib/blast/src/adapters/opencode.js` matches, and a node script
      that runs the built package's patched `copyOf` three times against
      `<pkg>/lib/blast/src/adapters/opencode-brand` into a fresh temp cache
      dir succeeds every time.

## Workflow follow-up

- After all tasks are done: `scripts/ship-change.sh fix-brand-cache-eacces`
  archives the change, commits and pushes.
