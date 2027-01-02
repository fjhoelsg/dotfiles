-- gitsigns: hunk signs with its defaults, plus keys in git buffers
require("gitsigns").setup({
  on_attach = function(buf)
    local gs = require("gitsigns")
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
    end
    -- Selected lines in visual mode
    local function lines()
      return { vim.fn.line("."), vim.fn.line("v") }
    end

    -- Hunk navigation; diff mode keeps the built-in ]c/[c
    map("n", "]c", function()
      if vim.wo.diff then
        vim.cmd.normal({ vim.v.count1 .. "]c", bang = true })
      else
        gs.nav_hunk("next")
      end
    end, "Next hunk")
    map("n", "[c", function()
      if vim.wo.diff then
        vim.cmd.normal({ vim.v.count1 .. "[c", bang = true })
      else
        gs.nav_hunk("prev")
      end
    end, "Previous hunk")

    -- Stage and reset
    map("n", "<leader>hs", gs.stage_hunk, "Stage hunk")
    map("n", "<leader>hr", gs.reset_hunk, "Reset hunk")
    map("x", "<leader>hs", function()
      gs.stage_hunk(lines())
    end, "Stage selected lines")
    map("x", "<leader>hr", function()
      gs.reset_hunk(lines())
    end, "Reset selected lines")
    map("n", "<leader>hS", gs.stage_buffer, "Stage buffer")
    map("n", "<leader>hR", gs.reset_buffer, "Reset buffer")

    -- Inspect
    map("n", "<leader>hp", gs.preview_hunk, "Preview hunk")
    map("n", "<leader>hi", gs.preview_hunk_inline, "Preview hunk inline")
    map("n", "<leader>hb", function()
      gs.blame_line({ full = true })
    end, "Blame line")
    map("n", "<leader>hd", gs.diffthis, "Diff against index")
    map("n", "<leader>hD", function()
      gs.diffthis("~")
    end, "Diff against last commit")
    map("n", "<leader>hq", gs.setqflist, "Buffer hunks to quickfix")
    map("n", "<leader>hQ", function()
      gs.setqflist("all")
    end, "All hunks to quickfix")

    -- Toggles
    map("n", "<leader>tb", gs.toggle_current_line_blame, "Toggle line blame")
    map("n", "<leader>tw", gs.toggle_word_diff, "Toggle word diff")

    -- Text object: inner hunk
    map({ "o", "x" }, "ih", gs.select_hunk, "Inner hunk")
  end,
})
