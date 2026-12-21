# Story 014: Lauf im Zeitraffer: gestauchte Karte, Tipp beendet den Lauf

> **Epic**: Karte und Netzdarstellung
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories karte`)

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (States „Lauf (Zeitraffer)“; Edge Case „Nah im Lauf“; AC-23, AC-25)
**Requirement**: `TR-karte-008` (Ruf-Eingänge Lauf, `t_lauf`, Ende von 16; Ausgang „Tipp im Lauf“)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

System 16 ruft beim Öffnen „Lauf“ und gibt je Bild die Zeit des gezeigten Stands. Die Karte steht dann auf Übersicht, in Petrol-Tief, waagrecht gestaucht für den 56-dp-Streifen, ohne Namen, Marken, Frachtpunkte, Bahnen und Heckwelle. Ein Tipp meldet nur „Lauf beenden“. Meldet 16 das Ende, fährt die Karte in 150 ms auf volle Breite.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1, Ruf-Schnittstellen; §3 Zeitraffer über `EreignisstromPort`)
**ADR Decision Summary**: Den Ereignisstrom liest der Zeitraffer, nicht die Karte; die Karte erhält von 16 nur die Lauf-Zeit und zeichnet Rümpfe nach `rumpf_ort` zu dieser Zeit.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Übergang 150 ms als Tween; Stauchung nur über die Transformation aus Story 002.

**Control Manifest Rules (this layer)**:
- Required: Lesen nur über Snapshots; Reduzierte Bewegung nur über den wirksamen Wert.
- Forbidden: Die Karte entnimmt nichts aus dem `EreignisstromPort` (Besitz Zeitraffer).

---

## Acceptance Criteria

- [ ] **AC-23** **GIVEN** den Lauf von `FAKE_16`, **WHEN** „Nah“ gerufen wird, **THEN** bleibt die Übersicht; ein Tipp meldet nur „Lauf beenden“.
- [ ] **AC-25** (Lauf, 16) **GIVEN** `FAKE_16` ruft Lauf auf `KN_M` mit Engpass, Prognose, Nachweis und fahrenden Rümpfen, **WHEN** gezeichnet wird, **THEN** enthält die Zeichenliste keine Namen, Marken, Frachtpunkte, Bahnen und keine Heckwelle, der Grund ist `#082C38`, und ein Tipp sendet „Lauf beenden“. Meldet `FAKE_16` das Ende, ist die Karte nach 150 ms auf voller Breite, und die Marken setzen nach Engpass und Grundsätze ein.

---

## Implementation Notes

- Lauf schließt alle anderen Darstellungen aus (Abdeckung endet).
- Rümpfe im Lauf: `t` = `t_lauf` von 16 (Story 004).
- Reduzierte Bewegung: Ende ohne Übergang; das Einsetzen der Marken nach dem Lauf gehört Story 015.

---

## Out of Scope

- Zeitraffer-Epic: Logstreifen, Ereignisstrom, Halbblatt
- Story 015: Rückkehr-Einsetzen nach „Ende“

---

## Files

- `src/anzeige/karte/karte_lauf.gd` (neu), `src/anzeige/karte/karte.gd`
- `tests/integration/karte/karte_lauf_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/karte/karte_lauf_test.gd` mit `FAKE_16`, grün.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-002-zeichenliste-und-ebenenfolge.md`, `production/epics/karte/story-007-gesten-erster-finger.md`
- Unlocks: `production/epics/karte/story-015-rueckkehr-einsetzen-und-nachweis-folge.md`
