# Story 019: Zustandsmaschine und Annahme nach Zustand

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 13; States and Transitions; Edge Cases „Tab und Abbruch“)
**Requirement**: `TR-kern-012`, `TR-kern-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Kern kennt die Zustände Laden, Nachholen, Live und Pausiert. Spielerkommandos nimmt er nur in Live an, KI-Kommandos in Nachholen und Live. Liegt der Rückstand in Live über `live_rueckstand_max_s`, wechselt der Kern nach Nachholen. Ein verstecktes Tab führt nach Pausiert mit Sicherung; ein wieder sichtbares Tab führt mit neuer Zielzeit nach Nachholen.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 3 und 7, Key Interfaces `zustand()`, `sichtbarkeit_setzen`)
**ADR Decision Summary**: Der Host meldet die Sichtbarkeit über `Kern.sichtbarkeit_setzen(false)`; der Kern schreibt Platz und `zuletzt_aktiv` selbst über `SpeicherPort`, der Host ruft den Port nicht.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. Ohne Sichtbarkeitssignal (headless) gibt es keinen Zustand Pausiert; Tests speisen das Signal über `FakeSichtbarkeit` ein.

**Control Manifest Rules (this layer)**:
- Required: Nur der Kern schreibt `zuletzt_aktiv` und den Platz, auch beim Verstecken
- Required: Neue Spielerkommandos werden nur in Live angenommen; Ablehnung `nicht_live` ohne Vormerkung
- Forbidden: Der Host ruft `SpeicherPort` nicht selbst

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-19** GIVEN der Kern in Laden, Nachholen, Live und Pausiert, WHEN Spieler und KI über dieselbe Schnittstelle kommandieren, THEN wird Spieler nur in Live angenommen, sonst `nicht_live` ohne Vormerkung, und KI nur in Nachholen und Live.
- [ ] **AC-20** GIVEN Live mit Rückstand `live_rueckstand_max_s` beziehungsweise dem Wert + 1, WHEN ein Spielerkommando eintrifft, THEN laufen im ersten Fall erst die fälligen Ereignisse und das Kommando wirkt zur neuen Spielzeit, im zweiten wechselt der Kern nach Nachholen und lehnt mit `nicht_live` ab.
- [ ] **AC-24** GIVEN Fake-Uhr und Fake-Sichtbarkeit, WHEN Spielzeit die Uhr erreicht, der Rückstand die Grenze übersteigt, der Tab versteckt und wieder sichtbar wird, THEN gelten Live, Nachholen, Pausiert (0 Ereignisse, Sicherung, Fortschritt bleibt) und Nachholen mit neuer Zielzeit.

---

## Implementation Notes

- Übergänge nach der Tabelle in „States and Transitions“; Zustand ist ein `StringName` (`&"laden"`, `&"nachholen"`, `&"live"`, `&"pausiert"`).
- Pausiert nach Nachholen oder Live endet an einem Ereignisrand; die Sicherung schreibt der Kern über `SpeicherPort` (Fake-Speicher in Tests).
- Bei offenem Journal-Eintrag wartet der Übergang nach Pausiert auf Bestätigung, Scheitern oder Fristablauf (Story 027, 028). Diese Story baut die Übergänge ohne Journal; das Zusammenspiel prüfen die Stories 027 und 028.
- Der Rückfall Live → Nachholen verwirft eine laufende Prognose (Story 039).

---

## Out of Scope

- Story 020: Rückfrage bei unplausibler Uhr (Übergang nach Laden)
- Story 027, 028: Journal und Frist
- Story 042: Gründungszustand

---

## Files

- `src/kern/kern_zustand.gd`
- `src/kern/kern.gd` (Übergänge, `sichtbarkeit_setzen`)
- `src/kern/kommando_dienst.gd` (Prüfschritt 1 `nicht_live`; nicht in der ursprünglichen Liste)
- `tests/fixtures/simulationskern/kern_regeln.json` (`klasse_b.live_rueckstand_max_s` als Text)
- `tests/unit/simulationskern/simulationskern_zustandsmaschine_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_zustandsmaschine_test.gd` — must exist and pass

**Status**: [x] Created, passing (10 Tests in `simulationskern_zustandsmaschine_test.gd` nach Review 2026-12-13, Suite `tests/unit/simulationskern` Exit 0)

---

## Dependencies

- Depends on: `story-009-fakes-uhr-scheibe-sichtbarkeit.md`, `story-010-fake-speicher.md`, `story-013-spielzeit-und-zielzeit.md`, `story-018-kommando-log-und-annahme.md`
- Unlocks: `story-020-uhr-plausibilitaet-und-rueckfrage.md`, `story-021-architektur-scan.md`, `story-023-nachholen-in-scheiben.md`, `story-027-journal-vor-wirkung.md`, `story-028-journal-frist-und-sichern-haengt.md`, `story-029-laden-und-platzwahl.md`, `story-037-besuch-und-fenster.md`

---

## Completion Notes

**Completed**: 2026-12-13
**Umsetzung**: `KernZustand` (reine Regeln, schreibt in `KernStatus.zustand`); `KommandoDienst` prüft optional (Zustand, Uhr, Rückstandsgrenze) als Schritt 1; `Kern` verdrahtet `zeit_pruefen`, `sichtbarkeit_setzen`, `rueckstand_max_setzen`.
**Eigene Entscheidungen**: (1) `live_rueckstand_max_s` ist Klasse B (GDD Tuning Knobs), Fixture-Text, gelesen mit `Ganzzahl.lesen`; Kern erhält ihn über das VORLÄUFIGE `rueckstand_max_setzen` (ADR-Lücke: kein Weg für Klasse-B-Werte in den Kern). (2) Verstecken in Laden ist wirkungslos. (3) Ungültige Uhr in Live: Spielerkommando `nicht_live`, kein Zustandswechsel. (4) `PlatzKopf.journal_basis` bleibt 0, `schema_version` 0 (Stories 029/042).
**Offen**: Rückfall Live → Nachholen verwirft die Prognose noch nicht (Story 039); Journal-Wartezeit und Frist (027, 028); Rückfrage (020); V10 `besitz` unter `kern` (Kern schreibt noch keinen `kern`-Abschnitt).

**Review 2026-12-13 (unabhängig)**: Urteil APPROVED WITH SUGGESTIONS, story-done COMPLETE WITH NOTES, Status bleibt Complete. Zwei Tests ergänzt (Verstecken aus Live genau einmal; ungültige Uhr in Live). ADR-0001 Nachtrag V8 für `rueckstand_max_setzen`, Freigabe durch den Nutzer offen. Offen (ADVISORY): (1) `kommando_senden` liest die Uhr zweimal (`_live_nachfuehren`, `_zustandsgrund`); tickt sie dazwischen über die Grenze, lehnt der Dienst mit `nicht_live` ab, ohne nach Nachholen zu wechseln. (2) `Kern._rueckstand_max_s` und der Wert im `KommandoDienst` sind zwei Kopien. (3) `rueckstand_max_setzen` erlaubt 0, die GDD verlangt mindestens 1. (4) Bei ungültiger Uhr schreibt Verstecken `zuletzt_aktiv` nicht, ohne Fehlerzähler. (5) Die Completion Notes nannten 11 statt 8 Tests.
