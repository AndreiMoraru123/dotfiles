-- Keep only your personal keybinding overrides here. Add new bindings with
-- o.bind or replace defaults with o.rebind.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable only the preinstalled app/webapp bindings, set this in the same
-- place in ~/.config/hypr/hyprland.lua:
--   omarchy_preinstalled_bindings = false

-- Add a new binding. xdg-terminal-exec opens the default terminal.
-- o.bind("SUPER + SHIFT + R", "SSH", "xdg-terminal-exec -e ssh your-server")

-- Change an existing binding. o.rebind takes the same arguments as o.bind.
-- This example replaces the default file manager with Flea.
-- o.rebind("SUPER + SHIFT + F", "File manager", { launch = "flea" })

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, { panel = "omarchy.emojis" })

-- BEGIN OMARCHY-MIGRATION-KIT

-- Universal clipboard helpers (mirrors Omarchy's default clipboard.lua on ALT)
local function send_shortcut_once(mods, key)
  return function()
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
    hl.timer(function()
      hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
    end, { timeout = 50, type = "oneshot" })
  end
end

local function active_window_is_terminal()
  local window = hl.get_active_window()
  if not window then
    return false
  end
  for _, tag in ipairs(window.tags or {}) do
    if tag:gsub("%*$", "") == "terminal" then
      return true
    end
  end
  return false
end

local function universal_clipboard_shortcut(default_mods, default_key, terminal_mods, terminal_key)
  return function()
    if active_window_is_terminal() then
      send_shortcut_once(terminal_mods, terminal_key)()
    else
      send_shortcut_once(default_mods, default_key)()
    end
  end
end

-- macOS-like Universal Clipboard (works in both terminals and GUI apps)
o.bind("ALT + C", "Universal copy", universal_clipboard_shortcut("CTRL", "C", "CTRL SHIFT", "C"))
o.bind("ALT + V", "Universal paste", universal_clipboard_shortcut("CTRL", "V", "CTRL SHIFT", "V"))
o.bind("ALT + X", "Universal cut", send_shortcut_once("CTRL", "X"))

-- Launcher, Screenshot & System (macOS / Raycast parity on ALT)
o.bind("ALT + RETURN", "Omarchy Menu", { menu = "root" })
o.bind("ALT + SHIFT + RETURN", "Apps Launcher", { menu = "apps" })
o.bind("ALT + SHIFT + S", "Screenshot", "omarchy-capture-screenshot")
o.bind("ALT + CTRL + PRINT", "Extract text (OCR)", "omarchy-capture-text")
o.bind("ALT + ESCAPE", "System menu", { menu = "system" })
o.bind("ALT + CTRL + Q", "Lock system", "omarchy-system-lock")
o.bind("ALT + CTRL + L", "Lock system", "omarchy-system-lock")

-- Focus & move windows (AeroSpace / GlazeWM parity: h/j/k/l + arrows)
o.bind("ALT + H", "Focus left", hl.dsp.focus({ direction = "l" }))
o.bind("ALT + J", "Focus down", hl.dsp.focus({ direction = "d" }))
o.bind("ALT + K", "Focus up", hl.dsp.focus({ direction = "u" }))
o.bind("ALT + L", "Focus right", hl.dsp.focus({ direction = "r" }))
o.bind("ALT + LEFT", "Focus left", hl.dsp.focus({ direction = "l" }))
o.bind("ALT + DOWN", "Focus down", hl.dsp.focus({ direction = "d" }))
o.bind("ALT + UP", "Focus up", hl.dsp.focus({ direction = "u" }))
o.bind("ALT + RIGHT", "Focus right", hl.dsp.focus({ direction = "r" }))

o.bind("ALT + SHIFT + H", "Move window left", hl.dsp.window.swap({ direction = "l" }))
o.bind("ALT + SHIFT + J", "Move window down", hl.dsp.window.swap({ direction = "d" }))
o.bind("ALT + SHIFT + K", "Move window up", hl.dsp.window.swap({ direction = "u" }))
o.bind("ALT + SHIFT + L", "Move window right", hl.dsp.window.swap({ direction = "r" }))
o.bind("ALT + SHIFT + LEFT", "Move window left", hl.dsp.window.swap({ direction = "l" }))
o.bind("ALT + SHIFT + DOWN", "Move window down", hl.dsp.window.swap({ direction = "d" }))
o.bind("ALT + SHIFT + UP", "Move window up", hl.dsp.window.swap({ direction = "u" }))
o.bind("ALT + SHIFT + RIGHT", "Move window right", hl.dsp.window.swap({ direction = "r" }))

-- GlazeWM-style 3-monitor pinning when docked (1=Laptop, 2=4K Monitor, 3=TV);
-- falls back to regular per-monitor workspaces when undocked.
local monitor_slots = {
  [1] = "eDP-1",     -- Laptop (middle)
  [2] = "HDMI-A-1",  -- Samsung 4K (right)
  [3] = "DP-1",      -- LG TV (left)
}

for ws = 1, 10 do
  local key = "code:" .. tostring(ws + 9)
  local target_mon = monitor_slots[ws]
  if target_mon then
    o.bind("ALT + " .. key, "Focus monitor/WS " .. ws, function()
      local m = hl.get_monitor(target_mon)
      if m then
        hl.dispatch(hl.dsp.focus({ monitor = m.name }))
      else
        o.workspaces.focus(ws)()
      end
    end)
    o.bind("ALT + SHIFT + " .. key, "Move window to monitor/WS " .. ws, function()
      local m = hl.get_monitor(target_mon)
      if m then
        hl.dispatch(hl.dsp.window.move({ monitor = m.name }))
      else
        o.workspaces.move_window(ws)()
      end
    end)
  else
    o.bind("ALT + " .. key, "Switch to workspace " .. ws, o.workspaces.focus(ws))
    o.bind("ALT + SHIFT + " .. key, "Move window to workspace " .. ws, o.workspaces.move_window(ws))
  end
end

-- Replaces Omarchy's default ALT+TAB / ALT+SHIFT+TAB (window cycle) to match AeroSpace
o.rebind("ALT + TAB", "Previous workspace", hl.dsp.focus({ workspace = "previous_per_monitor" }))
o.rebind("ALT + SHIFT + TAB", "Move workspace to next monitor", function()
  local monitors = hl.get_monitors()
  local active = hl.get_active_monitor()
  if not active or #monitors < 2 then
    return
  end
  for i, m in ipairs(monitors) do
    if m.name == active.name then
      local next_m = monitors[(i % #monitors) + 1]
      hl.dispatch(hl.dsp.workspace.move({ monitor = next_m.name }))
      return
    end
  end
end)
o.bind("ALT + CTRL + SHIFT + H", "Move window to left monitor", o.workspaces.move_window_to_monitor("l"))
o.bind("ALT + CTRL + SHIFT + L", "Move window to right monitor", o.workspaces.move_window_to_monitor("r"))
o.bind("ALT + CTRL + SHIFT + LEFT", "Move window to left monitor", o.workspaces.move_window_to_monitor("l"))
o.bind("ALT + CTRL + SHIFT + RIGHT", "Move window to right monitor", o.workspaces.move_window_to_monitor("r"))

-- Layout, window controls & mouse drag/resize
o.bind("ALT + Q", "Close window", hl.dsp.window.close())
o.bind("ALT + SHIFT + Q", "Close window", hl.dsp.window.close())
o.bind("ALT + slash", "Toggle split direction", hl.dsp.layout("togglesplit"))
o.bind("ALT + CTRL + F", "Toggle floating", hl.dsp.window.float({ action = "toggle" }))
o.bind("ALT + CTRL + SHIFT + F", "Toggle fullscreen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
o.bind("ALT + O", "Pop window out (float & pin)", "omarchy-hyprland-window-pop")
o.bind("ALT + comma", "Toggle accordion / window group", hl.dsp.group.toggle())
o.bind("ALT + SHIFT + comma", "Remove window from group", hl.dsp.window.move({ out_of_group = true }))
o.bind("ALT + CTRL + LEFT", "Previous window in group", hl.dsp.group.prev())
o.bind("ALT + CTRL + RIGHT", "Next window in group", hl.dsp.group.next())
o.bind("ALT + SHIFT + minus", "Shrink width", hl.dsp.window.resize({ x = -50, y = 0, relative = true }))
o.bind("ALT + SHIFT + equal", "Grow width", hl.dsp.window.resize({ x = 50, y = 0, relative = true }))
o.bind("ALT + SHIFT + R", "Reload Hyprland", "hyprctl reload")

o.bind("ALT + M", "Minimize window", "omarchy-hyprland-window-minimize")
o.bind("ALT + SHIFT + M", "Toggle minimized scratchpad", hl.dsp.workspace.toggle_special("minimized"))
-- Replaces Omarchy's default SUPER+SHIFT+M (Spotify) with YouTube Music (Pear Desktop)
o.rebind("SUPER + SHIFT + M", "YouTube Music", "~/.local/bin/focus-or-launch.sh 'youtube-music|com\\.github\\.th-ch\\.youtube-music|YouTube Music' youtube-music")
-- Replaces Omarchy's default SUPER+SHIFT+X (always new X window) with focus-or-launch
o.rebind("SUPER + SHIFT + X", "X", "~/.local/bin/focus-or-launch.sh '^chrome-x\\.com__.*' omarchy-launch-webapp https://x.com/")
o.bind("ALT + grave", "Toggle Quake console", hl.dsp.workspace.toggle_special("qconsole"))

o.bind("ALT + mouse:272", "Move window", hl.dsp.window.drag(), { mouse = true })
o.bind("ALT + mouse:273", "Resize window", hl.dsp.window.resize(), { mouse = true })
o.bind("ALT + mouse_down", "Scroll active workspace forward", hl.dsp.focus({ workspace = "m+1" }))
o.bind("ALT + mouse_up", "Scroll active workspace backward", hl.dsp.focus({ workspace = "m-1" }))

-- Focus-or-launch app shortcuts
o.bind("ALT + B", "Firefox (Default)", "~/.local/bin/focus-or-launch.sh 'firefox' firefox")
o.bind("ALT + G", "Ghostty (focus or launch)", "~/.local/bin/focus-or-launch.sh 'com\\.mitchellh\\.ghostty|ghostty' ghostty")
o.bind("ALT + SHIFT + G", "Ghostty (new window)", { launch = "ghostty" })
o.bind("ALT + T", "Terminal (focus or launch)", "~/.local/bin/focus-or-launch.sh '^foot$|org\\.codeberg\\.dnkl\\.foot|org\\.omarchy\\.agent' omarchy-launch-terminal")
o.bind("ALT + SHIFT + T", "Terminal (new window)", o.launch_terminal())
o.bind("ALT + Z", "Zed Editor", "~/.local/bin/focus-or-launch.sh 'dev\\.zed\\.Zed|zed' zeditor")
o.bind("ALT + A", "Antigravity App", "~/.local/bin/focus-or-launch.sh 'antigravity($|-app)|Antigravity$' antigravity")
o.bind("ALT + E", "Antigravity IDE", "~/.local/bin/focus-or-launch.sh 'antigravity-ide|Antigravity IDE' antigravity-ide")
o.bind("ALT + F", "Files (Folio)", "~/.local/bin/focus-or-launch.sh '^folio$' folio")
o.bind("ALT + W", "WhatsApp", { webapp = "https://web.whatsapp.com/", focus = true })

-- Omarchy menus, panels & utilities (ported from SUPER + ...)
o.bind("ALT + CTRL + V", "Clipboard manager", { panel = "omarchy.clipboard" })
o.bind("ALT + CTRL + E", "Emojis", { panel = "omarchy.emojis" })
o.bind("ALT + CTRL + K", "Keybindings", { menu = "learn.keybindings" })
o.bind("ALT + CTRL + T", "Theme menu", { menu = "theme" })
o.bind("ALT + CTRL + W", "Background switcher", { menu = "background" })
o.bind("ALT + CTRL + C", "Capture menu", { menu = "capture" })
o.bind("ALT + CTRL + O", "Toggle menu", { menu = "toggle" })
o.bind("ALT + CTRL + H", "Hardware menu", { menu = "hardware" })
o.bind("ALT + CTRL + S", "Share menu", { menu = "share" })
o.bind("ALT + CTRL + R", "Set reminder", { menu = "reminder-set" })

o.bind("ALT + CTRL + A", "Audio", { panel = "omarchy.audio" })
o.bind("ALT + CTRL + B", "Bluetooth", { panel = "omarchy.bluetooth" })
o.bind("ALT + CTRL + D", "Display", { panel = "omarchy.monitor" })
o.bind("ALT + CTRL + N", "Network", { panel = "omarchy.network" })
o.bind("ALT + CTRL + P", "Power", { panel = "omarchy.power" })
o.bind("ALT + CTRL + X", "Agents", { panel = "omarchy.agents" })
o.bind("ALT + SHIFT + CTRL + A", "Agent", "omarchy-agent --pick")

o.bind_toggle("ALT + SHIFT + SPACE", "Toggle top bar", "bar")
o.bind_toggle("ALT + CTRL + I", "Toggle locking on idle", "idle")
o.bind("ALT + BACKSPACE", "Toggle transparency on a window", "omarchy-hyprland-window-transparency-toggle")
o.bind("ALT + SHIFT + BACKSPACE", "Toggle window gaps", "omarchy-hyprland-window-gaps-toggle")

o.bind("ALT + CTRL + comma", "Control notifications with the keyboard", { ipc = "notifications.keyboard" })

o.bind("ALT + CTRL + Z", "Zoom in", function()
  local zoom = hl.get_config("cursor.zoom_factor") or 1
  hl.config({ cursor = { zoom_factor = zoom + 1 } })
end)
o.bind("ALT + CTRL + SHIFT + Z", "Reset zoom", function()
  hl.config({ cursor = { zoom_factor = 1 } })
end)

-- END OMARCHY-MIGRATION-KIT
