#!/usr/bin/env sh
set -eu

# Rex keeps its look in app preferences, not in init.lua. These values match
# ghostty/config. Rex reads them at launch: quit Rex (cmd+q) after running this.

D=com.superlogical.rex

# font-family and font-size
defaults write "$D" Workspace.terminalFontName -string 'Iosevka Mayukai Original'
defaults write "$D" Workspace.terminalFontPointSize -float 20

# background-opacity = 0.7. Rex ignores the two window keys below unless
# advanced appearance is on. 50 matched Ghostty's 0.7 in screenshots.
defaults write "$D" Workspace.experiments.isAdvancedAppearanceEnabled -bool true
defaults write "$D" Workspace.usesAdvancedCustomization -bool true
defaults write "$D" Workspace.windowTransparencyPercent -float 50
# background-blur-radius = 20. 50 is the system blur.
defaults write "$D" Workspace.windowBlurPercent -float 50
# Ghostty keeps the same look when unfocused; Rex turns more opaque by default.
defaults write "$D" Workspace.usesInactiveWindowStyles -bool false

# Ghostty's quick terminal, pinned to the top edge, on opt+backquote.
defaults write "$D" Workspace.experiments.isQuickTerminalEnabled -bool true
defaults write "$D" Workspace.quickTerminalPin -string top
# Shortcuts recorded in Rex Settings live in this file. Copy it back here after
# changing one.
shortcuts="$HOME/Library/Application Support/com.superlogical.rex/Shortcuts"
mkdir -p "$shortcuts"
cp "$(dirname "$0")/shortcuts.json" "$shortcuts/shortcuts.json"

# theme = Vesper. Needs Rex running with Remote Control on (Settings > General).
# Importing again does not duplicate the theme.
vesper=/Applications/Ghostty.app/Contents/Resources/ghostty/themes/Vesper
# rex is on PATH only inside Rex panes.
rex=$(command -v rex || printf '%s' "$HOME/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex")
# A restarted app can leave a lost client behind; target the connected one.
app=$("$rex" client ls --json 2>/dev/null |
  jq -r '[.clients[] | select(.info.kind == "app" and .connection_state == "connected")][0].client_id // empty')
if [ -n "$app" ] && "$rex" -C "$app" do client.theme.import path="$vesper" 2>/dev/null; then
  printf 'Vesper imported.\n'
else
  printf 'Vesper not imported: open Rex, turn on Remote Control, run this again.\n'
fi

printf 'Rex appearance written. Quit and reopen Rex to apply.\n'
