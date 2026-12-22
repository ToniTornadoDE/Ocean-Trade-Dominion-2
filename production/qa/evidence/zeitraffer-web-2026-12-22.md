# Evidence: Zeitraffer im Web-Testbau (Stories 011, 014, 016, 017)

Stand 2026-12-22. Web-Testbau (Preset „Testbau“), Chromium headless über das Playwright-Plugin, Viewport 390 × 844
(CSS-Pixel = dp), eigener statischer Server auf eigenem Port, gezielt per PID beendet. Routen über das Testgerüst:
`?szene=zr_lauf|zr_rueckkehr|zr_logbuch|zr_beleg_017&satz=<satz>` (dieselben Belegszenen und Sätze wie die Godot-Renders).
Wartezeit je Seite 7 s, dann Screenshot des Viewports.

| Bild | Story | Inhalt |
|---|---|---|
| `story-011-lauf-streifen-und-karte-im-lauf/zr-lauf-web.png` | 011 | Lauf: Streifen links mit Lochung, Klammer und Marke „Di 06:40“, rechts die Karte als Fläche |
| `story-011-lauf-streifen-und-karte-im-lauf/zr-warten-web.png` | 011 | Warten mit Hinweis |
| `story-011-lauf-streifen-und-karte-im-lauf/zr-aufholen-web.png` | 011 | Aufholen mit Pille |
| `story-014-rueckkehr-halbblatt-inhalt-und-groesse/zr-rueckkehr-web.png` | 014 | Halbblatt AC-54: Kopf „Seit Mo 19:40“, „14 h · 2 Fenster“, NACHWEIS, Knopf „Weiter“ |
| `story-014-rueckkehr-halbblatt-inhalt-und-groesse/zr-rueckkehr-30-web.png` | 014 | Halbblatt mit 30 Einträgen bei Höchsthöhe |
| `story-016-logbuch-filter-eintragsarten-und-nur-lesen/zr-logbuch-alle-web.png` | 016 | Logbuch „Alle“, Tage mit Abrechnung als ganzes Geld („+ 92 500“) |
| `story-016-logbuch-filter-eintragsarten-und-nur-lesen/zr-logbuch-arten-web.png` | 016 | Logbuch mit allen Eintragsarten |
| `story-017-hinweisband-verbote-und-graustufen/zr-nicht-gesichert-web.png` | 017 | Hinweisband „Nicht gesichert ›“ von 17 über dem Halbblatt, ohne Überdeckung |

## Offen

- **Touch-Eingabe (ADR-0007 §7), geklärt:** Der erste CDP-Touch auf „Neu“ wirkte nicht. Ursache: Der
  `SubViewportContainer` der Belegszenen war 0 × 0 groß und gab deshalb kein Zeiger-Ereignis an den SubViewport weiter
  (Maus und Touch gleich; das Canvas erhielt `touchstart`/`touchend`). Weder die Karte noch die Fläche darunter waren
  beteiligt, und das Logbuch selbst reagiert (Tipp in einem SubViewport ohne Container schaltet). Behoben in den
  Belegszenen (`rahmen.size = BILD`), Regressionstest `tests/unit/zeitraffer/zeitraffer_belegszene_eingabe_test.gd`
  (vorher rot, Größe und Filter). Danach im Web: CDP-Touch (`Input.dispatchTouchEvent`, Touch-Emulation an) auf
  „Neu“ (66, 192) schaltet den Filter: `story-016-…/zr-logbuch-touch-neu-web.png`; Tipp auf „Alle“ (166, 192) zurück:
  `zr-logbuch-touch-alle-web.png`. Eingaben im Lauf (Story 012) bleiben im Web unbelegt: Die Eingabe-Szene lädt ein
  Double aus `tests/unit/`, das der Testbau nicht exportiert.
- **Echtes Spiel:** Die Bilder kommen aus Belegszenen mit festen Sätzen, nicht aus einem Lauf im Host. Der Host-Anschluss
  ist seit ade0ac2c da; seit b09d1c5d bekommt der Streifen seine Zeichen aus dem Ereignisstrom, seit 43e6342b zeigen
  Halbblatt und Logbuch die Nachweis-Fenster. Ein Beleg aus einem Lauf im Host steht aus.
- **iPhone-Lauf** steht aus; Beleg nur Chromium. Sign-off der Leads offen.
