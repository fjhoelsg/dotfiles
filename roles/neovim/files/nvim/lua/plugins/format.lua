----------------------------------------------------------------------
-- Formatting (conform.nvim)
----------------------------------------------------------------------

local conform = require("conform")

-- Filetypes prettier formats (with a prettier config in the project)
local prettier_fts = {
  "javascript",
  "javascriptreact",
  "typescript",
  "typescriptreact",
  "css",
  "scss",
  "less",
  "html",
  "json",
  "jsonc",
  "markdown",
  "graphql",
}

-- Format on save with their language server, always
local lsp_on_save = {
  go = true,
  rust = true,
  terraform = true,
  ["terraform-vars"] = true,
}

local formatters_by_ft = {
  lua = { "stylua" },
  python = { "ruff_format" },
}
for _, ft in ipairs(prettier_fts) do
  formatters_by_ft[ft] = { "prettier" }
end

-- A ruff config: ruff.toml, .ruff.toml, or [tool.ruff] in pyproject.toml
local function ruff_root(_, ctx)
  return vim.fs.root(ctx.dirname, function(name, path)
    if name == "ruff.toml" or name == ".ruff.toml" then
      return true
    end
    if name == "pyproject.toml" then
      local file = io.open(vim.fs.joinpath(path, name))
      if file then
        local text = file:read("*a")
        file:close()
        return text:find("%[tool%.ruff[%]%.]") ~= nil
      end
    end
    return false
  end)
end

vim.g.format_on_save = true

conform.setup({
  formatters_by_ft = formatters_by_ft,
  formatters = {
    -- Only inside a project with a config for them (require_cwd). StyLua
    -- looks for stylua.toml/.stylua.toml, so the Neovim config's own
    -- files format. prettier comes from the project's node_modules,
    -- else from Homebrew.
    stylua = { require_cwd = true },
    prettier = { require_cwd = true },
    ruff_format = { require_cwd = true, cwd = ruff_root },
  },
  -- Use the language server when no formatter is listed (manual format)
  default_format_opts = { lsp_format = "fallback" },
  -- Don't warn when a formatter fails
  notify_on_error = false,
  format_on_save = function(buf)
    if not vim.g.format_on_save then
      return
    end
    local ft = vim.bo[buf].filetype
    if lsp_on_save[ft] then
      return { timeout_ms = 500 }
    end
    -- Listed formatters, only where they run (a project with their
    -- config; checked first, so other saves don't warn "Formatters
    -- unavailable"). No language server fallback, so everything else
    -- (shell, YAML, TOML...) formats only by hand.
    if formatters_by_ft[ft] and #conform.list_formatters_to_run(buf) > 0 then
      return { timeout_ms = 500, lsp_format = "never" }
    end
  end,
})

vim.keymap.set({ "n", "x" }, "<leader>f", function()
  conform.format({ async = true })
end, { desc = "Format buffer or selection" })

vim.keymap.set("n", "<leader>tf", function()
  vim.g.format_on_save = not vim.g.format_on_save
  vim.notify("Format on save " .. (vim.g.format_on_save and "on" or "off"))
end, { desc = "Toggle format on save" })

----------------------------------------------------------------------
-- Linting (nvim-lint)
----------------------------------------------------------------------

local lint = require("lint")

lint.linters_by_ft = {
  yaml = { "yamllint" },
  -- Not yamllint: ansible-lint already applies its rules. Listed empty,
  -- since nvim-lint would otherwise use yaml's linters for yaml.ansible.
  ["yaml.ansible"] = {},
  -- Syntax check with zsh -n
  zsh = { "zsh" },
}

vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
  group = vim.api.nvim_create_augroup("config.lint", { clear = true }),
  callback = function(ev)
    lint.try_lint()
    -- actionlint only for GitHub Actions workflows
    if ev.file:find("/%.github/workflows/[^/]+%.ya?ml$") then
      lint.try_lint("actionlint")
    end
  end,
})
