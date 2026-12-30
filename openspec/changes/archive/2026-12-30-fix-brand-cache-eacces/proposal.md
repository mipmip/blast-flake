# Proposal

## Why

The second `blast run opencode` fails with
`blast: EACCES, Permission denied '/home/pim/.cache/hyai/opencode/brand/themes'`.
blast re-copies its `opencode-brand` plugin into the user cache on every launch
with `fs.cpSync(..., { recursive: true, preserveTimestamps: true })`, and cpSync
copies the source file mode. Packaged through Nix the source files are
read-only (444) in the store, so the first run creates read-only cache files
and the second run cannot overwrite them. A plain `npm install` ships 644
files, which is why upstream does not hit this. No fixed upstream release
exists yet (latest is still 0.39.3).

## What Changes

- `pkgs/blast.nix`: in `installPhase`, patch `copyOf` in the packaged
  `src/adapters/opencode.js` so the per-launch copy of `opencode-brand` into
  `~/.cache/hyai/opencode/brand` goes through a staging dir and a rename,
  instead of an unconditional `cpSync` onto the existing cache copy. The store
  canonicalizes files to read-only, so the unpatched copy fails with EACCES
  from the second launch on.
- Add a requirement to the `blast-package` spec: re-copying the brand plugin
  into the user cache SHALL succeed on every launch, not just the first.
- Link this change to bean `blast-flake-htqy` and move that bean to
  in-progress.

Out of scope: patching blast's `copyOf` to skip an existing copy (an upstream
fix), the `opencode-ask` plugin (its `settledCopy` never overwrites an existing
copy), and any change to the pin or the upstream tarball.

## Capabilities

### Modified Capabilities

- `blast-package`: gains the requirement that re-copying the brand plugin into
  the user cache SHALL succeed on every launch, so the CLI can refresh it after
  a pin bump without EACCES.

## Impact

- `pkgs/blast.nix` only, plus the delta spec. No change to `flake.nix`,
  `scripts/`, CI, or the pin.
- Bean `blast-flake-htqy` (bug "Fix EACCES on second 'blast run opencode'").
- Gate: `nix flake check` must pass, and a simulated double `cpSync` from the
  built package's brand dir must succeed.
