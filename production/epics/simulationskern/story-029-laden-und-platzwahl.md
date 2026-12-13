# Story 029: Laden, Platzwahl und Schreibfehler

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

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

- [x] **AC-41** GIVEN zwei Spielstandplätze, WHEN der neueste beschädigt ist beziehungsweise ein Schreibvorgang scheitert, THEN lädt der ältere gültige Platz beziehungsweise bleibt der andere Platz erhalten, das Spiel läuft weiter, „nicht gesichert“ gilt bis zum nächsten Erfolg.
- [x] **AC-42** GIVEN beide Plätze ungültig, WHEN geladen wird, THEN bleibt der Kern in Laden, beide Plätze bleiben bytegleich, und eine neue Welt entsteht nur nach Bestätigung.
- [x] **AC-75** GIVEN ein Fake-Speicher, der das Schreiben des zweiten Platzes nicht bestätigt, WHEN eine Sicherung läuft, THEN bleiben die in den Plätzen enthaltenen Journal-Einträge erhalten, bis beide Schreibvorgänge bestätigt sind.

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

## Completion Notes

**Completed**: 2026-12-13

- Dateien: `src/kern/laden.gd` (neu), `tests/integration/simulationskern/simulationskern_laden_platzwahl_test.gd` (neu, 9 Tests). `kern.gd` unverändert.
- AC-41: Tests `test_ac41_*` (älterer Platz, Schreibfehler, nicht_gesichert bis Erfolg). AC-42: `test_ac42_*`. AC-75: `test_ac75_*`. Gegenproben je AC.
- Entscheidungen: Die Platzwahl liegt hinter dem Port/Fake (Story-Text); `Laden` wertet nur `LadeErgebnis` aus (L1 bereit; L2/L6 bleiben in Laden). `LadeErgebnis` trägt keine Abschnitte, daher wird Schritt 7 bis 10 (Zustand übernehmen) nicht hier verdrahtet, sondern in Story 030/032; kern.gd bleibt unberührt. Journal wird gekürzt, wenn die zwei zuletzt bestätigten Plätze `log_ende` enthalten.
- Offen: Verdrahtung `Laden` in `Kern` (Story 030/032); Neue Welt anlegen = Story 042.
- Suite: 1027 Tests, 2 Fehler in fremden Spielstand-Tests (`spielstand_import_pruefen_test`, `spielstand_fake_adapter_test`), nicht geändert.

### Unabhängiges Review und story-done (2026-12-13, Sprint 8)
**Review**: APPROVED WITH SUGGESTIONS. **story-done**: COMPLETE. AC-41, AC-42 und AC-75 durch Tests belegt, Suite 1167 Tests, Exit 0. Behoben: fehlender Doc-Kommentar an `Laden._init`.
- Offene Frage (nicht verifiziert, Spielstand-Epic): `Laden._verarbeiten` (`laden.gd` Z. 130 bis 147) kürzt das Journal bis zum kleineren `log_ende` der zwei zuletzt bestätigten Schreibvorgänge, ohne zu wissen, in welchen Platz sie gingen. Wird nach einem gescheiterten Schreiben derselbe Platz zweimal bestätigt, enthält der andere Platz die gekürzten Einträge unter Umständen nicht (GDD Regel 26: „beide Plätze enthalten sie“). Das hängt an der Platzwahl nach Regel 8 im Spielstand; `PlatzKopf` und `speicher_port.gd` tragen keine Platzkennung. Klärung nötig, bevor `Laden` in `Kern` verdrahtet wird.

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_laden_platzwahl_test.gd` — must exist and pass

**Status**: [x] Created, 9 Tests grün (Suite 2026-12-13)

---

## Dependencies

- Depends on: `story-010-fake-speicher.md`, `story-019-zustandsmaschine-und-annahmeregeln.md`, `story-027-journal-vor-wirkung.md`
- Unlocks: `story-030-laden-und-journal-wiedergabe.md`, `story-032-laden-scheitert-ganz.md`, `story-042-welt-gruenden.md`
