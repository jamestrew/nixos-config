rex.bind("ctrl+b>r", "client.config.reload")
rex.bind("ctrl+b>d", "client.tab.close")
rex.bind("ctrl+b>=", "pane.split", { direction = "right" })
rex.bind("ctrl+b>shift+=", "pane.move", { direction = "up" })
rex.bind("ctrl+b>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+b>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })
rex.bind("ctrl+b>ctrl+j", "session.switch")

local home = os.getenv("HOME")
local picker = home .. "/nixos-config/dots/rex/session.sh"

local function session_key(key, name, title, directory, label)
  rex.action {
    name = name,
    title = title,
    run = function(ctx)
      local command = { "/bin/bash", picker, assert(ctx.client_id), home .. directory, label }
      local split, err = rex.session.new_split {
        anchor_id = ctx.block_id,
        direction = "vertical",
        side = "after",
        ratio = 0.6,
        focus = true,
        layout = rex.layout.block {
          flavor = "com.superlogical.terminal.shell",
          options = { command = command },
        },
      }
      if not split then error(err) end
      return split
    end,
  }
  rex.bind("ctrl+b>ctrl+" .. key, name)
end

session_key("p", "pick_project", "Pick Project", "/projects")
session_key("c", "pick_config", "Pick Config", "/nixos-config/dots")
session_key("x", "open_scratch", "Open Scratch", "", "scratch")
session_key("o", "open_obsidian", "Open Obsidian", "/obsidian/personal", "obsidian")
