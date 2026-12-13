# TODO

## Offene Probleme

- **Abgestürzter Sperrbildschirm / falsch gesperrte Monitore**
  Am 13.12. blieb die Sitzung gesperrt, während `hyprlock` nicht mehr lief: alle
  Monitore zeigten den Hyprland-Hinweis „lockscreen app died". Ursache der
  Fehlversuche war ein automatischer Test, der `hyprlock` mitten in der
  PAM-Abfrage killte (drei Fehlversuche → `pam_faillock`).
  Offen:
  - Warum war nur der erste Monitor nach `hl.clear_crashed_lockscreen()` frei,
    während DVI-I-1/DVI-I-2 den Platzhalter behielten? (`hyprctl locked` war
    bereits wieder `false`, ein zweiter Aufruf meldet „session is not locked".)
  - `scripts/rice-lockguard` ist geschrieben, aber noch nicht in `rice-switch`
    verdrahtet/getestet. Er soll nach 6 s ohne `hyprlock`-Prozess entsperren und
    eine Benachrichtigung schicken.
  - Grund für das Verschwinden von `hyprlock` im Normalbetrieb klären
    (kein Coredump, also reguläres Ende).

## Nächste Schritte

- GTK-/Icon-Farben aus dem Wallpaper (`matugen` schreibt `gtk-3.0/gtk.css`).
- Wallpaper-Favoriten im Picker.
- Aufnahme-Binds (`gpu-screen-recorder` ist installiert) als `rice-record`.
- Emoji-Picker und Tastenkürzel-Übersicht als rofi-Module.
