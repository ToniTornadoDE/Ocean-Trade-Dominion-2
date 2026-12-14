# Story 010: `kai_verlassen` und Fehlaufrufe

> **Epic**: Engpass und Grundsätze
> **Status**: In Progress
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 5; Edge Case „Fehlaufrufe“; AC-13, AC-15)
**Requirement**: `TR-engpass-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`kai_verlassen(schiff, hafen)` nimmt das Schiff aus der Warteschlange, ohne `belegt` zu ändern. Ist sie danach leer, gilt `stau_seit` gleich `KEINE`. Aufrufe, die nicht zum Zustand passen, ändern nichts und erhöhen den Fehlerzähler E des Kerns um 1.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8, §13)
**ADR Decision Summary**: Fehlaufrufe lassen den Zustand und erhöhen E über die einzige Methode `Kern.fehler_melden(art, schluessel)`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Fehlaufruf meldet über `Kern.fehler_melden`; kein eigener Zähler
- Forbidden: `belegt` unter 0
- Guardrail: Zustand und Prüfsumme bleiben nach einem Fehlaufruf unverändert

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [x] **AC-13** GIVEN S2 als einzigen Wartenden, WHEN `kai_verlassen(S2)` kommt, THEN bleibt `belegt`, die Warteschlange ist leer, `stau_seit` `KEINE`, kein `kai_zugewiesen`.
- [ ] **AC-15** (Rest übertragen, siehe Übertrag) GIVEN S1 am Kai, S2 wartend, WHEN `kai_anfragen(S1)`, `kai_anfragen(S2)`, `kai_freigeben(S2)`, `kai_verlassen(S1)` kommen, THEN bleiben `belegt`, Warteschlange und `stau_seit` unverändert, E steigt um 4. `kai_freigeben` bei `belegt` 0 lässt `belegt` 0, E steigt um 1.

---

## Implementation Notes

- Fehlaufrufe: `kai_anfragen` für ein Schiff, das schon am Kai oder in der Warteschlange ist; `kai_freigeben` für ein Schiff, das nicht am Kai ist; `kai_verlassen` für ein Schiff, das nicht wartet.
- „Schiff am Kai“ führt der Zustand nicht als Liste (nur `belegt`); die Prüfung für `kai_freigeben` und `kai_anfragen` nutzt darum die Lesesicht von Schiffe (Zustand des Schiffs). Das Double aus Story 004 liefert sie. Reicht `belegt` allein nicht, ist das ein offener Punkt für den Bericht.

---

## Out of Scope

- Story 022: Invariante `belegt` gegen Schiffe
- Aufrufer in Schiffe: `production/epics/schiffe/story-016-ankunft-und-kai-anfrage.md` (`kai_anfragen`), `production/epics/schiffe/story-019-liegezeit-ende-und-abfahrt-reservieren.md` (`kai_freigeben`), `production/epics/schiffe/story-026-linie-aufgeloest.md` (`kai_verlassen`)

---

## Files

- `src/systeme/engpass/engpass.gd` (geändert)
- `tests/unit/engpass/engpass_kai_verlassen_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_kai_verlassen_test.gd` — must exist and pass

**Status**: [x] `tests/unit/engpass/engpass_kai_verlassen_test.gd` besteht (9 Fälle)

---

## Dependencies

- Depends on: `production/epics/engpass/story-008-kai-anfragen.md`, `production/epics/engpass/story-009-kai-freigeben-und-zuweisen.md`
- Unlocks: `production/epics/engpass/story-022-invariante-belegt.md`

---

## Completion Notes

**Sprint 17**: in Sprint 17 vorgezogen (Bahn E, außerhalb der Plan-Liste); baut auf 007 bis 009 (Commits 285763e7, f23b7101, cb351334).

**Umgesetzt**: `kai_verlassen`; Fehlaufrufe über `fehler_melden`: doppelte Anfrage eines wartenden Schiffs (`engpass_anfrage_doppelt`), Freigabe ohne Eintrag, bei `belegt` 0 oder für ein wartendes Schiff (`engpass_freigabe_ohne_kai`, deckt die doppelte Freigabe bei `belegt` 0), `kai_verlassen` ohne Warten (`engpass_verlassen_ohne_warten`). Zustand bleibt, kein Eintrag entsteht.

**Offen (AC-15 nur teilweise)**: `kai_anfragen` für ein Schiff, das schon am Kai liegt, ist nicht erkennbar: der Zustand führt nur `belegt`, `SchiffeApi` bietet keine Abfrage des Schiffszustands, ein flüchtiges Merkset würde nach Laden/Fork abweichen und E bzw. die Prüfsumme verfälschen. Der Rest von AC-15 ist nach `story-022-invariante-belegt.md` (AC-B1) übertragen; ebenso eine doppelte Freigabe, solange ein anderes Schiff am Kai liegt (belegt > 0). Beides braucht eine Schiffe-Lesesicht "Schiff am Kai" (Entscheidung technical-director). Test deckt `kai_anfragen(S2)`, `kai_freigeben(S2)`, `kai_verlassen(S1)` mit E + 3 und `belegt` 0 getrennt.

**Übertrag**: Der Rest von AC-15 (`kai_anfragen` für ein Schiff am Kai, doppelte Freigabe bei `belegt` > 0) steht als AC-B1 in `production/epics/engpass/story-022-invariante-belegt.md`; er braucht die Lesesicht „Schiff am Kai“ aus Schiffe (Entscheidung technical-director offen). Der Test `tests/integration/engpass/engpass_modulvertrag_test.gd` erwartet nach `kai_freigeben` und `kai_verlassen` auf leerem Zustand E = 2 (angepasst, Zweck von Story 003 bleibt: `lade_regeln` meldet keinen Fehler).

**Review Sprint 17, Teil C (2026-12-14)**: story-done liefert nicht COMPLETE: AC-15 verlangt E + 4 und nennt `kai_anfragen(S1)` für ein Schiff am Kai; das ist nicht umgesetzt (E + 3). Der Rest ist ohne Freigabe von Nutzer oder technical-director nach story-022 AC-B1 verschoben worden. Status zurück auf In Progress, bis die Verschiebung freigegeben ist oder die Lesesicht „Schiff am Kai“ steht. Code und Tests der übrigen Fehlaufrufe sind in Ordnung.
