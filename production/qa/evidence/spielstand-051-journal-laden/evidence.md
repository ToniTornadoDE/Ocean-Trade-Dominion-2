# Beleg: Bestätigte Kommandos wirken nach dem Neuladen (Spielstand Story 051)

Stand 2026-12-22. Web-Export (Preset „Spieler“, Debug) aus 7770cbeb plus den Quelländerungen dieses Commits. Chromium über das
Playwright-Plugin, 390 × 844, echte Hauptszene, echte IndexedDB. Hashes: erste 6 Byte SHA-256 der Werte.

| Schritt | Platz A | Platz B | Journal | Kasse |
|---|---|---|---|---|
| Welt gegründet, Kai in Rotterdam gewählt (`1-kai-kaufen.png`) | `70085afde4ed` | `2c0dd3b017e4` | leer | 100 000 |
| „Kaufen“ | `70085afde4ed` | `2c0dd3b017e4` | Eintrag 0 | 70 000 |
| Seite verlassen, vor dem Neuladen gelesen | `70085afde4ed` | `2c0dd3b017e4` | Eintrag 0 | – |
| Neu geladen (`2-kasse-nach-neuladen.png`) | `40dc7db73ee1` | `2c0dd3b017e4` | Eintrag 0 | 70 000 |
| Verstecken gemeldet | `40dc7db73ee1` | `c7547de3aebe` | nicht gelesen | – |
| Neu geladen (`3-kasse-nach-verstecken-und-neuladen.png`) | nicht gelesen | nicht gelesen | nicht gelesen | 70 000 |

Vor dem ersten Neuladen enthielt kein Platz den Kauf; er kam aus dem Journal. Nach dem zweiten wirkte er nicht doppelt.
Die Kasse 70 000 direkt nach dem Kauf folgt aus dem Streifen der nächsten Region („Preis 60 000 · Kasse danach 10 000“).

Grenzen: Das Verstecken ist ein nachgebildetes `visibilitychange`. Die Zahl der Kais wurde im Browser nicht abgelesen, sie
prüft `host_journal_laden_test.gd`. iPhone: nicht gemessen.
