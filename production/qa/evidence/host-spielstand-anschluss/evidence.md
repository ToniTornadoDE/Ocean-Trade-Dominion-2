# Evidence: Export, Import und „Neue Welt“ im Host (EO Story 021, Spielstand Story 050)

Stand 2026-12-22. Web-Export (Preset „Spieler“, Debug) aus a2345e6a plus dem Host-Anschluss dieses Commits und der damals
offenen Änderung in `src/kern/kern.gd`. Chromium über das Playwright-Plugin, Viewport 390 × 844, echte Hauptszene, echte
IndexedDB, Tipps als Mausklicks. Hashes: erste 6 Byte SHA-256 der Werte im Store `plaetze`.

| Schritt | Platz A | Platz B | Neuladen | Bild |
|---|---|---|---|---|
| Welt „Nordsee Linie“ (Minze) gegründet, Exportieren geöffnet | `e3e19f43ec3b` | `c9366d1e78e4` | – | `1-exportieren.png` |
| Neue Welt, Streifen offen | `e3e19f43ec3b` | `c9366d1e78e4` | 0 | `2-neue-welt-streifen.png` |
| Streifen „Abbrechen“: Blatt mit Name und Farbe zurück | `e3e19f43ec3b` | `c9366d1e78e4` | 0 | `3-nach-abbrechen-blatt.png` |
| Streifen „Neue Welt“: „Andere Linie“ (Himmel) | `d894573b61c5` | `00cfc5526397` | 0 | `4-neue-welt-karte.png` |
| Text der ersten Welt eingefügt und geprüft | `d894573b61c5` | `00cfc5526397` | 0 | `5-import-vergleich.png` |
| Vergleich „Abbrechen“ | `d894573b61c5` | `00cfc5526397` | 0 | – |
| Erneut geprüft, „Ersetzen“: erste Welt (Minze) wieder da | `fc4e4d8eb605` | `dc2fbad1ffc3` | 1 | `6-nach-ersetzen-neu-geladen.png` |

Der Importtext entstand mit `SpielstandExport` aus den Bytes der ersten Welt; seine Länge (12 488 Zeichen) ist die, die das
Export-Sheet nannte. Nach dem Neuladen sicherte das Spiel selbst, deshalb gleichen die Hashes der letzten Zeile nicht der ersten.

## Offen

- „Datei sichern / teilen“ und „Als Text kopieren“ melden „nicht geklappt“, „Datei wählen“ hat keine Wirkung: Die Wege fehlen im
  `PlattformPort` (Nachtrag zu ADR-0009).
- „Einstieg wiederholen“ hat keinen Empfänger, solange Teil 1 fehlt.
- Die Spielzeit zeigt „20809 Tage“: Der Platzkopf führt Unix-Sekunden, nicht die Zeit seit der Gründung.
- Der Streifen „Neue Welt“ sagt „Danach lädt das Spiel neu“; das Spiel wechselt ohne Neuladen zur Karte.
- iPhone: nicht gemessen.

## Nachtrag mit Journal beim Laden (6277adc4)

Zweiter Web-Export aus 6277adc4 plus diesem Commit: Welt gegründet, Kai gekauft, Seite neu geladen. Das Kontor zeigt danach
Kasse 70 000, und „Exportieren“ öffnet mit 13 612 Zeichen (`7-exportieren-nach-kauf-und-neuladen.png`). Import und „Neue
Welt“ wurden mit diesem Bau nicht im Browser wiederholt; dafür steht `host_spielstand_anschluss_test.gd`.
