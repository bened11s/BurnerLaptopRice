# Cinder

Minimalistische, wallpaper-getriebene Hyprland-Rice für meinen HP Pavilion

| Sperrbildschirm | Leiste | Einstellungen |
| --- | --- | --- |
| ![Hyprlock](docs/lock.jpg) | ![Waybar](docs/bar.png) | ![Einstellungen](docs/settings.jpg) |

Statt Wayland-Config-Dateien (`.conf`) läuft alles über die **Lua-Config von
Hyprland 0.57+**.

## Was drin ist

| Teil | Beschreibung |
| --- | --- |
| **Hyprland** | `config/hypr/hyprland.lua` + `rules.lua` + `keybinds.lua` |
| **Farben** | komplett aus dem Wallpaper generiert (matugen, Material You / Dark) |
| **Wallpaper** | `awww` (früher swww) mit Fade-Transition |
| **Bar** | waybar, drei Pillen oben, Workspaces als Kanji (pro Monitor eigene Gruppe 1–5), CPU-/GPU-/RAM-Anzeige |
| **Medienplayer** | `rice-player` (`SUPER + ALT + P`): Terminal-Fenster nur für den aktiven MPRIS-Player – Cover als farbiges ASCII-Raster, Titel, Artist, Album, Fortschrittsbalken und Equalizer komplett in Textzeichen; Leertaste Play/Pause, Pfeile spulen, `n`/`p` Titel, `Tab` Player, `q` beenden |
| **System** | CPU- und RAM-Werte von waybar, GPU-Auslastung über `config/waybar/scripts/gpu.sh` (nvidia-smi) |
| **Launcher** | rofi (drun + Fenster + Befehle), 1000 px, Wallpaper im Vorschaufenster |
| **Bluetooth** | rofi-Menü (`SUPER + B`): verbinden, trennen, koppeln, entfernen |
| **WLAN** | rofi-Menü (`SUPER + ALT + N`): verbinden, trennen, Passwort, versteckte Netze |
| **Benachrichtigungen** | mako (leichtgewichtig, ~25 MB) |
| **Lockscreen** | hyprlock mit getrennter Stunden-/Minuten-Uhr (Adwaita Sans 112) |
| **Terminal** | kitty, Farben aus dem Wallpaper; Startbanner im Burner-Modus: klassisches Arch-Logo links, Systeminfos rechts (fastfetch), inklusive Linux-Tagen aus dem Daycounter |
| **Idle** | hypridle unter systemd (`burner-idle`), sperren nach 10 min, DPMS aus nach 15 min |
| **GTK** | GTK-3/4-Apps bekommen die Wallpaper-Farben (Import wird beim Rückwechsel entfernt) |
| **Clipboard** | cliphist + rofi (`SUPER + V`), Verlauf bleibt über Rice-Wechsel hinweg |
| **Aufnahme** | gpu-screen-recorder: ganze Fläche oder Bereich mit slurp, Ton optional (`SUPER + ALT + R`) |
| **Screenshots** | Overlay (Quickshell) mit eingefrorenem Bild: Bereich ziehen, Fenster anklicken oder Monitor; `C` kopieren, `S` speichern, `E` swappy, `T` Text (OCR), `Q` QR-Code, `R` aufnehmen; `Print` nimmt den fokussierten Monitor auf (`~/Bilder/Screenshots`) |
| **Emoji** | Picker aus der Unicode-Datenbank (`SUPER + Period`), Auswahl in der Zwischenablage |
| **Tastenkürzel** | durchsuchbare Übersicht der aktiven Binds (`SUPER + K`) |
| **Monitore** | Anordnung im Fenster ändern (Monitore per Drag & Drop verschieben, Drehung, Skalierung, Ein/Aus – wirkt sofort), Profile speichern/wechseln (`SUPER + ALT + M`), Schutz vor Abschalten des aktiven Monitors |
| **Einstellungen** | GTK-Fenster (`SUPER + SHIFT + G`): Seitenleiste mit Suche, Karten mit Schaltern und Reglern – Aussehen (Wallpaper-Bibliothek, Theme, Konto), Leisten-Layout (Pillen, Dynamic Island, Notch, Leiste, Minimal), Darstellung (Presets, Rundung, Deckkraft, Schrift), Leiste (Module, Feinheiten), Quick Settings (Schalter, Helligkeit, Lautstärke, Nacht-Temperatur), Benachrichtigungen, Audio, Netzwerk, Bluetooth, Akku, Energie, Fenster, Workspaces, Maus & Touchpad, Tastatur & Tastenkürzel, Autostart, Sperre & Standby, Monitore, Backup & Restore, Systeminfo, Sprache, Plugins, Über, System, Sitzung |
| **Darstellung** | Rundung, Deckkraft, Schriftgröße/-stärke, Oberflächen-Stile (Klar, Liquid Glass, Aurora, Neon, Flach) und Presets (Klar, Glas, Aurora, Neon, Flach, Kompakt) – `rice-appearance`, schreibt `waybar/style.css` aus `style.css.in` plus Stil- und Layout-Overlay |
| **Leiste** | Module einzeln an/aus (CPU/GPU/RAM, Medien, Tray, Glocke, 12-h-Uhr) und Feinheiten (Höhe, Abstand oben, Seitenabstand, Modulabstand) – `rice-bar`, Zustand in `$STATE/bar.json` |
| **Leisten-Layout** | Fünf Formen: Pillen, Dynamic Island, Notch, Leiste, Minimal – `rice-bar set layout <name>`, Overlay `config/waybar/layout-<name>.css.in`; kombinierbar mit allen Oberflächen-Stilen und Feinheiten |
| **Wächter** | `burner-monitor-guard` prüft alle 20 s, ob jeder Bildschirm noch ein Bild liefert, und baut eingefrorene Outputs automatisch neu auf |
| **Selbsttest** | `rice-doctor` prüft Abhängigkeiten, Config, Dienste, Bildschirme, Wallpaper und Befehle; `--fix` repariert, was es reparieren kann (Dienste, eingefrorene Bildschirme, Wallpaper, Verlinkung) |
| **Funktionstest** | `rice-smoke` testet die Werkzeuge einmal echt durch (Tastenkürzel, Emoji, Darstellung/Presets, Leiste/Geometrie, Medienplayer, Nacht-/Gaming-Modus im Trockentest, Energieprofil, Monitorprofile, Wallpaper, Sicherung, Update, kurze Testaufnahme); `--quick` lässt Aufnahme und Update aus |
| **Update** | `rice-update` sichert vorher automatisch, holt Änderungen aus dem Repo, installiert sie, lädt die Rice neu und prüft sie; `--check` fragt nur nach |
| **Energie** | Automatisch per `rice-power-auto` (Dienst `burner-power-auto`): **Netz → Auslastung** (`performance`), **Akku → Stromsparen** (`power-saver`, CPU-Boost aus). Das Profil-Symbol in der Leiste (`rice-power-profile`) erscheint nur im Akkubetrieb. Wo `power-profiles-daemon` kein Performance anbietet, regelt der Fallback CPU-Governor und Boost direkt; Controller-/Funk-Akkus werden dabei nicht als Laptop-Akku gewertet |
| **Bildschirme** | `rice-display-auto` schaltet das Laptop-Panel aus, sobald ein externer Monitor (Dock, HDMI, DP, DVI) verbunden ist, und sofort wieder an, wenn keiner mehr da ist |
| **Sicherung** | `rice-backup` archiviert Config, Skripte und Einstellungen nach `~/.local/state/burner-rice/backups/`; `--restore latest` spielt sie zurück und installiert neu |

