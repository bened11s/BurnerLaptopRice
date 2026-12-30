# TODO

Stand: 30.12.2026 · BurnerLaptopRice v1.9.0

## Offen

- **Sperrbildschirm auf mehreren Monitoren (nur noch Restrisiko)**
  Am 13.12. blieb nach einem abgestürzten `hyprlock` der Hyprland-Hinweisschirm
  stehen; nach `clear_crashed_lockscreen()` behielten DVI-I-1 und DVI-I-2 den
  Platzhalter. `rice-unlock` lädt seit v1.1.0 zusätzlich den Renderer neu und
  setzt das Wallpaper pro Output – der Fall wurde aber **nicht nachgestellt**,
  weil ein Crashtest mit laufender PAM-Abfrage schon einmal eine Sperre
  ausgelöst hat (`pam_faillock`).
  - Wenn es wieder passiert: `rice-unlock` ausprobieren und
    `~/.local/state/burner-rice/lockguard.log` behalten.
  - Grund für das Verschwinden von `hyprlock` im Normalbetrieb ist weiterhin
    unklar (kein Coredump).
- **Bildschirm-Wächter beobachten**
  `burner-monitor-guard` heilt eingefrorene Outputs; nach ein paar Tagen
  `monitor-guard.log` prüfen, ob er zu früh zuschlägt.
- **Alltagstest**: Aufnahme, Emoji-Picker, Monitor-Profile, Update-Weg
  (`rice-update`) und Bluetooth nach längerer Wiedergabe.

## Erledigt (30.12.)

- v1.9.0: Schnellregler für Helligkeit und Lautstärke in den Quick Settings;
  Audio-Seite liest den tatsächlichen Ausgabe-/Mikrofonpegel statt fest 80 %;
  Darstellungs-Regler aktualisieren das Einstellungsfenster live (Rundung);
  System-Seite und „Idle bearbeiten“ nutzen die aktive State-`idle.conf`;
  Idle-Dimmen auf `brightnessctl -s set 10%` korrigiert (vorher roher Wert 10
  = fast schwarz); `rice-doctor` prüft das; Pfadhinweis in `rice-update`
  korrigiert.
- v1.8.0: Leisten-Feinheiten (`height`, `margin_top`, `margin_side`,
  `spacing` in `rice-bar`, Regler im Einstellungsfenster, Rofi-Menü,
  `geometry`/`reset-geometry`), Darstellungs-Presets (`rice-appearance preset
  klar|glas|aurora|neon|flach|kompakt`, GUI + Rofi), Nachtmodus-Temperatur in
  den Quick Settings, entprellte Regler, strengere Werteprüfung in
  `rice-appearance`.
- Fixes: `rice-game` idempotent (kein Überschreiben des Vorzustands, kein
  Profilwechsel bei `off` im ausgeschalteten Zustand, kein doppelter
  Automatik-Start), `rice-night` mit `XDG_STATE_HOME` und Temperaturprüfung
  auch bei `on`, klare Fehlermeldung bei fehlender `power-profile`.
- Tests: `rice-smoke --quick` prüft Presets, Leisten-Geometrie,
  Medienplayer-Demo sowie Nacht-/Gaming-Trockentest; `rice-doctor` prüft
  Lua-DPMS in `hypridle.conf`/`idle.conf` und `hyprctl eval` im
  Einstellungsfenster.

## Erledigt (29.12.)

- v1.7.0: Nachtmodus (`rice-night`), Gaming-Modus (`rice-game`), fünf
  Oberflächen-Stile, fünf Leisten-Layouts, Medienplayer (`rice-player`),
  Hyprland-Lua-Fixes (`hl.config`/`hl.dsp` in Einstellungen, Idle, Abmelden),
  Fokus-Ringe im Einstellungsfenster, frische Screenshots.

## Nächste Schritte

- Sperrbildschirm: Szenario gezielt nachstellen, sobald ein Testrechner oder
  eine Wegwerf-Session verfügbar ist.
- Optional: weitere Presets/Leisten-Details nach Geschmack.

## Erledigt (13.–14.12.)

- v1.3.0: Laptop-allein-Bug behoben (Lua-Pattern ohne `|` ließ eDP-1 nie als
  intern erkennen; `monitors.lua` setzte es auf `-1817x925`), Funktionstest
  `rice-smoke` (Werkzeuge, Sicherung, Update, Testaufnahme), `rice-update`
  legt vorher automatisch eine Sicherung an.
- v1.2.0: Energieprofil in der Leiste (`rice-power-profile`), Sicherung
  (`rice-backup`, `--list`, `--restore latest`), `rice-doctor --fix`
  repariert Dienste, eingefrorene Bildschirme, Wallpaper und Verlinkung.
- Wächter getestet: negative Koordinaten werden innerhalb von 20 s
  zurückgesetzt (Test mit `-1817x925` → nach einem Intervall wieder 0,0).

- Config-Laden per Flagdatei statt `hyprctl eval` (eval-Binds sind tote
  Hüllen); `rice-switch` setzt/löscht `$STATE/active` und lädt neu.
- Monitore: eigene Aufstellung kommt aus `~/.config/hypr/monitor-setup.lua`;
  nach dem Umbau nicht mehr verloren.
- `rice-settings`: GTK-Fenster (`rice-settings-gui`) mit Seitenleiste, Suche
  und Karten; rofi-Menü bleibt Rückfall.
- Optik: Karten mit Rand wie die Haupt-Rice, Notch in der Mitte (Workspaces +
  Uhr), Darstellung (Rundung, Deckkraft, Schrift) über `rice-appearance`,
  Leisten-Module über `rice-bar`.
- Leichtgewicht: `swaync` (258 MB) → `mako` (~25 MB), Tray-Apps nicht mehr im
  Autostart.
- Lockguard entsperrt nie automatisch; `rice-unlock` nur vom TTY.
- Keybinds der Haupt-Rice übernommen (`config/hypr/keybinds.lua`).
- GTK-Farben aus dem Wallpaper (GTK 3 + 4), Wallpaper-Favoriten.
- Aufnahme (`rice-record`), Emoji (`rice-emoji`), Tastenkürzel (`rice-keybinds`),
  Monitor-Profile (`rice-monitors` inkl. `rearm` und `auto`).
- Screenshot-Overlay mit Freeze, Bereich/Fenster, OCR/QR.
- `rice-monitor-guard` und `rice-doctor` (Selbsttest, 27 Prüfungen).
- `rice-update` (git pull, installieren, neu laden, prüfen) plus Einträge im
  Einstellungsfenster; Version in `VERSION`, Fenstertitel und Selbsttest.
- MIT-Lizenz und `CHANGELOG.md`.
