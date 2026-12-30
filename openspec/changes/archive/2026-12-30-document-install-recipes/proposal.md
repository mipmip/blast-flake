# Proposal

Beans: [blast-flake-mfz3](../../../.beans/blast-flake-mfz3--install-documentation.md)

## Why

The README explains how to install `blast`, but the NixOS snippet refers to an
undefined `system` variable and there is no home-manager example. People
following the install section should be able to copy a complete configuration
for their setup.

## What Changes

- Complete the NixOS installation example using the flake overlay or package
  output.
- Add a home-manager installation example.
- Keep the existing one-off run, profile install, overlay, supported systems,
  Node, and coding agent guidance.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `blast-package`: The installation documentation requirement covers complete
  NixOS and home-manager configuration examples in addition to the existing
  flake input, overlay, one-off run, profile install, and coding agent notes.

## Impact

`README.md` only. No flake outputs, package builds, or runtime behavior change.
