#!/bin/bash

MONITOR=$(swaymsg -t get_workspaces |
    jq -er '.[] | select(.focused) | .output') || exit 1

OUTPUT="$HOME/Pictures/Screenshots/$(date +'%y%m%d_%H%M%S').png"

grim -l 9 -o "$MONITOR" "$OUTPUT" \
  && swappy -f "$OUTPUT" -o "$OUTPUT" \
  && wl-copy --type image/png < "$OUTPUT" \
  && notify-send 'Képernyőkép elkészítve!' -u low
