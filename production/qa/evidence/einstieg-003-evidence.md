# Evidence: einstieg/003 Ladebildschirm bis zum Ladeergebnis

**Datum:** 2026-12-19
**Story:** `production/epics/einstieg/story-003-ladebildschirm.md` (AC-1, AC-3)
**Build:** Web-Export `--export-release "Spieler"` vom 2026-12-19 aus dem Arbeitsstand der Story (Godot 4.7.2.stable.official.ed1daf0bf), lokal über `python3 -m http.server` auf 127.0.0.1 ausgeliefert
**Browser:** Chromium über das Playwright-Plugin, Viewport 390 × 844 CSS-Pixel (Hochformat)

## Ablauf

1. Ein Init-Skript umhüllt `indexedDB.open`. Nur für die Spielstand-Datenbank `otd_spielstand` (bis 2026-12-19 `linienwerk_spielstand`) (aus `src/spielstand/adapter/idb_bruecke.js`) werden `success`, `error` und `upgradeneeded` um 20 s verzögert. Die Emscripten-Dateisystem-Datenbank der Engine bleibt unberührt. So meldet der Spielstand sein Ladeergebnis spät, wie es AC-1 mit einem Fake-Spielstand verlangt.
2. Die Seite lädt. Die Spielstand-Datenbank wird im Lauf nach der Umbenennung 2019 ms nach Seitenstart geöffnet (erster Lauf: 1648 ms); ab da steht der Ladebildschirm und wartet.
3. Aufnahme 0,5 s danach: `einstieg-ladebildschirm.png`.
4. Aufnahme 1,5 s danach: `einstieg-ladebildschirm-1500ms.png`.

Ein erster Versuch verzögerte jede IndexedDB-Öffnung. Dann blieb die Engine im Godot-Startbild stehen, weil auch ihr eigenes Dateisystem wartete. Dieser Versuch zählt nicht als Beleg; die Bilder wurden mit dem zweiten Lauf überschrieben.

## Ergebnis

| Prüfung | Ergebnis |
|---|---|
| Bild zeigt den Ladebildschirm | Ja: voller Petrol-Grund, mittig der Schriftzug „Ocean Trade Dominion“ in hellem Sandton mit Sperrung, nach ganzen Wörtern auf zwei Zeilen umbrochen, sonst nichts |
| Bedienelemente | Keine |
| 0,5 s und 1,5 s pixelgleich (AC-1) | Ja: `cmp` meldet beide PNG-Dateien byte-identisch |
| Konsole ohne Startfehler (AC-3) | Ja: keine Fehlermeldung, kein `Host-Startfehler`. Einträge: Engine-Version, OpenGL ES 3.0 / WebGL 2.0, Build-Konfiguration, „Host: Sichtbarkeits-Callbacks angemeldet“, dazu eine Chromium-Leistungswarnung „GPU stall due to ReadPixels“ (vom Screenshot, kein Spielfehler) |

Farbwerte wurden nicht pixelgenau ausgemessen; der Abgleich mit `#0C3440` und `#ECE4D4` ist per Augenschein. Die Werte selbst prüft `tests/unit/einstieg/ladebildschirm_test.gd` aus `assets/data/darstellung/ladebildschirm.json`.

## Nachlauf nach der Umbenennung (2026-12-19)

Das Spiel heißt seit 2026-12-19 „Ocean Trade Dominion“ (Nutzervorgabe). Der erste Lauf zeigte noch „Linienwerk“. Nach der Umbenennung wurde neu exportiert (Seitentitel „Ocean Trade Dominion“) und der Ablauf oben wiederholt; die Bilder oben stammen aus diesem zweiten Lauf. Der Name ist breiter als 390 px minus Rand und bricht deshalb in „Ocean Trade“ und „Dominion“ um (neues Datenfeld `rand_px` 16, `AUTOWRAP_WORD_SMART`).

| Prüfung | Ergebnis |
|---|---|
| 390 × 844, 0,5 s und 1,5 s | byte-identisch (`cmp`) |
| 320 × 568 (`einstieg-ladebildschirm-320.png`) | zwei Zeilen, mittig, innerhalb des Rands |
| Konsole | keine Fehlermeldung, kein `Host-Startfehler` |

## Nicht gemessen

iPhone-Safari: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.

## Dateien

- `production/qa/evidence/einstieg-ladebildschirm.png`
- `production/qa/evidence/einstieg-ladebildschirm-1500ms.png`
- `production/qa/evidence/einstieg-ladebildschirm-320.png`
