-- nvim-treesitter (`main`) only installs parsers and queries; Neovim
-- does the highlighting. Building parsers needs tree-sitter-cli and a C
-- compiler (Xcode Command Line Tools).

local parsers = {
  "bash",
  "zsh",
  "yaml",
  "json",
  "toml",
  "jinja",
  "jinja_inline",
  "markdown",
  "markdown_inline",
  "lua",
  "luadoc",
  "vim",
  "vimdoc",
  "query",
  "diff",
  "gitcommit",
  "git_rebase",
  "git_config",
  "gitignore",
  "gitattributes",
  "regex",
  "dockerfile",
  "hcl",
  "terraform",
  "python",
  "go",
  "gomod",
  "gosum",
  "gowork",
  "javascript",
  "typescript",
  "tsx",
  "jsdoc",
  "sql",
  "rust",
}

-- Install missing parsers (a no-op once they're there). Without a UI
-- (Ansible's apply) wait, so Neovim doesn't exit halfway.
local task = require("nvim-treesitter").install(parsers)
if #vim.api.nvim_list_uis() == 0 then
  task:wait(300000)
end

-- Highlight with treesitter wherever a parser exists for the filetype
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("config.treesitter", { clear = true }),
  callback = function(ev)
    pcall(vim.treesitter.start, ev.buf)
  end,
})
