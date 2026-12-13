#!/usr/bin/env bash
# Screenshot: Bereich waehlen -> swappy (BurnerLaptopRice)
set -euo pipefail

DIR="$HOME/Pictures/Screenshots"
mkdir -p "$DIR"
FILE="$DIR/$(date +'%Y-%m-%d_%H-%M-%S').png"

if ! region="$(slurp 2>/dev/null)"; then
	exit 0
fi

grim -g "$region" - | tee "$FILE" | wl-copy
notify-send -a Screenshot -i "$FILE" "Screenshot gespeichert" "$FILE" 2>/dev/null || true
