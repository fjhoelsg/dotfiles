-- File type icons; also stands in for nvim-web-devicons for plugins
-- that look for it
require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()

-- Statusline with its default sections (mode, git, diagnostics, LSP,
-- file name and info, location, search count)
require("mini.statusline").setup()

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
