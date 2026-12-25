-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false
--
-- Disable Omarchy's default touchpad gestures. Add your own in hypr/input.lua.
-- omarchy_default_gestures = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- Bind each monitor's workspace block so window rules always land on the right
-- screen regardless of which monitor is currently focused (falls back gracefully when undocked).
for ws = 1, 5 do
  hl.workspace_rule({ workspace = tostring(ws), monitor = "eDP-1" })
end
for ws = 11, 15 do
  hl.workspace_rule({ workspace = tostring(ws), monitor = "HDMI-A-1" })
end
for ws = 21, 25 do
  hl.workspace_rule({ workspace = tostring(ws), monitor = "DP-1" })
end

-- Persistent per-app workspaces (each app gets its own workspace on its monitor):
-- Laptop (eDP-1): 1-5
o.window("^(foot|org\\.codeberg\\.dnkl\\.foot)$", { workspace = "1" })
o.window("^com\\.mitchellh\\.ghostty$", { workspace = "2" })
o.window("^chrome-web\\.whatsapp\\.com__.*", { workspace = "3" })
o.window("^folio$", { workspace = "4" })

-- 4K Samsung Monitor (HDMI-A-1): 11-15 (bar labels 1, 2, 3, 4, 5)
o.window("^firefox$", { workspace = "11" })
o.window("^dev\\.zed\\.Zed$", { workspace = "12" })
o.window("^antigravity-ide$", { workspace = "13" })
o.window("^(antigravity|Antigravity)$", { workspace = "14" })
o.window("^chrome-x\\.com__.*", { workspace = "15" })

-- LG TV (DP-1): 21-25 (bar labels 1, 2...)
o.window("^com\\.github\\.th-ch\\.youtube-music$", { workspace = "21" })
