## Why

The scheduled freshness job only reports that upstream is ahead of the pin; a
human still has to run `scripts/update.sh`, commit, and open a pull request.
Upstream releases roughly weekly, so the pin drifts between bumps. The update
path is already a single command and already verifies the published sha256
and the tarball version before writing anything, so it can run unattended.

## What Changes

- Replace the `freshness` job in `.github/workflows/ci.yml` with an `update-pin`
  job on the same weekly schedule (plus `workflow_dispatch`): it runs
  `scripts/update.sh` and, when the pin changed, opens a pull request with
  `peter-evans/create-pull-request@v7`.
- The job declares `contents: write` and `pull-requests: write` at job level;
  the workflow default stays `contents: read`, so the `check` job keeps a
  read-only token.
- Update the `continuous-integration` spec: a newer upstream release SHALL open a
  bump pull request instead of failing a report-only job.
- Link this change to bean `blast-flake-6axl`.

Out of scope: merging the bump pull request automatically (a human reviews and
merges it), changing `scripts/update.sh`, `flake.nix` or `pkgs/`, darwin
runners, and a binary cache.

## Capabilities

### Modified Capabilities

- `continuous-integration`: the scheduled job now bumps the pin and opens a pull
  request when upstream publishes a newer release, instead of only reporting
  that the pin is stale.

## Impact

- `.github/workflows/ci.yml`: one job replaced; new workflow files are not
  needed.
- README and CHANGELOG describe the automatic bump.
- No change to `flake.nix`, `pkgs/`, or `scripts/update.sh`.
- Bump pull requests arrive from branch `auto/update-blast-pin` and run the
  `check` job like any other pull request, so a bad pin cannot merge green.
