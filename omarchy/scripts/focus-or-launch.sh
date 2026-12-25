#!/usr/bin/env bash
# Hyprland port of Andrei's focus-or-launch script (GlazeWM / AeroSpace).
# Usage: focus-or-launch.sh <class-regex> <launch-command...>
#
# Behavior:
#   - Finds all Hyprland clients matching <class-regex> (case-insensitive).
#   - If none exist, launches <launch-command>.
#   - If the active window already matches, cycles to the next matching window.
#   - If a matching window is hidden in special:minimized, pulls it to the current workspace and focuses it.
#   - Otherwise focuses the first matching window (preferring current workspace).

set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "Usage: $0 <class-regex> <launch-command...>" >&2
  exit 1
fi

CLASS_REGEX="$1"
shift

if ! command -v hyprctl >/dev/null 2>&1 || ! command -v jq >/dev/null 2>&1; then
  nohup "$@" >/dev/null 2>&1 &
  exit 0
fi

CLIENTS_JSON="$(hyprctl clients -j 2>/dev/null || echo '[]')"
ACTIVE_JSON="$(hyprctl activewindow -j 2>/dev/null || echo '{}')"
ACTIVE_WS_JSON="$(hyprctl activeworkspace -j 2>/dev/null || echo '{}')"

ACTIVE_ADDR="$(echo "$ACTIVE_JSON" | jq -r '.address // ""')"
ACTIVE_WS_ID="$(echo "$ACTIVE_WS_JSON" | jq -r '.id // 1')"

mapfile -t MATCHES < <(
  echo "$CLIENTS_JSON" | jq -r --arg re "$CLASS_REGEX" '
    [.[] | select((.workspace.name // "") != "special:qconsole") | select(((.class // "") | test($re; "i")) or ((.initialClass // "") | test($re; "i")))]
    | sort_by(.workspace.id, .address)
    | .[]
    | "\(.address)|\(.workspace.name // "")|\(.workspace.id // 0)"
  '
)

if [ "${#MATCHES[@]}" -eq 0 ]; then
  nohup "$@" >/dev/null 2>&1 &
  exit 0
fi

TARGET_ENTRY=""
FOUND_ACTIVE_IDX=-1

for i in "${!MATCHES[@]}"; do
  addr="${MATCHES[$i]%%|*}"
  if [ "$addr" = "$ACTIVE_ADDR" ]; then
    FOUND_ACTIVE_IDX="$i"
    break
  fi
done

if [ "$FOUND_ACTIVE_IDX" -ge 0 ]; then
  NEXT_IDX=$(( (FOUND_ACTIVE_IDX + 1) % ${#MATCHES[@]} ))
  TARGET_ENTRY="${MATCHES[$NEXT_IDX]}"
else
  # Prefer a matching window on the current workspace first
  for entry in "${MATCHES[@]}"; do
    ws_id="${entry##*|}"
    if [ "$ws_id" = "$ACTIVE_WS_ID" ]; then
      TARGET_ENTRY="$entry"
      break
    fi
  done
  [ -z "$TARGET_ENTRY" ] && TARGET_ENTRY="${MATCHES[0]}"
fi

TARGET_ADDR="${TARGET_ENTRY%%|*}"
REST="${TARGET_ENTRY#*|}"
TARGET_WS_NAME="${REST%%|*}"

# If hidden in our minimized scratchpad, restore it to the active workspace
if [ "$TARGET_WS_NAME" = "special:minimized" ]; then
  hyprctl dispatch "hl.dsp.window.move({ workspace = \"${ACTIVE_WS_ID}\", window = \"address:${TARGET_ADDR}\" })" >/dev/null
fi

hyprctl dispatch "hl.dsp.focus({ window = \"address:${TARGET_ADDR}\" })" >/dev/null
