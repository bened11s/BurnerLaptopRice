#!/usr/bin/env bash
# Screenshot (BurnerLaptopRice) – wie in der Haupt-Rice:
#   screenshot.sh                 Overlay: einfrieren, Bereich waehlen, C = Zwischenablage
#   screenshot.sh full            fokussierter Monitor -> Zwischenablage
#   screenshot.sh region --edit   Overlay mit Bearbeiten als Enter-Aktion
#
# Das Overlay (Quickshell, config/quickshell/burner-screenshot) friert alle
# Monitore ein; im Ausschnitt: C kopieren, S speichern, E swappy, T Text (OCR),
# Q QR-Code, R aufnehmen, Enter Vorgabe, Esc/Rechtsklick schliessen.
# C legt die Aufnahme im Cache ab (Link in der Benachrichtigung: Speichern oder
# Bearbeiten), S schreibt direkt Screenshot_<Datum>.png nach ~/Bilder/Screenshots.
# Ohne Quickshell faellt der Bereichsmodus auf hyprpicker + slurp zurueck.
set -uo pipefail

RICE_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../.." && pwd)"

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
	# Overlay wie in der Haupt-Rice (Quickshell): Standbild, Auswahl, Aktionen.
	overlay_shot() {
		local preset="$1" state accent qs_pid i
		command -v qs >/dev/null 2>&1 || return 1
		[ -f "$RICE_DIR/config/quickshell/burner-screenshot/shell.qml" ] || return 1
		# Nur ein Overlay gleichzeitig (Doppelstart durch hektisches Druecken).
		pkill -f -- "qs -p $RICE_DIR/config/quickshell/burner-screenshot" \
			>/dev/null 2>&1 || true
		state="$(mktemp -d "${XDG_RUNTIME_DIR:-/tmp}/burner-shot.XXXXXX")" || return 1
		accent="$(sed -n 's/^[[:space:]]*primary:[[:space:]]*\(#[0-9a-fA-F]\{6\}\).*/\1/p' \
			"$RICE_DIR/config/rofi/colors.rasi" 2>/dev/null | head -1)"
		[ -n "$accent" ] || accent="#84d6c2"

		RICE_DIR="$RICE_DIR" BURNER_SHOT_STATE="$state" \
			BURNER_SHOT_PRESET="$preset" BURNER_SHOT_ACCENT="$accent" \
			qs -p "$RICE_DIR/config/quickshell/burner-screenshot" \
			>"$state/qs.log" 2>&1 &
		qs_pid=$!

		# Warten, bis das Overlay fertig ist (done-Marker) oder beendet wurde.
		# 600 * 0,1 s = 10 min Notbremse, falls Quickshell haengt.
		for i in $(seq 1 6000); do
			[ -e "$state/done" ] && break
			kill -0 "$qs_pid" 2>/dev/null || break
			sleep 0.1
		done
		kill "$qs_pid" 2>/dev/null || true
		wait "$qs_pid" 2>/dev/null || true
		rm -rf "$state"
		return 0
	}

	# Plugin-Schalter aus den Einstellungen (Screenshot-Overlay an/aus).
	plugin_overlay=1
	if [ -f "$HOME/.local/state/burner-rice/plugins.json" ] &&
		grep -Eq '"screenshot_overlay"[[:space:]]*:[[:space:]]*false' \
			"$HOME/.local/state/burner-rice/plugins.json"; then
		plugin_overlay=0
	fi

	if [ "$plugin_overlay" = 1 ] &&
		overlay_shot "$([ "$edit" = "yes" ] && echo edit || echo copy)"; then
		exit 0
	fi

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
