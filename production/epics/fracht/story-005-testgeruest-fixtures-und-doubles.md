# Story 005: Testgerüst: Fixtures, `ZW-Stub` und Doubles

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Config/Data
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Acceptance Criteria, Testvoraussetzungen)
**Requirement**: `TR-fracht-003`, `TR-fracht-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Logic-ACs dieses Epics brauchen gemeinsame Testdaten und Doubles. Die Story liefert die Fixtures `FN-Welt12`, `WP`, `WG` und die Regeldaten `R0` als Dateien, den reihenfolgeunabhängigen `ZW-Stub` für `zufall_wert` sowie `SR-Double` (Schiffe und Reisen) und `WA-Double` (Wirtschaft und Abrechnung).

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Fakes, Test-Seams, §4)
**ADR Decision Summary**: gdUnit4 headless, Fakes für die Ports und Test-Seams statt echter Zeit und echten Zufalls; Fixtures sind Konstantendateien oder Fabrikfunktionen, nie inline eingestreute Zahlen.
**ADR Version**: 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: gdUnit4 headless; die Befehlszeile steht in `.claude/docs/coding-standards.md` (CI/CD Rules). Version und Kompatibilität des Addons mit 4.7.2 sind beim Einrichten zu prüfen.

**Control Manifest Rules (this layer)**:
- Required: Fixtures als Konstantendateien; Tests deterministisch und unabhängig
- Forbidden: echte Seeds in ACs, Aufrufreihenfolge-Abhängigkeit im Stub
- Guardrail: kein Datei-, Datenbank- oder Netz-Zugriff in Unit-Tests außer dem Lesen der Fixtures

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`, Testvoraussetzungen:*

- [x] `FN-Welt12` bildet die 12 Häfen mit Kennungen 1 bis 12, Regionen, `aufkommen` und `basis` der Startwerte-Tabelle; `WP` und `WG` legen die Linien in der im GDD genannten Anlegereihenfolge an, sodass `quelle(L) < quelle(Q) < quelle(M)` gilt.
- [x] `ZW-Stub` ist eine reine Funktion von (`quelle`, Ereignisart, Index): erst die Tabelle des ACs, sonst der Rückfallwert `w = (index · 2654435761 + quelle · 40503 + art_nr · 97) mod 2^32`; er protokolliert jeden Aufruf als (`quelle`, Art, Index).
- [x] `SR-Double` ruft die vier Fracht-Methoden mit vorgegebenen Werten und ruft nach jedem Anlegen einer Linie `linie_bedient(linie, ja)`, sofern der Test nichts anderes setzt; `WA-Double` protokolliert jeden Aufruf `fracht_abgeliefert(besitzer, herkunft, ziel, menge)`.

---

## Implementation Notes

- Fixtures liegen in `tests/fixtures/fracht_und_nachfrage/` (Pfad aus dem GDD); die Test-Suites selbst liegen im Epic-Testroot `tests/unit/fracht/` und `tests/integration/fracht/`.
- Ein Selbsttest des Stubs ruft ihn zweimal in vertauschter Reihenfolge und erwartet gleiche Werte.
- Der Stub ersetzt den Zufallsport des Kerns über die Fakes aus Epic `simulationskern` (Stories 009 bis 012).
- Die echten Linien für `WP` und `WG` entstehen über das System Liniennetz aus Epic `liniennetz`; bis dessen Stories bereit sind, trägt die Fixture die Linienlisten nur als Daten.

---

## Out of Scope

- Die ACs, die diese Fixtures nutzen (Stories 006 bis 030)
- Das Standardszenario `SZ` des Simulationskerns (Epic `simulationskern`, Story 012)

---

## Files

- `tests/fixtures/fracht_und_nachfrage/fn_welt12.gd`
- `tests/fixtures/fracht_und_nachfrage/regeldaten_r0.gd`
- `tests/fixtures/fracht_und_nachfrage/netz_wp.gd`
- `tests/fixtures/fracht_und_nachfrage/netz_wg.gd`
- `tests/fixtures/fracht_und_nachfrage/zw_stub.gd`
- `tests/fixtures/fracht_und_nachfrage/sr_double.gd`
- `tests/fixtures/fracht_und_nachfrage/wa_double.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**:
- Config/Data: smoke check pass (`production/qa/smoke-*.md`)

**Status**: [x] Selbsttest `tests/unit/fracht/fracht_testgeruest_test.gd` (9 Fälle, grün). Smoke-Datei `production/qa/smoke-*.md` nicht angelegt (ADVISORY).

---

## Dependencies

- Depends on: `production/epics/fracht/story-001-ladung-kennung-zustand.md`, `production/epics/fracht/story-002-modulgeruest-und-api.md`; Epics `production/epics/simulationskern/EPIC.md`, `production/epics/liniennetz/EPIC.md`, `production/epics/weltdaten/EPIC.md`
- Unlocks: Stories 006 bis 030

---

## Completion Notes

**Completed**: 2026-12-14 (COMPLETE WITH NOTES)
**Dateien**: Fixtures in `tests/fixtures/fracht_und_nachfrage/`: `fn_welt12.gd` (`FnWelt12`), `regeldaten_r0.gd` (`RegeldatenR0`, Datei so benannt, Story-Liste hatte denselben Namen), `netz_wp.gd` (`NetzWp` mit `LinienDef`), `netz_wg.gd` (`NetzWg`), `zw_stub.gd` (`ZwStub`), `sr_double.gd` (`SrDouble`), `wa_double.gd` (`WaDouble`); Test `tests/unit/fracht/fracht_testgeruest_test.gd`.
**AC-Belege**: AC-1 durch `test_ac1_welt12_*`, `test_ac1_r0_*`, `test_ac1_wp_*`, `test_ac1_wg_*`; AC-2 durch `test_ac2_stub_*` (Formel, Tabelle, Protokoll, vertauschte Reihenfolge); AC-3 durch `test_ac3_sr_double_*`, `test_ac3_wa_double_*`.
**Entscheidungen**:
- Linien von WP und WG nur als Daten (`LinienDef`, Anlegereihenfolge); das Anlegen über Liniennetz machen die Integrationstests.
- `SrDouble` hält eine `FrachtApi` und bietet `holen`, `abgeben`, `zurueck`, `bedient_melden`, `nach_anlegen` (meldet `linie_bedient(linie, ja)`, per `bedient_setzen` oder `standard_bedient` änderbar).
- `WaDouble` erbt `WirtschaftApi` und protokolliert `fracht_abgeliefert` als `Ablieferung`.
- `ZwStub` ist eine eigene Klasse mit `zufall_wert(quelle, art, index)`; er hängt noch an keinem Port des Kerns (Zufall ist dort statisch). Die Anbindung gehört den Stories, die Fracht-Ereignisse bauen.
- `R0` führt `teu_je_punkt` 120 (Tuning-Knob, nicht in der GDD-Zeile von R0).
**Offene Punkte**: Die 66 Distanzen der echten 12 Häfen liegen in keiner Datei; `FnWelt12` kennt nur die 11 Paare aus dem GDD Weltdaten, `distanz` liefert sonst 0. Nachliefern, sobald die echten Regeldaten der Weltdaten stehen. `FnWelt12` hat deshalb noch kein `welt_abschnitt`.
**Suite**: `bash tools/ci/run-tests.sh` Exit 100 wegen fremder Suites (siehe Bericht); alle Fälle dieser Story grün.
