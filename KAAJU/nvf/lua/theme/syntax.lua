local Theme = require("theme.palette")
local darken = require("highlights").darken

function Theme.apply_syntax(acc)
  local map = {
    -- Comments & inlay hints
    Comment = { fg = acc.muted, italic = true, bg = "NONE" },
    ["@comment"] = { fg = acc.muted, italic = true, bg = "NONE" },
    LspInlayHint = { fg = acc.muted, italic = true, bg = "NONE" },

    -- Variables, params, Nix/struct keys & modules
    Identifier = { fg = acc.fg, bg = "NONE" },
    ["@variable"] = { fg = acc.fg, bg = "NONE" },
    ["@lsp.type.variable"] = {}, -- let Treesitter colors show through
    ["@lsp.typemod.variable.mutable"] = { underline = true },
    ["@variable.parameter"] = { fg = acc.rose, italic = true, bg = "NONE" },
    ["@lsp.type.parameter"] = { fg = acc.rose, italic = true, bg = "NONE" },
    ["@variable.member"] = { fg = acc.foam, bg = "NONE" },
    ["@property"] = { fg = acc.foam, bg = "NONE" },
    ["@lsp.type.property"] = { fg = acc.foam, bg = "NONE" },
    ["@variable.builtin"] = { fg = acc.love, italic = true, bg = "NONE" },
    ["@lsp.type.selfKeyword"] = { fg = acc.love, italic = true, bg = "NONE" },
    ["@lsp.type.selfTypeKeyword"] = { fg = acc.gold, italic = true, bg = "NONE" },
    ["@module"] = { fg = acc.sky, bg = "NONE" },
    ["@lsp.type.namespace"] = { fg = acc.sky, bg = "NONE" },

    -- Strings & literals
    String = { fg = acc.gold, bg = "NONE" },
    ["@string"] = { fg = acc.gold, bg = "NONE" },
    ["@string.escape"] = { fg = acc.sky, bg = "NONE" },
    ["@string.regexp"] = { fg = acc.sage, bg = "NONE" },
    ["@string.special.path"] = { fg = acc.sage, bg = "NONE" },
    ["@string.special.url"] = { fg = acc.sky, underline = true, bg = "NONE" },
    ["@lsp.type.formatSpecifier"] = { fg = acc.rose, bg = "NONE" },
    Number = { fg = acc.rose, bg = "NONE" },
    Boolean = { fg = acc.rose, bold = true, bg = "NONE" },
    Constant = { fg = acc.rose, bg = "NONE" },
    ["@number"] = { fg = acc.rose, bg = "NONE" },
    ["@boolean"] = { fg = acc.rose, bold = true, bg = "NONE" },
    ["@constant"] = { fg = acc.rose, bg = "NONE" },
    ["@constant.builtin"] = { fg = acc.rose, bold = true, bg = "NONE" },

    -- Types, structs, enums & traits
    Type = { fg = acc.foam, bg = "NONE" },
    ["@type"] = { fg = acc.foam, bg = "NONE" },
    ["@type.builtin"] = { fg = acc.foam, italic = true, bg = "NONE" },
    ["@lsp.type.type"] = { fg = acc.foam, bg = "NONE" },
    ["@lsp.type.struct"] = { fg = acc.foam, bg = "NONE" },
    ["@lsp.type.enum"] = { fg = acc.foam, bg = "NONE" },
    ["@lsp.type.interface"] = { fg = acc.sky, italic = true, bg = "NONE" },
    ["@lsp.type.typeParameter"] = { fg = acc.iris, italic = true, bg = "NONE" },
    ["@lsp.type.enumMember"] = { fg = acc.rose, bg = "NONE" },

    -- Functions & macros
    Function = { fg = acc.pine, bg = "NONE" },
    ["@function"] = { fg = acc.pine, bg = "NONE" },
    ["@function.call"] = { fg = acc.pine, bg = "NONE" },
    ["@function.method"] = { fg = acc.sky, bg = "NONE" },
    ["@function.method.call"] = { fg = acc.sky, bg = "NONE" },
    ["@function.macro"] = { fg = acc.love, bg = "NONE" },
    ["@constant.macro"] = { fg = acc.love, bg = "NONE" },
    ["@lsp.type.macro"] = { fg = acc.love, bg = "NONE" },
    ["@lsp.type.derive"] = { fg = acc.iris, italic = true, bg = "NONE" },

    -- Keywords
    Keyword = { fg = acc.iris, bg = "NONE" },
    Conditional = { fg = acc.iris, italic = true, bg = "NONE" },
    Repeat = { fg = acc.iris, italic = true, bg = "NONE" },
    Statement = { fg = acc.iris, bg = "NONE" },
    ["@keyword"] = { fg = acc.iris, bg = "NONE" },
    ["@keyword.function"] = { fg = acc.iris, bg = "NONE" },
    ["@keyword.type"] = { fg = acc.iris, bg = "NONE" },
    ["@keyword.modifier"] = { fg = acc.iris, italic = true, bg = "NONE" },
    ["@keyword.import"] = { fg = acc.love, italic = true, bg = "NONE" },
    ["@keyword.return"] = { fg = acc.love, italic = true, bg = "NONE" },
    ["@keyword.conditional"] = { fg = acc.iris, italic = true, bg = "NONE" },
    ["@keyword.repeat"] = { fg = acc.iris, italic = true, bg = "NONE" },
    ["@keyword.operator"] = { fg = acc.subtle, bg = "NONE" },

    -- Operators, attributes, lifetimes & punctuation
    Operator = { fg = acc.subtle, bg = "NONE" },
    ["@operator"] = { fg = acc.subtle, bg = "NONE" },
    ["@attribute"] = { fg = acc.iris, italic = true, bg = "NONE" },
    ["@label"] = { fg = acc.love, italic = true, bg = "NONE" },
    ["@lsp.type.lifetime"] = { fg = acc.love, italic = true, bg = "NONE" },
    ["@lsp.mod.deprecated"] = { strikethrough = true },
    ["@punctuation.special"] = { fg = acc.sky, bg = "NONE" },
    ["@punctuation.delimiter"] = { fg = acc.subtle, bg = "NONE" },
    ["@punctuation.bracket"] = { fg = acc.subtle, bg = "NONE" },

    -- Diagnostics
    DiagnosticError = { fg = acc.love, bg = "NONE" },
    DiagnosticWarn = { fg = acc.gold, bg = "NONE" },
    DiagnosticInfo = { fg = acc.foam, bg = "NONE" },
    DiagnosticHint = { fg = acc.iris, bg = "NONE" },
    DiagnosticVirtualTextError = { fg = acc.love, italic = true, bg = "NONE" },
    DiagnosticVirtualTextWarn = { fg = acc.gold, italic = true, bg = "NONE" },
    DiagnosticVirtualTextInfo = { fg = acc.foam, italic = true, bg = "NONE" },
    DiagnosticVirtualTextHint = { fg = acc.iris, italic = true, bg = "NONE" },
    DiagnosticUnderlineError = { undercurl = true, sp = acc.love },
    DiagnosticUnderlineWarn = { undercurl = true, sp = acc.gold },
    DiagnosticUnderlineInfo = { undercurl = true, sp = acc.foam },
    DiagnosticUnderlineHint = { undercurl = true, sp = acc.iris },

    -- Diffs & Git
    Added = { fg = acc.sage, bg = "NONE" },
    Changed = { fg = acc.gold, bg = "NONE" },
    Removed = { fg = acc.love, bg = "NONE" },
    DiffAdd = { bg = darken(acc.sage, 0.25) },
    DiffChange = { bg = darken(acc.gold, 0.2) },
    DiffDelete = { fg = acc.love, bg = darken(acc.love, 0.25) },

    -- Rainbow delimiters
    RainbowDelimiterRed = { fg = acc.love, bg = "NONE" },
    RainbowDelimiterYellow = { fg = acc.gold, bg = "NONE" },
    RainbowDelimiterBlue = { fg = acc.pine, bg = "NONE" },
    RainbowDelimiterOrange = { fg = acc.rose, bg = "NONE" },
    RainbowDelimiterGreen = { fg = acc.sage, bg = "NONE" },
    RainbowDelimiterViolet = { fg = acc.iris, bg = "NONE" },
    RainbowDelimiterCyan = { fg = acc.foam, bg = "NONE" },

    -- Blink.cmp
    BlinkCmpLabel = { fg = acc.fg, bg = "NONE" },
    BlinkCmpLabelMatch = { fg = acc.gold, bold = true, bg = "NONE" },
    BlinkCmpLabelDeprecated = { fg = acc.muted, strikethrough = true, bg = "NONE" },
    BlinkCmpGhostText = { fg = acc.muted, italic = true, bg = "NONE" },
    BlinkCmpKindFunction = { fg = acc.pine, bg = "NONE" },
    BlinkCmpKindMethod = { fg = acc.sky, bg = "NONE" },
    BlinkCmpKindVariable = { fg = acc.fg, bg = "NONE" },
    BlinkCmpKindField = { fg = acc.foam, bg = "NONE" },
    BlinkCmpKindProperty = { fg = acc.foam, bg = "NONE" },
    BlinkCmpKindKeyword = { fg = acc.iris, bg = "NONE" },
    BlinkCmpKindStruct = { fg = acc.foam, bg = "NONE" },
    BlinkCmpKindClass = { fg = acc.foam, bg = "NONE" },
    BlinkCmpKindInterface = { fg = acc.sky, bg = "NONE" },
    BlinkCmpKindEnum = { fg = acc.rose, bg = "NONE" },
    BlinkCmpKindConstant = { fg = acc.rose, bg = "NONE" },
    BlinkCmpKindSnippet = { fg = acc.gold, bg = "NONE" },
    BlinkCmpKindModule = { fg = acc.sky, bg = "NONE" },

    -- Neo-tree
    NeoTreeDirectoryName = { fg = acc.pine, bg = "NONE" },
    NeoTreeDirectoryIcon = { fg = acc.pine, bg = "NONE" },
    NeoTreeRootName = { fg = acc.iris, bold = true, bg = "NONE" },
    NeoTreeIndentMarker = { fg = acc.muted, bg = "NONE" },
    NeoTreeGitAdded = { fg = acc.sage, bg = "NONE" },
    NeoTreeGitModified = { fg = acc.gold, bg = "NONE" },
    NeoTreeGitDeleted = { fg = acc.love, bg = "NONE" },
    NeoTreeGitUntracked = { fg = acc.rose, bg = "NONE" },
    NeoTreeGitConflict = { fg = acc.love, bold = true, bg = "NONE" },

    -- Alpha dashboard
    AlphaHeader = { fg = acc.iris, bold = true, bg = "NONE" },
    AlphaButtons = { fg = acc.foam, bg = "NONE" },
    AlphaShortcut = { fg = acc.gold, bold = true, bg = "NONE" },
    AlphaFooter = { fg = acc.muted, italic = true, bg = "NONE" },

    -- Telescope, WhichKey, Trouble, Leap, Todo, HighlightUndo
    TelescopeMatching = { fg = acc.gold, bold = true, bg = "NONE" },
    TelescopePromptPrefix = { fg = acc.iris, bg = "NONE" },
    TelescopeTitle = { fg = acc.iris, bold = true, bg = "NONE" },

    WhichKey = { fg = acc.iris, bold = true, bg = "NONE" },
    WhichKeyGroup = { fg = acc.foam, bg = "NONE" },
    WhichKeyDesc = { fg = acc.fg, bg = "NONE" },
    WhichKeySeparator = { fg = acc.muted, bg = "NONE" },
    WhichKeyNormal = { bg = "NONE" },

    TroubleCount = { fg = acc.gold, bold = true, bg = "NONE" },
    TroubleNormal = { bg = "NONE" },

    LeapMatch = { fg = acc.gold, bold = true, underline = true, bg = "NONE" },
    LeapLabel = { fg = acc.bg, bg = acc.love, bold = true },
    LeapBackdrop = { fg = acc.muted },

    Todo = { fg = acc.gold, bold = true, italic = true, bg = "NONE" },
    HighlightUndo = { fg = acc.bg, bg = acc.gold, bold = true },

    -- Render-Markdown / Markdown
    ["@markup.heading.1"] = { fg = acc.iris, bold = true, bg = "NONE" },
    ["@markup.heading.2"] = { fg = acc.foam, bold = true, bg = "NONE" },
    ["@markup.heading.3"] = { fg = acc.rose, bold = true, bg = "NONE" },
    ["@markup.heading.4"] = { fg = acc.gold, bold = true, bg = "NONE" },
    ["@markup.heading.5"] = { fg = acc.pine, bold = true, bg = "NONE" },
    ["@markup.heading.6"] = { fg = acc.sage, bold = true, bg = "NONE" },
    ["@markup.raw"] = { fg = acc.sage, bg = "NONE" },
    ["@markup.quote"] = { fg = acc.subtle, italic = true, bg = "NONE" },
    ["@markup.link.url"] = { fg = acc.sky, underline = true, bg = "NONE" },
    ["@markup.strong"] = { bold = true },
    ["@markup.italic"] = { italic = true },
  }

  for group, opts in pairs(map) do
    vim.api.nvim_set_hl(0, group, opts)
  end
end

function Theme.apply_overrides()
  for group, opts in pairs(Theme.cfg.overrides or {}) do
    vim.api.nvim_set_hl(0, group, opts)
  end
end

return Theme
