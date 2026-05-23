# 0001. Shell out to the afm CLI from the Lua filter

- Status: accepted
- Date: 2026-04-28
- Deciders: @P4suta
- Tags: architecture, integration

## Context

Pandoc's filter API supports two embedding shapes for non-trivial
parsers:

- **JSON filters** — external processes that read Pandoc JSON on stdin
  and emit transformed JSON on stdout. Polyglot but heavy.
- **Lua filters** — in-process Lua scripts that walk the AST. Lighter
  to ship and trivially cross-platform, since Pandoc bundles its own
  Lua 5.4.

afm — the Aozora Flavored Markdown reference parser — is implemented in
Rust. Reimplementing afm's seven-phase lexer in pure Lua would be a
multi-month effort and would diverge from the upstream parser at the
first edge case. The remaining options are:

1. **Bundle a Lua port of afm.** Rejected — see Alternatives.
2. **Spawn the `afm` binary from inside the Lua filter** via
   `pandoc.pipe(cmd, args, stdin)`. Pandoc 3.0 added `pandoc.pipe`
   precisely for this kind of bridge.

## Decision

Adopt option 2: spawn the `afm` CLI from inside the Lua filter via
`pandoc.pipe`. The filter ships only Lua sources; the `afm` binary is
expected to be on `$PATH`.

## Consequences

Easier:
- **Spec parity is automatic.** afm bug fixes flow into afm-pandoc on
  the next afm release.
- **Maintenance surface is minimal.** A single Lua file plus a fixture
  directory.

Harder:
- **Per-fragment process overhead.** Each afm fragment spawns one
  `afm render`. Documents with many small fragments will be slow.
  Mitigation: batch into a single `afm render` per document by joining
  fragments with sentinel separators (revisit if it matters in
  practice).
- **External dependency.** Users must install `afm` separately. We
  publish prebuilt binaries from the afm repo to ease this.

## Alternatives considered

- **Lua port of afm** — rejected. Aozora's seven-phase lexer is
  non-trivial; a port would diverge from the upstream parser within
  months and create a second authority for spec compliance.
- **JSON filter (`afm-pandoc` as a Rust binary speaking Pandoc JSON
  on stdin/stdout)** — kept as a future option. Worth revisiting if
  per-fragment overhead becomes a real bottleneck. Until then the Lua
  filter is the cheaper integration shape.

## References

- afm parse pipeline: <https://github.com/P4suta/afm/blob/main/docs/adr/0008-MOVED.md>
- Pandoc Lua filters: <https://pandoc.org/lua-filters.html>
- `pandoc.pipe`: <https://pandoc.org/lua-filters.html#module-pandoc>
