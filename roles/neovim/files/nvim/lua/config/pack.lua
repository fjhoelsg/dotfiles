-- Plugins, installed by vim.pack into its own directory. The exact
-- commits live in nvim-pack-lock.json next to init.lua, which stays on
-- this machine (not in the dotfiles repo). No lazy-loading.

local function gh(repo)
  return "https://github.com/" .. repo
end

-- No UI attached: Ansible's apply or the `update` command. Build steps
-- then finish before Neovim exits; in a normal session they run async.
local function headless()
  return #vim.api.nvim_list_uis() == 0
end

----------------------------------------------------------------------
-- Build steps after a plugin changes
----------------------------------------------------------------------

-- Download blink.cmp's prebuilt Rust fuzzy matcher for the checked-out
-- release (a no-op when it's there). Headless, wait up to 2 minutes;
-- in a normal session blink.cmp's setup fetches it in the background.
local function blink_matcher()
  local done = false
  local function fail(msg)
    vim.api.nvim_echo(
      { { "Error: blink.cmp fuzzy matcher: " .. msg } },
      true,
      { err = true }
    )
  end
  require("blink.cmp.fuzzy.download").ensure_downloaded(function(err)
    if err then
      fail(tostring(err))
    end
    done = true
  end)
  local function finished()
    return done
  end
  if headless() and not vim.wait(120000, finished) then
    fail("download timed out")
  end
end

-- Registered before vim.pack.add, so they also run on first install
vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("config.pack", { clear = true }),
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    -- A new nvim-treesitter may expect newer parsers
    if name == "nvim-treesitter" and kind == "update" then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      local task = require("nvim-treesitter").update()
      if headless() then
        task:wait(300000)
      end
    end
    -- Each blink.cmp release has its own prebuilt fuzzy matcher
    if name == "blink.cmp" and kind == "update" then
      if not ev.data.active then
        vim.cmd.packadd("blink.cmp")
      end
      blink_matcher()
    end
  end,
})

----------------------------------------------------------------------
-- Plugin list
----------------------------------------------------------------------

vim.pack.add({
  -- Colorscheme (mocha when dark, latte when light)
  gh("catppuccin/nvim"),
  -- Parser and query installer for treesitter (the `main` rewrite)
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  -- Fuzzy picker for files, grep, buffers, help...
  gh("ibhagwan/fzf-lua"),
  -- File explorer that edits directories like buffers
  { src = gh("stevearc/oil.nvim"), version = vim.version.range("2") },
  -- Statusline
  { src = gh("nvim-mini/mini.statusline"), version = "stable" },
  -- File type icons (Nerd Font)
  { src = gh("nvim-mini/mini.icons"), version = "stable" },
  -- Popup with the keys that can follow a prefix
  { src = gh("folke/which-key.nvim"), version = vim.version.range("3") },
  -- Git hunks in the sign column, staging and blame
  gh("lewis6991/gitsigns.nvim"),
  -- Detect a file's indentation
  gh("NMAC427/guess-indent.nvim"),
  -- More a/i text objects (arguments, quotes, brackets...)
  { src = gh("nvim-mini/mini.ai"), version = "stable" },
  -- Add, change and delete surrounding pairs
  { src = gh("nvim-mini/mini.surround"), version = "stable" },
  -- Jump anywhere on screen with labels
  gh("folke/flash.nvim"),
  -- Server configs for vim.lsp (data only, see plugins/lsp.lua)
  gh("neovim/nvim-lspconfig"),
  -- Neovim API and plugin types for lua_ls in Lua files
  gh("folke/lazydev.nvim"),
  -- JSON and YAML schemas for jsonls and yamlls
  gh("b0o/SchemaStore.nvim"),
  -- Completion (1.x: `main` is v2, with breaking changes)
  { src = gh("saghen/blink.cmp"), version = vim.version.range("1") },
  -- Formatting, with format on save
  gh("stevearc/conform.nvim"),
  -- Linters that aren't language servers
  gh("mfussenegger/nvim-lint"),
})

-- First install, or a run after the matcher went missing
if headless() then
  blink_matcher()
end