## Installation

```bash
./install.sh
```

Kopiert nach `~/.local/share/burner-rice`, legt die Befehle `rice-switch`,
`rice-wall`, `rice-theme`, `rice-power`, `rice-kill`, `rice-waybar`, `rice-settings`,
`rice-appearance`, `rice-bar`, `rice-player`, `rice-wallhaven`, `rice-night`,
`rice-game`, `rice-doctor`, `rice-smoke`, `rice-update`, `rice-backup`,
`rice-monitors`, `rice-bluetooth`, `rice-wifi` u. a. in `~/.local/bin` ab.
**Es wird nichts in `~/.config` überschrieben.**

Benötigt: `waybar mako matugen awww rofi kitty hyprlock hypridle grim slurp
wl-clipboard jq curl brightnessctl playerctl pavucontrol bluez-utils
networkmanager quickshell`
(install.sh prüft das). Für OCR und QR-Codes im Screenshot-Overlay zusätzlich
`tesseract` (mit `tesseract-data-deu`/`-eng`) und `zbar`.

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

Beim Wechsel werden Shell/waybar/mako/hypridle getauscht und die Config neu
geladen. `hyprctl reload` stellt jederzeit die alte Rice wieder her.

## Aktualisieren

```bash
rice-update --check     # nur nachsehen, ob es etwas Neues gibt
rice-update             # holen, installieren, neu laden, Selbsttest
rice-update --force     # wie oben, aber lokale Änderungen vorher wegräumen
```

