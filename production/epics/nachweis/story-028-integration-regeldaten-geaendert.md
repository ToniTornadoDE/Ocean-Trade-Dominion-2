# Story 028: Integration: Regeldaten geändert ergibt „Regeln geändert“

> **Epic**: Nachweis
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/nachweis.md` (Regel 12; Edge Case „Regeldaten zwischen Zwischenstand und Rechnung geändert“; AC-59 erster Satz)
**Requirement**: `TR-nachweis-009` (Grund „Regeln geändert“)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Hat ein Spielstand eine andere `regeldaten_version` als der Build, verwirft der Lader Zwischenstände und offene Aufträge; der Kern meldet jeden mit `kontrolle_nicht_ermittelt(…, regeldaten_geaendert)` (simulationskern/041). Diese Story prüft mit echtem Kern, dass der Nachweis daraus „nicht ermittelt (Regeln geändert)“ macht. Der Gegenfall (Klasse-B-Änderung verwirft nichts) liegt in Story 004.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3 „Regeldaten-Wechsel (W15)“); ADR-0002: Spielstand und Speicher-Port (§9 Ladefolge); ADR-0004: Regeldaten (Abdruck und `regeldaten_version`)
**ADR Decision Summary**: Bei anderer `regeldaten_version` verwirft der Lader Zwischenstände und offene Aufträge; der Kern meldet jeden verworfenen Auftrag nach `zuruecksetzen` mit Grund „Regeldaten geändert“. Ein Versionssprung kostet höchstens die offenen Nachweise von 2 Fenstern.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-16 (ADR-0002); 2026-11-23 (ADR-0004)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless mit Fake-Speicher und zwei Regeldaten-Ständen.

**Control Manifest Rules (Feature)**:
- Required: Bei Regeldaten-Wechsel verwirft der Lader Zwischenstände und offene Aufträge; Ergebnis „nicht ermittelt“ mit Grund „Regeldaten geändert“ (ADR-0006 §3).

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-59), auf diese Story zugeschnitten:*

- [ ] **AC-1 Regeln geändert (GDD AC-59, erster Satz).** GIVEN E1 und eine Änderung der Klasse-A-Regeldaten zwischen Zwischenstand und Rechnung, WHEN der Spielstand geladen wird und der Nachweis fertig wird, THEN lautet E1 „nicht ermittelt“ mit Grund „Regeln geändert“, ohne Stufe und Betrag, und das Fenster wird freigegeben.
- [ ] **AC-2 Fertige Fenster bleiben.** GIVEN ein schon freigegebenes Fenster im selben Spielstand, THEN behält es nach dem Laden mit geänderten Regeldaten alle Ergebnisse.

---

## Implementation Notes

- Reihenfolge auf Kernseite: zuerst `zuruecksetzen(fensterdaten)`, dann je Auftrag `kontrolle_nicht_ermittelt` (`RegelWechsel.auftraege_verwerfen`).

---

## Out of Scope

- Story 004: Klasse-B-Änderung verwirft keinen Zwischenstand (AC-59 zweiter Satz).

---

## Files

- `tests/integration/nachweis/nachweis_regeldaten_geaendert_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_regeldaten_geaendert_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-009-halt-nicht-ermittelt-und-freigabe.md`, `production/epics/nachweis/story-022-fensterdaten-im-spielstand.md`, `production/epics/simulationskern/story-041-regeldaten-aenderung-beim-laden.md`
- Unlocks: None
