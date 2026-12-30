# Tasks

## 1. Complete the installation recipes

- [x] 1.1 Replace the incomplete direct package example in `README.md` with a
      complete NixOS configuration example using the flake input and overlay or
      package output; verify no example refers to an undefined `system` variable
- [x] 1.2 Add a home-manager configuration example to `README.md` that installs
      `blast` through the flake; verify it uses a defined package output and
      `home.packages`

## 2. Verify the documentation

- [x] 2.1 Check the README examples remain consistent with `flake.nix` outputs
      and still mention `nix run`, `nix profile add`, the overlay, supported
      systems, bundled Node, and the separately installed coding agent; verify
      with `openspec validate document-install-recipes --strict` and a manual
      read of the install section

## Workflow follow-up

- Archive the change after implementation and review are complete.
- When archiving, update bean `blast-flake-mfz3` with the archived proposal
  link and completed status.
