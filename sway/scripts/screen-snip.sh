#!/bin/bash

SELECTION=$(slurp -b 00000077 -c dddddd) || exit 0

OUTPUT="$HOME/Pictures/Screenshots/$(date +'%y%m%d_%H%M%S').png"

grim -l 3 -g "$SELECTION" "$OUTPUT" \
  && swappy -f "$OUTPUT" -o "$OUTPUT" \
  && wl-copy --type image/png < "$OUTPUT" \
  && notify-send 'Kivágott fotó elkészitve!' -u low

