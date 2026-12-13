# Story 012: Standardszenario `SZ` als Fixture

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Config/Data
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Acceptance Criteria, Einleitung: `SZ` ist das Standardszenario mit festem Seed, Regeldaten `R1`, festem Kommando-Log, Fake-Uhr, Testsystemen und KI-Stub)
**Requirement**: `TR-kern-001`, `TR-kern-015` (der Welt-Seed kommt in Tests aus der Fixture)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Integrationstests (Stories 023 und folgende) laufen auf `SZ`. Diese Story legt die Daten und einen Aufbauhelfer an: Seed, Regeldaten `R1`, ein festes Kommando-Log, eine Fake-Uhr-Zeitleiste und die Testsysteme. Sie ist ein Daten- und Hilfsmodul ohne neue Spiellogik.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (§2 Verzeichnisse, §3, §4); Regeldaten: ADR-0004
**ADR Decision Summary**: Fixtures liegen in `tests/fixtures/<system>/`, Testhilfen in `tests/support/`. Der Welt-Seed kommt in Tests aus der Fixture; Schwellen liest ein Test aus der Klasse-B-Datei.
**ADR Version**: 2026-12-07 (ADR-0008), 2026-11-23 (ADR-0004)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zahlenwerte in Daten stehen als JSON-Strings und laufen durch `Ganzzahl.lesen` (ADR-0004 §2); keine rohen JSON-Zahlen für Seed oder Prüfsumme (Godot liest JSON-Zahlen als Float).

