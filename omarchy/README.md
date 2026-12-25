# Omarchy Desktop Configuration

Omarchy (Arch Linux + Hyprland 0.57 Lua) configuration for Andrei's 3-monitor setup (LG TV left, ASUS TUF Laptop middle, Samsung 4K right) and ZSA Voyager keyboard.

## What's Included

- **`hypr/`** — Hyprland 0.57 Lua overrides:
  - `ALT`-based WM keybindings matching macOS AeroSpace / Windows GlazeWM (`ALT + RETURN` Quickshell menu, `ALT + SHIFT + S` screenshots, `ALT + C/V/X` universal clipboard, `ALT + H/J/K/L` focus/swap, `ALT + 1/2/3` pinned to Laptop / 4K Monitor / TV with undocked fallback, `ALT + /` toggle split, `ALT + ,` accordion window grouping, `ALT + M` / `ALT + SHIFT + M` minimize/scratchpad, `SUPER + SHIFT + M` YouTube Music Pear Desktop).
  - Focus-or-launch app shortcuts: `ALT + B` Firefox, `ALT + G` Ghostty, `ALT + T` Terminal (`foot`), `ALT + Z` Zed, `ALT + A` Antigravity App, `ALT + E` Antigravity IDE, `ALT + F` Folio, `ALT + W` WhatsApp.
- **`monitors/settings`** — Left-to-right layout & scaling (`DP-1` TV @ `1.25`, `eDP-1` Laptop @ `1.5`, `HDMI-A-1` 4K @ `1.5`).
- **`fontconfig/60-iosevka-text.conf`** — `Iosevka Aile` (`ttc-iosevka-aile`) for `sans-serif` / `system-ui`, paired with `Iosevka Mayukai Original` for all code/monospace surfaces.
- **`foot/foot.ini` & `ghostty/config`** — Terminal configs tuned for Wayland `1.5` scaling (`Iosevka Mayukai Original`, `foot` URL launching via `Ctrl+Shift+O`).
- **`zed/settings.json`** — Zed configured with `Mayukai Dark` (from `AndreiMoraru123/mayukai-zed`), `Iosevka Mayukai Original` + `Iosevka Aile`, `ty` + `ruff`, Vim mode.
- **`antigravity-ide/settings.json`** — Antigravity IDE with `Mayukai Dark`, `Iosevka Mayukai Original`, `clice` (C++), `pyrefly` + `ruff` (Python), Vim mode.
- **`keyd/voyager.conf`** — ZSA Voyager (`3297:1977`) `Ctrl + H/J/K/L` → Arrow keys (with `Ctrl + Shift + H/J/K/L` selection).
- **`systemd/rex-tailscale.conf`** — Drop-in enabling `--tailscale --tailscale-hostname omarchy` for Superlogical Rex Server (`~/.local/bin/rex`).
- **`scripts/focus-or-launch.sh`** — Hyprland 0.57 Lua-compatible focus/cycle/restore-or-launch script (skips `special:qconsole`).

## Apply

```bash
./omarchy/install.sh
```
