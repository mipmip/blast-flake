# blast-package Specification

## Purpose

Makes the HostYourAI command line, `blast`, installable from this flake as a
normal Nix package, so users get it from the store and a profile instead of a
`curl | sh` installer that writes outside both. This capability was renamed
from `hyai-package` when upstream renamed the CLI to `blast`.

## Requirements

### Requirement: The flake exposes an installable blast package

The flake SHALL expose the CLI as `packages.<system>.blast` and as
`packages.<system>.default`, for `x86_64-linux`, `aarch64-linux` and
`aarch64-darwin`. `x86_64-darwin` is excluded because nixpkgs 26.11 dropped
support for it. It SHALL also expose an
`overlays.default` that adds the same package to a nixpkgs instance under the
attribute name `blast`. The flake SHALL NOT expose a `hyai` attribute.

#### Scenario: Building the default package

- **WHEN** a user runs `nix build .#` on a supported system
- **THEN** the build succeeds
- **AND** `result/bin/blast` exists and is executable

#### Scenario: Using the overlay

- **WHEN** a nixpkgs instance is created with `overlays = [ self.overlays.default ]`
- **THEN** `pkgs.blast` resolves to the same derivation as `packages.<system>.blast`

#### Scenario: Running without installing

- **WHEN** a user runs `nix run .# -- --version`
- **THEN** the CLI starts and reports its version

#### Scenario: The old attribute is gone

- **WHEN** a user evaluates `packages.<system>.hyai` or `nix run .#hyai`
- **THEN** evaluation fails with an attribute-missing error

### Requirement: The packaged binary is named blast and runs without a Node.js on the user's PATH

The package SHALL install the CLI as `bin/blast` and set
`meta.mainProgram = "blast"`. It SHALL supply its own Node.js, satisfying the
upstream requirement of Node 20 or newer. The user SHALL NOT need `node` or
`npm` installed for `blast` to start.

#### Scenario: No node on PATH

- **WHEN** `result/bin/blast --version` is run in an environment whose PATH
  contains no `node`
- **THEN** the command succeeds and prints the version

### Requirement: The package reports the pinned version

The `blast` binary in the built package SHALL report exactly the version
recorded in the pin. A pin whose recorded version disagrees with the version
inside the fetched tarball SHALL fail the build.

#### Scenario: Version matches the pin

- **WHEN** `blast --version` is run from the built package
- **THEN** its output equals the `version` field of the pin

### Requirement: No coding agent is bundled

`blast` launches a separate coding agent (OpenCode, Codex or Claude Code). The
package SHALL NOT place any such agent in its closure, and SHALL NOT set
`HYAI_AGENT_BIN`, so that the user's own agent is always the one that is used.

#### Scenario: Agent is absent

- **WHEN** the built package's closure is inspected
- **THEN** it contains no coding agent binary

#### Scenario: The user is told what is missing

- **WHEN** a user runs `blast doctor` with no agent installed
- **THEN** `blast` reports the agent as missing and names how to install it
- **AND** this is documented in the README as expected behaviour, not a defect

### Requirement: Installation is documented under the blast name

The README SHALL document how to install the CLI as a flake input
(`github:mipmip/blast-flake`) with the overlay, as a one-off `nix run`, and
into a profile as `#blast`. It SHALL include complete NixOS and home-manager
configuration examples that install the flake package without referring to an
undefined `system` variable. It SHALL state that a coding agent is not
included and must be installed separately.

#### Scenario: A reader can install it

- **WHEN** a reader follows the README
- **THEN** they reach a working `blast --version` without consulting other sources

#### Scenario: A NixOS user copies the configuration

- **WHEN** a NixOS user follows the README configuration example
- **THEN** the example evaluates and makes `blast` available on their system

#### Scenario: A home-manager user copies the configuration

- **WHEN** a home-manager user follows the README configuration example
- **THEN** the example evaluates and makes `blast` available in their user profile

### Requirement: The brand plugin can be re-copied into the user cache on every launch

blast re-copies `src/adapters/opencode-brand` into
`~/.cache/hyai/opencode/brand` on every launch. The package SHALL be patched
so this succeeds on the second and later launches too: store files are
read-only, so an unconditional `cpSync` onto the existing cache copy fails
with EACCES.

#### Scenario: The brand plugin is re-copied on a second launch

- **WHEN** the built package's brand plugin dir is copied twice into a fresh
  cache dir the way the patched `copyOf` does
- **THEN** both copies succeed
