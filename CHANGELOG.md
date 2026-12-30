# Änderungen

## v1.9.0

- **Schnellregler in den Quick Settings**: Helligkeit (`brightnessctl`) und
  Lautstärke (`pactl`) lassen sich im Einstellungsfenster jetzt direkt mit
  Reglern einstellen; beide zeigen den aktuellen Prozentwert und speichern
  entprellt, damit beim Ziehen nicht pro Pixel ein Prozess gestartet wird.
- **Audio-Seite korrigiert**: Die Regler für Ausgabe- und Mikrofonlautstärke
  starteten bisher immer bei 80 %, unabhängig vom tatsächlichen Pegel. Sie
  lesen jetzt den aktuellen Pegel (`pactl get-sink-volume` bzw.
  `get-source-volume`), zeigen ihn an und begrenzen auf 0–100 %.
- **Darstellung**: Änderungen an Rundung, Deckkraft, Schriftgröße und
  Schriftstärke aktualisieren auch das Einstellungsfenster selbst (Rundung
  wirkt sofort auf die Oberfläche, nicht erst nach erneutem Öffnen).
- **Ruhezeiten**: Die System-Seite zeigt die tatsächlich aktive
  `idle.conf` aus dem State-Ordner an (statt immer der Repo-Vorlage), und
  „Idle-Konfiguration bearbeiten“ öffnet genau diese Datei, wenn eigene
  Zeiten gespeichert sind.
- **Idle-Dimmen korrigiert**: `hypridle.conf` und die vom Einstellungsfenster
  erzeugte `idle.conf` nutzten `brightnessctl -s set 10` – das ist der rohe
  Wert 10 von z. B. 65535 (praktisch schwarz), nicht 10 %. Jetzt steht dort
  `set 10%`; `rice-doctor` prüft beide Idle-Dateien auf diese Falle.
- **Kleinkram**: Veralteter Pfadhinweis in `rice-update --help` korrigiert
  (`~/projects/Cinder`).

## v1.8.0

- **Leisten-Feinheiten** (`rice-bar`): Höhe, Abstand oben, Seitenabstand und
  Modulabstand lassen sich jetzt unabhängig vom Layout einstellen
  (`bar.json`: `height`, `margin_top`, `margin_side`, `spacing`; `auto`
  überlässt den Wert weiter dem gewählten Layout). Neues `rice-bar geometry`
  liefert die effektiven Maße als JSON, `rice-bar reset-geometry` stellt die
  Layout-Standardwerte wieder her. Im Einstellungsfenster unter **Leiste →
  Feinheiten** mit Reglern, im Rofi-Menü unter **Leiste → Feinheiten** und in
  der Doku beschrieben.
- **Darstellungs-Presets** (`rice-appearance preset <name>`): Klar, Glas,
  Aurora, Neon, Flach und Kompakt setzen Oberflächenstil, Rundung, Deckkraft,
  Schriftgröße und Schriftstärke in einem Schritt (Schriftfamilie bleibt
  erhalten). `rice-appearance presets` listet sie als JSON; Auswahl im
  Einstellungsfenster unter **Darstellung** und im Rofi-Menü unter
  **Darstellung → Darstellungs-Presets**.
- **Quick Settings**: Nachtmodus-Temperatur (3500/4000/4500/5000 K) direkt
  wählbar; die Auswahl schaltet den Nachtmodus ein. Außerdem zeigen die
  Regler unter **Darstellung** und **Leiste** jetzt live ihren Wert und
  entprellt gespeichert, statt bei jedem Pixel einen Befehl zu starten.
- **Fixes**: `rice-game` ist jetzt idempotent – ein wiederholtes `on`/`off`
  überschreibt den gespeicherten Vorzustand nicht mehr und `off` im
  ausgeschalteten Zustand setzt kein Energieprofil; `start_auto` startet die
  Energie-Automatik nicht doppelt. `rice-night` respektiert `XDG_STATE_HOME`,
  prüft Temperaturen auch bei `on` und liefert klare Fehlermeldungen.
  `rice-appearance` validiert die Wertebereiche für Deckkraft, Schriftgröße
  und Schriftstärke strenger.