**Control Manifest Rules (this layer)**:
- Required: Jeder Zahlenwert in Daten steht als JSON-String nach der Grammatik `zahl`
- Required: Test-Fixtures nutzen Konstantendateien oder Fabrikfunktionen
- Forbidden: Seed oder Prüfsumme als JSON-Zahl

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md` (Einleitung der Acceptance Criteria); ein eigenes AC gibt es nicht:*

- [x] Eine Fabrik `sz_bauen()` liefert einen Kern mit festem Seed, Regeldaten `R1`, Fake-Uhr, Fake-Scheibe, Fake-Speicher, Testsystemen und KI-Stub.
- [x] Das feste Kommando-Log und die Zeitleiste liegen als Datei in `tests/fixtures/simulationskern/`; zweimal gebaut ergeben sie dieselbe Prüfsumme (sobald Story 014 vorliegt).
- [x] `R2` (eine Variante von `R1` mit geänderter Phase) und eine Klasse-B-Datei mit geänderten Werten liegen ebenfalls als Fixture vor.

---

## Implementation Notes

- Regeldaten `R1` muss das Weltdaten-Epic liefern können (`Regeldaten`-Objekt, ADR-0004 §4). Bis dahin genügt ein kleiner von Hand geschriebener Satz derselben Form; ersetze ihn, sobald der Lader steht (offener Punkt).
- Nenne in der Fixture-Datei die Quelle jedes Werts (GDD-Zeile oder ADR-Abschnitt), damit ein Prüfer sie nachvollziehen kann.

---

## Out of Scope

- Weltdaten-Epic: der Lader und die echte Welt
- Alle Tests, die `SZ` nutzen

---

## Files

- `tests/fixtures/simulationskern/sz_seed.json`, `sz_kommando_log.json`, `sz_zeitleiste.json`, `regeldaten_r1.json`, `regeldaten_r2.json`, `vorgaben_geaendert.json`
- `tests/support/sz_fabrik.gd`
- `tests/unit/simulationskern/simulationskern_sz_fabrik_test.gd` (9 Tests)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**:
- Config/Data: smoke check pass (`production/qa/smoke-*.md`)

**Status**: Unit-Test vorhanden (`simulationskern_sz_fabrik_test.gd`, 9 Tests gruen; Suite 929 gruen). Smoke-Bericht `production/qa/smoke-*.md` fehlt: ausserhalb der Schreibfreigabe der Instanz, ADVISORY.

---

## Dependencies

- Depends on: `story-011-testsysteme-und-ki-stub.md`; fachlich auch `production/epics/weltdaten/EPIC.md` (Lader für `R1`)
- Unlocks: `story-023-nachholen-in-scheiben.md`, `story-043-golden-run.md`

---

## Completion Notes

*Stand 2026-12-13, /dev-story, /code-review und /story-done nach SKILL.md (Kernphasen, ohne Hilfsagenten).*

- `SzFabrik.sz_bauen(regeldaten_datei = R1) -> SzFabrik.SzAufbau`. Der Aufbau bündelt `kern` (noch nicht gestartet), `uhr`, `scheibe`, `speicher`, `ki`, `ki_port`, `termine`, `regeln`, `welt_seed`, `phasen`, `kommandos`, `uhr_schritte_s`. Abweichung vom Wortlaut "liefert einen Kern": Der Kern hat noch keinen Zugriff auf Uhr, Scheibe, Speicher und KI-Port von außen, Tests brauchen sie aber.
- Entscheidung: Der KI-Stub sendet an einen sammelnden `SammelPort`, weil der Kern noch keine Kommando-Schnittstelle nach außen führt (Feld `kommandos` aus ADR-0001 offen). Ersetzen, wenn Kern sie anlegt.
- Entscheidung: R1/R2 sind Stand-ins (Abschnitt `welt` wie Fixture `M`, Version, `ereignisphasen`); `Regeldaten` wird direkt gebaut, nicht über `RegeldatenLader` (Abdruck nötig). R2 = Version 2, `ki_zug` Phase 61 statt 60. Ersetzen, sobald der Lader echte Regeldaten liefert (offener Punkt der Story).
- Testwerte ohne GDD-Quelle: Seed 20261213, `test_zug` Phase 10, Zeitleiste und Log-Zeiten; in den Dateien als Testwerte vermerkt. `vorgaben_geaendert.json`: `live_rueckstand_max_s` 9 (Standard 5), `nachhol_sicherung_s` 45 (GDD 30).
- Offen: `ki_zug`-Ereignisse plant noch kein Testsystem (Schlüssel `ki` ist der KI-Stub); Story 023 muss sie planen. Die Prüfsumme-Gleichheit gilt für den Zustand nach `starten()`; Läufe prüfen spätere Stories.
- Review: keine BLOCKING-Befunde; ein kleiner ADVISORY (fehlender Doc-Kommentar an `KERN_REGELN`) behoben.
- story-done: COMPLETE WITH NOTES (Smoke-Bericht fehlt, ADVISORY). Status bleibt In Progress, bis der Koordinator den Smoke-Bericht schreibt oder das Gate erlässt.

Koordinator 2026-12-13: Das Smoke-Gate für Config/Data ist hier ADVISORY (`testing.strict` nicht gesetzt). Die Fixtures sind durch die grüne Gesamtsuite (929 Tests, Exit 0) und die neun Tests der Fabrik belegt; ein eigener Smoke-Bericht entfällt. Status damit Complete.
- Review 2026-12-13 (unabhängig), behoben: `sz_bauen` gab die Klasse-B-Werte nicht an den Kern; SZ lief mit `live_rueckstand_max_s` 0 und ohne Uhr-Prüfung, obwohl der ADR-Nachtrag das dem Testgerüst zuweist. Neuer Parameter `klasse_b_datei` (Standard `kern_regeln.json`), Setter-Aufrufe in `sz_bauen`, ein Test.
- Review zum Rückgabetyp: `SzAufbau` statt `Kern` ist richtig, weil Tests Uhr, Speicher und Termine brauchen; ein reiner Kern würde sie über Kern-Interna suchen lassen. Der Wortlaut „liefert einen Kern“ im AC ist damit sinngemäß erfüllt (`aufbau.kern`); die Story sollte ihn bei Gelegenheit angleichen.
- Review, ADVISORY (offen): (1) `welt_seed` liegt nur im Bündel, der Kern nimmt noch keinen Seed an; der Prüfsummen-Test sieht den Seed nicht und hat keine Gegenprobe (R1 gegen R2 oder anderer Seed ergibt andere Summe). Mit Story 014 und der Gründung nachziehen. (2) `_zahl`/`_json` prüfen mit `assert`; in Release-Läufen entfielen sie, vertretbar für Testhilfe. (3) `vorgaben_geaendert.json` hat kein `uhr_plausibel_s`.
