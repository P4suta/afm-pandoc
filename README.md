# afm-pandoc

A [Pandoc](https://pandoc.org/) Lua filter that pipes [Aozora Flavored
Markdown (afm)](https://github.com/P4suta/afm) — CommonMark + GFM +
Aozora Bunko typography (ruby, bouten, 縦中横, `［＃…］` annotations,
gaiji, accent decomposition) — through the `afm` CLI before Pandoc
converts the result to its final output format.

## Status

Pre-alpha scaffolding. Filter walks the AST and identifies afm fragments
but does not yet invoke the `afm` CLI.

## What this gives you

- A drop-in `--lua-filter=src/aozora.lua` that:
  - Detects fenced code blocks with `class="afm"` and replaces them
    with the rendered HTML (or LaTeX, depending on the output target).
  - Walks `Para` blocks for inline afm sentinels (`｜…《…》`,
    `［＃…］`, `〔…〕`) and rewrites them.
- Honours the `afm_mode` document-level metadata key for horizontal /
  vertical writing.
- Preserves the per-paragraph escape contract — afm-emitted HTML is
  spliced as `RawBlock("html", ...)` only after `afm` has done its own
  HTML-escape pass.

## Install

```sh
# Place the filter anywhere reachable by Pandoc and pass it via --lua-filter.
git clone https://github.com/P4suta/afm-pandoc.git
pandoc --lua-filter=afm-pandoc/src/aozora.lua input.md -o output.html
```

The `afm` binary must be on `$PATH` — see
[P4suta/afm releases](https://github.com/P4suta/afm/releases).

## Usage

Inside a Pandoc Markdown document:

```markdown
---
title: 第一章
afm_mode: vertical
---

```afm
彼は｜青梅《おうめ》に向かって走った。

［＃ここから２字下げ］
第一章
［＃ここで字下げ終わり］
```

…or just inline:

｜青梅《おうめ》に行った。
```

## Compatibility

- Pandoc ≥ 3.0 (Lua 5.4 filter API).
- afm ≥ 0.2.

## Sibling projects

| Repo | Role |
|---|---|
| [`P4suta/aozora`](https://github.com/P4suta/aozora) | Aozora Bunko notation parser |
| [`P4suta/afm`](https://github.com/P4suta/afm) | Aozora Flavored Markdown |
| [`P4suta/aozora-tools`](https://github.com/P4suta/aozora-tools) | Editor tooling |
| `P4suta/afm-hugo` | Hugo module |
| `P4suta/afm-zola` | Zola theme |
| `P4suta/afm-obsidian` | Obsidian plugin |
| `P4suta/afm-logseq` | Logseq plugin |
| **`P4suta/afm-pandoc`** (this repo) | **Pandoc Lua filter** |
| `P4suta/afm-typst` | Typst package |
| `P4suta/afm-epub` | EPUB3 generator |

## Licence

Dual-licensed under [Apache-2.0](./LICENSE-APACHE) OR [MIT](./LICENSE-MIT)
at the user's option. See [`NOTICE`](./NOTICE) for third-party material.
