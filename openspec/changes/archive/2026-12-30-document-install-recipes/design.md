# Design

## Context

See proposal.md - Why. The flake exposes `packages.<system>.blast` and
`overlays.default`, and the README already covers one-off runs, profile
installs, and an overlay-based flake input. The standalone NixOS line is
incomplete and home-manager is missing.

## Goals / Non-Goals

**Goals:**

- README installation examples work when copied into a NixOS or home-manager
  configuration.
- Keep the existing installation methods and unrelated README sections intact.

**Non-Goals:**

- Adding a NixOS or home-manager module output to the flake.
- Changing package outputs, builds, or supported systems.

## Decisions

- Use the existing flake package and overlay in the snippets instead of adding
  a flake module. `blast` is a CLI without module options, so a module output
  would add API surface without simplifying installation.
- Show explicit system and `pkgs` bindings in both recipes so no example relies
  on an undefined `system` variable.
- Document the same package through both NixOS (`environment.systemPackages`)
  and home-manager (`home.packages`) module contexts.

## Risks / Trade-offs

- Snippets can drift from flake outputs -> verify each example references
  existing flake attributes and evaluate the Nix expressions in the flake
  check or parse check available during implementation.
