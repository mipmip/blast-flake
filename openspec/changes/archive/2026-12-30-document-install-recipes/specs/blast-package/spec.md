# Spec Delta

## MODIFIED Requirements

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
