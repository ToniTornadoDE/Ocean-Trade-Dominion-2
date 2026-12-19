# Evidence: spielstand/039 Meldungen zu Import und Sperre

Chromium (Koordinator, 2026-12-19): Export „Testbau“, Route `index.html?szene=spielstand_meldungen_import&meldung=<Kennung>`, Playwright-Plugin `playwright@claude-plugins-official`, Viewport 390 × 844, frischer Browserkontext je Fall. Die Szene treibt einen echten `Spielstand` gegen den `FakeAdapter` und liest nur `SpielstandLesesicht`; außer „Datei beschädigt“ (echte `ImportPruefung` über ungültige Bytes) sind die Prüfergebnisse nachgebaut. Kein IndexedDB-Beleg. Import-Sheet, Streifen, Sperre und Sheet sind Platzhalter; Sicherungszeiten in UTC (Zeitzone offen für das Presentation-Epic).

| Meldung | Konsole (Auszug, Vorsatz `SPIELSTAND_IMPORT:`) | Bild |
|---------|---------|------|
| Bitte aktualisieren | `IMPORT_SHEET offen`, `GRUND bitte_aktualisieren Bitte aktualisieren.`, `ENDE BESTANDEN` | `spielstand-import-bitte-aktualisieren.png` |
| Datei beschädigt | `IMPORT_SHEET offen`, `GRUND datei_beschaedigt Datei beschädigt.`, `ENDE BESTANDEN` | `spielstand-import-datei-beschaedigt.png` |
| Schon geladen | `IMPORT_SHEET offen`, `GRUND schon_geladen Schon geladen. Dieser Stand ist schon da.`, `ENDE BESTANDEN` | `spielstand-import-schon-geladen.png` |
| Woanders geöffnet | `SPERRE steht woanders_geoeffnet`, `BAND fehlt`, `ENDE BESTANDEN` | `spielstand-import-woanders-geoeffnet.png` |
| Einträge fehlen (AC-32) | `SHEET steht eintraege_fehlen`, `ENDE BESTANDEN` (LadeErgebnis über `Spielstand.lade_ergebnis_bauen`, L1) | `spielstand-import-eintraege-fehlen.png` |
| Vergleich | `VERGLEICH diese_welt … aelter=nein`, `VERGLEICH import spielzeit=1 Tag 2 h sicherung=2026-12-15 10:00 aelter=ja`, `EINTRAG zuerst_exportieren steht`, `STREIFEN steht ersetzen_erlaubt=ja`, `ENDE BESTANDEN` | `spielstand-import-vergleich.png` |
| Vergleich, gleiche Zeit | beide `aelter=nein`, `ENDE BESTANDEN` | `spielstand-import-vergleich-gleich.png` |
| Vergleich, unbekannte Zeit | `VERGLEICH import … sicherung=unbekannt aelter=nein`, `ENDE BESTANDEN` | `spielstand-import-vergleich-unbekannt.png` |

Keine Fehler in der Konsole. Regress im selben Bau: `?szene=spielstand_meldungen_sicherung&meldung=ohne_speicher_menue` und `?szene=spielstand_band` je `ENDE BESTANDEN`.

iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.
