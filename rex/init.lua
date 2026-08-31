local prefix = "ctrl+space>"

-- tmux workflow.
rex.bind(prefix .. "ctrl+space", "pane.send_key", { key = "ctrl+space" })

rex.action({
  name = "new_named_session",
  title = "New Named Session",
  args = { name = "string?", cwd = "string?" },
  run = function(ctx, args)
    local cwd = args.cwd
    if cwd == nil and ctx.block_id ~= nil then
      local process = rex.block.call("com.superlogical.terminal", "process", {})
      cwd = process and process.foreground and process.foreground.cwd
        or process and process.child and process.child.cwd
    end

    local default_name = cwd and cwd:match("([^/]+)/*$") or ""
    local name = args.name or rex.ui.input({
      title = "New session (" .. (ctx.server or "this Mac") .. ")",
      placeholder = "Session name",
      value = default_name,
      confirm = "Create session",
    })
    if name == nil then return end
    if name:match("^%s*$") then error("Session name cannot be empty", 0) end

    local terminal = rex.layout.block({
      flavor = "com.superlogical.terminal.shell",
      options = cwd and { cwd = cwd } or nil,
    })
    local created, err = rex.call("session.create", {
      label = name,
      initial_windows = {{ window_label = "Terminal", layout = terminal }},
    })
    if err ~= nil then error(err, 0) end
    if ctx.origin == "key" or ctx.origin == "palette" then
      rex.client.queue("session.select", { session_id = created.session_id })
    end
    return created
  end,
})
rex.bind("cmd+n", "new_named_session")
rex.bind(prefix .. "shift+s", "new_named_session")
rex.bind(prefix .. "shift+t", "sex_pick")
rex.bind(prefix .. "o", "sex_last")
rex.bind(prefix .. "shift+9", "session.previous")
rex.bind(prefix .. "shift+0", "session.next")
rex.bind(prefix .. "shift+4", "session.rename")

rex.bind(prefix .. "c", "client.tab.new")
rex.bind(prefix .. "n", "client.tab.next")
rex.bind(prefix .. "p", "client.tab.previous")
rex.bind(prefix .. "ctrl+n", "client.tab.next")
rex.bind(prefix .. "ctrl+p", "client.tab.previous")
rex.bind(prefix .. ",", "client.tab.rename")
rex.bind(prefix .. "shift+7", "client.tab.close")
for index = 1, 9 do
  rex.bind(prefix .. index, "client.tab.goto", { index = index })
end

rex.bind(prefix .. "shift+5", "pane.split", { direction = "right" })
rex.bind(prefix .. "shift+'", "pane.split", { direction = "down" })
rex.bind(prefix .. "shift+1", "pane.move_to_new_tab")
rex.bind(prefix .. "x", "pane.close")
rex.bind(prefix .. "m", "pane.zoom")
rex.bind(prefix .. "z", "pane.zoom")
rex.action({
  name = "toggle_session_scratch",
  title = "Toggle Session Scratch Terminal",
  run = function(ctx)
    local view = assert(rex.session.view({}))
    local current, scratch, scratch_window, scratch_layer
    for _, window in ipairs(view.windows) do
      if window.window_id == view.active_window_id then current = window end
      for _, layer in ipairs(window.layers) do
        for _, block in ipairs(layer.blocks) do
          if block.block_id == ctx.block_id then current = window end
          if block.label == "Session scratch" then
            scratch, scratch_window, scratch_layer = block, window, layer
          end
        end
      end
    end
    assert(current, "Open a session tab before toggling its scratch terminal")

    if scratch then
      if scratch_window.window_id == current.window_id
        and scratch_layer.kind == "floating" and scratch_layer.state ~= "minimized" then
        assert(rex.session.set_layer_state({ layer_id = scratch_layer.layer_id, state = "minimized" }))
        return { block_id = scratch.block_id, state = "minimized" }
      end

      local layer_id = scratch_layer.layer_id
      local bounds = scratch_layer.kind == "floating" and scratch_layer.bounds or { 0.1, 0.125, 0.8, 0.75 }
      if scratch_window.window_id ~= current.window_id then
        local anchor
        for _, layer in ipairs(current.layers) do
          if layer.kind == "tiled" and layer.blocks[1] then anchor = layer.blocks[1].block_id end
        end
        if anchor then
          assert(rex.session.move_block({ block_id = scratch.block_id, anchor_block_id = anchor }))
          layer_id = assert(rex.session.float_block({ block_id = scratch.block_id, bounds = bounds })).layer_id
        end
      elseif scratch_layer.kind ~= "floating" then
        layer_id = assert(rex.session.float_block({ block_id = scratch.block_id, bounds = bounds })).layer_id
      end
      assert(rex.session.set_layer_state({ layer_id = layer_id, state = "normal", focus = true }))
      return { block_id = scratch.block_id, state = "normal" }
    end

    local cwd
    if ctx.block_id then
      local process, err = rex.block.call("com.superlogical.terminal", "process", {})
      if err then error(err, 0) end
      cwd = process and process.foreground and process.foreground.cwd
        or process and process.child and process.child.cwd
    end
    local created = assert(rex.session.new_layer({
      window_id = current.window_id,
      bounds = { 0.1, 0.125, 0.8, 0.75 },
      focus = true,
      layout = rex.layout.block({
        flavor = "com.superlogical.terminal.shell",
        label = "Session scratch",
        options = cwd and { cwd = cwd } or nil,
      }),
    }))
    return { block_id = created.block_ids[1], state = "normal" }
  end,
})
rex.bind(prefix .. "f", "toggle_session_scratch")
rex.bind(prefix .. "shift+e", "pane.balance")
rex.bind(prefix .. "q", "pane.go_to")
rex.bind(prefix .. "w", "pane.go_to")
rex.bind(prefix .. "'", "pane.go_to")

