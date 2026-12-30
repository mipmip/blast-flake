## ADDED Requirements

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
