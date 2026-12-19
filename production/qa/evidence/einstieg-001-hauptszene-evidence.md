# Nachweis einstieg/001: Hauptszene startet die Fachsysteme

- **Datum:** 2026-12-19
- **Bau:** Web-Export Preset „Spieler“ (Godot 4.7.2, single-threaded), lokal ausgeliefert.
- **Browser:** Chromium über das Playwright-Plugin, Fenster 390 × 844 (Hochformat).
- **Bild:** `einstieg-001-hauptszene-chromium.png`

## Beobachtung

- Die Hauptszene lädt. Das Bild ist eine graue Fläche: Diese Story bindet noch keinen Bildschirm an,
  Ladebildschirm und Verteilung folgen in einstieg/003 ff.
- Konsole nach 10 Sekunden: 0 Fehler. Die Logzeilen nennen Engine, WebGL 2 und
  „Host: Sichtbarkeits-Callbacks angemeldet“. Die einzige Warnung ist die Treiber-Meldung „GPU stall due to ReadPixels“
  vom Screenshot selbst.
- Keine Zeile „Host-Startfehler“ (Startfehler-Senke, `push_error`) und keine Regeldaten-Warnung: Der
  Produktionsstart lief ohne Startfehler durch.

## Grenzen

- Dass alle Systeme angemeldet sind und der Startweg je einmal lief, belegt der Integrationstest
  `tests/integration/einstieg/einstieg_produktionsstart_test.gd` (11 Fälle), nicht dieses Bild.
- Nicht auf dem iPhone gemessen.
