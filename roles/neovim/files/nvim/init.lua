-- Cache compiled Lua modules for a faster startup
vim.loader.enable()

-- Space as leader, set before any mapping reads it
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Core settings, no plugins needed
require("config.options")
require("config.filetypes")
require("config.keymaps")
require("config.autocmds")
require("config.watch")

-- Plugins: install and load them, then configure each area
require("config.pack")
require("plugins.colorscheme")
require("plugins.treesitter")
require("plugins.picker")
require("plugins.files")
require("plugins.ui")
require("plugins.git")
require("plugins.editing")
require("plugins.lsp")
require("plugins.completion")
require("plugins.format")
