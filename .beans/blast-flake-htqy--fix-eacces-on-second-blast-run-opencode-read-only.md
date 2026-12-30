---
# blast-flake-htqy
title: Fix EACCES on second 'blast run opencode' (read-only brand cache)
status: completed
type: bug
priority: high
created_at: 2026-12-30T15:38:43Z
updated_at: 2026-12-30T15:43:09Z
openspec-link: openspec/changes/archive/2026-12-30-fix-brand-cache-eacces
---

Via the nix package, blast's opencode-brand plugin files are read-only (444) in the store. blast re-copies them into ~/.cache/hyai/opencode/brand on every launch with fs.cpSync, which fails with EACCES on the second run because the first copy made the cache files read-only. Fix in pkgs/blast.nix: chmod u+w the brand dir in installPhase so cache copies stay writable.
