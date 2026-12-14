# Story 031: Zweite Instanz und Generation

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 26; Edge Cases „zweiter Tab“)
**Requirement**: `TR-kern-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein zweiter Tab beansprucht beim Laden die nächsthöhere Generation und gewinnt damit. Findet ein Tab eine höhere Generation als seine eigene, schreibt er nicht mehr, geht nach Pausiert, verlässt diesen Zustand nur durch Neuladen und meldet „woanders geöffnet“. Das gilt auch für Journal-Einträge.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§4 Wächter, §6)
**ADR Decision Summary**: Wächterlesen und Schreiben liegen in derselben Transaktion; ist der gelesene Wert höher als die eigene Generation, bricht die Brücke ab und meldet `woanders_geoeffnet`.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zwei Kern-Instanzen teilen sich einen `FakeSpeicher` (Story 010). Der Test bildet die Atomarität des echten Wächters im Fake nach; die Atomarität selbst belegt der Abbruchtest am iPhone im Spielstand-Epic.

**Control Manifest Rules (this layer)**:
- Required: Jeder Tab beansprucht beim Laden eine eigene Generation; alle Sicherungen und Journal-Einträge tragen sie
- Required: Ein Eintrag mit niedrigerer Generation als die `journal_basis` des Platzes wird nicht wiedergegeben
- Forbidden: Schreiben nach „woanders geöffnet“

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-45** GIVEN zwei Kern-Instanzen auf einem Fake-Speicher, WHEN die erste eine höhere Generation schreibt, THEN schreibt die zweite bei ihrem nächsten Versuch nichts, geht nach Pausiert und meldet „woanders geöffnet“.
- [x] **AC-66** GIVEN zwei Tabs auf einem Fake-Speicher, WHEN der zweite lädt und der erste danach ein Kommando gibt, THEN steht die höhere Generation vor dem ersten Lesen des zweiten Tabs fest, der erste lehnt mit `nicht_gesichert` ab, das Journal enthält keinen doppelten Log-Index, und ein Eintrag mit niedrigerer Generation als die `journal_basis` des Platzes wird beim Laden nicht wiedergegeben.

---

## Implementation Notes

- Gegenprobe: eine einzelne Instanz schreibt ohne Fehler.
- Der Status „woanders geöffnet“ erscheint in `kern_status()`; die UI gehört der Entscheidungs-Oberfläche.

---

## Out of Scope

- Spielstand-Epic: der echte Wächter in IndexedDB
- Story 042: `woanders_geoeffnet` bei der Gründung

---

## Files

- `src/kern/kern.gd` (Wechsel nach Pausiert und „woanders geöffnet“ in `kern_status()`; nachgetragen bei der Planung von Sprint 13, 2026-12-14)
- `src/kern/generation.gd`
- `tests/integration/simulationskern/simulationskern_zweite_instanz_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_zweite_instanz_test.gd` — must exist and pass

**Status**: [x] `tests/integration/simulationskern/simulationskern_zweite_instanz_test.gd`, 5 Tests, grün

---

## Dependencies

- Depends on: `story-030-laden-und-journal-wiedergabe.md`
- Unlocks: None

---

## Completion Notes

**Completed**: 2026-12-14. Suite 1658 Tests grün (Exit 0).

- Neu: `src/kern/generation.gd` (`Generation`, Wächter des Kerns): hört `SpeicherPort.geschrieben`; `woanders_geoeffnet` bei irgendeinem Schreibauftrag setzt das Flag und sendet einmal `woanders_gemeldet`.
- `src/kern/kern.gd`: Kern legt `Generation` in `_init` an; bei der Meldung `sichern_haengt()` (Pausiert, gesperrt bis Neuladen) und `kern_status().grund = &"woanders_geoeffnet"` (`Kern.GRUND_WOANDERS`); Zugriff `woanders_geoeffnet()`. In Laden ohne Zustandswirkung.
- Bereits vorhanden und genutzt, nicht doppelt gebaut: Journal-Weg lehnt bei Nicht-ok mit `nicht_gesichert` ab (Story 027); `FakeSpeicher.teilen()` mit Wächter; `JournalWiedergabe.auswaehlen` filtert nach `journal_basis` (Story 030); `GruendungAblauf` L11 (Story 042, außerhalb).
- Entscheidung: „woanders geöffnet“ nutzt die Sperre von „Sichern hängt“ (`KernZustand._haengt`), damit Zeigen und Rückfrage gesperrt sind, ohne `kern_zustand.gd` zu ändern; nur der Grund unterscheidet sich.
- Offen: Gründung (`zur_gruendung`) hebt die Sperre auf; Behandlung bei „woanders“ gehört Story 042. Atomarität des echten Wächters: iPhone-Abbruchtest im Spielstand-Epic.

**Review 2026-12-14 (unabhängig)**: Code-Review APPROVED WITH SUGGESTIONS, story-done COMPLETE WITH NOTES. Die Sperre von „Sichern hängt“ für „woanders“ mitzunutzen ist sicher (`sichern_haengt()` gibt false in Laden und bei gesetzter Sperre, der Grund wird nur beim Wechsel gesetzt). Lücke: `_uhr_lesen` überschreibt den Grund bei ungültiger oder unplausibler Uhr; Laden und Gründung melden „woanders“ nicht erneut. Beides in `kern.gd`, als AC-B5 und AC-B6 in simulationskern/050.
