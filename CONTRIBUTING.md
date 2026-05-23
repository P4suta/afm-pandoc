# Contributing to afm-pandoc

Thank you for considering a contribution.

## Licence agreement

By submitting a contribution to this repository you agree that your
contribution is offered under the project's dual licence — Apache-2.0 OR
MIT, at the user's option.

## Issues vs discussions

- Use **Issues** for confirmed bugs, regressions, or concrete feature
  proposals.
- Use **Discussions** for open-ended questions and design ideas.

Security issues do not go in either — see [`SECURITY.md`](./SECURITY.md).

## Local development

Prerequisites:
- **Pandoc** ≥ 3.0.
- **Lua** ≥ 5.4 (Pandoc bundles its own; only needed if running unit
  tests outside Pandoc).
- **afm** CLI on `$PATH`.

Run the tests:

```sh
just test                  # pandoc --lua-filter=src/aozora.lua over test/fixtures/
```

## Coding conventions

- **Lua 5.4.** No nightly Pandoc / Lua features.
- **No global mutation.** Filter functions return new AST nodes; do not
  monkey-patch the Pandoc API.
- **Escape-once contract.** Anything emitted as `RawBlock("html", …)`
  has already been HTML-escaped by `afm`; do not double-escape and do
  not pass user content through string concatenation.

## Conventional Commits

Allowed scopes: `filter`, `inline`, `block`, `meta`, `examples`, `docs`, `ci`.

## Pull request gates

- All `test/fixtures/` golden files match (`just test` green).
- `pandoc --lua-filter=src/aozora.lua` succeeds with `--strict` on the
  example documents.
