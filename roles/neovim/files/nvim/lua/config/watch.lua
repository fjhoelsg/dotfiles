-- Reload buffers as soon as their file changes on disk, even while
-- Neovim has focus (an agent editing in another Rex pane). checktime
-- does the reload, so autoread's protections stay: a buffer with
-- unsaved changes asks first (W12).

local uv = vim.uv
local watchers = {} -- buffer number -> { fs = fs_event, timer = timer }
local group = vim.api.nvim_create_augroup("config.watch", { clear = true })

local function stop(buf)
  local w = watchers[buf]
  if w then
    w.fs:close()
    w.timer:close()
    watchers[buf] = nil
  end
end

-- Watch the buffer's file. Restarted after every event: an atomic save
-- (write a temp file, rename it over this one, as many macOS tools do)
-- leaves the old watch on a file that's gone.
local function start(buf)
  stop(buf)
  local path = vim.api.nvim_buf_get_name(buf)
  if vim.bo[buf].buftype ~= "" or not uv.fs_stat(path) then
    return
  end
  local w = { fs = assert(uv.new_fs_event()), timer = assert(uv.new_timer()) }
  watchers[buf] = w
  -- Each event (re)starts a 100 ms timer, so a burst of events (write,
  -- rename) leads to one check
  local check = vim.schedule_wrap(function()
    if vim.api.nvim_buf_is_valid(buf) and watchers[buf] == w then
      vim.cmd.checktime(buf)
      start(buf)
    end
  end)
  w.fs:start(path, {}, function()
    if not w.timer:is_closing() then
      w.timer:start(100, 0, check)
    end
  end)
end

vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
  group = group,
  callback = function(ev)
    start(ev.buf)
  end,
})

vim.api.nvim_create_autocmd({ "BufDelete", "BufWipeout" }, {
  group = group,
  callback = function(ev)
    stop(ev.buf)
  end,
})