rex.mode("repeat", { exclusive = true })
rex.bind(prefix .. "ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/esc", "client.mode.exit")

for key, direction in pairs({
  ["shift+h"] = "left",
  ["shift+j"] = "down",
  ["shift+k"] = "up",
  ["shift+l"] = "right",
  left = "left",
  down = "down",
  up = "up",
  right = "right",
}) do
  rex.bind(prefix .. key, "pane.resize", { direction = direction, amount = 5 })
  rex.bind("repeat/" .. key, "pane.resize", { direction = direction, amount = 5 })
end

for key, direction in pairs({
  ["ctrl+left"] = "left",
  ["ctrl+down"] = "down",
  ["ctrl+up"] = "up",
  ["ctrl+right"] = "right",
}) do
  rex.bind(prefix .. key, "pane.resize", { direction = direction, amount = 1 })
  rex.bind("repeat/" .. key, "pane.resize", { direction = direction, amount = 1 })
end

for key, direction in pairs({
  ["alt+left"] = "left",
  ["alt+down"] = "down",
  ["alt+up"] = "up",
  ["alt+right"] = "right",
}) do
  rex.bind(prefix .. key, "pane.resize", { direction = direction, amount = 5 })
  rex.bind("repeat/" .. key, "pane.resize", { direction = direction, amount = 5 })
end

rex.bind("repeat/m", "pane.zoom")

rex.bind(prefix .. "[", "pane.copy_mode.enter")
rex.bind(prefix .. "]", "pane.paste")
rex.bind(prefix .. "r", "client.config.reload")
rex.bind(prefix .. "/", "client.find.open")
rex.bind(prefix .. "shift+;", "client.palette.toggle")
rex.bind(prefix .. "shift+/", "client.palette.toggle")

rex.action({
  name = "copy_mode_page_up",
  title = "Enter copy mode and page up",
  run = function()
    rex.client.queue("pane.copy_mode.enter", {})
    rex.client.queue("pane.copy_mode.move", { to = "page_up" })
  end,
})
rex.bind(prefix .. "pageup", "copy_mode_page_up")

-- Neovim pane navigation.
local data = os.getenv("XDG_DATA_HOME") or (os.getenv("HOME") .. "/.local/share")
local ok, navigator = pcall(dofile, data .. "/nvim/lazy/rex-navigator.nvim/rex/navigator.lua")
if ok then
  navigator.setup({ wrap = false })
  for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
    local action = "rex_navigate_" .. direction
    rex.bind("ctrl+" .. key, "pane.send_key", { key = "ctrl+" .. key })
    rex.bind("alt+" .. key, action)
  end
else
  rex.log("warn", "rex-navigator not loaded: " .. tostring(navigator))
end

-- >>> rex-agent-resume
-- Starts the rex-agent-resume watcher whenever the server loads this file.
dofile("/Users/trent/.local/share/rex-agent-resume/plugin.lua")
-- <<< rex-agent-resume

dofile(os.getenv("HOME") .. "/.local/share/rex-copy-mode/copy-mode.lua").setup({
  key = "ctrl+space>enter",
  nvim = "/opt/homebrew/bin/nvim",
  rex = "/Users/trent/.local/bin/rex",
})

require("sex").setup({
  fzf_args = {
    "--bind", "start:change-prompt(Sessions> )+reload(/Users/trent/.local/bin/sex list --icons -r)",
    "--bind", "ctrl-f:change-prompt(Find> )+reload(/Users/trent/dotfiles/bin/sesh-find-dirs)",
    "--header", "^a all  ^t sessions  ^g configs  ^x zoxide  ^d kill  ^f find  ^/ preview",
  },
})
rex.bind(prefix .. "s", "sex_pick_palette")
local sessions_root = os.getenv("HOME") .. "/.local/share/rex-sessions/lua/"
package.path = sessions_root .. "?.lua;" .. sessions_root .. "?/init.lua;" .. package.path
require("rex_sessions").setup({
  shell = "/bin/sh",
  repos = { "~/Development" },
  keys = { pick = prefix .. "k", last = false, pin = false },
  start_server = "open",
})
rex.bind("cmd+k", "session.switch")
