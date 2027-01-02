local map = vim.keymap.set

----------------------------------------------------------------------
-- Windows
----------------------------------------------------------------------

-- Move between splits with Ctrl+h/j/k/l (Neovim splits only; Rex panes
-- keep their own keys)
map("n", "<C-h>", "<C-w>h", { desc = "Go to the left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to the window below" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to the window above" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to the right window" })

----------------------------------------------------------------------
-- Editing
----------------------------------------------------------------------

-- Esc also clears search highlights
map("n", "<Esc>", "<Cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Save, quit, and reload the current Lua or Vim file
map("n", "<leader>w", "<Cmd>write<CR>", { desc = "Write file" })
map("n", "<leader>q", "<Cmd>quit<CR>", { desc = "Quit window" })
map(
  "n",
  "<leader>o",
  "<Cmd>update<CR><Cmd>source<CR>",
  { desc = "Save and source file" }
)

-- No arrow keys, to build hjkl habits
for _, key in ipairs({ "<Up>", "<Down>", "<Left>", "<Right>" }) do
  map({ "n", "i" }, key, "<Nop>", { desc = "Disabled (use hjkl)" })
end

-- Undo history tree (nvim.undotree, loaded in options.lua)
map("n", "<leader>u", "<Cmd>Undotree<CR>", { desc = "Toggle undotree" })

----------------------------------------------------------------------
-- Copy a file reference (path:line) for agents and chats
----------------------------------------------------------------------

-- Path of the current file, relative to the git root, else to the cwd
local function relative_path()
  local file = vim.api.nvim_buf_get_name(0)
  local root = vim.fs.root(0, ".git") or vim.fn.getcwd()
  return vim.fs.relpath(root, file) or vim.fn.fnamemodify(file, ":~")
end

local function yank_reference()
  local ref = relative_path()
  local mode = vim.fn.mode()
  if mode == "v" or mode == "V" or mode == "\22" then
    local first, last = vim.fn.line("v"), vim.fn.line(".")
    if first > last then
      first, last = last, first
    end
    ref = ("%s:%d-%d"):format(ref, first, last)
    -- Leave visual mode, as a yank would
    vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)
  else
    ref = ("%s:%d"):format(ref, vim.fn.line("."))
  end
  vim.fn.setreg("+", ref)
  vim.notify("Copied " .. ref)
end

map(
  { "n", "x" },
  "<leader>yr",
  yank_reference,
  { desc = "Copy file reference (path:line)" }
)
