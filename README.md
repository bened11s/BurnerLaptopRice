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
| **Benachrichtigungen** | swaync |
| **Lockscreen** | hyprlock mit getrennter Stunden-/Minuten-Uhr (Adwaita Sans 112) |
| **Terminal** | kitty, Farben aus dem Wallpaper |
| **Idle** | hypridle unter systemd (`burner-idle`), sperren nach 5 min, DPMS aus nach 8 min |
| **Clipboard** | cliphist + rofi (`SUPER + V`), Verlauf bleibt über Rice-Wechsel hinweg |

## Installation

```bash
./install.sh
```

Kopiert nach `~/.local/share/burner-rice`, legt die Befehle `rice-switch`,
`rice-wall`, `rice-power`, `rice-kill` und `rice-waybar` in `~/.local/bin` ab.
**Es wird nichts in `~/.config` überschrieben.**

Benötigt: `waybar swaync matugen awww rofi kitty hyprlock hypridle grim slurp
wl-clipboard jq curl brightnessctl playerctl pavucontrol` (install.sh prüft das).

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
```

matugen erzeugt aus dem Bild die passende Palette für Hyprland, waybar, kitty,
rofi und hyprlock. Alles landet direkt in `config/…` der installierten Rice.
Wallpaper-Quellen: `wallpapers/`, `~/Pictures/wallpapers`,
`~/Pictures/Wallpapers/Wallhaven`.

Das Standard-Wallpaper (`wallpapers/default.jpg`) ist das aus dem Video.

## Wichtigste Keybinds

| Taste | Aktion |
| --- | --- |
| `SUPER + Return` | kitty |
| `SUPER + SHIFT + Return` | kitty schwebend |
| `SUPER + D` | rofi Launcher |
| `SUPER + Q` | Fenster schließen |
| `SUPER + Space` | schwebend an/aus |
| `SUPER + SHIFT + F` | Vollbild |
| `SUPER + 1…0` | Workspace |
| `SUPER + SHIFT + 1…0` | Fenster auf Workspace |
| `SUPER + W` | Wallpaper wählen |
| `SUPER + L` | sperren |
| `SUPER + Escape` | Power-Menü |
| `SUPER + SHIFT + Q` | Prozess killen |
| `SUPER + SHIFT + R` | Burner-Rice neu laden |
| `SUPER + H` | waybar verstecken |
| `SUPER + C` | Farbpicker |
| `SUPER + V` | Zwischenablage-Verlauf |
| `SUPER + Print` | Screenshot (Bereich) |
| `SUPER + SHIFT + S` | Screenshot + swappy |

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
scripts/       rice-switch, rice-wall, rice-power, rice-kill, rice-waybar
wallpapers/    default.jpg
```

## Anpassen

* Farben nach Geschmack: `MATUGEN_PREFER=lightness|saturation|darkness|value|…`
  vor `rice-wall` setzen.
* Andere Geräte/Monitore: `hl.monitor` in `config/hypr/hyprland.lua`.
* Keybinds: `config/hypr/keybinds.lua` – `bind()` räumt die alte Belegung
  derselben Tastenkombination automatisch weg.

## Herkunft

Idee/Stil: [binnewbs/arch-hyprland](https://github.com/binnewbs) (Video oben).
Die Farb-Pipeline (matugen), waybar-Pillen und die Uhr im Lockscreen sind
bewusst daran angelehnt; die Hyprland-Config ist eine Neuimplementierung in Lua.
