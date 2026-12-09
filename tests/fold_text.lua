-- Checks the fold text handler from lazy.lua against real buffer lines, without nvim-ufo
-- installed: a stub `ufo` module captures the handler that config() passes to ufo.setup().
-- Run from the repo root: nvim --clean --headless -l tests/fold_text.lua
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")

local captured
package.loaded["ufo"] = {
  setup = function(opts)
    captured = opts
  end,
  getFolds = function()
    return {}
  end,
}

local spec
for _, s in ipairs(dofile(root .. "/lazy.lua")) do
  if s[1] == "kevinhwang91/nvim-ufo" then
    spec = s
  end
end
spec.config(spec, vim.deepcopy(spec.opts or {}))
local handler = captured.fold_virt_text_handler

-- Like ufo's ctx.get_fold_virt_text: one chunk per non-empty line, none for an empty line
local function virt_text(lnum)
  local text = vim.fn.getline(lnum)
  if text == "" then
    return {}
  end
  return { { text, "Normal" } }
end
local ctx = { get_fold_virt_text = virt_text }
local function truncate(text)
  return text
end

local failures = {}
local function check(name, lines, lnum, end_lnum, expected)
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  local ok, result = pcall(handler, virt_text(lnum), lnum, end_lnum, 200, truncate, ctx)
  local got
  if ok then
    local parts = {}
    for _, chunk in ipairs(result) do
      parts[#parts + 1] = chunk[1]
    end
    -- Drop the line count suffix and trailing padding
    got = vim.trim((table.concat(parts):gsub("%s*󰁂.*$", "")))
  else
    got = "error: " .. tostring(result)
  end
  if got == expected then
    print("ok   " .. name)
  else
    print(("FAIL %s\n     expected: %s\n     got:      %s"):format(name, expected, got))
    failures[#failures + 1] = name
  end
end

vim.g.lazy_ufo_recipe_enable_next_line_virt_text = true
check("two-line fold shows its last line once", { "if x then", "end" }, 1, 2, "if x then end")
check("three-line fold shows the next and last lines", { "foo = {", "  a = 1,", "}" }, 1, 3, "foo = { a = 1, }")
check("blank line before the last line isn't repeated", { "if x then", "", "end" }, 1, 3, "if x then end")
check("blank last line doesn't error", { "local function f()", "  return 1", "" }, 1, 3, "local function f() return 1")
check("long fold shows ... before the last line", { "do", "  a()", "  b()", "  c()", "end" }, 1, 5, "do ... end")

vim.g.lazy_ufo_recipe_enable_next_line_virt_text = false
check("without next-line text, shows ... and the last line", { "if x then", "  y()", "end" }, 1, 3, "if x then ... end")

if #failures > 0 then
  print(("%d check(s) failed"):format(#failures))
  os.exit(1)
end
print("All checks passed")
