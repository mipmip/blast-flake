## Context

`scripts/update.sh` already does the safe part: it fetches the upstream
manifest, downloads the artifact, verifies the published sha256 against the
download and the tarball's `package.json` version against the manifest, and
only then rewrites `pkgs/sources.json`. In `--check` mode it writes nothing and
exits 1 when upstream is ahead. The current `freshness` job only ever calls
`--check`, so staleness is reported but never resolved. See proposal.md.

## Goals / Non-Goals

**Goals:**

- When upstream publishes a newer release, a reviewed pull request with the
  new pin is waiting for a human, produced by the weekly scheduled run.
- The scheduled run never fails merely because a newer release exists.
- The write-capable token is scoped to the bump job only.

**Non-Goals:**

- Auto-merging the bump PR; a human reviews and merges.
- Changing the update script, the flake, or the package.
- More frequent than weekly scheduling; `workflow_dispatch` covers manual
  triggers.

## Decisions

### Decision: Replace `freshness` with `update-pin` in the same workflow file

One job swap in `.github/workflows/ci.yml` keeps the schedule trigger and run
history in one place. The `check` job is untouched. Alternative: a separate
`update-pin.yml` — rejected because the schedule cron and the workflow-level
`permissions: contents: read` already live in `ci.yml`, and splitting would give
the bump job a second file for no isolation benefit.

### Decision: `peter-evans/create-pull-request@v7` for the pull request

The action commits the working-tree change on a dedicated branch
(`auto/update-blast-pin`), opens or updates the PR, and exits 0 doing nothing when
the pin did not change, which keeps the scheduled run green when upstream is
quiet. It uses the default `GITHUB_TOKEN`, so no PAT or extra secret is
stored.

### Decision: Job-level permissions, workflow default stays read-only

The workflow declares `permissions: contents: read`. The `update-pin` job
overrides with `permissions: { contents: write, pull-requests: write }`. Job-level
permissions replace the workflow default for that job only, so the `check` job
on push/PR keeps a read-only token.

### Decision: Title and commit message carry the version

The bump step records `jq -r .version pkgs/sources.json` as a step output; the
PR title and commit message are `Update blast pin to <version>`, matching the
existing manual commit convention.

### Decision: Fail the run on real errors only

`continue-on-error` is removed. The job fails when the manifest is
unreachable, the hash mismatches, or the tarball version disagrees — all cases
where `update.sh` leaves the pin untouched and a human should look. A mere
newer release no longer fails anything because it produces a PR instead.

## Risks / Trade-offs

- **Upstream serves a bad artifact** → `update.sh` aborts before writing, the
  job fails, no PR is opened. Visible, and does not block pushes.
- **PR pile-up if bumps are not reviewed** → the same branch is reused and the
  open PR is updated, so at most one bump PR is open at a time.
- **GITHUB_TOKEN cannot trigger the check job on the PR** → mitigated: pull
  requests from the same repo do trigger `check`; if that ever changes, the PR
  still gets reviewed manually. (Workflows triggered by `GITHUB_TOKEN` do run
  for same-repo PRs, so this is a note, not a mitigation.)
- **Fork PRs** → the scheduled job never runs on forks with write tokens; no
  action needed.

## Migration Plan

The `freshness` job is replaced in the same commit that adds `update-pin`, so
there is no window where both run. Nothing else migrates; the pin itself is
unchanged by this change.

## Open Questions

None.
