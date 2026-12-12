# Story 029: Laden, Platzwahl und Schreibfehler

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 26; Edge Cases „Spielstand und Regeldaten“)
**Requirement**: `TR-kern-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Spielstand liegt in zwei abwechselnd beschriebenen Plätzen; es gilt der gültige Platz mit der höchsten Sicherungsnummer. Diese Story baut die Kern-Seite des Ladens gegen den `SpeicherPort`: Platzwahl, Rückfall auf den älteren gültigen Platz, Verhalten bei beiden ungültigen Plätzen und beim Scheitern eines Schreibvorgangs.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§6, §9 Ladereihenfolge); ADR-0001 Entscheidung 1
**ADR Decision Summary**: Der Kern hängt nur am `SpeicherPort`; die Ladereihenfolge hat elf feste Schritte, kein Journal-Kommando wirkt vor Schritt 11. Ein Platz wird nur am Ereignisrand und ohne offenen Journal-Eintrag geschrieben.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Fake-Speicher beschädigt Plätze auf Zuruf (Story 010). Die echte Kodierung (`LWSS`) liegt im Spielstand-Epic; hier entscheiden der Port und der Fake über „gültig“.

**Control Manifest Rules (this layer)**:
- Required: Die Ladereihenfolge muss genau eingehalten werden
- Required: Sind beide Plätze ungültig, bleibt der Kern in Laden und überschreibt nichts
- Forbidden: eine neue Welt ohne ausdrückliche Bestätigung

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-41** GIVEN zwei Spielstandplätze, WHEN der neueste beschädigt ist beziehungsweise ein Schreibvorgang scheitert, THEN lädt der ältere gültige Platz beziehungsweise bleibt der andere Platz erhalten, das Spiel läuft weiter, „nicht gesichert“ gilt bis zum nächsten Erfolg.
- [ ] **AC-42** GIVEN beide Plätze ungültig, WHEN geladen wird, THEN bleibt der Kern in Laden, beide Plätze bleiben bytegleich, und eine neue Welt entsteht nur nach Bestätigung.
- [ ] **AC-75** GIVEN ein Fake-Speicher, der das Schreiben des zweiten Platzes nicht bestätigt, WHEN eine Sicherung läuft, THEN bleiben die in den Plätzen enthaltenen Journal-Einträge erhalten, bis beide Schreibvorgänge bestätigt sind.

---

## Implementation Notes

- Das Laden führt Schritt 7 bis 10 der Ladereihenfolge auf Kern-Seite aus (Zustand übernehmen, Ableitungen in Systemordnung, Invarianten). Schritte 1 bis 6 gehören dem Spielstand.
- Journal-Einträge entfallen erst, wenn beide Plätze sie bestätigt enthalten.
- Gegenprobe ohne Fehler in jedem Fehlerfall-Test.

---

## Out of Scope

- Story 030: Journal-Wiedergabe
- Story 032: Laden, das ganz scheitert (Schema, Migration)
- Spielstand-Epic: Binärformat und Migrationen

---

## Files

- `src/kern/laden.gd`
- `tests/integration/simulationskern/simulationskern_laden_platzwahl_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_laden_platzwahl_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-010-fake-speicher.md`, `story-019-zustandsmaschine-und-annahmeregeln.md`, `story-027-journal-vor-wirkung.md`
- Unlocks: `story-030-laden-und-journal-wiedergabe.md`, `story-032-laden-scheitert-ganz.md`, `story-042-welt-gruenden.md`
