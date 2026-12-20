# Story 014: Determinismus: zweimal gleich, Live gleich Nachholen

> **Epic**: KI-Reederei
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/ki-reederei.md` (Regel 9; Edge Case „Nachholen viele Tage“; AC-30 Z.514, AC-31 Z.515)
**Requirement**: `TR-ki-005`, `TR-ki-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die KI zieht keinen Zufall und rechnet nur in Ganzzahl; gleicher Zustand ergibt dasselbe Kommando. Sie wächst in der Abwesenheit wie in der Anwesenheit (Säule 4). Diese Story beweist es über 8 Tage `KI-Lauf`: zweimal gleich, live gleich nachgeholt, auch mit Tab-Schließen.

**ADR Governing Implementation**: ADR-0001 (Determinismus, Nachholen in Scheiben); ADR-0008 (Golden-Run, Zufallsprotokoll); ADR-0005 (§7)
**ADR Decision Summary**: Der Kern rechnet in Nachholen wie live; der Golden-Run vergleicht Log und Prüfsumme bitgleich.
**ADR Version**: ADR-0001 2026-12-13; ADR-0008 2026-12-07; ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: gdUnit4 headless; keine Wanduhr im Test (Uhr über `UhrPort`).

**Control Manifest Rules (Core Layer)**:
- Required: kein Zufall außer über `zufall_wert`, keine Fließkommazahl im Simulationspfad (Architektur-Scan).
- Required: KI-Kommandos werden in jedem rechnenden Zustand angenommen — Z.351.

---

## Acceptance Criteria

*Aus `design/gdd/ki-reederei.md`, auf diese Story zugeschnitten:*

- [ ] **AC-30** (Z.514) GIVEN `KI-Lauf`, WHEN er zweimal läuft, THEN ergeben beide dieselbe Folge von KI-Kommandos (Zeitstempel, Art, Nutzdaten, Log-Index) und dasselbe P; das Zufallsprotokoll zählt während aller 192 `ki_zug` 0 Aufrufe; der letzte Zufallsindex bleibt für jede Ereignisart mit Quelle `q(K2)` bei −1.
- [ ] **AC-31** (Z.515, Integration) GIVEN `KI-Lauf`, WHEN er einmal live bis +691 200 läuft und einmal ab einem Spielstand bei +0 per Nachholen in Zeitscheiben, THEN enthalten beide genau 192 Züge (+3600 bis +691 200), dieselbe KI-Kommandofolge und dasselbe P; dasselbe gilt für eine dritte Variante mit Tab-Schließen bei +100 000 und +400 000.

---

## Implementation Notes

- Tab-Schließen nach dem Muster der Investitionen-Story 017 (Speichern, neuer Kern, Laden, Nachholen).
- **Folgeauftrag außerhalb dieses Epics:** `ereignisse/story-014` AC-17 lief mit dem KI-Stub (Deviation ADVISORY). Nach dieser Story mit echter KI erneut ausführen; das ist ein Ereignisse-AC, kein KI-AC, und wird hier nur als Freigabe genannt.

---

## Out of Scope

- Fork und Kontrollverlauf (story-015); Messung `ki_zug_us` (story-018).

---

## Files

- `tests/integration/ki/ki_determinismus_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/ki/ki_determinismus_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/ki/story-013-kommandoweg-ohne-journal-und-log-reihenfolge.md`, `production/epics/investitionen/story-017-determinismus-live-nachholen-laden.md`, `production/epics/simulationskern/story-023-nachholen-in-scheiben.md`
- Unlocks: `production/epics/ki/story-015-fork-und-kontrollverlauf.md`; Wiederholung von AC-17 in `production/epics/ereignisse/story-014-integration-unabhaengigkeit-und-determinismus.md`