- **Selbsttests**: `rice-smoke --quick` prüft jetzt zusätzlich
  Darstellungs-Presets, Leisten-Geometrie, die Demo-Ausgabe des Medienplayers
  sowie Nacht- und Gaming-Modus im Trockentest mit temporärem State;
  `rice-doctor` prüft, dass `hypridle.conf` und eine eigene `idle.conf` die
  Lua-DPMS-Befehle nutzen und die Einstellungen `hl.config` per `hyprctl eval`
  anwenden.

## v1.7.0

- **Hyprland-0.57-Lua-Fixes**: Das Einstellungsfenster setzt Runtime-Optionen
  jetzt per `hyprctl eval 'hl.config({...})'` statt über das unter Lua
  entfernte `hyprctl keyword` (Fenster, Arbeitsbereiche, Maus & Touchpad,
  Tastatur, Sprache); Änderungen warten auf ihren Abschluss, damit schnelle
  Klicks nicht überholt werden. `hypridle` (Repo und von den Einstellungen
  erzeugte `idle.conf`) nutzt `hl.dsp.dpms`, `rice-power` meldet sich mit
  `hl.dsp.exit` ab – damit funktionieren DPMS und Abmelden wieder.
- **Einstellungsfenster (UX/Barrierefreiheit)**: sichtbare Fokus-Ringe auf allen
  interaktiven Elementen (Buttons, Schalter, Auswahlfelder, Suchfeld,
  Navigationsliste) für die Tastaturbedienung; kleine Beschriftungen
  (Abschnittstitel, Untertitel, Monitor-Kacheln) vergrößert und auf
  `on_surface_variant` statt `outline` umgestellt für besseren Kontrast;
  Chip-Auswahlflächen etwas größer für leichtere Bedienung.

- **Gaming-Modus** (`rice-game`): ein Schalter, der fürs Spielen das Energieprofil
  auf `performance` hebt, Benachrichtigungen stumm schaltet (do-not-disturb) und
  dabei die Energie-Automatik pausiert, damit das Profil hält. Beim Ausschalten
  werden Profil/DND wiederhergestellt und die Automatik neu gestartet. Schalter in
  der Waybar (`custom/game`), Tastenkürzel `CTRL + SUPER + G`, Eintrag im rofi-Menü
  und ein Schalter im GTK-Fenster. Zustand in `$STATE/game.json`.

- **Nachtmodus (Blaulichtfilter)** über `hyprsunset` (`rice-night`): Farbtemperatur
  absenken, um abends die Augen zu schonen. Schalter in der Waybar (`custom/night`,
  Rechtsklick öffnet die Temperatur-Auswahl), Tastenkürzel `CTRL + SUPER + N`,
  Einträge im rofi-Menü (`rice-settings`) und ein Schalter im GTK-Fenster
  (`rice-settings-gui` → Quick Settings). Temperaturvoreinstellungen 3500/4000/4500/5000 K,
  Zustand in `$STATE/night.json`; beim Ausschalten setzt Hyprland das Gamma automatisch zurück.

- **Oberflächen-Stile überarbeitet** (`rice-appearance set style <stil>`): alle
  fünf Waybar-Oberflächen neu gestaltet, mit Blick auf schwebende Glas-Pillen,
  präzise Leuchtkanten, monochrome Flächen und weiche Wallpaper-Verläufe aus
  aktuellen r/hyprland-Rices. **Klar** (`standard`): mattes Material-You mit
  klarer Kante, weichem Licht von oben und einem dezenten Wurf. **Liquid
  Glass** (`glass`): gerauchtes Glas mit schmaler Lichtkante, kühler
  Transluzenz und Primärton-Schimmer statt grellem Weiß. **Aurora**
  (`aurora`): mehrstufige Primär-/Sekundär-/Tertiär-Farbwäsche diagonal über
  die Karten, gehalten durch Surface-Mischungen. **Neon** (`neon`): tiefes
  Obsidian-Schwarz mit einer präzisen Akzentkante und engem Schein statt
  breitem Farbnebel. **Flach** (`flat`): deckend und streng monochrom ohne
  Schatten/Verläufe, aktive Workspaces als invertierter Block. Alle
  Oberflächen decken Tooltip, Hover, aktive/urgent-Workspaces, Coverbild,
  Medien-/Statusmodule sowie Warn- und Fehlerzustände ab; die
  Leisten-Layout-Overlays bleiben kombinierbar.
