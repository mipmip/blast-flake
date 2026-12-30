# Design

## Context

`blast run opencode` calls `prepareLaunch` in `src/adapters/opencode.js`, which
calls `copyOf(BRAND_DIR, dir, 'brand')`: an unconditional
`fs.cpSync(source, copy, { recursive: true, preserveTimestamps: true })` from
the packaged `src/adapters/opencode-brand` into
`~/.cache/hyai/opencode/brand`. cpSync applies the source file mode to the
destination. In the Nix store the source files are 444, so the first launch
creates read-only cache files and the second launch fails with EACCES (the
error names the `themes` subdirectory). With an npm install the source is 644
and repeated copies succeed, which is why upstream has not seen this. See
proposal.md.

## Goals / Non-Goals

- Goal: second and later `blast run opencode` launches work from the nix
  package.
- Goal: minimal diff in `pkgs/blast.nix`; no patching of upstream JS.
- Non-goal: changing blast's copy semantics upstream (that is an upstream
  issue: `copyOf` should skip an existing copy like `settledCopy` does).
- Non-goal: `opencode-ask` — `settledCopy` copies to a temp dir and renames,
  and returns early when the copy exists, so it never overwrites.

## Decisions

### D1: Patch `copyOf` in installPhase, not a chmod

A first attempt, `chmod -R u+w` on the packaged brand tree, does not work: the
Nix store canonicalizes every path to read-only, so the files are 444 again in
the store and cpSync still copies 444 into the cache. Instead the derivation
patches the one line in `copyOf` that does the unconditional copy
(`src/adapters/opencode.js`): copy to a staging dir next to the target, remove
the old copy, rename the staging dir into place. `fs.renameSync` replaces the
read-only cache files because the cache directory itself is writable, and the
staging copy keeps the per-launch refresh after a pin bump. The patch diverges
the packaged JS from the tarball bytes by one statement; the pin still hashes
the tarball, not the patched tree.

### D2: Only the brand tree

Only `opencode-brand` is re-copied on every launch. `opencode-ask` goes
through `settledCopy`, which copies to a temp dir, renames, and returns early
when the copy exists, so it never overwrites. Changing more than `copyOf`
would be scope creep.

## Risks / Trade-offs

- [Risk] A future upstream release fixes `copyOf` and the chmod becomes
  unnecessary. → Mitigation: harmless; writable plugin files in the store are
  not a defect. Remove in a future bump if upstream fixes it.
- [Risk] Writable files in a store path are unusual. → Mitigation: the store
  itself is still read-only to everyone; this only sets the mode bits stored
  in the path.

## Migration Plan

No migration: the fix lands in the next package build. Users hit by the bug can
already recover with `rm -rf ~/.cache/hyai/opencode/brand` until they get the
fixed package.

## Open Questions

None.
