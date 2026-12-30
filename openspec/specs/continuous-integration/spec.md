# continuous-integration Specification

## Purpose

Keeps every push and pull request validated by the flake's own checks, and
opens a reviewed pull request on a schedule when upstream has published a newer
blast version than the pinned one.

## Requirements

### Requirement: Every push and pull request is validated

The repository SHALL run the flake's checks on every push and every pull
request. The run SHALL invoke the flake's existing `checks` output rather than
reimplementing them, so a check added to the flake is enforced without a second
edit. A failing check SHALL fail the run with a non-zero status.

#### Scenario: A broken push is rejected

- **WHEN** a commit that fails `nix flake check` is pushed or opened as a pull
  request
- **THEN** the workflow run fails

#### Scenario: Checked-in checks are what runs

- **WHEN** a new check is added to the flake's `checks` output
- **THEN** the workflow enforces it on the next run without the workflow itself
  being edited

### Requirement: Continuous integration is limited to x86_64-linux

The push and pull-request workflow SHALL evaluate only `x86_64-linux`. It SHALL
NOT attempt to build `aarch64-darwin` or `aarch64-linux` on that runner.

#### Scenario: Darwin is not built on Linux

- **WHEN** the push or pull-request workflow runs
- **THEN** it builds and checks only `x86_64-linux`
- **AND** it does not fail because a darwin target cannot build there

### Requirement: A newer upstream release opens a bump pull request

The repository SHALL run a scheduled job that invokes the update script in
write mode. When the pin changes, the job SHALL commit the new
`pkgs/sources.json` on a dedicated branch and open a pull request whose title
names the new version. The job SHALL NOT merge the pull request itself. When the
pin is current, the job SHALL succeed and SHALL NOT create a commit or pull
request.

#### Scenario: A newer release exists

- **WHEN** the scheduled job runs and upstream has published a newer version
- **THEN** the update script verifies the published sha256 against the
  downloaded artifact and the tarball version against the manifest
- **AND** a pull request is opened with the new pin
- **AND** the pull request title names the new version

#### Scenario: The pin is current

- **WHEN** the scheduled job runs and the pin names the newest release
- **THEN** the job succeeds
- **AND** no pull request or commit is created

#### Scenario: The manifest disagrees with the artifact

- **WHEN** the scheduled job runs and the published sha256 or the tarball
  version does not match the manifest
- **THEN** the job fails
- **AND** the pin is left unchanged
- **AND** no pull request is created

### Requirement: The bump job's write access stays scoped

The scheduled bump job SHALL declare `contents: write` and
`pull-requests: write` at job level. The workflow default SHALL remain
`contents: read`, and the push and pull-request check job SHALL NOT gain write
access.

#### Scenario: The check job runs on a push

- **WHEN** the check job runs on a push or pull request
- **THEN** its token has read-only contents access
- **AND** the bump job is not part of that run
