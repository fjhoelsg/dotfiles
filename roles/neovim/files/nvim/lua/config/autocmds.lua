local autocmd = vim.api.nvim_create_autocmd
local function augroup(name)
  return vim.api.nvim_create_augroup(name, { clear = true })
end

-- Briefly highlight yanked text
autocmd("TextYankPost", {
  group = augroup("config.yank_highlight"),
  callback = function()
    vim.hl.hl_op()
  end,
})

----------------------------------------------------------------------
-- Prose
----------------------------------------------------------------------

local prose = augroup("config.prose")

-- Spell check commit messages
autocmd("FileType", {
  group = prose,
  pattern = "gitcommit",
  callback = function()
    vim.opt_local.spell = true
  end,
})

-- Soft-wrap prose at word boundaries, keeping the indent of wrapped lines
autocmd("FileType", {
  group = prose,
  pattern = { "markdown", "text", "gitcommit" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.breakindent = true
  end,
})

----------------------------------------------------------------------
-- Files changed on disk (agents in other panes)
----------------------------------------------------------------------

local reload = augroup("config.reload")

-- Check for outside changes when coming back to Neovim or a buffer.
-- autoread (the default) then reloads buffers without unsaved changes;
-- watch.lua catches changes while Neovim keeps focus.
autocmd({ "FocusGained", "BufEnter", "TermClose", "TermLeave" }, {
  group = reload,
  callback = function(ev)
    if vim.fn.getcmdwintype() == "" and vim.bo[ev.buf].buftype == "" then
      vim.cmd.checktime(ev.buf)
    end
  end,
})

-- Say when a buffer was reloaded
autocmd("FileChangedShellPost", {
  group = reload,
  callback = function(ev)
    local name = vim.fn.fnamemodify(ev.file, ":~:.")
    vim.notify(name .. " reloaded (changed on disk)", vim.log.levels.INFO)
  end,
})
