---
# blast-flake-xedu
title: Rename hyai-flake to blast-flake
status: completed
openspec-link: openspec/changes/archive/2026-12-30-rename-hyai-to-blast
type: epic
priority: high
created_at: 2026-12-30T14:04:27Z
updated_at: 2026-12-30T14:24:19Z
---

Upstream renamed the hyai CLI to blast (github.com/hostyourai/blast). The flake repo is renamed to mipmip/blast-flake as well. This epic renames all in-repo references: flake attrs, pkgs/blast.nix, CI branch and PR titles, README/AGENTS/CHANGELOG, openspec spec id hyai-package -> blast-package, and the bean prefix. Clean cut, no hyai alias: packages/apps expose blast only and the package installs bin/blast only. Historical openspec archive and upstream compat (HYAI_API_KEY, ~/.config/hyai) stay untouched.
