# Story 036: Zwischenstände, Verdrängung und begrenzte Versuche

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 17 und 18; Edge Cases „Tab in einem Kontrollverlauf geschlossen“)
**Requirement**: `TR-kern-014`, `TR-kern-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Es bestehen höchstens `zwischenstand_max` (2) Zwischenstände. Ein dritter macht alle offenen Aufträge des ältesten Fensters zu „nicht ermittelt“ (`zwischenstand_fehlt`). Bricht ein Kontrollverlauf ab, startet er neu ab seinem Zwischenstand; ein Versuchszähler begrenzt das auf `kontroll_versuche_max` (3), danach gilt das Ergebnis als „nicht ermittelt“ (`versuche_erschoepft`), und kein weiterer Versuch startet.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 3)
**ADR Decision Summary**: Versuche und Status eines Kontrollauftrags führt allein der Kern; er ruft `NachweisPort.kontrolle_nicht_ermittelt` mit dem Grund. Geschlossener Tab oder Absturz: Neustart ab Zwischenstand, ein Versuch mehr.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. Ein Abbruch wird im Test über ein Seam der Kern-Seam-Klasse ausgelöst (nur Testbau, ADR-0008 §6).

**Control Manifest Rules (this layer)**:
- Required: `zwischenstand_max` bleibt 2; Verdrängung macht die Aufträge des ältesten Fensters „nicht ermittelt“
- Required: Der Kern führt `versuche`, `status` und `halt`; Zusammenführen über (`t_z`, `eingriff_id`)
- Forbidden: ein weiterer Versuch nach `kontroll_versuche_max`

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-37** GIVEN ein fehlender Zwischenstand beziehungsweise ein Abbruch in jedem von `kontroll_versuche_max` Versuchen, WHEN der Nachweis abfragt, THEN wirkt der Eingriff normal, das Ergebnis lautet „nicht ermittelt“, und kein weiterer Versuch startet.
- [ ] **AC-38** GIVEN zwei Eingriffe beziehungsweise `zwischenstand_max` + 1 Besuche mit Eingriff, WHEN die Aufträge laufen, THEN entstehen drei Verläufe beziehungsweise wird der älteste Auftrag „nicht ermittelt“, und nie bestehen mehr als `zwischenstand_max` Zwischenstände.

---

## Implementation Notes

- „Drei Verläufe“ bei zwei Eingriffen: einer je Eingriff plus der Verlauf ohne alle.
- Die Lesesicht `verdraengt_bei_naechstem_eingriff` liefert das betroffene Fenster; bei nur einem offenen Fenster meldet sie nichts (Manifest).
- Die Schwellen liest der Test aus der Klasse-B-Datei.

---

## Out of Scope

- Story 033: Ablauf des Kontrollverlaufs
- Story 039: Verhalten bei Drosselung (zählt keinen Versuch)

---

## Files

- `src/kern/kontroll_verwaltung.gd`
- `tests/integration/simulationskern/simulationskern_zwischenstaende_versuche_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_zwischenstaende_versuche_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-033-kontrollverlauf-regel-17.md`
- Unlocks: `story-041-regeldaten-aenderung-beim-laden.md`, `story-045-messung-journal-und-kontrollbauart.md`
