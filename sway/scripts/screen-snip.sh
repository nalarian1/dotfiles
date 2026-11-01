#!/bin/bash

set -o pipefail

SELECTION=$(slurp -b 00000077 -c dddddd) || exit 0

REAL_WL_COPY=$(command -v wl-copy) || exit 1
WORKDIR=$(mktemp -d) || exit 1
trap 'rm -rf -- "$WORKDIR"' EXIT

# A Swappy ezt hívja meg a vágólap gomb megnyomásakor.
cat > "$WORKDIR/wl-copy" <<'EOF'
#!/bin/bash

"$SNIP_WL_COPY" "$@" || exit "$?"

notify-send -u low 'Képernyőkép' 'Vágólapra másolva.' || true
EOF

chmod +x "$WORKDIR/wl-copy"

# A kép közvetlenül a Swappyhoz kerül, nincs előzetes mentés.
if ! grim -l 3 -g "$SELECTION" - |
    env PATH="$WORKDIR:$PATH" \
        SNIP_WL_COPY="$REAL_WL_COPY" \
        G_MESSAGES_DEBUG=all \
        swappy -f - > "$WORKDIR/swappy.log" 2>&1
then
    cat "$WORKDIR/swappy.log" >&2
    notify-send -u normal 'Képernyőkép' 'Hiba történt a kivágás vagy szerkesztés során.'
    exit 1
fi

# A Mentés gomb által használt fájlútvonal kiolvasása.
SAVED_FILE=$(sed -n 's/.*saving surface to path: //p' \
    "$WORKDIR/swappy.log" | tail -n 1)

if [ -n "$SAVED_FILE" ]; then
    if [ -s "$SAVED_FILE" ]; then
        notify-send -u low 'Képernyőkép elmentve' "$SAVED_FILE"
    else
        notify-send -u normal 'Képernyőkép' 'A mentés nem sikerült.'
    fi
fi