- **Leisten-Layouts** (`rice-bar set layout <name>`, Zustand in
  `$STATE/bar.json`): fünf Formen für die Waybar – **Pillen** (Standard, drei
  schwebende Karten), **Dynamic Island** (`insel`, schwarze Kapsel in der Mitte
  mit schwebenden Seitenpillen), **Notch** (`notch`, oben angedockte dunkle
  Kerbe mit abgerundeten Unterkanten), **Leiste** (`leiste`, durchgehendes
  Panel über die volle Breite mit Workspaces/System links, Uhr mittig und
  Status/Medien rechts) und **Minimal** (`minimal`, nur eine kleine dunkle
  Kapsel mit Workspaces und Uhr). `rice-bar` schreibt Modullisten, Höhe,
  Abstände und Ränder in `config/waybar/config.jsonc` und startet Waybar bei
  Layoutwechsel neu; `rice-appearance` hängt das passende Overlay
  `config/waybar/layout-<name>.css.in` nach dem Oberflächen-Stil an
  `style.css` (alle Stile kombinierbar). Einstellungsfenster: neue Seite
  **Leisten-Layout** mit gezeichneten Vorschau-Karten; Rofi-Menü: **Leiste →
  Leisten-Layout**; `rice-bar get`/`set`/`reset` und `rice-smoke` bleiben
  kompatibel.
- **Medienplayer in Textzeichen** (`rice-player`, `SUPER + ALT + P`): eigenes
  Terminal-Fenster nur für den aktiven MPRIS-Player – Cover als farbiges
  ASCII-Raster (mit prozeduraler Schallplatte als Fallback), Titel, Künstler,
  Album, Fortschrittsleiste mit Achtelzeichen, Zeiten/Prozent und animierter
  Equalizer. Steuerung per Tastatur (Play/Pause, Spulen, Titel, Player-
  Wechsel, Neu laden); Cover-Cache unter `~/.cache/burner-rice/player/cover`.
  Dazu Keybind, Fensterregel, `install.sh`-Symlink und `rice-doctor`-Linkprüfung.

## v1.6.0

- **Energie-Automatik** (`rice-power-auto`, Dienst `burner-power-auto`): Am Netz
  gilt automatisch `performance` (CPU-Governor `performance`, Boost an), im
  Akkubetrieb `power-saver` (Governor `powersave`, Boost aus). Der Wächter
  startet mit der Rice über `rice-switch`, prüft alle 2 s und stellt das Profil
  auch wieder her, wenn es manuell oder von PPD geändert wurde.
- **Stromquellen-Erkennung korrigiert**: `rice-power-profile source` liefert
  `ac`/`battery` und richtet sich nach den Mains-Supplies (ACAD); Akkus mit
  `scope=Device` (z. B. DualSense-Controller) zählen nicht mehr als Laptop-Akku.
  Dadurch ist das Profil-Symbol im Netzbetrieb wirklich ausgeblendet.
- Manuelles Klick-Wechseln in Leiste/Einstellungen entfällt (die Automatik
  setzt das passende Profil durch); `rice-settings`-Beschreibung und
  `rice-doctor`/`rice-smoke` entsprechend angepasst.

## v1.5.1

- **Energieprofil**: wird in der Leiste nur noch im Akkubetrieb angezeigt und
  startet standardmäßig mit Auslastung (`performance`).
- Fällt `power-profiles-daemon` auf `placeholder` zurück (kein Performance),
  setzt `rice-power-profile` CPU-Governor (`performance`/`schedutil`/`powersave`)
  und Boost selbst und merkt sich das Profil in `$STATE/power-profile`.
