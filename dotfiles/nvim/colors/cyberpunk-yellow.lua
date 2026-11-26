-- ==============================================================================
-- Theme: Cyberpunk 2077 High-Voltage Yellow Screen for Neovim
-- Palette: Deep Cyan-Blue Typography & Cyber Accents over Electric Yellow
-- ==============================================================================

vim.cmd("hi clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end

vim.g.colors_name = "cyberpunk-yellow"
vim.o.termguicolors = true
vim.o.background = "light"

local c = {
  bg           = "#fcee0a",
  bg_dark      = "#ebd807",
  bg_highlight = "#e8d405",
  bg_popup     = "#faea20",
  fg           = "#005066", -- Deep Cyan-Blue
  fg_alt       = "#003c4d",
  fg_muted     = "#7a6e00",
  cyan         = "#005066",
  cyan_bright  = "#007a99",
  yellow       = "#8a7500",
  red          = "#c80030",
  green        = "#007828",
  blue         = "#004c9e",
  purple       = "#750099",
  orange       = "#b85400",
  border       = "#005066",
  selection    = "#005066",
  selection_fg = "#fcee0a",
  none         = "NONE",
}

local hl = {
  -- Editor Base
  Normal       = { fg = c.fg, bg = c.bg },
  NormalFloat  = { fg = c.fg, bg = c.bg_popup },
  FloatBorder  = { fg = c.border, bg = c.bg_popup },
  FloatTitle   = { fg = c.cyan, bg = c.bg_popup, bold = true },
  Cursor       = { fg = c.bg, bg = c.cyan },
  CursorLine   = { bg = c.bg_highlight },
  CursorColumn = { bg = c.bg_highlight },
  LineNr       = { fg = c.fg_muted },
  CursorLineNr = { fg = c.cyan, bold = true },
  Visual       = { fg = c.selection_fg, bg = c.selection, bold = true },
  Search       = { fg = c.selection_fg, bg = c.selection, bold = true },
  IncSearch    = { fg = c.bg, bg = c.red, bold = true },
  ColorColumn  = { bg = c.bg_highlight },
  SignColumn   = { bg = c.bg },
  StatusLine   = { fg = c.fg, bg = c.bg_dark, bold = true },
  StatusLineNC = { fg = c.fg_muted, bg = c.bg_dark },
  VertSplit    = { fg = c.border, bg = c.none },
  WinSeparator = { fg = c.border, bg = c.none },
  Pmenu        = { fg = c.fg, bg = c.bg_popup },
  PmenuSel     = { fg = c.selection_fg, bg = c.selection, bold = true },
  PmenuSbar    = { bg = c.bg_dark },
  PmenuThumb   = { bg = c.cyan },
  Directory    = { fg = c.blue, bold = true },
  MatchParen   = { fg = c.red, bg = c.bg_highlight, bold = true, underline = true },
  Question     = { fg = c.cyan, bold = true },
  MoreMsg      = { fg = c.green, bold = true },
  WarningMsg   = { fg = c.orange, bold = true },
  ErrorMsg     = { fg = c.red, bold = true },

  -- Syntax
  Comment        = { fg = c.fg_muted, italic = false },
  Constant       = { fg = c.blue, bold = true },
  String         = { fg = c.green },
  Character      = { fg = c.green },
  Number         = { fg = c.blue, bold = true },
  Boolean        = { fg = c.purple, bold = true },
  Float          = { fg = c.blue },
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
  Type           = { fg = c.blue, bold = true },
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
  Todo           = { fg = c.selection_fg, bg = c.cyan, bold = true },

  -- Treesitter
  ["@variable"]           = { fg = c.fg },
  ["@variable.builtin"]   = { fg = c.red },
  ["@variable.parameter"] = { fg = c.orange },
  ["@constant"]           = { fg = c.blue, bold = true },
  ["@constant.builtin"]   = { fg = c.blue, bold = true },
  ["@module"]             = { fg = c.cyan },
  ["@string"]             = { fg = c.green },
  ["@string.regex"]       = { fg = c.green },
  ["@string.escape"]      = { fg = c.red },
  ["@character"]          = { fg = c.green },
  ["@number"]             = { fg = c.blue, bold = true },
  ["@boolean"]            = { fg = c.purple, bold = true },
  ["@number.float"]       = { fg = c.blue },
  ["@function"]           = { fg = c.red, bold = true },
  ["@function.builtin"]   = { fg = c.red, bold = true },
  ["@function.call"]      = { fg = c.red },
  ["@function.macro"]     = { fg = c.purple },
  ["@attribute"]          = { fg = c.purple },
  ["@operator"]           = { fg = c.cyan },
  ["@keyword"]            = { fg = c.cyan, bold = true },
  ["@keyword.function"]   = { fg = c.cyan, bold = true },
  ["@keyword.return"]     = { fg = c.red, bold = true },
  ["@type"]               = { fg = c.blue, bold = true },
  ["@type.builtin"]       = { fg = c.blue },
  ["@punctuation.delimiter"] = { fg = c.cyan },
  ["@punctuation.bracket"]   = { fg = c.fg_alt },
  ["@comment"]            = { fg = c.fg_muted },
  ["@tag"]                = { fg = c.cyan },
  ["@tag.attribute"]      = { fg = c.blue },
  ["@tag.delimiter"]      = { fg = c.cyan },

  -- LSP / Diagnostics
  DiagnosticError            = { fg = c.red },
  DiagnosticWarn             = { fg = c.orange },
  DiagnosticInfo             = { fg = c.cyan },
  DiagnosticHint             = { fg = c.green },
  DiagnosticUnderlineError   = { sp = c.red, underline = true },
  DiagnosticUnderlineWarn    = { sp = c.orange, underline = true },
  DiagnosticUnderlineInfo    = { sp = c.cyan, underline = true },
  DiagnosticUnderlineHint    = { sp = c.green, underline = true },

  -- GitSigns / Diffs
  GitSignsAdd    = { fg = c.green },
  GitSignsChange = { fg = c.cyan },
  GitSignsDelete = { fg = c.red },
  DiffAdd        = { fg = c.green, bg = c.bg_highlight },
  DiffChange     = { fg = c.cyan, bg = c.bg_highlight },
  DiffDelete     = { fg = c.red, bg = c.bg_highlight },
  DiffText       = { fg = c.blue, bg = c.bg_highlight, bold = true },

  -- Telescope
  TelescopeBorder        = { fg = c.border, bg = c.bg_popup },
  TelescopePromptBorder  = { fg = c.cyan, bg = c.bg_popup },
  TelescopePromptTitle   = { fg = c.selection_fg, bg = c.cyan, bold = true },
  TelescopeResultsTitle  = { fg = c.selection_fg, bg = c.blue, bold = true },
  TelescopePreviewTitle  = { fg = c.selection_fg, bg = c.green, bold = true },
  TelescopeSelection     = { fg = c.selection_fg, bg = c.selection, bold = true },
  TelescopeMatching      = { fg = c.red, bold = true },

  -- WhichKey
  WhichKey          = { fg = c.cyan, bold = true },
  WhichKeyGroup     = { fg = c.blue, bold = true },
  WhichKeyDesc      = { fg = c.fg },
  WhichKeySeparator = { fg = c.fg_muted },
  WhichKeyFloat     = { bg = c.bg_popup },
  WhichKeyBorder    = { fg = c.border, bg = c.bg_popup },
}

for group, opts in pairs(hl) do
  vim.api.nvim_set_hl(0, group, opts)
end
