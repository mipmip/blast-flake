## REMOVED Requirements

### Requirement: A stale pin is surfaced on a schedule

**Reason**: Replaced by the auto-bump job: a newer upstream release now opens
a pull request instead of failing a report-only job.
**Migration**: No action needed; the scheduled `update-pin` job in
`.github/workflows/ci.yml` replaces the old freshness report.

## ADDED Requirements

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
