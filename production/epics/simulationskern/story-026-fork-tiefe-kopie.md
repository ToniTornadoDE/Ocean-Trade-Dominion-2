# Story 026: Fork als tiefe Zustandskopie

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 25, Absatz zu Fork und Ersatz-Seed)
**Requirement**: `TR-kern-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`Kern.fork(art, seed_ersatz)` erzeugt eine unabhängige tiefe Kopie aller Zustandsabschnitte mit eigener Warteschlange, eigenem Log, eigener `KommandoPort`- und `LesesichtPort`-Instanz und eigenem `LesesichtRegister`. Der Fork wirkt nicht auf den Hauptverlauf, schreibt weder in Log, Journal, Speicher noch Ereignisstrom und wird verworfen. Ein Ersatz-Seed tritt in allen Ziehungen des Forks an die Stelle des Welt-Seeds.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 4)
**ADR Decision Summary**: Tiefe Kopie über die Kopierfunktion jedes Moduls; abgeleitete unveränderliche Objekte werden als Referenz geteilt; die Kopie kostet in der Spike-Größe 442 KB rund 0,56 ms.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API außer Packed-Array-Schreiben ohne Setter (4.7): Die Kopie darf keine Elementschreibung verlieren. Kopie und Original rechnen bitgleich weiter (Konzept-Bedingung 11).

**Control Manifest Rules (this layer)**:
- Required: `Kern.fork` kopiert tief; eigene Warteschlange, eigenes Log, eigene `KommandoPort`-Instanz
- Forbidden: Forks berühren Journal, Speicher oder Ereignisstrom; ein Fork ruft nie den `NachweisPort`
- Guardrail: Zustandsspeicher höchstens 15 gleichzeitige Zustände zu je 442 KB

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-34** GIVEN Live mit Fork, in dem KI-Kommandos und 1 000 Prognose-Kommandos laufen und E steigt, WHEN der Fork rechnet und verworfen wird, THEN bleiben Log-Länge, Journal, Ereignisstrom und E des Hauptverlaufs unverändert, seine Prüfsumme gleicht der eines Laufs ohne Fork, und die Spielzeit läuft weiter.

---

## Implementation Notes

- **Lücke im GDD:** Zum Ersatz-Seed (Regel 25: tritt in allen Ziehungen an die Stelle des Welt-Seeds, `ART_PROGNOSE_SEED` als reine Funktion ohne Index-Zähler und ohne E) gibt es kein eigenes AC. Setze es nach dem Text der Regel um; ein ergänzendes AC ist im Abschlussbericht als offener Punkt genannt. Schreibe einen Test dafür, ohne ihn als GDD-AC auszugeben.
- Der Fork-Journal-Schutz: Ein Test setzt einen `FakeSpeicher` ein, der jeden Aufruf zählt, und prüft, dass der Fork 0 Aufrufe auslöst.
- Kommandos im Fork tragen die Art als Namen wie im Hauptverlauf (K1); ein Fork-Log wird nie gespeichert.
- Ein Fork stellt das Fenster `halt_setzen`/`am_halt` bereit (Story 033 nutzt es); hier genügt die Schnittstelle.

---

## Out of Scope

- Story 033: Kontrollverlauf aus einem Fork
- Story 039: Rangfolge der Rechenarbeit für Fork und Kontrollverläufe
- Prognose-Epic: Prognose als Nutzer des Forks

---

## Files

- `src/kern/kern_fork.gd`
- `tests/integration/simulationskern/simulationskern_fork_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_fork_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-014-pruefsumme.md`, `story-018-kommando-log-und-annahme.md`, `story-023-nachholen-in-scheiben.md`
- Unlocks: `story-033-kontrollverlauf-regel-17.md`, `story-039-rangfolge-der-rechenarbeit.md`
