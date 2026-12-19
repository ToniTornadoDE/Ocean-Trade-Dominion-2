# Evidence: spielstand/038 Meldungen zur Sicherung

Chromium (Koordinator, 2026-12-19): Export „Testbau“, Route `index.html?szene=spielstand_meldungen_sicherung&meldung=<Kennung>`, Playwright-Plugin `playwright@claude-plugins-official`, Viewport 390 × 844, frischer Browserkontext je Fall. Die Szene treibt einen echten `Spielstand` gegen den `FakeAdapter` und liest nur `SpielstandLesesicht`; sie ist kein IndexedDB-Beleg. Band, Menü, Sheet und Sperre sind Platzhalter der Szene; das endgültige Zeichnen gehört dem Presentation-Epic.

| Meldung | Konsole (Auszug, Vorsatz `SPIELSTAND_MELDUNG:`) | Bild |
|---------|---------|------|
| Nicht gesichert | `BAND steht nicht_gesichert Nicht gesichert`, `SPERRE fehlt`, `SHEET fehlt`, `ENDE BESTANDEN` | `spielstand-meldung-nicht-gesichert.png` |
| Speicher voll | `BAND steht speicher_voll Speicher voll · Exportieren`, `ENDE BESTANDEN`; Tipp: `TIPP 1`, `REIHENFOLGE exportieren,importieren,neue_welt`, vier Einträge `gesperrt=nein oeffnet=ja`, `MENUE offen grund=speicher_voll stand_zeile=ja` | `spielstand-meldung-speicher-voll.png`, `spielstand-meldung-speicher-voll-menue.png` |
| Speichern nicht möglich | `BAND steht speichern_nicht_moeglich Speichern nicht möglich`, `SHEET steht`, `ENDE BESTANDEN` | `spielstand-meldung-speichern-nicht-moeglich.png` |
| Sichern hängt | `BAND fehlt`, `SPERRE steht sichern_haengt`, `ENDE BESTANDEN` | `spielstand-meldung-sichern-haengt.png` |
| Ohne Speicher, Menü (AC-34) | vier Einträge `gesperrt=ja oeffnet=nein grund=ohne_speicher`, `MENUE offen grund=ohne_speicher stand_zeile=nein`, `ENDE BESTANDEN` | `spielstand-meldung-ohne-speicher-menue.png` |

Keine Fehler in der Konsole. Regress Story 037 im selben Bau: `?szene=spielstand_band` im Tab mit `BAND steht`, `ENDE BESTANDEN`.

iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.
