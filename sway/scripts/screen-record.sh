#!/bin/bash

if pgrep -x wf-recorder >/dev/null; then
    pkill -INT -x wf-recorder &&
        notify-send "Képernyőfelvétel" "Felvétel leállítása…"
else
    display_output=$(swaymsg -t get_outputs |
        jq -r '.[] | select(.active) | .name' |
        fuzzel --dmenu --prompt "Kijelző: ")

    [ -n "$display_output" ] || exit 0

    sound_choice=$(printf "Hanggal\nHang nélkül\n" |
        fuzzel --dmenu --prompt "Hangfelvétel: ")

    case "$sound_choice" in
        "Hanggal")
            set -- --audio="$(pactl get-default-sink).monitor" -C aac
            ;;
        "Hang nélkül")
            set --
            ;;
        *)
            exit 0
            ;;
    esac

    mkdir -p "$HOME/Videos"

    notify-send "Képernyőfelvétel" \
        "$display_output — $sound_choice — leállítás: Alt+Pause"

    wf-recorder -o "$display_output" "$@" \
        -c libx264 \
        -x yuv420p \
        -f "$HOME/Videos/felvetel-$(date +%Y%m%d-%H%M%S).mp4" ||
        notify-send -u critical "Képernyőfelvétel" \
            "Hiba történt a rögzítéskor"
fi
