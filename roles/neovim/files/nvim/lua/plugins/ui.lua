-- File type icons; also stands in for nvim-web-devicons for plugins
-- that look for it
require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()

-- Statusline: mini.statusline's default sections (mode, git,
-- diagnostics, LSP, file name and info, location, search count), plus
-- progress of running jobs (language servers, vim.pack) after LSP
local statusline = require("mini.statusline")
statusline.setup({
  content = {
    active = function()
      local mode, mode_hl = statusline.section_mode({ trunc_width = 120 })
      local git = statusline.section_git({ trunc_width = 40 })
      local diff = statusline.section_diff({ trunc_width = 75 })
      local diagnostics = statusline.section_diagnostics({ trunc_width = 75 })
      local lsp = statusline.section_lsp({ trunc_width = 75 })
      local progress = vim.ui.progress_status()
      local filename = statusline.section_filename({ trunc_width = 140 })
      local fileinfo = statusline.section_fileinfo({ trunc_width = 120 })
      local location = statusline.section_location({ trunc_width = 75 })
      local search = statusline.section_searchcount({ trunc_width = 75 })
      return statusline.combine_groups({
        { hl = mode_hl, strings = { mode } },
        {
          hl = "MiniStatuslineDevinfo",
          strings = { git, diff, diagnostics, lsp, progress },
        },
        "%<",
        { hl = "MiniStatuslineFilename", strings = { filename } },
        "%=",
        { hl = "MiniStatuslineFileinfo", strings = { fileinfo } },
        { hl = mode_hl, strings = { search, location } },
      })
    end,
  },
})

-- Redraw the statusline as progress changes
vim.api.nvim_create_autocmd("Progress", {
  group = vim.api.nvim_create_augroup("config.statusline", { clear = true }),
  command = "redrawstatus",
})

-- Key hints after a prefix. Groups name the prefixes.
local wk = require("which-key")
wk.setup()
wk.add({
  { "<leader>s", group = "search" },
  { "<leader>y", group = "yank" },
  { "<leader>h", group = "git hunks" },
  { "<leader>t", group = "toggle" },
  { "gs", group = "surround", mode = { "n", "x" } },
})
