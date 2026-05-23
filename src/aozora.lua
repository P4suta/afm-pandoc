--[[
  src/aozora.lua — Pandoc Lua filter for Aozora Flavored Markdown.

  Usage:
      pandoc --lua-filter=src/aozora.lua input.md -o output.html

  ADR-0001 records the decision to shell out to the `afm` CLI rather
  than reimplement the parser in Lua.

  The filter recognises:

    1. Fenced code blocks with class="afm":
         ```afm
         ｜青梅《おうめ》
         ［＃ここから２字下げ］
         ```
       → the entire block is rendered through `afm render` and
         spliced as a RawBlock("html", …).

    2. Inline afm sentinels inside ordinary paragraphs:
         彼は｜青梅《おうめ》に向かった。
       → the paragraph's plain-text representation is rendered
         through `afm render` and spliced as a RawBlock("html", …).

  Both pathways pre-escape user content via the afm CLI itself, so
  the filter must NOT do its own escaping or string concatenation
  on AST node contents. (See SECURITY.md.)
]]

local AFM_BIN = os.getenv("AFM_BIN") or "afm"

local function trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- Spawn the afm CLI with `src` on stdin and capture stdout. Returns
-- (html, err) where exactly one is non-nil.
local function run_afm(src, mode)
  -- TODO(afm-pandoc#1): replace with `pandoc.pipe` once we settle on
  -- the CLI flag set. Until then we no-op so the filter remains a
  -- pass-through during scaffolding.
  if AFM_BIN == "" or AFM_BIN == "stub" then
    return src, nil
  end
  -- The real implementation will call:
  --   pandoc.pipe(AFM_BIN, { "render", "--mode", mode }, src)
  -- and convert any non-zero exit code into a Lua error, surfaced via
  -- pandoc.utils.warning so a single bad fragment does not abort the
  -- whole document conversion.
  return src, nil
end

-- Document-level metadata cache. Populated in the Meta walker so each
-- node walker can check it without re-resolving the AST.
local doc_mode = "horizontal"

function Meta(meta)
  local m = meta.afm_mode
  if m and pandoc.utils.stringify(m) ~= "" then
    doc_mode = pandoc.utils.stringify(m)
  end
  return meta
end

function CodeBlock(block)
  if block.classes:includes("afm") then
    local html, err = run_afm(block.text, doc_mode)
    if err then
      pandoc.utils.warning("afm: " .. tostring(err))
      return nil  -- leave the block alone
    end
    return pandoc.RawBlock("html", html)
  end
  return nil
end

-- Inline sentinels: detect `｜…《…》` / `［＃…］` / `〔…〕` in a Para.
-- We treat the para's stringified content as the unit of work — the
-- afm CLI does the actual recognition.
local AFM_SENTINEL_PATTERN = "[｜［〔]"

function Para(para)
  local text = pandoc.utils.stringify(para)
  if not text:find(AFM_SENTINEL_PATTERN) then
    return nil
  end
  local html, err = run_afm(text, doc_mode)
  if err then
    pandoc.utils.warning("afm: " .. tostring(err))
    return nil
  end
  return pandoc.RawBlock("html", trim(html))
end

return {
  { Meta = Meta },
  { CodeBlock = CodeBlock, Para = Para },
}
