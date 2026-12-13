# BurnerLaptopRice

Minimalistische, wallpaper-getriebene Hyprland-Rice für meinen HP Pavilion –
nachgebaut nach dem Setup aus **„arch linux + hyprland rice setup"** von
[Bintang M](https://www.youtube.com/watch?v=NrRVr-kysko) (Dotfiles: `binnewbs/arch-hyprland`).

| Sperrbildschirm | Leiste |
|---|---|
| ![Hyprlock](docs/lock.jpg) | ![Waybar](docs/bar.png) |

Statt Wayland-Config-Dateien (`.conf`) läuft alles über die **Lua-Config von
Hyprland 0.57+**.

## Was drin ist

| Teil | Beschreibung |
| --- | --- |
| **Hyprland** | `config/hypr/hyprland.lua` + `rules.lua` + `keybinds.lua` |
| **Farben** | komplett aus dem Wallpaper generiert (matugen, Material You / Dark) |
| **Wallpaper** | `awww` (früher swww) mit Fade-Transition |
| **Bar** | waybar, drei Pillen oben, Workspaces als Kanji |
| **Launcher** | rofi (drun + Fenster + Befehle), 1000 px, Wallpaper im Vorschaufenster |
| **Bluetooth** | rofi-Menü (`SUPER + B`): verbinden, trennen, koppeln, entfernen |
| **WLAN** | rofi-Menü (`SUPER + ALT + N`): verbinden, trennen, Passwort, versteckte Netze |
| **Benachrichtigungen** | swaync |
| **Lockscreen** | hyprlock mit getrennter Stunden-/Minuten-Uhr (Adwaita Sans 112) |
| **Terminal** | kitty, Farben aus dem Wallpaper |
| **Idle** | hypridle unter systemd (`burner-idle`), sperren nach 10 min, DPMS aus nach 15 min |
| **GTK** | GTK-3/4-Apps bekommen die Wallpaper-Farben (Import wird beim Rückwechsel entfernt) |
| **Clipboard** | cliphist + rofi (`SUPER + V`), Verlauf bleibt über Rice-Wechsel hinweg |
| **Aufnahme** | gpu-screen-recorder: ganze Fläche oder Bereich mit slurp, Ton optional (`SUPER + ALT + R`) |
| **Emoji** | Picker aus der Unicode-Datenbank (`SUPER + Period`), Auswahl in der Zwischenablage |
| **Tastenkürzel** | durchsuchbare Übersicht der aktiven Binds (`SUPER + K`) |
| **Monitore** | Profile speichern/wechseln (`SUPER + ALT + M`), Schutz vor Abschalten des aktiven Monitors |

## Installation

```bash
./install.sh
```

Kopiert nach `~/.local/share/burner-rice`, legt die Befehle `rice-switch`,
`rice-wall`, `rice-power`, `rice-kill`, `rice-waybar`, `rice-bluetooth` und
`rice-wifi` in `~/.local/bin` ab.
**Es wird nichts in `~/.config` überschrieben.**

Benötigt: `waybar swaync matugen awww rofi kitty hyprlock hypridle grim slurp
wl-clipboard jq curl brightnessctl playerctl pavucontrol bluez-utils
networkmanager`
(install.sh prüft das).

## Umschalten

Die Rice liegt parallel zur bestehenden Hyprland-Rice. Sie wird **zur Laufzeit**
in die Session geladen – die alten Dateien bleiben unangetastet, deshalb bootet
der Rechner immer in die Hyprland-Rice.

```bash
rice-switch burner    # umschalten
rice-switch main      # zurück
rice-switch toggle
rice-switch status
```

Beim Wechsel werden Shell/waybar/swaync/hypridle getauscht und die Config neu
geladen. `hyprctl reload` stellt jederzeit die alte Rice wieder her.

## Wallpaper & Farben

```bash
rice-wall                  # Bild mit rofi wählen
rice-wall bild.jpg         # direkt setzen
rice-wall --random         # zufällig
rice-wall --wallhaven 猫   # zufälliges Wallhaven-Bild (SFW) laden
rice-wall --favorite       # aktuelles Bild als Favorit merken
```

Favoriten liegen in `~/.local/state/burner-rice/favorites` und stehen im Picker
oben.

matugen erzeugt aus dem Bild die passende Palette für Hyprland, waybar, kitty,
rofi, hyprlock und GTK. Alles landet direkt in `config/…` der installierten
Rice; für GTK wird `~/.config/gtk-3.0/burner-colors.css` (und GTK 4) geschrieben
und per Import-Zeile eingebunden – `rice-switch main` entfernt beides wieder.
Wallpaper-Quellen: `wallpapers/`, `~/Pictures/wallpapers`,
`~/Pictures/Wallpapers/Wallhaven`.

Das Standard-Wallpaper (`wallpapers/default.jpg`) ist das aus dem Video.

## Wichtigste Keybinds

Belegt wie in der Hyprland-Rice – wo dort die Shell aufgerufen wird, macht hier
rofi/swaync/hyprlock das Gegenstück.

| Taste | Aktion |
| --- | --- |
| `SUPER + Q` / `SUPER + Return` | Terminal (kitty) |
| `SUPER + W` | Browser (zen) |
| `SUPER + P` | Editor (kate) |
| `SUPER + E` | Dateimanager (dolphin) |
| `CTRL + ALT + V` | Audio-Einstellungen |
| `SUPER + B` | Bluetooth-Menü |
| `SUPER + ALT + N` | WLAN-Menü |
| `SUPER + Space` | App-Starter (rofi) |
| `SUPER + A` / `SUPER + N` | Benachrichtigungen / Steuerung |
| `SUPER + I` | Systemmonitor (btop) |
| `SUPER + X` | Power-Menü |
| `SUPER + L` | sperren |
| `SUPER + ALT + L` | Sperre retten (falls hyprlock fehlt) |
| `SUPER + SHIFT + L` | Standby |
| `SUPER + C` | Fenster schließen |
| `SUPER + F` | Vollbild |
| `SUPER + ALT + F` | maximieren |
| `SUPER + ALT + Space` | schwebend an/aus |
| `SUPER + SHIFT + P` | anheften |
| `CTRL + SUPER + \` | zentrieren |
| `SUPER + Pfeile` | Fokus |
| `SUPER + SHIFT + Pfeile` | Fenster verschieben |
| `SUPER + ,` | Fenstergruppe an/aus |
| `SUPER + U` | aus Gruppe lösen |
| `ALT + TAB` / `SHIFT + ALT + TAB` | Fenster wechseln |
| `SUPER + 1…0` | Workspace 1–10 |
| `SUPER + SHIFT + 1…0` | Fenster auf Workspace |
| `SUPER + ALT + 1…5` | Fenster auf Workspace |
| `CTRL + SUPER + ←/→` | Workspace zurück/weiter |
| `SUPER + Mausrad` | Workspace blättern |
| `SUPER + S` | Scratchpad |
| `SUPER + G` | Steam (Special) |
| `SUPER + M` | Spotify (Special) |
| `SUPER + D` | Discord (Special) |
| `CTRL + SHIFT + Escape` | Systemmonitor (Special) |
| `SUPER + ALT + S` | Fenster ins Scratchpad |
| `SUPER + SHIFT + M` | Ton stumm |
| `End` | alle Mikrofone stumm |
| `CTRL + SUPER + Space` | Play/Pause |
| `Print` | Screenshot ganzer Bildschirm |
| `SUPER + SHIFT + S` | Screenshot Bereich |
| `SUPER + SHIFT + ALT + S` | Screenshot + swappy |
| `SUPER + V` | Zwischenablage-Verlauf |
| `SUPER + ALT + V` | aus Zwischenablage löschen |
| `SUPER + SHIFT + C` | Farbpipette |
| `SUPER + SHIFT + W` | zufälliges Wallpaper |
| `SUPER + ALT + W` | Wallhaven-Suche |
| `CTRL + SUPER + SHIFT + T` | Farben neu aus dem Wallpaper |
| `CTRL + ALT + R` | Aufnahme an/aus |
| `SUPER + ALT + R` | Aufnahme mit Ton |
| `SUPER + SHIFT + ALT + R` | Aufnahme eines Bereichs mit Ton |
| `SUPER + Period` | Emoji-Picker |
| `SUPER + K` | Tastenkürzel-Übersicht |
| `SUPER + ALT + M` | nächstes Monitor-Profil |
| `SUPER + SHIFT + R` | Burner-Rice laden |
| `CTRL + SUPER + ALT + R` | waybar neu starten |
| `CTRL + SUPER + SHIFT + R` | zurück zur Hyprland-Rice |
| `SUPER + SHIFT + Q` | Prozess killen |

Nicht belegt (nur in der Haupt-Rice): `SUPER + K` (Tastenkürzel-Übersicht),
`SUPER + Period` (Emoji), `SUPER + Tab` (Workspace-Übersicht),
`SUPER + ALT + D/M` (Widgets, Bildschirm-Profile) und die Aufnahme-Binds.

## Struktur

```
config/
  hypr/        hyprland.lua, colors.lua, rules.lua, keybinds.lua,
               hyprlock.conf, hypridle.conf, scripts/
  waybar/      config.jsonc, style.css, colors.css
  rofi/        config.rasi, colors.rasi
  kitty/       kitty.conf, colors.conf
  swaync/      config.json, style.css, themes/
  matugen/     config + Templates für alle Farbdateien
scripts/       rice-switch, rice-wall, rice-power, rice-kill, rice-waybar,
               rice-bluetooth, rice-wifi, rice-toggle, rice-lockguard, rice-unlock
wallpapers/    default.jpg
```

## Sperrbildschirm & Notentriegelung

`rice-lockguard` (als `burner-lockguard.service`) hält hyprlock am Leben:
stirbt der Locker, wird er neu gestartet – die Session bleibt dabei gesperrt.

**Es wird nie automatisch entsperrt.** Startet hyprlock dauerhaft nicht, bleibt
der Hinweisschirm stehen (Backoff bis 30 s zwischen Versuchen, einmalige
Warnung). Bewusst ohne `clear_crashed_lockscreen()`, damit ja keine Lücke
entsteht.

Wirklich hinein kommt man nur so:

1. `Ctrl + Alt + F3` (TTY)
2. mit Benutzer + Passwort anmelden
3. `rice-unlock`

Der Passwortschritt ist damit erzwungen – ohne Anmeldung bleibt die Session zu.

## Anpassen

* Farben nach Geschmack: `MATUGEN_PREFER=lightness|saturation|darkness|value|…`
  vor `rice-wall` setzen.
* Andere Geräte/Monitore: `hl.monitor` in `config/hypr/hyprland.lua`.
* Keybinds: `config/hypr/keybinds.lua` – `bind()` räumt die alte Belegung
  derselben Tastenkombination automatisch weg.
* Idle-Zeiten: `config/hypr/hypridle.conf` (Sperre, DPMS, Bildschirmhelligkeit).
* Tray: waybar zeigt nur laufende Tray-Apps. Netzwerk und Bluetooth haben
  eigene rofi-Menüs (`SUPER + ALT + N`, `SUPER + B`); für zusätzliche
  Tray-Symbole `network-manager-applet` bzw. `blueman` installieren und im
  Burner-Modus starten (`nm-applet &`, `blueman-applet &`).

## Herkunft

Idee/Stil: [binnewbs/arch-hyprland](https://github.com/binnewbs) (Video oben).
Die Farb-Pipeline (matugen), waybar-Pillen und die Uhr im Lockscreen sind
bewusst daran angelehnt; die Hyprland-Config ist eine Neuimplementierung in Lua.
