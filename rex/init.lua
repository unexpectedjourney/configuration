-- Rex config, migrated from ~/.tmux.conf (prefix ctrl+a).

-- The prefix starts every sequence below, so pressing it twice sends ctrl+a to the program.
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })

-- Pane focus (~/.tmux.conf:6-13)
rex.bind("ctrl+a>up", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>down", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>left", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>right", "pane.focus", { direction = "right" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })

-- Tabs (tmux's prefix+c: new window)
rex.bind("ctrl+a>c", "client.tab.new")
for i = 1, 9 do -- tmux's prefix+1..9 (base-index 1)
  rex.bind("ctrl+a>" .. i, "client.tab.goto", { index = i })
end

-- Splits (~/.tmux.conf:16-17)
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })

-- Sessions (tmux's prefix+$ for rename-session)
rex.bind("ctrl+a>shift+4", "session.rename")
rex.bind("ctrl+a>s", "session.switch") -- tmux's prefix+s: session picker
