# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] - 2026-12-09

First tagged release.

### Added
- **Plugin specs** (from `lazy.lua`), all loaded at startup (`lazy = false`):
  - `kevinhwang91/nvim-ufo`, with `kevinhwang91/promise-async`
  - `luukvbaal/statuscol.nvim`
- **nvim-ufo setup**:
  - Folds come from treesitter, falling back to indent, for every filetype (`provider_selector`)
  - `open_fold_hl_timeout = 400` and `enable_get_fold_virt_text = true`
  - Fold preview window with a top and bottom border and `<C-u>`/`<C-d>` to scroll, `[`/`]` to jump to the top/bottom
- **Fold text**: a closed fold shows its first line, ` ... `, and its last line, then a suffix ` 󰁂 N P%` (folded line count and percent of the buffer) in the `MoreMsg` highlight
- **statuscol.nvim setup**: a status column of line number, fold column and sign column, each clickable, with `relculright = true`
- **Command** `:ToggleFoldsAtCurrentIndentation`: opens or closes every treesitter fold that starts at the cursor line's indentation (opens them if the cursor is in a closed fold, otherwise closes them)
- **Keymaps**:
  - `zr`: open all folds (`require("ufo").openAllFolds()`)
  - `zm`: close all folds (`require("ufo").closeAllFolds()`)
  - `<leader>z`: toggle the fold under the cursor (`za`)
  - `<leader>Z`: `:ToggleFoldsAtCurrentIndentation`
- **Options** (recipe `opts`, all off/unset by default):
  - `enable_next_line_virt_text`: for short folds (two lines or fewer, not counting blank lines right after the first) or folds whose first line is only `{`, show the next line inline in the fold text and join the last line without ` ... `
  - `enable_align_suffix`: right-align the fold suffix to a fixed column so it lines up across folds
  - `align_suffix_target_width`: the column to align to; defaults to `textwidth`

### Behavior worth knowing
- **Global fold options are set** when nvim-ufo loads: `foldcolumn = "1"`, `foldlevel = 99`, `foldlevelstart = 99`, `foldenable = true`
- **`fillchars` is replaced**, not appended to: `eob`, `fold` and `foldsep` become spaces and `foldopen`/`foldclose` become Nerd Font chevrons. This also hides the `~` on lines past the end of the buffer and drops any other `fillchars` you set before it loads
- **`zr` and `zm` are remapped** to open/close *all* folds, instead of Vim's default of changing `foldlevel` by one
- With `enable_align_suffix` and no `align_suffix_target_width`, the suffix isn't aligned if `textwidth` is `0` (Neovim's default)
- The fold preview window is configured, but no key to open it is mapped; map `require("ufo").peekFoldedLinesUnderCursor` yourself to use it
- Options are stored in `vim.g.lazy_ufo_recipe_*` variables and only take effect when they're set to a truthy value
