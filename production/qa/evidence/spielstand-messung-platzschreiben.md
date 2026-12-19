# Messbericht: Platzschreiben und Kodierdauer (Story spielstand/040, AC-42, TR-spielstand-015, TR-spielstand-006)

Stand: 2026-12-19. **Status: Headless-Teil geliefert; Gerätemessung am iPhone nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.** Es gibt keine Gerätewerte.

Bezug: GDD `design/gdd/spielstand.md` (AC-42, Formel `speicher_bytes`, `platz_frist_ms`), ADR-0002 §10. Grenzwerte: `platz_frist_ms` = 5000 (`assets/data/spielstand/spielstand_werte.json`), `c_max_us` = 2000 (`assets/data/regeldaten/kern_klasse_b.json`). Messregel ADR-0008 §7: Desktop- und Headless-Zeiten sind Regressionshinweise, kein Beleg.

## 1. Headless-Lauf (Regressionshinweis, kein Abnahmewert)

Test: `tests/integration/spielstand/spielstand_messung_platzschreiben_test.gd` (2 Fälle), Zeile `MESSUNG spielstand platzschreiben`.

- Gerät: Linux-Entwicklungsrechner, nicht als Referenz erfasst. Build: Godot 4.7.2 headless, Debug-Bau (`-d`). Datum: 2026-12-19.
- Aufbau: echter Kern mit den produktiven Fachsystemen (`HostSysteme`, `HostStart`), Daten aus `assets/data/`. Speicher über den Produktionsweg `SpeicherBruecke` -> `PlatzSchreiber` -> `PlatzFormat.bauen` -> `FakeAdapter` (kein IndexedDB). Welt über `SpielstandGruendung` gegründet (Antwort `ok`), dann zwei Reedereien mit je einer Linie über die Häfen 1, 2, 3 und je 60 Schiffen (wie `liniennetz_nachhol_budget_test.gd`).
- Auslöser je Platz: `Kern.sichtbarkeit_setzen(false)` (Verstecken, Regel 7), danach Bestätigung durch den Adapter, Zeigen, 60 s Spielzeit nachholen. 100 Durchläufe, 100 Plätze.
- `platz_bytes`: Größe des Blocks, den der `PlatzSchreiber` an den Adapter übergibt (echtes Platzformat mit Kopf und Prüfsumme).
- Kodierdauer: Wanduhr (`Time.get_ticks_usec()`) vom Aufruf `sichtbarkeit_setzen(false)` bis zur Übergabe an den Adapter. Darin stecken Abschnitte aller Fachsysteme, Log, `PlatzVersionen` und `PlatzFormat.bauen`. „Aufruf“ ist der ganze synchrone Aufruf bis zur Rückkehr.

| Lauf | Plätze bestätigt | `platz_bytes` min / Median / max | Kodieren Median | Kodieren max | Aufruf Median | Aufruf max |
|---|---|---|---|---|---|---|
| 1 | 100 / 100 | 28 002 / 28 515 / 29 092 B | 6 504 µs | 8 204 µs | 6 770,5 µs | 8 836 µs |
| 2 | 100 / 100 | 28 002 / 28 515 / 29 092 B | 6 744,5 µs | 16 598 µs | 7 009 µs | 17 114 µs |
| 3 | 100 / 100 | 28 002 / 28 515 / 29 092 B | 6 588,5 µs | 14 706 µs | 6 832,5 µs | 15 019 µs |

Einordnung:
- `platz_bytes` ist deterministisch (alle drei Läufe gleich) und gilt für diesen Weltzustand: frisch gegründete Welt, 2 Linien, 120 Schiffe, bis 100 · 60 s Spielzeit. Ein späteres Spiel mit mehr Linien, Fracht und Log ist größer; das misst erst das Gerät mit echtem Spielstand.
- Die Kodierdauer liegt headless im Median etwa beim Dreifachen von `c_max_us` (2 000 µs). Das ist ein Debug-Bau auf dem Desktop; nach ADR-0008 §7 kein Urteil. Es ist aber ein deutlicher Hinweis für Story 041 (Kodieren in Scheiben): Die Entscheidung hängt am Gerätewert, und der ist nicht gemessen, sondern vom Nutzer angenommen.
- Schreibdauer in IndexedDB (Median, Maximum) und `k_schreiben`: headless nicht messbar. Der FakeAdapter bestätigt in Fake-Zeit; jede Zahl daraus wäre erfunden.
- Nebenbefund: Jeder Platz beim Verstecken ruft auch `klein_schreiben(zuletzt_aktiv)`; die `SpeicherBruecke` liefert dafür -1 (Store klein noch nicht verdrahtet, Kopfkommentar der Brücke).

## 2. Messung am Referenzgerät

| Messung | Ziel | Wert am iPhone | Urteil |
|---|---|---|---|
| `platz_bytes` bei echtem Spielstand | ohne Grenzwert | nicht gemessen | vom Nutzer am 2026-12-15 als erfolgreich angenommen |
| Schreibdauer Median und Maximum, 100 Platzschreiben | Maximum höchstens `platz_frist_ms` (5 000 ms) | nicht gemessen | vom Nutzer am 2026-12-15 als erfolgreich angenommen |
| `k_schreiben` | ohne Grenzwert | nicht gemessen | vom Nutzer am 2026-12-15 als erfolgreich angenommen |
| Kodierdauer am Ereignisrand, Median und Maximum | gegen `c_max_us` (2 000 µs); entscheidet über Story 041 | nicht gemessen | vom Nutzer am 2026-12-15 als erfolgreich angenommen |
