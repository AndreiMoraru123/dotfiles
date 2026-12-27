#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Installing Hyprland configs"
mkdir -p ~/.config/hypr
cp "$DIR"/hypr/*.lua ~/.config/hypr/

echo "==> Installing monitor layout & scaling"
mkdir -p ~/.local/state/omarchy/monitors
cp "$DIR/monitors/settings" ~/.local/state/omarchy/monitors/settings

echo "==> Installing terminal & font configs"
mkdir -p ~/.config/foot ~/.config/ghostty ~/.config/fontconfig/conf.d
cp "$DIR/foot/foot.ini" ~/.config/foot/foot.ini
cp "$DIR/ghostty/config" ~/.config/ghostty/config
cp "$DIR/fontconfig/60-iosevka-text.conf" ~/.config/fontconfig/conf.d/60-iosevka-text.conf

echo "==> Symlinking Zed configs & installing browser/app flags"
mkdir -p ~/.config/zed
ln -sfn "$DIR/../zed/settings.json" ~/.config/zed/settings.json
ln -sfn "$DIR/../zed/keymap.json" ~/.config/zed/keymap.json
cp "$DIR/flags/chrome-flags.conf" ~/.config/chrome-flags.conf
cp "$DIR/flags/youtube-music-flags.conf" ~/.config/youtube-music-flags.conf

echo "==> Installing focus-or-launch.sh"
install -Dm755 "$DIR/scripts/focus-or-launch.sh" ~/.local/bin/focus-or-launch.sh

echo "==> Installing Rex systemd Tailscale drop-in"
mkdir -p ~/.config/systemd/user/rex.service.d
cp "$DIR/systemd/rex-tailscale.conf" ~/.config/systemd/user/rex.service.d/tailscale.conf

echo "==> Applying Omarchy defaults & GTK fonts"
omarchy default browser firefox || true
omarchy default editor zed || true
omarchy default agent --select agy || true
omarchy font set "Iosevka Mayukai Original" || true
gsettings set org.gnome.desktop.interface font-name 'Iosevka Aile 11' || true
gsettings set org.gnome.desktop.interface document-font-name 'Iosevka Aile 12' || true
gsettings set org.gnome.desktop.interface monospace-font-name 'Iosevka Mayukai Original 11' || true

if command -v keyd >/dev/null 2>&1; then
  echo "==> Installing /etc/keyd/voyager.conf (requires sudo)"
  sudo install -Dm644 "$DIR/keyd/voyager.conf" /etc/keyd/voyager.conf
  sudo keyd check /etc/keyd/voyager.conf
  sudo systemctl enable --now keyd
fi

if [ -f "$DIR/modprobe/nohidpp.conf" ]; then
  echo "==> Installing /etc/modprobe.d/nohidpp.conf for Logitech G305 scroll (requires sudo)"
  sudo install -Dm644 "$DIR/modprobe/nohidpp.conf" /etc/modprobe.d/nohidpp.conf
fi

if [ -f "$DIR/firefox/user.js" ]; then
  for prof in ~/.config/mozilla/firefox/*.default-release ~/.mozilla/firefox/*.default-release; do
    [ -d "$prof" ] || continue
    while IFS= read -r line; do
      [ -n "$line" ] || continue
      grep -Fq "$line" "$prof/user.js" 2>/dev/null || printf '%s\n' "$line" >> "$prof/user.js"
    done < "$DIR/firefox/user.js"
    if [ -f "$DIR/firefox/userContent.css" ]; then
      mkdir -p "$prof/chrome"
      cp "$DIR/firefox/userContent.css" "$prof/chrome/userContent.css"
    fi
  done
fi

if command -v hyprctl >/dev/null 2>&1; then
  hyprctl reload
  hyprctl configerrors
fi

echo "==> Done!"
