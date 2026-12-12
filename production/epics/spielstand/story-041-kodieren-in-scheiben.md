# Story 041: Kodieren in Scheiben (nur bei Überschreiten von `c_max_us`)

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M (Schätzung unsicher; Auslöser ist das Ergebnis aus Story 040)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§10)
**ADR Decision Summary**: Liegt das Maximum der Kodierdauer über `c_max_us`, gilt der Ausweichweg: Zustandskopie am Ereignisrand, Kodieren in Scheiben aus dem Restbudget nach Live und vor Prognose. Quellen werden am selben Ereignisrand tief kopiert.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Scheiben über `ScheibenPort`; `thread_support=false`, also keine Threads.

**Control Manifest Rules (Foundation)**:
- Required: Der Spielstand kodiert am Ereignisrand und misst die Dauer mit `ScheibenPort.messen_us()`; bei Überschreitung gilt der Ausweichweg.
- Guardrail: Kein Ereignis über `c_max_us` 2 000 µs.

---

## Acceptance Criteria

*Quelle: ADR-0002 §10 und GDD Open Questions (Kodierdauer; „liegt sie über `c_max_us`, Kodieren in Scheiben“); das GDD hat kein eigenes AC außer AC-42.*

- [ ] **Nur wenn Story 040 ein Maximum über `c_max_us` zeigt:** Das Kodieren eines Platzes in Scheiben liefert denselben Block wie das Kodieren in einem Zug (byteweise gleich `platz_st.bin` und mit echten Systemen).
- [ ] Keine Scheibe überschreitet `c_max_us`; die Zustandskopie entsteht am Ereignisrand, die Quellen werden am selben Rand tief kopiert.
- [ ] Zeigt Story 040 kein Überschreiten, wird diese Story mit dem Vermerk „nicht nötig“ und dem Messwert geschlossen; sie ändert dann keinen Code.

---

## Implementation Notes

- Bedingte Story: vor dem Start Story 040 lesen. Die Schätzung M gilt für den Fall, dass sie gebraucht wird, und überschreitet die 4-h-Vorgabe; `/dev-story` teilt sie dann.

---

## Out of Scope

- Story 040: Messung.

---

## Files

- `src/spielstand/platz_schreiber.gd`
- `tests/unit/spielstand/spielstand_kodieren_scheiben_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/spielstand/spielstand_kodieren_scheiben_test.gd` — must exist and pass (nur im Auslösefall)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-040-messung-platzschreiben.md`
- Unlocks: None
