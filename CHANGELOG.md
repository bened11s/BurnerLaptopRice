# Änderungen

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
