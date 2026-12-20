# Story 023: Neuladen während „Wird gerechnet“ und Versuche erschöpft

> **Epic**: Nachweis
> **Status**: Blocked — BLOCKED: Der Kern beendet offene Aufträge nach einem Laden mit `kontrolle_nicht_ermittelt(…, zwischenstand_fehlt)`, weil Zwischenstände den Neustart nicht überleben (Doku von `NachweisPort.fensterdaten_lesen`, simulationskern/054 AC-B15, simulationskern/067 „Grenzfall“). TR-nachweis-008 und ADR-0006 §3 („Neuladen oder Absturz: Neustart ab dem Zwischenstand, Versuch + 1“) verlangen persistierte Zwischenstände und Versuchszähler. Entscheidung durch technical-director nötig, ob der Kern Zwischenstände sichert oder TR und GDD angepasst werden
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag, nach der Entscheidung)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/nachweis.md` (States and Transitions, „Wird gerechnet übersteht Neuladen“; Edge Case „Tab während eines Kontrollverlaufs geschlossen“; AC-53)
**Requirement**: `TR-nachweis-008` (Neustart ab Zwischenstand, höchstens `kontroll_versuche_max` Mal; Zwischenstände und Versuchszähler persistiert)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Schließt der Spieler den Tab während eines Kontrollverlaufs, soll der Verlauf beim nächsten Laden neu ab seinem Zwischenstand starten, höchstens dreimal; danach „Versuche erschöpft“. Im heutigen Kern entsteht ein Zwischenstand nach dem Laden nur über den Journal-Weg neu (simulationskern/067 AC-2); liegt der Zwischenstand vor dem geladenen Platz, enden die Aufträge mit „Zwischenstand fehlt“. Die Kern-Seite der Versuche prüft Kern AC-37 (simulationskern/036).

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3 „Zwischenstand“, „Unterbrechungen“); ADR-0002: Spielstand und Speicher-Port (§7, §9; Kontrollverwaltung beim Laden)
**ADR Decision Summary**: Zwischenstände liegen in den Verwaltungsdaten; nach Neuladen oder Absturz startet der Verlauf ab dem Zwischenstand mit Versuch + 1, nach `kontroll_versuche_max` gilt „Versuche erschöpft“. Zurückstellen wegen Drosselung zählt keinen Versuch.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-16 (ADR-0002)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless mit Fake-Speicher; Größe der Zwischenstände (bis 2 × 442 KB, mit vollen Fachsystemen bis 4-mal so viel) ist ein Speicherthema für das Web.

**Control Manifest Rules (Feature)**:
- Required: Kontrollaufträge stehen in den Verwaltungsdaten und gehören nicht zur Prüfsumme.
- Guardrail: Zwischenstände höchstens `zwischenstand_max` 2 × rund 442 KB (ADR-0006 §3).

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-53), auf die Nachweis-Seite zugeschnitten:*

- [ ] **AC-1 Zustand übersteht Neuladen (GDD AC-53, erster Teil).** GIVEN ein Fenster im Zustand „Wird gerechnet“, WHEN der Tab geschlossen und die App neu geladen wird, THEN steht der Eintrag weiter auf „Wird gerechnet“, und der Verlauf startet neu ab seinem Zwischenstand.
- [ ] **AC-2 Versuche erschöpft (GDD AC-53, zweiter Teil).** GIVEN der Verlauf bricht in jedem von 3 Versuchen ab, THEN lautet der Eintrag „nicht ermittelt“ mit Grund „Versuche erschöpft“, und das Fenster wird nach Regel 7 freigegeben.

---

## Implementation Notes

- Nach der Entscheidung: Prüfen, ob die Nachweis-Seite außer dem Grund aus Story 009 etwas braucht (etwa den Zustand „Wird gerechnet“ in den Fensterdaten, Story 022).

---

## Out of Scope

- Kern AC-37: Versuchszähler im Kern.

---

## Files

- `tests/integration/nachweis/nachweis_neuladen_test.gd` (neu)
- je nach Entscheidung Dateien des Kerns (`src/kern/kontroll_verwaltung.gd`, Sicherungsweg)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_neuladen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-022-fensterdaten-im-spielstand.md`
- Unlocks: None
