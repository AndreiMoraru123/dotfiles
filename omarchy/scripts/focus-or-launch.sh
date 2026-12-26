#!/usr/bin/env bash
# Hyprland port of Andrei's focus-or-launch script (GlazeWM / AeroSpace).
#
# Usage:
#   focus-or-launch.sh <class-regex> <launch-command...>
#   focus-or-launch.sh --new-grouped <workspace-id> <class-regex> <launch-command...>
#
# Normal mode:
#   - Finds all Hyprland clients matching <class-regex> (case-insensitive, skipping special:qconsole).
#   - If none exist, launches <launch-command>.
#   - If the active window already matches, cycles to the next matching window (in visual tab order for groups).
#   - Otherwise focuses the most recently used matching window (preferring current workspace).
#   - Properly activates hidden tabs inside Hyprland window groups (accordion).
#
# --new-grouped <ws> mode:
#   - Focuses an existing matching window on <ws> (turning it into a group if needed),
#     then launches <launch-command> so the new window stacks into the accordion group.

set -euo pipefail

NEW_GROUPED_WS=""
if [ "${1:-}" = "--new-grouped" ]; then
  if [ "$#" -lt 4 ]; then
    echo "Usage: $0 --new-grouped <workspace-id> <class-regex> <launch-command...>" >&2
    exit 1
  fi
  NEW_GROUPED_WS="$2"
  shift 2
fi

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

if [ -n "$NEW_GROUPED_WS" ]; then
  # Find an existing matching window on the target workspace (preferring one already in a group)
  EXISTING="$(
    echo "$CLIENTS_JSON" | jq -r --arg re "$CLASS_REGEX" --argjson ws "$NEW_GROUPED_WS" '
      [.[]
        | select((.workspace.id // 0) == $ws)
        | select(((.class // "") | test($re; "i")) or ((.initialClass // "") | test($re; "i")))
      ]
      | sort_by((if ((.grouped // []) | length) > 0 then 0 else 1 end), (.focusHistoryID // 9999))
      | .[0] // empty
      | "\(.address)|\((.grouped // []) | length)"
    '
  )"

  if [ -n "$EXISTING" ]; then
    EXIST_ADDR="${EXISTING%%|*}"
    EXIST_GROUP_LEN="${EXISTING#*|}"
    hyprctl dispatch "hl.dsp.focus({ window = \"address:${EXIST_ADDR}\" })" >/dev/null
    if [ "$EXIST_GROUP_LEN" -eq 0 ]; then
      hyprctl dispatch "hl.dsp.group.toggle()" >/dev/null
    fi
  fi

  nohup "$@" >/dev/null 2>&1 &
  exit 0
fi

ACTIVE_JSON="$(hyprctl activewindow -j 2>/dev/null || echo '{}')"
ACTIVE_WS_JSON="$(hyprctl activeworkspace -j 2>/dev/null || echo '{}')"

ACTIVE_ADDR="$(echo "$ACTIVE_JSON" | jq -r '.address // ""')"
ACTIVE_WS_ID="$(echo "$ACTIVE_WS_JSON" | jq -r '.id // 1')"
ACTIVE_GROUP_HEAD="$(echo "$ACTIVE_JSON" | jq -r 'if ((.grouped // []) | length) > 0 then .grouped[0] else "" end')"

mapfile -t MATCHES < <(
  echo "$CLIENTS_JSON" | jq -r --arg re "$CLASS_REGEX" '
    [.[]
      | select((.workspace.name // "") != "special:qconsole")
      | select(((.class // "") | test($re; "i")) or ((.initialClass // "") | test($re; "i")))
    ]
    | sort_by(
        .workspace.id,
        (if ((.grouped // []) | length) > 0 then (.grouped[0]) else "" end),
        (.address as $a | if ((.grouped // []) | length) > 0 then ((.grouped | index($a)) // 0) else 0 end),
        .address
      )
    | .[]
    | .address as $addr
    | ((.grouped // []) | length) as $glen
    | (if $glen > 0 then (((.grouped | index($addr)) // -1) + 1) else 0 end) as $gidx
    | (if $glen > 0 then .grouped[0] else "" end) as $ghead
    | "\($addr)|\(.workspace.name // "")|\(.workspace.id // 0)|\($gidx)|\($ghead)|\(.focusHistoryID // 9999)"
  '
)

if [ "${#MATCHES[@]}" -eq 0 ]; then
  nohup "$@" >/dev/null 2>&1 &
  exit 0
fi

TARGET_ENTRY=""
FOUND_ACTIVE_IDX=-1

for i in "${!MATCHES[@]}"; do
  IFS='|' read -r addr _ <<< "${MATCHES[$i]}"
  if [ "$addr" = "$ACTIVE_ADDR" ]; then
    FOUND_ACTIVE_IDX="$i"
    break
  fi
done

if [ "$FOUND_ACTIVE_IDX" -ge 0 ]; then
  NEXT_IDX=$(( (FOUND_ACTIVE_IDX + 1) % ${#MATCHES[@]} ))
  TARGET_ENTRY="${MATCHES[$NEXT_IDX]}"
else
  # Prefer the most recently used matching window (current workspace first, then global MRU)
  BEST_CURRENT_HIST=999999
  BEST_CURRENT_ENTRY=""
  BEST_ANY_HIST=999999
  BEST_ANY_ENTRY=""
  for entry in "${MATCHES[@]}"; do
    IFS='|' read -r _ _ ws_id _ _ fhist <<< "$entry"
    if [ "$ws_id" = "$ACTIVE_WS_ID" ] && [ "$fhist" -lt "$BEST_CURRENT_HIST" ]; then
      BEST_CURRENT_HIST="$fhist"
      BEST_CURRENT_ENTRY="$entry"
    fi
    if [ "$fhist" -lt "$BEST_ANY_HIST" ]; then
      BEST_ANY_HIST="$fhist"
      BEST_ANY_ENTRY="$entry"
    fi
  done
  TARGET_ENTRY="${BEST_CURRENT_ENTRY:-$BEST_ANY_ENTRY}"
fi

IFS='|' read -r TARGET_ADDR TARGET_WS_NAME TARGET_WS_ID TARGET_GROUP_IDX TARGET_GROUP_HEAD _ <<< "$TARGET_ENTRY"

# If hidden in our minimized scratchpad, restore it to the active workspace
if [ "$TARGET_WS_NAME" = "special:minimized" ]; then
  hyprctl dispatch "hl.dsp.window.move({ workspace = \"${ACTIVE_WS_ID}\", window = \"address:${TARGET_ADDR}\" })" >/dev/null
fi

if [ -n "$TARGET_GROUP_HEAD" ] && [ "$TARGET_GROUP_HEAD" = "$ACTIVE_GROUP_HEAD" ] && [ "$TARGET_GROUP_IDX" -gt 0 ]; then
  # Already inside the same Hyprland group: switch directly to the target tab
  hyprctl dispatch "hl.dsp.group.active({ index = ${TARGET_GROUP_IDX} })" >/dev/null
else
  hyprctl dispatch "hl.dsp.focus({ window = \"address:${TARGET_ADDR}\" })" >/dev/null
  if [ "$TARGET_GROUP_IDX" -gt 0 ]; then
    hyprctl dispatch "hl.dsp.group.active({ index = ${TARGET_GROUP_IDX} })" >/dev/null
  fi
fi
