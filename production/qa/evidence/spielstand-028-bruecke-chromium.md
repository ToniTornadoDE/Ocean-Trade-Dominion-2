# Evidence: spielstand/028 Tab/App-Erkennung, `persist()` und `storage.estimate` in Chromium

**Datum:** 2026-12-19
**Story:** `production/epics/spielstand/story-028-tab-app-erkennung.md`
**Build:** Web-Export `--export-release "Spieler"` vom 2026-12-19 (Stand nach Commit 635bacb0, Spielname „Ocean Trade Dominion“), lokal über `python3 -m http.server` auf 127.0.0.1 ausgeliefert
**Browser:** Chromium über das Playwright-Plugin, Viewport 390 × 844, je Fall ein frischer Browser-Kontext

## Ablauf

1. Seite laden, warten bis `window.LWBruecke` steht, dann 3 s.
2. `LWBruecke.antwortAn` auf einen Rekorder umstellen (das Spiel bekommt ab da keine Antworten mehr; für diese Prüfung gleichgültig).
3. `anzeigeart`, `persist` und `schaetzen` mit eigenen Auftrags-IDs aufrufen und die Antworten dekodieren (Base64, Byte-Werte, int64 BE).
4. Zum Vergleich `navigator.storage.estimate()` direkt im selben Kontext.

## Ergebnis

| Fall | `anzeigeart` | `persist` | `schaetzen` | Konsole |
|---|---|---|---|---|
| Tab (echtes Chromium, kein Standalone) | `ok`, 1 Byte `0` (Tab) | `ok`, 1 Byte `1` (gewährt) | `ok`, 16 Byte: Quota 10737565696, belegt 147456 | keine Fehler |
| App, emuliert (`matchMedia("(display-mode: standalone)")` liefert per Init-Skript `matches: true`) | `ok`, 1 Byte `1` (App) | `ok`, 1 Byte `1` | `ok`, 16 Byte: Quota 10737565696, belegt 147456 | keine Fehler |
| App emuliert, aber `navigator.storage` fehlt (Getter liefert `undefined`) | `ok`, 1 Byte `0` (gilt als Tab) | `ok`, 1 Byte `0` | `gescheitert`, keine Daten | – |

Die 16 Byte aus `schaetzen` stimmen in beiden Fällen genau mit dem direkten `navigator.storage.estimate()` überein (Quota 10737565696, usage 147456). Alle Antworten sind einfache Werte (Zahl, Text, Base64), kein int64 über die Brücke.

## Einordnung

- AC-1 (Anzeigeart): Tab ergibt 0, Standalone ergibt 1. Der App-Fall ist in Chromium nur emuliert; ein echter Home-Screen-Start am iPhone ist nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.
- AC-2 (`persist()`): Die Brücke reicht das Ergebnis von `navigator.storage.persist()` als 1/0 weiter; Chromium gewährt hier sofort. Das Wiederholen bis true prüft `tests/unit/spielstand/spielstand_tab_app_test.gd` gegen den Fake.
- AC-3 (`estimate`, fehlende API): `schaetzen` liefert Quota und Belegung; ohne Speicher-API gilt das Spiel als Tab. Dass `schaetzen` dann `gescheitert` meldet, ist für 028 kein Fehler: Der Bedarf wird erst in Story 042 gemessen.
- Safari am iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.
