rex.bind("ctrl+b>r", "client.config.reload")
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- Tabs (tmux windows, numbered from 1).
rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>d", "client.tab.close")
rex.bind("ctrl+b>shift+7", "client.tab.close")
rex.bind("ctrl+b>,", "client.tab.rename")
rex.bind("ctrl+b>n", "client.tab.next")
rex.bind("ctrl+b>p", "client.tab.previous")
for i = 1, 9 do
  rex.bind("ctrl+b>" .. i, "client.tab.goto", { index = i })
end
rex.bind("ctrl+b>0", "client.tab.goto", { index = -1 })

-- Panes
rex.bind("ctrl+b>=", "pane.split", { direction = "right" })
rex.bind("ctrl+b>shift+=", "pane.move", { direction = "up" })
rex.bind("ctrl+b>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+b>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+b>o", "pane.focus_next")
rex.bind("ctrl+b>z", "pane.zoom")
rex.bind("ctrl+b>x", "pane.close")
rex.bind("ctrl+b>shift+1", "pane.move_to_new_tab")
for _, direction in ipairs({ "left", "right", "up", "down" }) do
  rex.bind("ctrl+b>" .. direction, "pane.focus", { direction = direction })
  rex.bind("ctrl+b>ctrl+" .. direction, "pane.resize", { direction = direction, amount = 1 })
  rex.bind("ctrl+b>alt+" .. direction, "pane.resize", { direction = direction, amount = 5 })
end

-- Rex 1.0 ignores rex.on in init.lua. Remember the source of each switch
-- per client, keeping the previous entry too in case a picker is cancelled.
local history = {}
local function remember(ctx)
  local client, id = ctx.client_id, ctx.session_id
  if not client or not id then return end
  local recent = history[client] or {}
  if recent[1] ~= id then
    recent[2], recent[1] = recent[1], id
    history[client] = recent
  end
  return recent[2]
end

local function session_action(name, title, action)
  rex.action {
    name = name,
    title = title,
    run = function(ctx)
      remember(ctx)
      rex.client.queue(action)
    end,
  }
end

session_action("switch_session", "Switch Session", "session.switch")
session_action("next_session", "Next Session", "session.next")
session_action("previous_session", "Previous Session", "session.previous")

-- Client IDs are scoped to a server. Resolve the app on the destination
-- using session attachments when the binding's ID isn't listed there.
local function select_session(ctx, server, id)
  local args = { session_id = id }
  local clients, err = server.call("client.list")
  if not clients then error(err) end
  local attached = {}
  for _, client in ipairs(clients.clients or {}) do
    if client.info and client.info.kind == "app" then
      if client.client_id == ctx.client_id then
        rex.client.queue("session.select", args)
        return
      end
      for _, session in ipairs(client.session_ids or {}) do
        if session == id then table.insert(attached, client.client_id) end
      end
    end
  end
  if #attached ~= 1 then
    rex.client.queue("session.switch")
    return
  end
  local target = attached[1]
  local result, err = server.call("client.perform", {
    client_id = target, action = "session.select", args = args,
  })
  if not result then error(err) end
end

rex.action {
  name = "last_session",
  title = "Switch to Last Session",
  run = function(ctx)
    local previous = remember(ctx)
    if not previous then
      rex.client.queue("session.switch")
      return
    end

    -- While a remote pane is focused, rex.call can see only that host.
    -- Look up remote targets explicitly. The home app handles local IDs.
    for _, label in ipairs(rex.servers()) do
      local server = rex.server(label)
      local result = server.call("session.list")
      for _, session in ipairs(result and result.sessions or {}) do
        if session.session_id == previous then
          select_session(ctx, server, previous)
          return
        end
      end
    end
    rex.client.queue("session.select", { session_id = previous })
  end,
}

rex.bind("ctrl+b>ctrl+j", "switch_session")
rex.bind("ctrl+b>s", "switch_session")
rex.bind("ctrl+b>shift+4", "session.rename")
rex.bind("ctrl+b>shift+9", "previous_session")
rex.bind("ctrl+b>shift+0", "next_session")
rex.bind("ctrl+b>ctrl+6", "last_session")
rex.bind("ctrl+b>ctrl+shift+6", "last_session")

local function session_key(key, name, title, directory, label)
  rex.action {
    name = name,
    title = title,
    run = function(ctx)
      remember(ctx)
      -- Resolve Bash and HOME on the host running the split.
      local command = {
        "bash", "-c", 'source "$HOME/.config/rex/session.sh" "$HOME$1" "$2"',
        "rex-picker", directory, label or "",
      }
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
