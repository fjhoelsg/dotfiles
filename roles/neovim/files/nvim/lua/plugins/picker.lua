local fzf = require("fzf-lua")

fzf.setup({
  -- Telescope's keys, layout and highlights
  "telescope",
  -- File icons from mini.icons
  defaults = { file_icons = "mini" },
  keymap = {
    -- Keys handled by Neovim in the picker window (`true` keeps the rest)
    builtin = {
      true,
      -- Help on Ctrl+/ too, besides F1 (toggle the preview with F4).
      -- Terminals send Ctrl+/ as either key.
      ["<C-/>"] = "toggle-help",
      ["<C-_>"] = "toggle-help",
      -- No Alt keys
      ["<M-Esc>"] = false,
      ["<M-S-down>"] = false,
      ["<M-S-up>"] = false,
    },
    -- Keys handled by fzf
    fzf = {
      true,
      -- No Alt keys
      ["alt-a"] = false,
      ["alt-g"] = false,
      ["alt-G"] = false,
      ["alt-shift-down"] = false,
      ["alt-shift-up"] = false,
    },
  },
  actions = {
    -- The profile's file actions, minus Alt+q: Tab selects entries, and
    -- Enter opens one or sends the selection to the quickfix list
    -- (Ctrl+q selects all first)
    files = { ["alt-q"] = false },
  },
  -- No Alt keys (Enter sets the local value)
  nvim_options = { actions = { ["alt-enter"] = false } },
})

-- vim.ui.select (code actions, prompts) through fzf-lua
fzf.register_ui_select()

local function map(lhs, rhs, desc, mode)
  vim.keymap.set(mode or "n", lhs, rhs, { desc = desc })
end

-- Files and buffers
map("<leader>sf", fzf.files, "Search files")
map("<leader>sF", function()
  fzf.files({ hidden = true, no_ignore = true })
end, "Search all files (hidden, ignored)")
map("<leader><leader>", fzf.buffers, "Search buffers")
map("<leader>s.", fzf.oldfiles, "Search recent files")
map("<leader>sn", function()
  fzf.files({ cwd = vim.fn.stdpath("config") })
end, "Search Neovim config")

-- Text
map("<leader>sg", fzf.live_grep, "Search by grep")
map("<leader>sw", fzf.grep_cword, "Search word under cursor")
map("<leader>sw", fzf.grep_visual, "Search selection", "x")
map("<leader>/", fzf.blines, "Search in buffer")
map("<leader>s/", fzf.lines, "Search in open buffers")

-- Neovim
map("<leader>sh", fzf.helptags, "Search help")
map("<leader>sk", fzf.keymaps, "Search keymaps")
map("<leader>sc", fzf.commands, "Search commands")
map("<leader>ss", fzf.builtin, "Search pickers")
map("<leader>sr", fzf.resume, "Resume last search")

-- Diagnostics
map("<leader>sd", fzf.diagnostics_workspace, "Search workspace diagnostics")
map("<leader>sD", fzf.diagnostics_document, "Search buffer diagnostics")