Das Update läuft nur aus dem Git-Checkout (`~/projects/Cinder`); die
installierte Kopie unter `~/.local/share/burner-rice` wird dabei überschrieben.
Im Einstellungsfenster findest du beides unter *System → Nach Updates suchen /
Update installieren*.

## Wallpaper & Farben

```bash
rice-wall                  # Bild mit rofi wählen
rice-wall bild.jpg         # direkt setzen
rice-wall --random         # zufällig
rice-wall --wallhaven 猫   # zufälliges Wallhaven-Bild (SFW) laden
rice-wallhaven             # Wallhaven-Suche mit Kacheln, Desktop-Vorschau, Download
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

### Themes (Wallpaper-gebunden und fertige Schemata)

Wie in der Hyprland-Rice gibt es zwei Arten von Farbschemata:

- **Dynamisch (Wallpaper):** `rice-theme` steuert Modus (Auto/Hell/Dunkel) und
  Material-You-Stil und erzeugt die Palette mit matugen aus der dominanten
  Farbe des Wallpapers neu – Hintergrund und Akzente passen zum Gesamtbild.
  Ein Stil-Pin pro Wallpaper steht in `~/.local/state/burner-rice/variants.json`
  und gewinnt über den globalen Stil.
- **Fertige Schemata:** 30 komplette Paletten aus der Hyprland-Rice-Sammlung
  (catppuccin, dracula, everforest, gruvbox, nord, rosepine, tokyonight,
  synthwave, solarized, onedark, everblush, island, darkgreen, oldworld,
  shadotheme u. a.), inklusive heller Varianten wie catppuccin latte,
  rosepine dawn, everforest light, gruvbox light, island light und
  darkgreen. Bei einem festen Schema bleibt die Palette beim Wallpaperwechsel
  unverändert; die Farbdateien werden direkt aus der Schema-Datei gerendert.

Im Einstellungsfenster unter *Aussehen → Theme* und im rofi-Menü unter *Theme*
gibt es Suchfeld, klickbare Palettenkarten mit Swatches (☀ hell / ☾ dunkel),
Stil-Chips für das dynamische Theme und einen Zufalls-Button. Die Wallhaven-Suche
zeigt unten eine Live-Palette und die Stil-Chips für den ausgewählten Treffer
(bei festem Schema ausgegraut).

```bash
rice-theme status                    # aktuelles Schema, Modus, Stil, Pin und aufgelöster Wert
rice-theme schemes                   # alle fertigen Schemata als JSON (mit Vorschaufarben)
rice-theme set-scheme catppuccin latte light  # fertiges Schema aktivieren
rice-theme set-scheme dynamic        # zurück zum dynamischen Wallpaper-Theme (Auto)
rice-theme set-mode auto|dark|light  # Hell/Dunkel/Auto (dynamisch)
rice-theme set-variant <stil>        # globaler Stil (dynamisch), z. B. vibrant
rice-theme set-wall-variant <stil> [bild]  # nur für dieses Wallpaper (auto löscht)
rice-theme random                    # zufälliges Farbschema (inkl. dynamisch)
rice-theme reset                     # dynamisch, Auto/Auto
rice-theme preview <bild> [stil] [modus]   # Vorschau-Palette als JSON
```

Stile (Anzeigename mit unverändertem Schlüssel für `rice-theme`):
**Automatisch** (`auto`), **Sanfte Töne** (`tonalspot`), **Lebendig** (`vibrant`),
**Ausdrucksstark** (`expressive`), **Naturgetreu** (`fidelity`), **Fruchtig** (`fruitsalad`),
**Schwarz-Weiß** (`monochrome`), **Neutral** (`neutral`), **Regenbogen** (`rainbow`),
**Bildbasiert** (`content`). `auto` überlässt Modus und Stil matugens Smart-Modus
(`scheme-smart`); ein Pin pro Wallpaper steht in `~/.local/state/burner-rice/variants.json`
und gewinnt über den globalen Stil.

Unter **Aussehen → Oberflächen-Stile** wählt man das Aussehen von Leiste und
Einstellungsfenster (`rice-appearance set style <stil>`, ältere Aufrufe mit
`set glass on|off` funktionieren weiter):

| Stil | Schlüssel | Wirkung |
| --- | --- | --- |
| **Klar** | `standard` | Mattes Material-You mit klaren Kanten und weichem Licht von oben |
| **Liquid Glass** | `glass` | Gerauchtes Glas mit feiner Lichtkante, kühler Transluzenz und einem Hauch Primärton |
| **Aurora** | `aurora` | Weiche, mehrstufige Farbwäsche aus der Wallpaper-Palette (Primär, Sekundär, Tertiär) |
| **Neon** | `neon` | Tiefes Obsidian-Schwarz mit präziser Leuchtkante und engem Akzentschein |
| **Flach** | `flat` | Deckend, streng monochrom, ohne Schatten und Verläufe; aktive Workspaces invertiert |

![Oberflächen-Stile](docs/oberflaechen.png)

Unter **Darstellung → Presets** (oder `rice-appearance preset <name>`) setzt
ein Klick den passenden Stil mit Rundung, Deckkraft und Schrift zusammen:

| Preset | Schlüssel | Werte |
| --- | --- | --- |
| **Klar** | `klar` | Standard, Rundung 20, Deckkraft 0,88, Schrift 96 % / 500 |
| **Glas** | `glas` | Liquid Glass, Rundung 24, Deckkraft 0,62 |
| **Aurora** | `aurora` | Aurora, Rundung 22, Deckkraft 0,82 |
| **Neon** | `neon` | Neon, Rundung 12, Deckkraft 0,88 |
| **Flach** | `flach` | Flach, Rundung 8, Deckkraft 1,0 |
| **Kompakt** | `kompakt` | Klar, Rundung 12, Deckkraft 0,94, Schrift 92 % |

```bash
rice-appearance presets          # Presets als JSON (Key, Label, Werte)
rice-appearance preset glas      # Stil + Maße in einem Schritt
```

![Darstellung](docs/darstellung.jpg)

Auch die Wallhaven-Suche zeigt unten eine Live-Palette und die Stil-Chips für
den ausgewählten Treffer.

### Leisten-Layouts

Unter **Leisten-Layout** (oder mit `rice-bar set layout <name>`) wählt man die
Form der Waybar. Das Layout steht in `$STATE/bar.json`; `rice-bar` schreibt die
Modullisten und Maße in `config/waybar/config.jsonc`, `rice-appearance` hängt
das passende Overlay (`config/waybar/layout-<name>.css.in`) an `style.css` und
Waybar startet neu. Die Oberflächen-Stile (Klar, Glas, Aurora, Neon, Flach)
bleiben dabei kombinierbar.

| Layout | Schlüssel | Aussehen |
| --- | --- | --- |
| **Pillen** | `pillen` | Standard: drei schwebende Karten – System links, Workspaces/Uhr mittig, Medien/Status rechts |
| **Dynamic Island** | `insel` | Schwarze, schwebende Kapsel in der Mitte; seitliche Pillen bleiben erhalten |
| **Notch** | `notch` | Oben angedockte dunkle Kerbe mittig (abgerundete Unterkanten); Workspaces, Uhr und Akku, sonst keine Pillen |
| **Leiste** | `leiste` | Durchgehendes klassisches Panel über die volle Breite: Workspaces/System links, Uhr mittig, Status/Medien rechts |
| **Minimal** | `minimal` | Nur eine kleine dunkle Kapsel mit Workspaces und Uhr |

![Leisten-Layouts](docs/layouts.png)

`rice-bar set layout pillen|insel|notch|leiste|minimal` (Aliase wie `island`,
`bar`, `mini` werden akzeptiert) und `rice-bar reset` stellen das Standard-Layout
wieder her. In den Einstellungen gibt es die Vorschau-Karten unter
**Leisten-Layout**, im Rofi-Menü unter **Leiste → Leisten-Layout**.

Die Maße der Leiste lassen sich unabhängig vom Layout justieren:

```bash
rice-bar set height auto|24-64       # Leistenhöhe in Pixeln
rice-bar set margin_top auto|0-24    # Abstand zum oberen Bildschirmrand
rice-bar set margin_side auto|0-48   # Abstand links und rechts
rice-bar set spacing auto|0-20       # Abstand zwischen Modulen
rice-bar geometry                    # effektive Maße + Auto-Flags als JSON
rice-bar reset-geometry              # zurück auf die Layout-Standardwerte
```

`auto` (bzw. `0` bei `height`, `-1` in `bar.json`) überlässt den Wert wieder
dem Layout. Im Einstellungsfenster sitzen die Regler unter **Leiste →
Feinheiten**, im Rofi-Menü unter **Leiste → Feinheiten**.

![Leiste](docs/leiste.jpg)

Das Standard-Wallpaper (`wallpapers/default.jpg`) ist das aus dem Video.

## Medienplayer in Textzeichen

`rice-player` ist eine eigene Terminal-App (`SUPER + ALT + P`, Fensterklasse
`rice-player`) und zeigt nur den aktiven MPRIS-Player – ohne Bilder, nur aus
Zeichen:

![Medienplayer](docs/player.png)

- **Cover** als farbiges ASCII-Raster (aus dem Coverbild bzw. einer
  prozeduralen Schallplatte, wenn kein Cover da ist)
- **Titel, Künstler, Album** und Player-Name
- **Fortschritt** als Blockleiste mit Achtelzeichen, Zeiten und Prozent;
  bei Titeln ohne Länge (Streams/Video) als bewegter Balken
- **Status + Equalizer** animiert in Textzeichen

```bash
rice-player                 # Live-Ansicht (Terminal)
rice-player --once          # ein Bild als Text ausgeben
rice-player --demo          # Demo-Titel ohne Player
rice-player --player spotify  # bestimmten MPRIS-Player fest wählen
```

Tasten: `Leertaste` Play/Pause, `←`/`→` ±5 s, `n`/`p` Titel, `Tab` Player
wechseln, `r` neu laden, `q`/`Esc` beenden. Cover werden unter
`~/.cache/burner-rice/player/cover/` zwischengespeichert; Farben kommen aus
`config/kitty/colors.conf` (Theme/Matugen).

## Schnellregler

Unter **Quick Settings** bündelt das Einstellungsfenster die häufigsten
Schalter (WLAN, Bluetooth, Nicht stören, Ton, Nachtmodus, Gaming-Modus),
Regler für **Helligkeit** und **Lautstärke** sowie die Nachtmodus-Temperatur.
Die Regler zeigen den aktuellen Prozentwert und wirken sofort; die Audio-Seite
liest Ausgabe- und Mikrofonpegel jetzt ebenfalls korrekt aus PipeWire/Pulse.

![Quick Settings](docs/quick.jpg)

## Wenn etwas klemmt

```bash
rice-doctor            # Selbsttest: Abhängigkeiten, Config, Dienste, Bildschirme
rice-monitors rearm    # ein Bildschirm steht, liefert aber kein Bild
rice-monitors auto     # Anordnung ist verrutscht (Fenster außerhalb des Bildes)
rice-switch --reload   # Config neu laden, ohne umzuschalten
```

Der Wächter `burner-monitor-guard` (systemd-User-Unit, startet mit der Rice)
prüft alle 20 Sekunden, ob jeder aktive Bildschirm noch Bilder liefert. Bleibt
ein Output zweimal stumm, baut er ihn automatisch neu auf; sind die
Koordinaten negativ (verrutschte Anordnung), legt er alle Bildschirme wieder
ab 0,0 nebeneinander. Das deckt den Fall ab, dass ein Monitor „an" ist, aber
nur noch ein Standbild zeigt.

Denselben Selbsttest gibt es im Einstellungsfenster unter **System →
Selbsttest**; der Funktionstest der Werkzeuge (`rice-smoke`) liegt direkt
darüber unter **System → Funktionstest**.

## Wichtigste Keybinds

Belegt wie in der Hyprland-Rice – wo dort die Shell aufgerufen wird, macht hier
rofi/mako/hyprlock das Gegenstück.

| Taste | Aktion |
| --- | --- |
| `SUPER + Q` / `SUPER + Return` | Terminal (kitty) |
| `SUPER + W` | Browser (zen) |
| `SUPER + P` | Editor (kate) |
| `SUPER + E` | Dateimanager (nemo) |
| `CTRL + ALT + V` | Audio-Einstellungen |
| `SUPER + B` | Bluetooth-Menü |
| `SUPER + ALT + N` | WLAN-Menü |
| `SUPER + Space` | App-Starter (rofi) |
| `SUPER + A` / `SUPER + N` | Nicht stören / alle Benachrichtigungen weg |
| `SUPER + I` | Systemmonitor (btop) |
| `SUPER + X` | Power-Menü |
| `SUPER + SHIFT + G` | Einstellungen öffnen (Fenster, `rice-settings-gui`) |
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
| `SUPER + 1…5` | Workspace 1–5 des fokussierten Monitors (eigene Gruppe pro Monitor) |
| `SUPER + SHIFT + 1…5` | Fenster auf lokalen Workspace 1–5 |
| `SUPER + ALT + 1…5` | Fenster auf lokalen Workspace 1–5 |
| `CTRL + SUPER + ←/→` | Workspace zurück/weiter |
| `SUPER + Mausrad` | Workspace blättern |
| `SUPER + S` | Scratchpad |
| `SUPER + G` | Steam (Special) |
| `SUPER + M` | Spotify (Special) |
| `SUPER + ALT + P` | Medienplayer in Textzeichen (`rice-player`) |
| `SUPER + D` | Discord (Special) |
| `CTRL + SHIFT + Escape` | Systemmonitor (Special) |
| `SUPER + ALT + S` | Fenster ins Scratchpad |
| `SUPER + SHIFT + M` | Ton stumm |
| `End` | alle Mikrofone stumm |
| `CTRL + SUPER + Space` | Play/Pause |
| `Print` | Screenshot des fokussierten Monitors (Zwischenablage + `~/Bilder/Screenshots`) |
| `SUPER + SHIFT + S` | Screenshot-Overlay: Bereich/Fenster wählen, dann `C` kopieren, `S` speichern, `E` bearbeiten, `T` Text, `Q` QR, `R` aufnehmen |
| `SUPER + SHIFT + ALT + S` | Screenshot-Overlay, `Enter` bearbeitet direkt in swappy |
| `SUPER + V` | Zwischenablage-Verlauf |
| `SUPER + ALT + V` | aus Zwischenablage löschen |
| `SUPER + SHIFT + C` | Farbpipette |
| `SUPER + SHIFT + W` | zufälliges Wallpaper |
| `SUPER + ALT + W` | Wallhaven-Suche (`rice-wallhaven`): Vorschau, Doppelklick/Enter lädt + setzt, Rechtsklick/Shift+Enter lädt nur, Esc schließt |
| `CTRL + SUPER + SHIFT + T` | zufälliges Farbschema (`rice-theme random`) |
| `CTRL + SUPER + N` | Nachtmodus umschalten (`rice-night toggle`) |
| `CTRL + SUPER + G` | Gaming-Modus umschalten (`rice-game toggle`) |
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

In der Burner-Rice absichtlich nicht belegt: `SUPER + Tab` (Workspace-Übersicht),
`SUPER + ALT + D` (Widgets) – die gehören zur Quickshell-Shell der Haupt-Rice.

## Struktur

```
config/
  hypr/        hyprland.lua, colors.lua, rules.lua, keybinds.lua,
               hyprlock.conf, hypridle.conf, scripts/
  waybar/      config.jsonc, style.css, colors.css
  rofi/        config.rasi, colors.rasi
  kitty/       kitty.conf, colors.conf
  fish/        cinder.fish – Arch-Begruessung im Burner-Modus (fish_greeting)
  fastfetch/   config.jsonc – Arch-Logo + Systeminfos (aus matugen)
  mako/        config (Farben kommen aus colors.conf)
  matugen/     config + Templates für alle Farbdateien
  themes/      schemes/<name>/<flavour>/<mode>.txt – fertige Farbschemata (Hyprland-Rice)
