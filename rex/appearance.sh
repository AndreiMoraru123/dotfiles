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

printf 'Rex appearance written. Quit and reopen Rex to apply.\n'
