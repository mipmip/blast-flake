# Tasks

## 1. Derivation and flake

- [x] 1.1 `git mv pkgs/hyai.nix pkgs/blast.nix` and rewrite it: `pname = "blast"`,
      install tree under `$out/lib/blast`, wrapper from
      `$out/lib/blast/bin/blast.js` to `$out/bin/blast`,
      `meta.mainProgram = "blast"`, description updated. Verify: `grep -c hyai
      pkgs/blast.nix` returns 0 and the file still parses (`nix-instantiate
      --parse pkgs/blast.nix`).
- [x] 1.2 Rewrite `flake.nix`: description names blast, `overlays.default`
      exposes `blast = final.callPackage ./pkgs/blast.nix { }`,
      `packages` exposes `blast` and `default = blast`, `apps` runs
      `.../bin/blast`, and `checks` use the renamed package and
      `./pkgs/blast.nix` in the format check. Verify: `nix flake show` lists
      `packages.x86_64-linux.blast` and no `hyai` attribute remains
      (`nix eval .#packages.x86_64-linux --apply 'p: builtins.attrNames p'`).

## 2. Scripts and CI

- [x] 2.1 In `scripts/update.sh`, rename `HYAI_MANIFEST_URL` to
      `BLAST_MANIFEST_URL`. Verify: `shellcheck scripts/update.sh` passes and
      `grep -c HYAI scripts/update.sh` returns 0.
- [x] 2.2 In `.github/workflows/ci.yml`, rename the job to
      `auto-bump blast pin`, set PR title and commit message to
      `Update blast pin to <version>`, body text to blast, and branch to
      `auto/update-blast-pin`. Verify: `grep -c hyai .github/workflows/ci.yml`
      returns 0 and the YAML parses (`python3 -c "import yaml,sys;
      yaml.safe_load(open('.github/workflows/ci.yml'))"`).

## 3. Docs

- [x] 3.1 Rewrite `README.md`: title `# blast-flake`, install examples use
      `github:mipmip/blast-flake` and `#blast`, overlay example uses
      `pkgs.blast`, the upstream upgrade hint names `blast-latest.tgz`, all
      commands use `blast`, and the stale "Current version: 0.6.3" line is
      corrected to the pinned 0.39.3. Verify: `grep -ci hyai README.md`
      returns 0.
- [x] 3.2 Update `AGENTS.md`: title `# blast-flake`, body references to blast,
      and the bean example `blast-flake-rn3b`. Verify: `grep -c hyai-flake
      AGENTS.md` returns 0.
- [x] 3.3 Update `CHANGELOG.md`: reword the Unreleased entries from hyai to
      blast and add a `### Changed` entry: "Renamed from hyai-flake to
      blast-flake; the flake now exposes `blast` instead of `hyai` (breaking
      for existing flake inputs)". Verify: the only `hyai` matches in
      CHANGELOG.md are inside that rename entry.

## 4. OpenSpec and beans

- [x] 4.1 Rename bean prefix in `.beans.yml` to `blast-flake-`, `git mv` the
      nine bean files to `blast-flake-*`, and update their `parent` /
      `blocked_by` link fields. Verify: `beans check` passes (done during
      planning).
- [x] 4.2 `git rm -r openspec/specs/hyai-package`; the renamed capability is
      recreated as `openspec/specs/blast-package` from this change's delta at
      archive time. Update the purpose wording in
      `openspec/specs/version-pin/spec.md` to blast. Verify:
      `openspec list --specs` no longer lists `hyai-package` and
      `openspec validate rename-hyai-to-blast --strict` passes.
- [x] 4.3 Update the active changes `auto-bump-pin` and `add-ci-workflows`:
      branch `auto/update-blast-pin`, "Update blast pin" titles, and bean id
      `blast-flake-6axl`. Leave `openspec/changes/archive/` untouched. Verify:
      `grep -rn "update-hyai-pin" openspec/changes/auto-bump-pin
      openspec/changes/add-ci-workflows` returns nothing.
- [x] 4.4 Set bean `blast-flake-xedu` to in-progress. Verify:
      `beans show blast-flake-xedu` shows status in-progress.

## 5. Gate

- [x] 5.1 Run `nix flake check` and confirm the package builds, the version
      check passes against `bin/blast`, format and shellcheck pass. Verify:
      `nix flake check` exits 0.
- [x] 5.2 Run `openspec validate rename-hyai-to-blast --strict` and confirm
      it passes.

## Workflow follow-up

- After all tasks are done: `scripts/ship-change.sh rename-hyai-to-blast`
  archives the change, commits and pushes.
