-- Catppuccin. Its defaults already follow 'background' (mocha when
-- dark, latte when light; Rex reports the terminal's mode and its
-- changes) and enable the integrations for installed plugins.
require("catppuccin").setup({
  color_overrides = {
    -- Darker editor background; floats and the statusline stay a bit
    -- lighter than it
    mocha = { base = "#11111b", mantle = "#181825", crust = "#0b0b11" },
  },
  -- Both flavours: a stronger selection
  custom_highlights = function(colors)
    return { Visual = { bg = colors.surface2 } }
  end,
  integrations = {
    -- fzf-lua's telescope profile colors its windows with Telescope's
    -- groups, which Catppuccin only defines with this on
    telescope = { enabled = true },
  },
})

vim.cmd.colorscheme("catppuccin")
