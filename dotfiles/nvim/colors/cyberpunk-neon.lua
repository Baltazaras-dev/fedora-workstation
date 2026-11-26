-- ==============================================================================
-- Theme: Cyberpunk 2077 Dark Neon HUD for Neovim
-- Palette: Kiroshi Cyan, Arasaka Crimson & Electric Yellow over Obsidian Space
-- ==============================================================================

vim.cmd("hi clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end

vim.g.colors_name = "cyberpunk-neon"
vim.o.termguicolors = true
vim.o.background = "dark"

local c = {
  bg           = "#0a0b10",
  bg_dark      = "#07080c",
  bg_highlight = "#161922",
  bg_popup     = "#10131a",
  fg           = "#fcee0a",
  fg_alt       = "#e0e6ed",
  fg_muted     = "#555d6e",
  cyan         = "#00f0ff",
  cyan_bright  = "#33f3ff",
  yellow       = "#fcee0a",
  yellow_bright= "#fff55c",
  red          = "#ff003c",
  red_bright   = "#ff3366",
  green        = "#00ff9f",
  green_bright = "#33ffb3",
  blue         = "#0077ff",
  purple       = "#d600ff",
  orange       = "#ff7700",
  border       = "#00f0ff",
  none         = "NONE",
}

local hl = {
  -- Editor Base
  Normal       = { fg = c.fg, bg = c.bg },
  NormalFloat  = { fg = c.fg_alt, bg = c.bg_popup },
  FloatBorder  = { fg = c.border, bg = c.bg_popup },
  FloatTitle   = { fg = c.cyan, bg = c.bg_popup, bold = true },
  Cursor       = { fg = c.bg, bg = c.cyan },
  CursorLine   = { bg = c.bg_highlight },
  CursorColumn = { bg = c.bg_highlight },
  LineNr       = { fg = c.fg_muted },
  CursorLineNr = { fg = c.cyan, bold = true },
  Visual       = { fg = c.bg, bg = c.cyan, bold = true },
  Search       = { fg = c.bg, bg = c.yellow, bold = true },
  IncSearch    = { fg = c.bg, bg = c.red, bold = true },
  ColorColumn  = { bg = c.bg_highlight },
  SignColumn   = { bg = c.bg },
  StatusLine   = { fg = c.cyan, bg = c.bg_dark, bold = true },
  StatusLineNC = { fg = c.fg_muted, bg = c.bg_dark },
  VertSplit    = { fg = c.cyan, bg = c.none },
  WinSeparator = { fg = c.cyan, bg = c.none },
  Pmenu        = { fg = c.fg_alt, bg = c.bg_popup },
  PmenuSel     = { fg = c.bg, bg = c.cyan, bold = true },
  PmenuSbar    = { bg = c.bg_dark },
  PmenuThumb   = { bg = c.cyan },
  Directory    = { fg = c.cyan, bold = true },
  MatchParen   = { fg = c.yellow, bg = c.bg_highlight, bold = true, underline = true },
  Question     = { fg = c.cyan, bold = true },
  MoreMsg      = { fg = c.green, bold = true },
  WarningMsg   = { fg = c.yellow, bold = true },
  ErrorMsg     = { fg = c.red, bold = true },

  -- Syntax
  Comment        = { fg = c.fg_muted, italic = false },
  Constant       = { fg = c.yellow },
  String         = { fg = c.green },
  Character      = { fg = c.green_bright },
  Number         = { fg = c.yellow_bright, bold = true },
  Boolean        = { fg = c.cyan, bold = true },
  Float          = { fg = c.yellow_bright },
  Identifier     = { fg = c.fg_alt },
  Function       = { fg = c.red, bold = true },
  Statement      = { fg = c.cyan, bold = true },
  Conditional    = { fg = c.cyan, bold = true },
  Repeat         = { fg = c.cyan, bold = true },
  Label          = { fg = c.purple },
  Operator       = { fg = c.cyan },
  Keyword        = { fg = c.cyan, bold = true },
  Exception      = { fg = c.red, bold = true },
  PreProc        = { fg = c.purple },
  Include        = { fg = c.cyan },
  Define         = { fg = c.cyan },
  Macro          = { fg = c.purple },
  Type           = { fg = c.yellow, bold = true },
  StorageClass   = { fg = c.cyan },
  Structure      = { fg = c.cyan },
  Typedef        = { fg = c.cyan },
  Special        = { fg = c.purple },
  SpecialChar    = { fg = c.red },
  Tag            = { fg = c.cyan },
  Delimiter      = { fg = c.cyan },
  SpecialComment = { fg = c.cyan, bold = true },
  Debug          = { fg = c.red },
  Underlined     = { underline = true },
  Error          = { fg = c.red, bold = true },
  Todo           = { fg = c.bg, bg = c.yellow, bold = true },

  -- Treesitter
  ["@variable"]           = { fg = c.fg_alt },
  ["@variable.builtin"]   = { fg = c.red },
  ["@variable.parameter"] = { fg = c.orange },
  ["@constant"]           = { fg = c.yellow },
  ["@constant.builtin"]   = { fg = c.yellow_bright, bold = true },
  ["@module"]             = { fg = c.cyan },
  ["@string"]             = { fg = c.green },
  ["@string.regex"]       = { fg = c.green_bright },
  ["@string.escape"]      = { fg = c.red },
  ["@character"]          = { fg = c.green },
  ["@number"]             = { fg = c.yellow_bright },
  ["@boolean"]            = { fg = c.cyan, bold = true },
  ["@number.float"]       = { fg = c.yellow_bright },
  ["@function"]           = { fg = c.red, bold = true },
  ["@function.builtin"]   = { fg = c.red_bright, bold = true },
  ["@function.call"]      = { fg = c.red },
  ["@function.macro"]     = { fg = c.purple },
  ["@attribute"]          = { fg = c.purple },
  ["@operator"]           = { fg = c.cyan },
  ["@keyword"]            = { fg = c.cyan, bold = true },
  ["@keyword.function"]   = { fg = c.cyan, bold = true },
  ["@keyword.return"]     = { fg = c.red, bold = true },
  ["@type"]               = { fg = c.yellow, bold = true },
  ["@type.builtin"]       = { fg = c.yellow },
  ["@punctuation.delimiter"] = { fg = c.cyan },
  ["@punctuation.bracket"]   = { fg = c.fg_alt },
  ["@comment"]            = { fg = c.fg_muted },
  ["@tag"]                = { fg = c.cyan },
  ["@tag.attribute"]      = { fg = c.yellow },
  ["@tag.delimiter"]      = { fg = c.cyan },

  -- LSP / Diagnostics
  DiagnosticError            = { fg = c.red },
  DiagnosticWarn             = { fg = c.yellow },
  DiagnosticInfo             = { fg = c.cyan },
  DiagnosticHint             = { fg = c.green },
  DiagnosticUnderlineError   = { sp = c.red, underline = true },
  DiagnosticUnderlineWarn    = { sp = c.yellow, underline = true },
  DiagnosticUnderlineInfo    = { sp = c.cyan, underline = true },
  DiagnosticUnderlineHint    = { sp = c.green, underline = true },

  -- GitSigns / Diffs
  GitSignsAdd    = { fg = c.green },
  GitSignsChange = { fg = c.cyan },
  GitSignsDelete = { fg = c.red },
  DiffAdd        = { fg = c.green, bg = c.bg_highlight },
  DiffChange     = { fg = c.cyan, bg = c.bg_highlight },
  DiffDelete     = { fg = c.red, bg = c.bg_highlight },
  DiffText       = { fg = c.yellow, bg = c.bg_highlight, bold = true },

  -- Telescope
  TelescopeBorder        = { fg = c.border, bg = c.bg_popup },
  TelescopePromptBorder  = { fg = c.yellow, bg = c.bg_popup },
  TelescopePromptTitle   = { fg = c.bg, bg = c.yellow, bold = true },
  TelescopeResultsTitle  = { fg = c.bg, bg = c.cyan, bold = true },
  TelescopePreviewTitle  = { fg = c.bg, bg = c.green, bold = true },
  TelescopeSelection     = { fg = c.bg, bg = c.cyan, bold = true },
  TelescopeMatching      = { fg = c.red, bold = true },

  -- WhichKey
  WhichKey          = { fg = c.cyan, bold = true },
  WhichKeyGroup     = { fg = c.yellow, bold = true },
  WhichKeyDesc      = { fg = c.fg_alt },
  WhichKeySeparator = { fg = c.fg_muted },
  WhichKeyFloat     = { bg = c.bg_popup },
  WhichKeyBorder    = { fg = c.border, bg = c.bg_popup },
}

for group, opts in pairs(hl) do
  vim.api.nvim_set_hl(0, group, opts)
end
