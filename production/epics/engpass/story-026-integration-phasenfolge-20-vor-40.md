# Story 026: Integration: Wartende gehen vor neu Ankommenden (Phase 20 vor 40)

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 4 Schlusssatz; Edge Case „leere Warteschlange und Ankunft in derselben Sekunde“; AC-12)
**Requirement**: `TR-engpass-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Weil `liegezeit_ende` in Phase 20 und `ankunft` in Phase 40 laufen, gehen Wartende in derselben Sekunde vor neu Ankommenden an den Kai, auch wenn die Einfügefolge der Ereignisse umgekehrt ist. Der Test läuft mit dem echten Schiffe und Reisen.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5 Phasen, §8)
**ADR Decision Summary**: Phasen stehen in der Regeldatei der Ereignisarten; Phase 20 `liegezeit_ende`, Phase 40 `ankunft`; Kommandos laufen in Phase 255.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Ereignisarten nur mit Namen; Phase aus den Regeldaten
- Forbidden: Phasen oder IDs im Code
- Guardrail: Ergebnis hängt nicht von der Einfügefolge ab

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-12** GIVEN Hafen 2 mit 1 Kai, A am Kai mit `liegezeit_ende` t, W1 wartend seit t − 100, C mit `ankunft` in t, eingefügt in der Folge C, A, WHEN t läuft, THEN kommt `kai_freigeben(A)` (Phase 20) vor `kai_anfragen(C)` (Phase 40), W1 ist am Kai, C wartet, `stau_seit` ist t, die Schwere 0.
- [ ] **AC-12 (zusätzlich)** GIVEN zusätzlich W2 wartend seit t − 50, WHEN t läuft, THEN warten danach W2 und C, und `stau_seit` bleibt t − 100.
- [ ] **AC-B1** (Koordinator 2026-12-14 nach Empfehlung, aus engpass/024 AC 3) Das Aufrufprotokoll dieses Tests (ADR-0005 §8, zweiter Test) zeigt, dass Engpass nur die Aufrufpaare der Matrix nutzt: `SchiffeApi` und `WirtschaftApi` hinaus, `EngpassApi` herein, Liniennetz und Fracht nur über Lesesichten; jedes andere Paar lässt den Test scheitern.

---

## Implementation Notes

- Der Test baut `EG-Netz` mit echtem Schiffe und Reisen und dem Aufrufprotokoll. Bei leerer Warteschlange nach Phase 20 und Ankunft in Phase 40 gilt `stau_seit` ab dieser Sekunde neu (Edge Case).
- Ein Lauf mit umgekehrter Einfügefolge muss dasselbe Ergebnis liefern.

---

## Out of Scope

- Story 009: Zuweisungslogik
- Epic `schiffe`: Ereignisse `liegezeit_ende` und `ankunft`

---

## Files

- `tests/integration/engpass/engpass_phasenfolge_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/engpass/engpass_phasenfolge_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-009-kai-freigeben-und-zuweisen.md`, `production/epics/engpass/story-019-lesesicht-paar-und-lage.md`, `production/epics/schiffe/story-016-ankunft-und-kai-anfrage.md`, `production/epics/schiffe/story-017-kai-zugewiesen-loeschen-und-laden.md`, `production/epics/schiffe/story-019-liegezeit-ende-und-abfahrt-reservieren.md` (AC dort: `kai_freigeben` vor `kai_anfragen` in derselben Sekunde)
- Unlocks: `production/epics/engpass/story-030-integration-keine-verklemmung.md`
