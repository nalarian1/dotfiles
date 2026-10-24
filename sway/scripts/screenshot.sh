#!/bin/bash

OUTPUT="$HOME/Pictures/Screenshots/$(date +'%y%m%d_%H%M%S').png"

grim -l 9 "$OUTPUT" \
  && swappy -f "$OUTPUT" -o "$OUTPUT" \
  && wl-copy --type image/png < "$OUTPUT" \
  && notify-send 'Képernyőkép elkészitve!' -u low

