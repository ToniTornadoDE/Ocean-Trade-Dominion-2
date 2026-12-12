# Story 011: Kommando `kredit_aufnehmen`

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Core Rule 8; Kommandotabelle; States and Transitions; AC-17, AC-28)
**Requirement**: `TR-wirtschaft-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`kredit_aufnehmen(betrag)` erhöht `kasse` und `schuld` sofort um `betrag`, solange `schuld` danach höchstens den Kreditrahmen erreicht. Die Prüfkette lehnt in dieser Reihenfolge ab: `betrag_ungueltig` (Betrag ≤ 0), `rahmen_ueberschritten`. Der Rahmen liest die Flotte aus der Lesesicht von Schiffe. Die Wirkung bucht eine `kredit`-Zeile in die laufende Periode. Spieler und KI nutzen dasselbe Kommando.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4 Kommandos und Prüfreihenfolge)
**ADR Decision Summary**: `kommando_pruefen` ist wirkungsfrei und prüft in der Reihenfolge der GDD-Tabelle; `kommando_anwenden` wiederholt die vollständige Prüfung und führt die Wirkung in Phase 255 aus.
**ADR Version**: ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Die Kommandoart steht als Name (`StringName`) im Kommando; im Journal und im Kommando-Log steht sie als Name (Befund K1, Commit 99de8804).

**Control Manifest Rules (this layer)**:
- Required: Prüfkette mit einem Test je Grund und einem Fall mit zwei Verstößen; wirkungsfreie Prüfung
- Forbidden: Nummer der Kommandoart im Code; Wirkung in `kommando_pruefen`
- Guardrail: Die Prüfung liest nur die Lesesicht der Flotte, nie den Zustand von Schiffe

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [ ] **AC-17** GIVEN (Flotte, schuld, kasse, betrag) = (1 K, 0, 10 000 000, 3 600 000), (1 K, 1 000 000, 10 000 000, 2 600 001), (1 K, 0, 10 000 000, 0), (keine, 0, 10 000 000, −5), (keine, 0, 10 000 000, 1), WHEN `kredit_aufnehmen` geprüft wird, THEN sind die Ergebnisse angenommen (danach `kasse` 13 600 000 und `schuld` 3 600 000), `rahmen_ueberschritten`, `betrag_ungueltig`, `betrag_ungueltig`, `rahmen_ueberschritten`; jede Ablehnung lässt Log, P und E unverändert.
- [ ] **AC-28** GIVEN `kasse` −300 000, `schuld` 0 und 1 K, WHEN `kredit_aufnehmen(200 000)` kommt, THEN ist `kasse` −100 000, und das Konto bleibt „Im Dispo“; WHEN danach `kredit_aufnehmen(100 000)` kommt, THEN ist `kasse` 0, das Konto „Gedeckt“, `schuld` 300 000, und `kauf_pruefen(1, 1)` antwortet `kasse_reicht_nicht`.

---

## Implementation Notes

- Die Kommandoart heißt `kredit_aufnehmen`; Nummer 30 steht nur in den Regeldaten (Klasse A) und im Ereignisstrom (65 536 + 30).
- Die Rahmenrechnung ist `kreditrahmen` aus Story 005 mit dem Flottenwert aus der Lesesicht (`SchiffeLesesicht`, siehe `production/epics/schiffe/story-030-lesesicht.md`); in Tests stellt der `SR-Lesesicht-Double` die Flotte ein.
- Die Wirkung sättigt über `GeldRechnung` (Story 002); die Buchung der `kredit`-Zeile geht in die laufende Periode (Story 006).
- Die Prüfung ist reine Funktion des Kontos und der Lesesicht; sie ändert weder Zähler noch Zufallsindex.

---

## Out of Scope

- Story 012: `kredit_tilgen`
- Story 013: Prüfsummenvergleich und Journal für alle Kommandos
- Presentation-Epic: Kredit-Sheet (AC-49, AC-53)

---

## Files

- `src/systeme/wirtschaft/wirtschaft.gd` (Prüfung und Wirkung `kredit_aufnehmen`)
- `tests/unit/wirtschaft/wirtschaft_kredit_aufnehmen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_kredit_aufnehmen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-005-formeln-zinsen-tilgung-kreditrahmen.md`, `production/epics/wirtschaft/story-008-modulhuelle-api-und-startzustand.md`, `production/epics/wirtschaft/story-010-kauf-pruefen-und-buchen.md`, `production/epics/simulationskern/story-018-kommando-log-und-annahme.md`
- Unlocks: `production/epics/wirtschaft/story-012-kredit-tilgen.md`, `production/epics/wirtschaft/story-013-pruefketten-wirkungsfrei-und-log-mit-namen.md`
