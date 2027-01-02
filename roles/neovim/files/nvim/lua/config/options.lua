local opt = vim.opt

----------------------------------------------------------------------
-- Display
----------------------------------------------------------------------

-- Absolute number on the cursor line, relative numbers elsewhere
opt.number = true
opt.relativenumber = true
opt.cursorline = true
-- Always keep the sign column, so text doesn't shift when signs appear
opt.signcolumn = "yes"
-- Keep context around the cursor when scrolling
opt.scrolloff = 10
opt.sidescrolloff = 5
-- Long lines run off screen; prose filetypes wrap (autocmds.lua)
opt.wrap = false
-- Show trailing spaces and non-breaking spaces; tabs stay blank
opt.list = true
opt.listchars = { tab = "  ", trail = "·", nbsp = "␣" }
-- The statusline shows the mode
opt.showmode = false
-- One statusline for all windows
opt.laststatus = 3
-- Rounded borders on floating windows
opt.winborder = "rounded"

----------------------------------------------------------------------
-- Search and substitute
----------------------------------------------------------------------

-- Case-insensitive unless the pattern has a capital
opt.ignorecase = true
opt.smartcase = true
-- Preview :s results, with off-screen matches in a split
opt.inccommand = "split"

----------------------------------------------------------------------
-- Windows and diffs
----------------------------------------------------------------------

-- New splits open below and to the right
opt.splitbelow = true
opt.splitright = true
-- Side-by-side diffs; 0.13's other diffopt defaults stay
opt.diffopt:append("vertical")

----------------------------------------------------------------------
-- Indentation
----------------------------------------------------------------------

-- Fallback of 2 spaces; ftplugins, .editorconfig and guess-indent
-- override it per file
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2

----------------------------------------------------------------------
-- Behavior
----------------------------------------------------------------------

-- Ask to save instead of failing on :q with unsaved changes
opt.confirm = true
-- Mouse in every mode
opt.mouse = "a"
-- Write swap files and fire CursorHold sooner
opt.updatetime = 250
-- Shorter wait for mapped key sequences (which-key shows up sooner)
opt.timeoutlen = 300

-- Share the system clipboard. Scheduled, since finding the clipboard
-- tool slows down startup.
vim.schedule(function()
  opt.clipboard = "unnamedplus"
end)

----------------------------------------------------------------------
-- Built-in optional plugins
----------------------------------------------------------------------

-- :DiffTool, and directory diffs for `git difftool -d`
vim.cmd.packadd("nvim.difftool")
-- :Undotree
vim.cmd.packadd("nvim.undotree")
