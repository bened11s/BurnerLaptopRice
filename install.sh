#!/usr/bin/env bash
# ===========================================================================
#  BurnerLaptopRice · Installation
#
#  Kopiert die Rice nach ~/.local/share/burner-rice und legt die Befehle
#  rice-switch / rice-wall / rice-wallhaven / rice-power / rice-kill /
#  rice-waybar / rice-bluetooth / rice-wifi / rice-player in ~/.local/bin ab. Es werden
#  KEINE Dateien in ~/.config veraendert – die Rice wird per
#  `rice-switch burner` in die
#  laufende Session geladen.
# ===========================================================================
set -euo pipefail

REPO=$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)
DEST="$HOME/.local/share/burner-rice"
BIN="$HOME/.local/bin"
STATE="$HOME/.local/state/burner-rice"

DEPS=(hyprland waybar mako matugen awww rofi kitty hyprlock hypridle grim slurp python-gobject gtk4 libadwaita
	wl-clipboard cliphist swappy imagemagick hyprpicker jq curl brightnessctl hyprsunset
	playerctl pavucontrol bluez-utils networkmanager quickshell)
# optional (Tray-Symbole, werden nicht automatisch gestartet):
# network-manager-applet, blueman
# optional (Screenshot-Overlay): tesseract tesseract-data-deu tesseract-data-eng zbar

die() {
	echo "Fehler: $*" >&2
	exit 1
}

if [ "${1:-}" = "--uninstall" ]; then
	was_burner="no"
	pgrep -x waybar >/dev/null 2>&1 && was_burner="yes"

	systemctl --user stop burner-idle.service >/dev/null 2>&1 || true
	systemctl --user stop burner-lockguard.service >/dev/null 2>&1 || true
	systemctl --user stop burner-monitor-guard.service >/dev/null 2>&1 || true
	systemctl --user stop burner-display-auto.service >/dev/null 2>&1 || true
	systemctl --user stop burner-power-auto.service >/dev/null 2>&1 || true
	[ -x "$DEST/scripts/rice-wall" ] && "$DEST/scripts/rice-wall" --gtk-off >/dev/null 2>&1 || true
	FISH_CFG="$HOME/.config/fish/config.fish"
	if [ -f "$FISH_CFG" ]; then
		sed -i '/^# >>> cinder-fish >>>$/,/^# <<< cinder-fish <<<$/d' "$FISH_CFG"
	fi
	pkill -x waybar 2>/dev/null || true
	pkill -x mako 2>/dev/null || true
	pkill -x swaync 2>/dev/null || true
	pkill -x nm-applet 2>/dev/null || true
	pkill -x blueman-applet 2>/dev/null || true
	pkill -x hypridle 2>/dev/null || true
	pkill -x awww-daemon 2>/dev/null || true
	rm -rf "$DEST"
	for f in rice-switch rice-wall rice-theme rice-power rice-kill rice-waybar rice-toggle rice-lockguard rice-settings rice-unlock rice-bluetooth rice-wifi rice-record rice-emoji rice-keybinds rice-monitors rice-appearance rice-bar rice-settings-gui rice-wallhaven rice-player rice-monitor-guard rice-display-auto rice-power-auto rice-doctor rice-update rice-backup rice-power-profile rice-smoke rice-night rice-game; do
		[ -L "$BIN/$f" ] && rm -f "$BIN/$f"
	done

	if [ "$was_burner" = "yes" ]; then
		hyprctl reload >/dev/null 2>&1 || true
		sleep 0.5
		shell="$HOME/.config/dynamic-island/scripts/rice-shell"
		[ -x "$shell" ] && "$shell" start >/dev/null 2>&1 || true
	fi

	echo "BurnerLaptopRice entfernt. (State bleibt in $STATE)"
	echo "Haupt-Rice ist wieder aktiv."
	exit 0
fi

echo "==> Abhaengigkeiten pruefen"
missing=()
for d in "${DEPS[@]}"; do
	pacman -Q "$d" >/dev/null 2>&1 || missing+=("$d")