- **Bildschirm-Automation**: Sobald ein externer Monitor angeschlossen ist
  (Dock/HDMI/DP/DVI), geht das interne Laptop-Panel aus; ohne externen Monitor
  sofort wieder an. `hyprland.lua` reagiert auf Monitor-Ereignisse, der neue
  Wächter `burner-display-auto` prüft zusätzlich alle 0,25 s.
- **Deckel**: Standby bei geschlossenem Deckel deaktiviert (logind `ignore`),
  der Laptop bleibt auch ohne externen Monitor wach.

## v1.5.0

- **Anordnung der Monitore im Einstellungsfenster ändern**: Seite *Monitore* zeigt
  jeden Bildschirm mit Auflösung, Position und Nummer; mit ◀ ▶ verschieben,
  Drehung (0°/90°/180°/270°), Skalierung und Ein/Aus-Schalter – jede Änderung
  wird sofort angewendet.
- `rice-monitors set` (eigene Anordnung als JSON von stdin) als Backend;
  `apply`/`set` prüfen jetzt nach dem Anwenden, ob Hyprland die Zielpositionen
  übernommen hat, parken die Outputs bei Bedarf kurz und setzen sie danach
  final (Hyprland lehnt Positionen ab, die im Moment belegt sind) – außerdem
  wird die Anordnung nach dem Neuaufbau (Rotation) erneut gesetzt.
- `rice-monitors auto` rechnet Hochkant-Monitore (transform 1/3) jetzt mit der
  logischen Breite statt der physischen – keine Lücke mehr.
- Profil-Auswahl im Fenster liest die Profile direkt aus `monitor-profiles.json`
  (vorher blieb die Liste leer).

## v1.4.3

- Rofi-Menüs: Eingabefeld und Abstände haben jetzt feste Farben (surface_container_high
  bzw. surface_container). Vorher schien durch das Eingabefeld und zwischen den
  Zeilen der weiße Standardhintergrund von rofi durch – Ursache war `transparent`
  bzw. ein fehlender Hintergrund für `mainbox`.

## v1.4.2

- Kompakte Menüs (rofi) werden jetzt komplett von matugen erzeugt – Farben direkt
  aus dem Wallpaper, ohne `@import`. Fester Hintergrund in der Liste behebt das
  helle/weiße Fenster, das bei manchen Wallpapern unlesbar war.
- Terminal-Begrüßung (fastfetch): Schlüssel bündig ausgerichtet, Titel in der
  Akzentfarbe.

## v1.4.1 – 14.12.2026

- **Klassisches Arch-Terminal**: Im Burner-Modus begrüßt fish mit dem
  klassischen Arch-Logo links und den Systeminfos rechts (fastfetch, Farben
  aus dem Wallpaper via matugen). Die **Linux-Tage** aus dem NOX-Daycounter
  (`NOX_DAYCOUNT_START`, aktuell 215 Tage) stehen mit in der Liste.
- `install.sh` trägt den fish-Hook guarded ein (nur bei Flagdatei
  `~/.local/state/burner-rice/active`), `--uninstall` entfernt ihn wieder.
- `rice-wall` erzeugt zusätzlich `config/fastfetch/config.jsonc`.

## v1.4.0 – 14.12.2026

- **Name: Cinder** – die Rice heißt jetzt Cinder (Projektordner `~/projects/Cinder`,
  Fenstertitel, Doku). Interne Befehle (`rice-*`) und Zustandsordner bleiben
  vorerst gleich.
- **Einheitliches Menü-Theme**: kompakte rofi-Menüs (Power, Beenden, Emoji,
  Tastenkürzel, WLAN, Bluetooth, Einstellungen, Monitore) nutzen jetzt
  `config/rofi/menu.rasi` mit denselben Farben, aber ohne Wallpaper-Bild und
  deutlich schmaler.
