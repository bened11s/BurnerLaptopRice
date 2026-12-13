# TODO

## Offene Probleme

- **Sperrbildschirm auf mehreren Monitoren**
  Am 13.12. blieb die Sitzung gesperrt, während `hyprlock` nicht mehr lief: alle
  Monitore zeigten den Hyprland-Hinweis „lockscreen app died". Nach
  `hl.clear_crashed_lockscreen()` war nur HDMI-A-1 frei, DVI-I-1 und DVI-I-2
  behielten den Platzhalter, obwohl `hyprctl locked` bereits `false` war und
  alle Monitore dpms an. Ein zweiter Aufruf meldet „session is not locked".
  - Ursache unklar. Nächster Versuch: Szenario gezielt nachstellen
    (`hyprlock` starten, killen, `clear_crashed_lockscreen`), dabei
    `hyprctl monitors -j` und `hyprctl layers` beobachten.
  - Grund für das Verschwinden von `hyprlock` im Normalbetrieb klären
    (kein Coredump, also reguläres Ende – evtl. Prozess von einem Skript
    beendet).

## Erledigt (13.12.)

- Leichtgewicht: `swaync` (258 MB) durch `mako` (~25 MB) ersetzt, `nm-applet`
  und `blueman-applet` nicht mehr im Autostart (zusammen ~80 MB gespart).
  Waybar-Modul heißt jetzt `custom/mako` (Klick: alle weg, Rechtsklick: DND).


- `scripts/rice-lockguard`: startet einen abgestürzten Sperrbildschirm neu.
  **Entsperrt nie automatisch** – nach drei Fehlversuchen Backoff (max. 30 s)
  und einmalige Warnung, Session bleibt gesperrt.
- `scripts/rice-unlock`: Notentriegelung nur vom TTY nach Passwort-Anmeldung.
- Keybinds der Haupt-Rice übernommen (`config/hypr/keybinds.lua`).
- GTK-Farben: matugen schreibt `burner-colors.css` für GTK 3 und 4,
  `rice-switch main` entfernt den Import wieder.
- Wallpaper-Favoriten: `rice-wall --favorite`, Favoriten stehen oben im Picker.
- Aufnahme: `scripts/rice-record` (ganze Fläche, Bereich mit slurp, Ton
  optional, ein zweiter Aufruf stoppt). Clips nach `~/Videos/Recordings`.
- Emoji-Picker: `scripts/rice-emoji` (Liste aus der Unicode-Datenbank,
  Cache in `$STATE/emoji.txt`).
- Tastenkürzel-Übersicht: `scripts/rice-keybinds`. Befehle kommen aus
  `$STATE/keybinds.tsv`, das `keybinds.lua` beim Anwenden schreibt –
  `hyprctl binds` liefert bei Lua-Binds den Befehl nicht mehr mit.
- Monitor-Profile: `scripts/rice-monitors` (list/save/apply/next/delete).
  Ein Profil wird nur angewendet, wenn der fokussierte Monitor darin
  vorkommt; sonst Abbruch statt schwarzem Bildschirm.
- Doku/README aktualisiert.
- Tray: `network-manager-applet` installiert; `rice-switch` startet
  `nm-applet --indicator` mit und stoppt es beim Rückwechsel. `blueman-applet`
  wird nicht mehr gestartet (doppeltes BT-Symbol neben dem Waybar-Modul),
  bei Bedarf fliegt das Paket auch aus den `DEPS`.

## Nächste Schritte

- (offen) Multi-Monitor-Platzhalter nach `clear_crashed_lockscreen()`.
- (offen) `rice-emoji`, `rice-keybinds`, Aufnahme und Monitor-Profile im
  Alltag antesten.
