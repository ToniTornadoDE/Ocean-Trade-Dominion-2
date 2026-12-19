# Evidence: host/027 Messbau lädt Klasse-B-Werte und baut die Kostensonde (AC-3)

**Datum:** 2026-12-19
**Story:** `production/epics/host/story-027-messbau-klasse-b-werte-und-kostensonde.md`
**Builds:** Web-Exporte `--export-release "Messbau"` und `--export-release "Spieler"` vom 2026-12-19 aus dem Arbeitsstand der Story (Godot 4.7.2.stable.official.ed1daf0bf), lokal über `python3 -m http.server` auf 127.0.0.1 ausgeliefert
**Browser:** Chromium über das Playwright-Plugin, Viewport 390 × 844, je Fall ein frischer Browser-Kontext

## Ergebnis

| Fall | Konsole | Ergebnis |
|---|---|---|
| Messbau, `index.html?szene=klasse_b` | `MESSBAU_KLASSE_B {"einreihen_messung":true,"klasse_b_datei":true,"messbau_tag":true,"sonde":true,"startfehler":"","tests_im_export":false,"urteil":"OK"}` | bestanden: alle sieben Werte wie erwartet |
| Messbau, ohne Parameter | Engine-Zeilen und „Host: Sichtbarkeits-Callbacks angemeldet“, keine Fehlermeldung, kein Startfehler | bestanden: Spiel startet wie im Spieler |
| Spieler, `index.html?szene=klasse_b` | dieselben vier Zeilen, keine `MESSBAU`-Zeile, keine Fehlermeldung | bestanden: Der Parameter wirkt im Spieler nicht |

Screenshots: `host-messbau-klasse_b.png` (Messszene), `host-messbau-ohne.png` (Spielstart im Messbau).

## Hinweis

Beim Messbau-Export schreibt Godot auch `res://addons/gdUnit4/…` in das Paket: Das Preset schließt `tests/*`, `tools/*` und `reports/*` aus, aber nicht `addons/gdUnit4/*`. Das gilt ebenso für das Spieler-Preset und ist kein Teil dieser Story; vermerkt als Folgepunkt.

Safari am iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.
