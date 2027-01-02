-- Language servers through Neovim's vim.lsp. nvim-lspconfig only
-- provides the base configs (its lsp/ folder); the vim.lsp.config calls
-- here are merged on top of them (:help lsp-config-merge). Servers come
-- from Homebrew (packages role).

----------------------------------------------------------------------
-- Server settings
----------------------------------------------------------------------

-- Neovim's runtime and plugin types for lua_ls, in Lua files only
require("lazydev").setup()

-- StyLua formats Lua (plugins/format.lua)
vim.lsp.config("lua_ls", {
  settings = { Lua = { format = { enable = false } } },
})

-- Schemas for package.json, tsconfig.json and the like
vim.lsp.config("jsonls", {
  settings = {
    json = {
      schemas = require("schemastore").json.schemas(),
      validate = { enable = true },
    },
  },
})

-- Schemas from SchemaStore.nvim, instead of yamlls downloading its own
-- catalog at startup
vim.lsp.config("yamlls", {
  settings = {
    yaml = {
      schemaStore = { enable = false, url = "" },
      schemas = require("schemastore").yaml.schemas(),
    },
  },
})

-- Homebrew's actions-languageserver (GitHub's own) has a different
-- command name than the npm server nvim-lspconfig expects
vim.lsp.config("gh_actions_ls", {
  cmd = { "actions-languageserver", "--stdio" },
})

-- ty provides hover for Python; ruff keeps diagnostics and code actions
vim.lsp.config("ruff", {
  on_attach = function(client)
    client.server_capabilities.hoverProvider = false
  end,
})

vim.lsp.enable({
  "lua_ls",
  "bashls",
  "yamlls",
  "jsonls",
  "gh_actions_ls",
  "ansiblels",
  "taplo",
  "marksman",
  "ty",
  "ruff",
  "gopls",
  "rust_analyzer",
  "tsc",
  "dockerls",
  "terraformls",
})

----------------------------------------------------------------------
-- Diagnostics
----------------------------------------------------------------------

local severity = vim.diagnostic.severity

vim.diagnostic.config({
  -- Message at the end of the line
  virtual_text = true,
  -- Errors first where several share a spot
  severity_sort = true,
  -- Underline warnings and errors only
  underline = { severity = { min = severity.WARN } },
  -- Name the source in the float when more than one reports
  float = { source = "if_many" },
  -- Show the full message after ]d, [d and the like
  jump = {
    on_jump = function(diagnostic, buf)
      if diagnostic then
        vim.diagnostic.open_float({
          bufnr = buf,
          scope = "cursor",
          focus = false,
        })
      end
    end,
  },
  -- Nerd Font icons in the sign column
  signs = {
    text = {
      [severity.ERROR] = "󰅚",
      [severity.WARN] = "󰀪",
      [severity.INFO] = "󰋽",
      [severity.HINT] = "󰌶",
    },
  },
})

----------------------------------------------------------------------
-- Keys and behavior once a server attaches
----------------------------------------------------------------------

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("config.lsp", { clear = true }),
  callback = function(ev)
    local buf = ev.buf
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    local fzf = require("fzf-lua")
    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc })
    end

    -- Pickers instead of the quickfix list. grn, gra, K, insert <C-s>,
    -- <C-]> and grx stay built in.
    map("grr", fzf.lsp_references, "References")
    map("grd", fzf.lsp_definitions, "Definitions")
    map("grD", fzf.lsp_declarations, "Declarations")
    map("gri", fzf.lsp_implementations, "Implementations")
    map("grt", fzf.lsp_typedefs, "Type definitions")
    map("gO", fzf.lsp_document_symbols, "Document symbols")
    map("gW", fzf.lsp_live_workspace_symbols, "Workspace symbols")
    map("gd", fzf.lsp_definitions, "Definitions")
    map("gD", fzf.lsp_declarations, "Declarations")

    -- Inlay hints stay off until toggled, per buffer
    map("<leader>th", function()
      local on = vim.lsp.inlay_hint.is_enabled({ bufnr = buf })
      vim.lsp.inlay_hint.enable(not on, { bufnr = buf })
    end, "Toggle inlay hints")

    -- Highlight other uses of the symbol under the cursor while it rests
    if client:supports_method("textDocument/documentHighlight", buf) then
      local group = vim.api.nvim_create_augroup(
        "config.lsp.highlight." .. buf,
        { clear = true }
      )
      vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
        group = group,
        buffer = buf,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
        group = group,
        buffer = buf,
        callback = vim.lsp.buf.clear_references,
      })
    end
  end,
})

-- Progress of servers (indexing, loading) as progress messages, which
-- vim.ui.progress_status() in the statusline counts. Neovim doesn't do
-- this for LSP by itself.
vim.api.nvim_create_autocmd("LspProgress", {
  group = vim.api.nvim_create_augroup("config.lsp.progress", { clear = true }),
  callback = function(ev)
    local value = ev.data.params.value
    vim.api.nvim_echo({ { value.message or value.title or "" } }, false, {
      id = "lsp." .. ev.data.client_id .. "." .. ev.data.params.token,
      kind = "progress",
      source = "vim.lsp",
      title = value.title,
      status = value.kind ~= "end" and "running" or "success",
      percent = value.percentage,
    })
  end,
})
