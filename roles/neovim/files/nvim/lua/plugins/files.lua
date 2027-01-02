-- oil.nvim: directories open as editable buffers (it also replaces
-- Neovim's directory view; that, the icon column, the confirmation of
-- every edit and LSP rename support are its defaults)
require("oil").setup({
  -- Deleted files go to the macOS Trash
  delete_to_trash = true,
  -- Refresh when files change on disk
  watch_for_changes = true,
  keymaps = {
    -- Split keys like the picker's
    ["<C-v>"] = { "actions.select", opts = { vertical = true } },
    ["<C-x>"] = { "actions.select", opts = { horizontal = true } },
    ["R"] = "actions.refresh",
    -- Give Ctrl+h/l back to window movement, and drop Ctrl+s (now Ctrl+v)
    ["<C-h>"] = false,
    ["<C-l>"] = false,
    ["<C-s>"] = false,
  },
})

vim.keymap.set("n", "-", "<Cmd>Oil<CR>", { desc = "Open parent directory" })
