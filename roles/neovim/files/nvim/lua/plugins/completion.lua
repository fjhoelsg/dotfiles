-- blink.cmp 1.x. Its defaults cover the rest of what's wanted: the Rust
-- fuzzy matcher (prebuilt, fetched in config/pack.lua; Lua fallback
-- with a warning), lsp/path/snippets/buffer sources, snippets through
-- vim.snippet, command-line completion, Nerd Font Mono icon spacing,
-- and borders from 'winborder'.
require("blink.cmp").setup({
  keymap = {
    -- Tab accepts, Shift+Tab/Tab jump in snippets
    preset = "super-tab",
    -- Scroll the documentation with Ctrl+u/d: Ctrl+b is Rex's prefix
    ["<C-b>"] = false,
    ["<C-f>"] = false,
    ["<C-u>"] = { "scroll_documentation_up", "fallback" },
    ["<C-d>"] = { "scroll_documentation_down", "fallback" },
  },
  completion = {
    -- Documentation of the selected item after 500 ms (the default
    -- delay)
    documentation = { auto_show = true },
  },
  -- Parameter hints while typing a call
  signature = { enabled = true },
  sources = {
    -- lazydev first in Lua files: require() module names and
    -- ---@module annotations
    per_filetype = { lua = { inherit_defaults = true, "lazydev" } },
    providers = {
      lazydev = {
        name = "LazyDev",
        module = "lazydev.integrations.blink",
        score_offset = 100,
      },
    },
  },
})