done
if [ ${#missing[@]} -gt 0 ]; then
	echo "    fehlen: ${missing[*]}"
	echo "    installieren mit: sudo pacman -S ${missing[*]}"
	die "bitte zuerst die Pakete installieren"
fi
echo "    ok"

echo "==> Dateien nach $DEST kopieren"
mkdir -p "$DEST" "$BIN" "$STATE" "$STATE/favorites"
if command -v rsync >/dev/null; then
	rsync -a --delete --exclude '.git' --exclude 'generated' "$REPO/" "$DEST/"
else
	rm -rf "$DEST"
	mkdir -p "$DEST"
	cp -a "$REPO/." "$DEST/"
	rm -rf "$DEST/.git"
fi

echo "==> Skripte ausfuehrbar machen"
chmod +x "$DEST"/scripts/* "$DEST"/config/hypr/scripts/*.sh
for f in rice-switch rice-wall rice-theme rice-power rice-kill rice-waybar rice-toggle rice-lockguard rice-settings rice-unlock rice-bluetooth rice-wifi rice-record rice-emoji rice-keybinds rice-monitors rice-appearance rice-bar rice-settings-gui rice-wallhaven rice-player rice-monitor-guard rice-display-auto rice-power-auto rice-doctor rice-update rice-backup rice-power-profile rice-smoke rice-night rice-game; do
	ln -sfn "$DEST/scripts/$f" "$BIN/$f"
done

echo "==> Energieprofil initialisieren (Standard: performance)"
if [ ! -f "$STATE/power-profile" ] && [ -x "$DEST/scripts/rice-power-profile" ]; then
	"$DEST/scripts/rice-power-profile" set performance >/dev/null 2>&1 || true
fi

echo "==> Leiste rendern (waybar/config.jsonc)"
[ -x "$DEST/scripts/rice-bar" ] && "$DEST/scripts/rice-bar" render >/dev/null

echo "==> Darstellung rendern (waybar/style.css)"
[ -x "$DEST/scripts/rice-appearance" ] && "$DEST/scripts/rice-appearance" render >/dev/null

echo "==> Terminal-Hook in fish eintragen"
FISH_CFG="$HOME/.config/fish/config.fish"
if [ -f "$FISH_CFG" ] && ! grep -q 'cinder-fish' "$FISH_CFG"; then
	cat >>"$FISH_CFG" <<'HOOK'

# >>> cinder-fish >>>
# Cinder (optional): Flagdatei vorhanden -> Arch-Begruessung im Terminal
if test -f "$HOME/.local/state/burner-rice/active"; and test -f "$HOME/.local/share/burner-rice/config/fish/cinder.fish"
    source "$HOME/.local/share/burner-rice/config/fish/cinder.fish"
end
# <<< cinder-fish <<<
HOOK
fi

echo "==> Wallpaper-Symlink anlegen"
if [ ! -e "$STATE/current_wallpaper" ]; then
	ln -sfn "$DEST/wallpapers/default.jpg" "$STATE/current_wallpaper"
fi

echo
echo "Fertig."
echo
echo "  rice-switch burner   – Rice einschalten (jederzeit, ohne Logout)"
echo "  rice-switch main     – zurueck zur Hyprland-Rice"
echo "  rice-switch status   – was laeuft?"
echo "  rice-wall            – Wallpaper + Farben wechseln"
echo "  rice-theme           – Farbschema (Theme) passend zum Wallpaper wählen"
echo "  rice-wallhaven       – Wallhaven-Suche mit Vorschau"
echo "  rice-bluetooth       – Bluetooth-Geraete verbinden/koppeln"
echo "  rice-wifi            – WLAN verbinden/trennen"
echo "  rice-night           – Nachtmodus (Blaulichtfilter) umschalten"
echo "  rice-game            – Gaming-Modus (Leistung + Nicht-stören) umschalten"
echo
echo "Beim Start/Login ist immer die Hyprland-Rice aktiv."
