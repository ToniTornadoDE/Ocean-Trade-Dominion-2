# Story 028: Integration: `kurz_laden` mit echtem Fracht und Schiffe

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 7 Bei Stau, Formulas `kurz_teu`; Edge Cases „Höchstmenge trotz fehlender Ladung“, „weniger als `kurz_teu`“; AC-20)
**Requirement**: `TR-engpass-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story prüft `kurz_laden` im Zusammenspiel: Wartet beim Zuweisen ein Schiff desselben Besitzers, lädt das zugewiesene Schiff höchstens `kurz_teu` und liegt kürzer.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8)
**ADR Decision Summary**: Engpass weist Schiff für Schiff zu und ruft nach jeder Zuweisung zurück; das zugewiesene Schiff lädt über Fracht mit der Höchstmenge aus `lade_regeln`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: ganzzahlige Liegezeit `grund_s + je_teu_s · (geloescht + min(geladen, kurz_teu))`
- Forbidden: Fließkomma
- Guardrail: zugewiesenes Schiff sieht die noch Wartenden

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [x] **AC-20** GIVEN `kurz_laden`, ein Y-Schiff (K) mit 100 TEU für Hafen 2 und 200 TEU ladbarer Fracht, WHEN es den Kai bekommt, während S9 wartet, THEN liefert `lade_regeln(1, 2)` 60, es lädt 60 TEU und liegt 2160 s.
- [x] **AC-20 (ohne Wartenden)** GIVEN dieselbe Lage ohne Wartenden, WHEN das Schiff den Kai bekommt, THEN lädt es 120 TEU (2520 s), bei nur 40 TEU Fracht 40 (2040 s); bei `voll_laden` liefert `lade_regeln` `KEINE`.
- [x] **AC-20 (Erhöhung)** GIVEN `kais_setzen` um 2 mit zwei Wartenden, WHEN zugewiesen wird, THEN sieht das erste zugewiesene Schiff den zweiten Wartenden noch.

---

## Implementation Notes

- Die Nachzüge in Fracht Regel 9 und Schiffe `kai_zugewiesen` sind ausgeführt (Testvoraussetzung der GDD).

---

## Out of Scope

- Story 017: Logik von `lade_regeln`
- Story 009: Zuweisung

---

## Files

- `tests/integration/engpass/engpass_kurz_laden_test.gd`
- `tests/integration/engpass/engpass_kurz_laden_test.gd.uid`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/engpass/engpass_kurz_laden_test.gd` OR playtest doc

**Status**: [x] Created, grün (5 Tests)

---

## Dependencies

- Depends on: `production/epics/engpass/story-017-lade-regeln.md`, `production/epics/engpass/story-012-kais-setzen-wirkung.md`, `production/epics/fracht/story-019-ladung-holen-regeln-und-teilen.md`, `production/epics/schiffe/story-017-kai-zugewiesen-loeschen-und-laden.md`
- Unlocks: `production/epics/engpass/story-029-integration-bremse-und-rueckgabe.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing (AC-20, AC-20 ohne Wartenden, AC-20 Erhöhung)
**Deviations**: None. Aufbau mit echtem Engpass, Fracht und SchiffeSystem (Ankunft-Ereignis, Kai über `kai_freigeben` und `kais_setzen`); Liniennetz-API ist der Fake aus `tests/fixtures/schiffe/`. Der Test lief beim ersten Lauf grün; mit bewusst falscher Erwartung (2161 statt 2160) scheiterte er, danach zurückgesetzt.
**Test Evidence**: tests/integration/engpass/engpass_kurz_laden_test.gd (5 Tests, grün). Gesamtsuite: 2965 Tests, Exit 100 wegen fremder Rotfälle (engpass_ladefolge_schritt9_test, weltdaten_mvp_bestand_test, simulationskern_architektur_scan_systeme_test), keiner aus dieser Story.
**Reviewed by**: self, no independent review (Phasen aus code-review/story-done selbst ausgeführt; Engine-Helfer nicht gestartet)

## Calls beyond the design
- Quellen Y/S9/Blocker über `Kennungen`-Bitaufbau (Besitzer 1), Y fragt vor S9 an; S9 ist im Test ein echtes Schiff mit leerem Laderaum, damit `kai_zugewiesen` es kennt · kept 2026-12-15
