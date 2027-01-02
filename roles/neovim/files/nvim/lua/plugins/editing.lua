-- Detect each file's indentation (overrides the fallback in options.lua)
require("guess-indent").setup()

-- Extra a/i text objects. Comments use Neovim's built-in gc/gcc.
require("mini.ai").setup({
  -- Look for text objects further away than the 50-line default
  n_lines = 500,
  mappings = {
    -- Next/last variants on capitals, keeping Neovim's an/in/al/il
    -- (treesitter selection)
    around_next = "aN",
    inside_next = "iN",
    around_last = "aL",
    inside_last = "iL",
  },
})

-- Surround under gs, so s stays free for flash
require("mini.surround").setup({
  mappings = {
    add = "gsa",
    delete = "gsd",
    replace = "gsr",
    find = "gsf",
    find_left = "gsF",
    highlight = "gsh",
  },
})

-- flash: jump to any visible spot by typing a label
local flash = require("flash")
flash.setup({
  -- f/t/F/T/;/, stay built in
  modes = { char = { enabled = false } },
})

local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { desc = desc })
end
map({ "n", "x", "o" }, "s", flash.jump, "Flash jump")
map({ "n", "x", "o" }, "S", flash.treesitter, "Flash treesitter node")
map("o", "r", flash.remote, "Flash remote")
map({ "o", "x" }, "R", flash.treesitter_search, "Flash treesitter search")
map("c", "<C-s>", flash.toggle, "Toggle flash in search")