scripts/       rice-switch, rice-wall, rice-theme(+render.py), rice-wallhaven(+wallhaven.py), rice-player, rice-settings(-gui), rice-appearance, rice-bar,
               rice-power, rice-kill, rice-doctor, rice-smoke, rice-update,
               rice-backup, rice-power-profile, rice-power-auto,
               rice-waybar, rice-bluetooth, rice-wifi, rice-toggle, rice-record,
               rice-emoji, rice-keybinds, rice-monitors, rice-monitor-guard,
               rice-display-auto, rice-lockguard, rice-unlock, rice-night, rice-game
wallpapers/    default.jpg
VERSION        Version der Rice (auch im Fenstertitel und im Selbsttest)
CHANGELOG.md   Änderungen je Version
LICENSE        MIT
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
`rice-unlock` lädt danach den Renderer neu und legt das Wallpaper auf jedem
aktiven Bildschirm ab, damit keine Platzhalter auf einzelnen Monitoren hängen
bleiben.

## Anpassen

* Farbquelle nach Geschmack: Standard ist die dominante Bildfarbe
  (`MATUGEN_SOURCE_INDEX=0`, `1`–`4` = weitere Kandidaten). Mit
  `MATUGEN_PREFER=lightness|saturation|darkness|value|…` lässt sich stattdessen
  matugens Auswahlpräferenz erzwingen; vor `rice-wall` setzen.
* Andere Geräte/Monitore: `hl.monitor` in `config/hypr/hyprland.lua`.
* Keybinds: `config/hypr/keybinds.lua` – `bind()` räumt die alte Belegung
  derselben Tastenkombination automatisch weg.
* Idle-Zeiten: `config/hypr/hypridle.conf` (Sperre, DPMS, Bildschirmhelligkeit).
* Tray: leer, bis du selbst eine Tray-App startest (`nm-applet --indicator &`).
  Stand bewusst nicht im Autostart, weil jedes Symbol 25–55 MB kostet.
  Bluetooth hat sein eigenes rofi-Menü
  (`SUPER + B`) – `blueman-applet` wird bewusst nicht gestartet, damit kein
  zweites BT-Symbol im Tray steht. WLAN ebenfalls per Menü (`SUPER + ALT + N`).