- **Netzwerk im Einstellungsfenster**: aktive Verbindung, WLAN an/aus, Netzwerke
  in Reichweite mit Signal/Sicherheit und Passwortfeld zum Verbinden.
- **Bluetooth im Einstellungsfenster**: Adapter an/aus, gekoppelte Geräte
  verbinden/trennen, 6-Sekunden-Scan und Pairing gefundener Geräte.
- **Wallhaven im Einstellungsfenster**: Suchbegriff eingeben und das Bild direkt
  als Wallpaper setzen (leer = zufällig).

## v1.3.0 – 14.12.2026

- **Laptop-Bildschirm allein bleibt sichtbar**: Die Erkennung „nur interne Panels
  angeschlossen" prüfte den Port mit dem Lua-Pattern `^(eDP|LVDS|DSI)%-` – Lua
  kennt aber kein `|`. Dadurch galt eDP-1 nie als intern, die Position
  `-1817x925` aus `monitors.lua` blieb stehen und der einzige Bildschirm lag
  außerhalb des sichtbaren Bereichs (Fenster „verschwanden", der Wächter musste
  ständig nachsetzen). Jetzt werden die Präfixe einzeln geprüft und der Laptop
  allein auf `0x0` gesetzt.
- **Funktionstest**: `rice-smoke` prüft die Alltagswerkzeuge einmal echt durch
  (Tastenkürzel, Emoji-Liste, Darstellung, Leiste, Energieprofil, Monitorprofile,
  Wallpaper, Sicherung, Update-Weg, kurze Testaufnahme inkl. Aufräumen).
  `--quick` überspringt Aufnahme und Update. Im Einstellungsfenster unter
  *System* und im rofi-Menü.
- **Automatische Sicherung vor Updates**: `rice-update` ruft vor jedem
  `git pull` `rice-backup` auf, sodass immer ein Stand von vorher existiert.

## v1.2.0 – 14.12.2026

- **Energieprofil** in der Leiste (`rice-power-profile`): zeigt `power-profiles-daemon`
  an, Klick schaltet Auslastung → Ausgewogen → Stromsparen. An/aus unter
  *Leiste* im Einstellungsfenster.
- **Sicherung und Wiederherstellung**: `rice-backup` legt Config, Skripte und
  Einstellungen als tar.gz ab, `--list` zeigt sie, `--restore latest` spielt
  zurück und installiert neu. Im Fenster unter *System*.
- **Selbsttest repariert jetzt**: `rice-doctor --fix` startet fehlende Dienste,
  baut eingefrorene Bildschirme neu auf, setzt Wallpaper/Farben zurück und
  verlinkt Befehle neu.

## v1.1.0 – 14.12.2026

- **Updates aus dem Repo**: `rice-update` holt Änderungen (`git pull`), installiert,
  lädt die Rice neu und lässt den Selbsttest laufen. `--check` schaut nur nach,
  `--force` sichert lokale Änderungen vorher weg. Auch im Einstellungsfenster
  unter *System*.
- **Sperrbildschirm-Rettung aufgeräumt**: `rice-unlock` lädt nach dem Entsperren
  den Renderer neu und legt das Wallpaper auf jedem aktiven Bildschirm neu ab –
  damit verschwinden die hängenden Platzhalter auf den übrigen Monitoren.
- **Version sichtbar**: `VERSION`, Fenstertitel (*Einstellungen · BurnerLaptopRice
  v1.1.0*) und eine Zeile im Selbsttest.
- Lizenz (MIT) und diese Änderungsliste ergänzt.

## v1.0.0 – 14.12.2026

- Monitor-Wächter `burner-monitor-guard`: baut eingefrorene Bildschirme neu auf,
  repariert negative Koordinaten der Anordnung.
- `rice-monitors auto` (Anordnung zurücksetzen) und `rice-monitors rearm`
  (einzelner Bildschirm neu aufbauen).
- Selbsttest `rice-doctor` mit 27 Prüfungen, auch im Einstellungsfenster.
- Screenshot-Overlay mit Einfrieren, Bereich/Fenster, OCR/QR.
