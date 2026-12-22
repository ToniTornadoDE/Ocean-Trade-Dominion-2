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

- **Touch-Eingabe (ADR-0007 §7):** Ein Tipp per CDP-Touch (`Input.dispatchTouchEvent`, Touch-Emulation an) auf das Segment
  „Neu“ des Logbuchs schaltete den Filter nicht um; das Bild ist verworfen. Ursache ungeklärt (Weitergabe von
  `InputEventScreenTouch` durch den `SubViewportContainer` der Belegszene oder Touch-Ziel im Canvas). Eingaben im Lauf
  (Story 012) sind deshalb im Web nicht belegt; die Eingabe-Szene lädt außerdem ein Double aus `tests/unit/`, das der
  Testbau nicht exportiert.
- **Echtes Spiel:** Die Bilder kommen aus Belegszenen mit festen Sätzen, nicht aus einem Lauf im Host (der Host-Anschluss
  ist seit ade0ac2c da; Streifen ohne Zeichen-Quelle, Halbblatt und Logbuch ohne Nachweis-Fenster).
- **iPhone-Lauf** steht aus; Beleg nur Chromium. Sign-off der Leads offen.
