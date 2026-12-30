## 1. Scheduled auto-bump job

- [x] 1.1 In `.github/workflows/ci.yml`, replace the `freshness` job with an
      `update-pin` job triggered on `schedule` and `workflow_dispatch`, declaring
      job-level `permissions: { contents: write, pull-requests: write }`; verify
      the workflow-level `permissions: contents: read` is unchanged and the
      `check` job is untouched
- [x] 1.2 The job runs `./scripts/update.sh`, exports the new version from
      `pkgs/sources.json` as a step output, then calls
      `peter-evans/create-pull-request@v7` with branch `auto/update-blast-pin`,
      title and commit message `Update blast pin to <version>`, and
      `delete-branch: true`; verify the action does nothing when the pin is
      current
- [x] 1.3 Verify the YAML parses (actionlint or equivalent) and that the job
      needs only `curl`, `jq`, `sha256sum`, `git` — all present on
      `ubuntu-latest`

## 2. Spec and docs

- [x] 2.1 Add `specs/continuous-integration/spec.md` to this change with the
      MODIFIED requirement that a newer upstream release opens a bump pull
      request, and the scenarios for newer release, current pin, and manifest
      mismatch
- [x] 2.2 Update `README.md`: the "Continuous integration" section describes
      `update-pin` instead of `freshness`, and "Updating the pinned version"
      mentions the automatic bump PR
- [x] 2.3 Add a `CHANGELOG.md` entry under `## [Unreleased]` describing the
      scheduled auto-bump PR

## 3. Close the loop

- [x] 3.1 Link this change to bean `blast-flake-6axl` in proposal.md (done) and
      verify the bean is `in-progress`
- [x] 3.2 Run `./scripts/update.sh --check` locally and confirm exit 0 at the
      current pin, and `nix flake check --system x86_64-linux` passes
