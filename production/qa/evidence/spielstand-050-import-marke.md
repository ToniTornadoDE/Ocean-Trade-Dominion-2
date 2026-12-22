# Evidence: spielstand/050 AC-6, Marke `import_geladen` in IndexedDB

**Datum:** 2026-12-22
**Story:** `production/epics/spielstand/story-050-import-weg-marke-und-neuladen.md` (ADR-0002 §19)
**Build:** Web-Testbau (`tools/build/web-build.sh testbau`, debug) aus der Arbeitskopie über HEAD b187abe, mit dem Fall `import_marke` in `tests/web/idb_adapter_smoke.gd`; lokal ausgeliefert
**Browser:** Chrome 159 (Linux) über das Playwright-Plugin, Aufruf `?szene=idb_adapter`
**Bild:** `spielstand-050-import-marke-web.png`

## Ablauf

Der echte `IdbAdapter` (mit `idb_bruecke.js`) startet auf einer gelöschten Datenbank. Dieselbe Auftragsfolge läuft gegen einen frischen `FakeAdapter`. Je Schritt müssen Ergebnis und Antwortbytes dem Sollwert und dem Fake gleichen, danach auch der ganze Store `journal`.

| # | Schritt | Ergebnis | Antwort (int64) | `import_geladen` | `ersetzen_offen` |
|---|---|---|---|---|---|
| 1 | öffnen | ok | – | fehlt | fehlt |
| 2 | beanspruchen ohne Marke | ok | 1 | fehlt | fehlt |
| 3 | ersetzen mit alter Generation 0 | woanders_geoeffnet | – | fehlt | fehlt |
| 4 | ersetzen mit Generation 1 | ok | – | 1 | fehlt |
| 5 | beanspruchen | ok | 2, −1, 1 | fehlt | fehlt |
| 6 | beanspruchen danach | ok | 3 | fehlt | fehlt |
| 7 | beanspruchen mit Ersetzen-Marke | ok | 4 | fehlt | 4 |
| 8 | ersetzen mit Generation 4 | ok | – | 4 | fehlt |
| 9 | beanspruchen mit Ersetzen-Marke | ok | 5, −1, 4 | fehlt | 5 |
| 10 | beanspruchen | ok | 6, 5 | fehlt | fehlt |

Konsole: `PRUEFUNG import_marke - BESTANDEN | 10 Schritte, IndexedDB und Fake gleich`, `ENDE urteil=BESTANDEN` (alle 8 Prüfungen), 0 Fehler.

## Nicht gemessen

- iPhone (Safari und Home-Screen-App): nicht gemessen.
- Gegenprobe mit veränderter Brücke im Browser: nicht gelaufen.
- Beide Marken zugleich beim Beanspruchen: Über die Aufträge nicht erreichbar, weil `journal_ersetzen` `ersetzen_offen` löscht.
- Das Neuladen der Seite nach einem Import im Spieler-Build: nicht gemessen; der Ablauf ist mit dem Fake belegt (AC-4, AC-5).
