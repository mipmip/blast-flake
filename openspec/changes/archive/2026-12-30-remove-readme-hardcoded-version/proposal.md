# Proposal

Bean: [blast-flake-463u](../../../.beans/blast-flake-463u--03-release-and-maintenance.md)

## Why

The README repeats the pinned version in the current-version line and in the
licence URL. After a version bump that changes only `pkgs/sources.json`, the
README still names the old version, which contradicts the `version-pin`
requirement that the pin is the single source of the version.

## What Changes

- Remove the literal current version from the README and point readers at
  `pkgs/sources.json` for the pinned version.
- Remove the literal version from the licence URL and refer readers to the
  licence inside the packaged tarball.
- Keep the version string out of the README so a version bump needs no README
  edit.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None. The existing `version-pin` requirement already states that the pin is the
single source and that a version bump changes no other file; this change makes
the README comply with it.

## Impact

- `README.md` only.
