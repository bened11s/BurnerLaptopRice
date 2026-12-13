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

- `scripts/rice-lockguard`: startet einen abgestürzten Sperrbildschirm neu.
  **Entsperrt nie automatisch** – nach drei Fehlversuchen Backoff (max. 30 s)
  und einmalige Warnung, Session bleibt gesperrt.
- `scripts/rice-unlock`: Notentriegelung nur vom TTY nach Passwort-Anmeldung.
- Keybinds der Haupt-Rice übernommen (`config/hypr/keybinds.lua`).
- GTK-Farben: matugen schreibt `burner-colors.css` für GTK 3 und 4,
  `rice-switch main` entfernt den Import wieder.
- Wallpaper-Favoriten: `rice-wall --favorite`, Favoriten stehen oben im Picker.
- Doku/README aktualisiert.

## Nächste Schritte

- Aufnahme-Binds (`gpu-screen-recorder` ist installiert) als `rice-record`.
- Emoji-Picker (`SUPER+Period`) und Tastenkürzel-Übersicht (`SUPER+K`)
  als rofi-Module – in der Haupt-Rice vorhanden, hier bewusst noch nicht.
- Monitor-Profile (`ALT+M` / `ALT+SHIFT+M`).
- Tray-Apps: `network-manager-applet` und `blueman` installieren, dann füllt
  sich der Tray (aktuell nur bei laufenden Apps belegt).
