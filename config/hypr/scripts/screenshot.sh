#!/usr/bin/env bash
# Screenshot (BurnerLaptopRice)
#   screenshot.sh                Bereich waehlen, speichern, in die Zwischenablage
#   screenshot.sh full           ganzer Bildschirm
#   screenshot.sh region --edit  Bereich waehlen und in swappy bearbeiten
set -euo pipefail

mode="${1:-region}"
edit="no"
for arg in "$@"; do
	[ "$arg" = "--edit" ] && edit="yes"
done

DIR="$HOME/Pictures/Screenshots"
mkdir -p "$DIR"
FILE="$DIR/$(date +'%Y-%m-%d_%H-%M-%S').png"

if [ "$mode" = "full" ]; then
	grim - | tee "$FILE" | wl-copy
else
	region="$(slurp 2>/dev/null)" || exit 0
	grim -g "$region" - | tee "$FILE" | wl-copy
fi

notify-send -a Screenshot -i "$FILE" "Screenshot gespeichert" "$FILE" 2>/dev/null || true

if [ "$edit" = "yes" ] && command -v swappy >/dev/null 2>&1; then
	exec swappy -f "$FILE"
fi
