----------------------------------------------------------------------
-- Tmux-style key bindings
----------------------------------------------------------------------

-- Prefix: Ctrl+B

-- Tabs ("windows" in tmux)
rex.bind("ctrl+b>c", "client.tab.new")

-- Next/previous tab. Wrapped in our own actions so the keys always
-- count as handled and never reach the terminal, even with one tab.
rex.action{
  name  = "tab_next",
  title = "Next Tab (tmux)",
  run   = function(ctx, args)
    rex.client.queue("client.tab.next")
  end,
}
rex.action{
  name  = "tab_previous",
  title = "Previous Tab (tmux)",
  run   = function(ctx, args)
    rex.client.queue("client.tab.previous")
  end,
}
rex.bind("ctrl+b>n", "tab_next")
rex.bind("ctrl+b>p", "tab_previous")

-- Panes ("panes" in tmux too). % and " on a US layout.
rex.bind("ctrl+b>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+b>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+b>z", "pane.zoom")
rex.bind("ctrl+b>x", "pane.close")

-- Move between panes with vim keys
local function focus(direction)
  return function()
    rex.session.focus_direction{ direction = direction }
    return true
  end
end
rex.bind("ctrl+b>h", focus("left"))
rex.bind("ctrl+b>j", focus("down"))
rex.bind("ctrl+b>k", focus("up"))
rex.bind("ctrl+b>l", focus("right"))

-- Resize panes with Ctrl + vim keys, 5 cells at a time
rex.bind("ctrl+b>ctrl+h", "pane.resize", { direction = "left", amount = 5 })
rex.bind("ctrl+b>ctrl+j", "pane.resize", { direction = "down", amount = 5 })
rex.bind("ctrl+b>ctrl+k", "pane.resize", { direction = "up", amount = 5 })
rex.bind("ctrl+b>ctrl+l", "pane.resize", { direction = "right", amount = 5 })

-- Rex has no repeat timer like tmux `bind -r`, so Ctrl+B r enters a mode
-- where h/j/k/l resize until Escape or Enter
rex.mode("resize", { exclusive = true })
rex.bind("ctrl+b>r", "client.mode.enter", { name = "resize" })
rex.bind("resize/h", "pane.resize", { direction = "left", amount = 5 })
rex.bind("resize/j", "pane.resize", { direction = "down", amount = 5 })
rex.bind("resize/k", "pane.resize", { direction = "up", amount = 5 })
rex.bind("resize/l", "pane.resize", { direction = "right", amount = 5 })
rex.bind("resize/escape", "client.mode.exit")
rex.bind("resize/enter", "client.mode.exit")

-- Copy and paste, as in tmux: Ctrl+B [ enters copy mode, h/j/k/l move,
-- v starts a selection, y yanks to the clipboard and leaves, and
-- Ctrl+B ] pastes the clipboard (same as Cmd+V)
rex.bind("ctrl+b>[", "pane.copy_mode.enter")
rex.bind("ctrl+b>]", "pane.paste")

-- Press Ctrl+B twice to send one Ctrl+B to the program (e.g. page up in Neovim)
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })
