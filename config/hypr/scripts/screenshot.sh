#!/usr/bin/env bash
# Screenshot (BurnerLaptopRice) – Verhalten wie in der Haupt-Rice:
#   screenshot.sh                 Bereich waehlen (Standbild) -> Zwischenablage
#   screenshot.sh full            fokussierter Monitor -> Zwischenablage
#   screenshot.sh region --edit   Bereich waehlen -> swappy
#
# Jede Aufnahme landet zusaetzlich als Screenshot_<Datum>.png in
# ~/Bilder/Screenshots (XDG-Bilderordner). Die Benachrichtigung zeigt eine
# Vorschau; ein Klick darauf oeffnet das Bild in swappy.
set -uo pipefail

mode="region"
edit="no"
for arg in "$@"; do
	case "$arg" in
	full | region) mode="$arg" ;;
	--edit) edit="yes" ;;
	esac
done

pictures="$(xdg-user-dir PICTURES 2>/dev/null || true)"
[ -n "$pictures" ] || pictures="$HOME/Pictures"
dir="$pictures/Screenshots"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/burner-rice/screenshots"
mkdir -p "$dir" "$cache"

stamp="$(date +'%Y-%m-%d_%H-%M-%S')"
file="$dir/Screenshot_$stamp.png"

freezer=""
cleanup() {
	if [ -n "$freezer" ] && kill -0 "$freezer" 2>/dev/null; then
		kill "$freezer" 2>/dev/null || true
		wait "$freezer" 2>/dev/null || true
	fi
	freezer=""
}
trap cleanup EXIT

# Wie das Overlay der Haupt-Rice: Bildschirm einfrieren, damit die Auswahl
# dem Standbild entspricht und sich darunter nichts bewegt.
grab_region() {
	if command -v hyprpicker >/dev/null 2>&1; then
		hyprpicker -r -z >/dev/null 2>&1 &
		freezer=$!
		sleep 0.2
	fi
	local region
	region="$(slurp 2>/dev/null)" || return 1
	[ -n "$region" ] || return 1
	cleanup
	grim -l 0 -g "$region" -
}

grab_full() {
	local mon
	mon="$(hyprctl monitors -j 2>/dev/null | jq -r 'first(.[] | select(.focused)) | .name // empty' 2>/dev/null)"
	if [ -n "$mon" ]; then
		grim -l 0 -o "$mon" -
	else
		grim -l 0 -
	fi
}

notify_shot() {
	local f="$1"
	# notify-send --wait blockiert bis zum Klick/Ablauf; der Handler laeuft
	# abgekoppelt, damit der Tastendruck nicht haengt.
	(
		choice="$(notify-send -a Screenshot -i "$f" \
			-h "string:image-path:$f" -t 8000 \
			-A "default=Bearbeiten" --wait \
			"Screenshot gespeichert" "$(basename "$f")" 2>/dev/null)" || exit 0
		if [ "${choice:-}" = "default" ] && command -v swappy >/dev/null 2>&1; then
			setsid swappy -f "$f" >/dev/null 2>&1 &
		fi
	) >/dev/null 2>&1 &
	disown 2>/dev/null || true
}

if [ "$mode" = "full" ]; then
	if ! grab_full >"$file"; then
		rm -f "$file"
		exit 1
	fi
else
	if [ "$edit" = "yes" ]; then
		tmp="$cache/Screenshot_$stamp.png"
		if ! grab_region >"$tmp"; then
			rm -f "$tmp"
			exit 0
		fi
		setsid swappy -f "$tmp" >/dev/null 2>&1 &
		exit 0
	fi
	if ! grab_region >"$file"; then
		rm -f "$file"
		exit 0
	fi
fi

if [ ! -s "$file" ]; then
	rm -f "$file"
	exit 1
fi

wl-copy --type image/png <"$file" 2>/dev/null || true
notify_shot "$file"
