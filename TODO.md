# TODO

Stand: 14.12.2026 · BurnerLaptopRice v1.0

## Offen

- **Sperrbildschirm auf mehreren Monitoren**
  Am 13.12. blieb die Sitzung gesperrt, während `hyprlock` nicht mehr lief: alle
  Monitore zeigten den Hyprland-Hinweis „lockscreen app died". Nach
  `hl.clear_crashed_lockscreen()` war nur HDMI-A-1 frei, DVI-I-1 und DVI-I-2
  behielten den Platzhalter, obwohl `hyprctl locked` bereits `false` war und
  alle Monitore dpms an.
  - Nächster Versuch: Szenario gezielt nachstellen (`hyprlock` starten, killen,
    `clear_crashed_lockscreen`), dabei `hyprctl monitors -j` und
    `hyprctl layers` beobachten.
  - Grund für das Verschwinden von `hyprlock` im Normalbetrieb klären
    (kein Coredump – evtl. Prozess von einem Skript beendet).
- **Bildschirm-Wächter im Alltag beobachten**
  `burner-monitor-guard` ist neu: nach ein paar Tagen `monitor-guard.log`
  prüfen, ob er eingefrorene Outputs sauber heilt und nicht zu früh zuschlägt.
- **Aufnahme / Emoji / Monitor-Profile** im Alltag weiter antesten.

## Erledigt (13.–14.12.)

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
- `rice-monitor-guard`: baut eingefrorene Outputs automatisch neu auf und
  richtet verrutschte Anordnungen (negative Koordinaten) wieder ab 0,0 aus.
- `rice-doctor`: Selbsttest für Abhängigkeiten, Config, Dienste, Bildschirme,
  Wallpaper, Installation – auch im Einstellungsfenster unter System.

## Nächste Schritte (nach v1.0)

- Lockscreen-Mehrschirm-Bug nachstellen und beheben.
- Optional: weitere Leisten-Feinheiten, mehr Darstellungs-Presets.
