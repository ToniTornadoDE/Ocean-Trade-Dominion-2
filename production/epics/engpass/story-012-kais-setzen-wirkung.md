# Story 012: `kais_setzen`: Teilwirkung

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 6; Edge Cases „Zahl unter `belegt`“, „Zahl erhöht“; AC-9 Teil 2, AC-14)
**Requirement**: `TR-engpass-001`, `TR-engpass-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Teilwirkung setzt `kais` für den Besitzer. Wird die Zahl auf `start_kais` zurückgesetzt, wird die gespeicherte Abweichung gelöscht. Steigt die Zahl, weist das System sofort nach Regel 4 zu. Sinkt sie unter `belegt`, bleiben die Schiffe am Kai bis zum Ende ihrer Liegezeit; neue Zuweisungen gibt es erst bei `belegt < kais`. Zurücksetzen und Senken erreicht seit `kein_rueckbau` nur noch ein Test; im Spiel steigt die Zahl nur.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4, §8)
**ADR Decision Summary**: Die Wirkung läuft in Phase 255 im Kommando des besitzenden Systems; die Teilwirkung wiederholt die vollständige Prüfung.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Wirkung wiederholt die Prüfung aus Story 011; Rückruf `kai_zugewiesen` im selben Schritt
- Forbidden: Rückbau im Spielbetrieb (nur Test über die Teilwirkung)
- Guardrail: Abweichung gleich `start_kais` wird nie gespeichert

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-9 (Teil 2)** GIVEN `E0`, WHEN `kais_setzen(3, 2)`, dann `kais_setzen(3, 1)` angenommen sind (nur im Test), THEN ist der Schlüssel `engpass` bitgleich mit dem neuen Zustand.
- [ ] **AC-14** GIVEN Hafen 2 mit 1 Kai, S1 am Kai, S2, S3, S4 wartend, WHEN `kais_setzen(2, 3)` in T angenommen ist, THEN kommen in T `kai_zugewiesen(S2)` und `kai_zugewiesen(S3)`, S4 wartet. GIVEN 2 Kais belegt und S3 wartend, WHEN `kais_setzen(2, 1)` angenommen ist (nur im Test), THEN bleibt `belegt` 2; erst das zweite `kai_freigeben` weist S3 zu.
- [ ] GIVEN `kais_setzen` mit gleicher Zahl wie die Abweichung, WHEN es wirkt, THEN weist die Wiederholung der Prüfung es als `kais_unveraendert` ab, und der Zustand bleibt.

---

## Implementation Notes

- Nach dem Setzen der Zahl ruft die Wirkung dieselbe Zuweisungsschleife wie `kai_freigeben` (Story 009); kein zweiter Pfad.
- `stau_seit` läuft bei Senkung unter `belegt` weiter; der Engpass ist dann selbst verursacht und wird trotzdem gemeldet.

---

## Out of Scope

- Story 011: Prüfung
- Story 023: Zuweisung beim Laden

---

## Files

- `src/systeme/engpass/engpass.gd`
- `tests/unit/engpass/engpass_kais_setzen_wirkung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_kais_setzen_wirkung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-009-kai-freigeben-und-zuweisen.md`, `production/epics/engpass/story-011-kais-setzen-pruefkette.md`
- Unlocks: `production/epics/engpass/story-023-zuweisung-bei-gestiegenem-start-kais.md`, `production/epics/engpass/story-034-integration-fork.md`
