# Story 026: Integration: Neuer Besuch während „Wird gerechnet“ und Verdrängung

> **Epic**: Nachweis
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/nachweis.md` (Edge Cases „neuer Besuch, während ein Fenster noch Wird gerechnet ist“, „dritter Zwischenstand“; AC-54, AC-76)
**Requirement**: `TR-nachweis-016` (Verdrängung über `zwischenstand_max`); `TR-nachweis-007` (das älteste Fenster zuerst, ein rechnendes Fenster rechnet im neuen Besuch zuerst weiter)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Kern-Seite ist gebaut (Verdrängung und Reihenfolge in `KontrollVerwaltung`, simulationskern/036 und 039). Diese Story prüft mit echtem Kern auf NW-1, dass der Nachweis daraus die richtigen Ergebnisse und die richtige Reihenfolge in der Lesesicht macht.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3 „Reihenfolge“, „Verdrängung (S2-a)“); ADR-0001: Simulationskern (Entscheidung 3)
**ADR Decision Summary**: Es bleibt bei `zwischenstand_max` 2. Ein dritter Zwischenstand macht alle offenen Aufträge des ältesten Fensters „nicht ermittelt“ (Zwischenstand fehlt); fertige behalten ihr Ergebnis; das Fenster wird atomar freigegeben. Der neue Eingriff wird normal angenommen. Das älteste Fenster rechnet zuerst.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless mit echtem Kern und Fake-Scheibe.

**Control Manifest Rules (Feature)**:
- Required: Reihenfolge der Kontrollverläufe: ältestes Fenster zuerst, im Fenster in Log-Reihenfolge, der Verlauf ohne alle zuletzt.
- Forbidden: Nie mehr als ein Kontrollrechner gleichzeitig.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-54, AC-76), auf diese Story zugeschnitten:*

- [ ] **AC-1 Neuer Besuch (GDD AC-54).** GIVEN Fenster F1 steht auf „Wird gerechnet“ und ist das einzige offene Fenster, WHEN ein neuer Besuch beginnt und der Spieler E4 bestätigt, THEN wird E4 angenommen und öffnet F2, F1 rechnet zuerst weiter, und die Lesesicht liefert F1 mit „Nachweis wird gerechnet“ vor F2.
- [ ] **AC-2 Verdrängung (GDD AC-76).** GIVEN NW-1 mit echtem Kern, F1 mit E1 und E2 sowie F2 mit E3, alle mit offenen Aufträgen, wobei der Verlauf von E1 schon fertig ist, WHEN in einem neuen Besuch E5 bestätigt wird, THEN wird E5 angenommen und öffnet F3; es gibt genau 2 Zwischenstände (F2 und F3); der Auftrag von E2 und der Verlauf ohne alle von F1 lauten „nicht ermittelt“ mit „Zwischenstand fehlt“, E1 behält sein Ergebnis, und die Lesesicht gibt alle Ergebnisse von F1 im selben Lesevorgang frei.

---

## Implementation Notes

- AC-1 braucht den Zustand „Wird gerechnet“ (Story 018, offener Punkt zur Quelle).
- Der Hinweis vor dem Verdrängen ist Story 021.

---

## Out of Scope

- Story 021: Hinweis vor dem Bestätigen (GDD AC-77).

---

## Files

- `tests/integration/nachweis/nachweis_besuch_verdraengung_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_besuch_verdraengung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-009-halt-nicht-ermittelt-und-freigabe.md`, `production/epics/nachweis/story-018-zustandsautomat-und-fenster-halten.md`, `production/epics/nachweis/story-020-lesesicht-des-nachweises.md`
- Unlocks: None
