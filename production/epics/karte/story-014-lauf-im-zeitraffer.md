# Story 014: Lauf im Zeitraffer: gestauchte Karte, Tipp beendet den Lauf

> **Epic**: Karte und Netzdarstellung
> **Status**: Done
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-22 (Done, `/story-done`)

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

- [x] **AC-23** **GIVEN** den Lauf von `FAKE_16`, **WHEN** „Nah“ gerufen wird, **THEN** bleibt die Übersicht; ein Tipp meldet nur „Lauf beenden“.
- [x] **AC-25** (Lauf, 16) **GIVEN** `FAKE_16` ruft Lauf auf `KN_M` mit Engpass, Prognose, Nachweis und fahrenden Rümpfen, **WHEN** gezeichnet wird, **THEN** enthält die Zeichenliste keine Namen, Marken, Frachtpunkte, Bahnen und keine Heckwelle, der Grund ist `#082C38`, und ein Tipp sendet „Lauf beenden“. Meldet `FAKE_16` das Ende, ist die Karte nach 150 ms auf voller Breite, und die Marken setzen nach Engpass und Grundsätze ein.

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

**Status**: [x] Created; grün (siehe Completion Notes)

---

## Dependencies

- Depends on: `production/epics/karte/story-002-zeichenliste-und-ebenenfolge.md`, `production/epics/karte/story-007-gesten-erster-finger.md`
- Unlocks: `production/epics/karte/story-015-rueckkehr-einsetzen-und-nachweis-folge.md`

---

## Completion Notes

**Completed**: 2026-12-22
**Verdict**: COMPLETE WITH NOTES. ACs 2/2 in `tests/integration/karte/karte_lauf_test.gd` (Rufe wie von `FAKE_16`).
AC-23: `test_ac23_nah_im_lauf_bleibt_uebersicht_und_tipp_meldet_nur_lauf_beenden` (Nah ohne Wirkung, Tipp sendet nur
`tipp_im_lauf`, kein `treffer`). AC-25: `test_ac25_lauf_ohne_namen_marken_frachtpunkte_bahnen_auf_petrol_tief_gestaucht`
(KN_M mit allen Zeichenarten: keine Einträge der Ebenen 6, 10, 11, 12; Grund `#082C38`; `stauchung_x` 334/390, Streifen 56 dp;
Tipp meldet „Lauf beenden“) und `test_ac25_nach_ende_in_150_ms_auf_voller_breite_und_petrol_grund` (nach 150 ms
`stauchung_x` 1, Petrol-Grund, Namen und Marken wieder da, Tipp wieder ein Treffer). Dazu reduzierte Bewegung (volle Breite
im ersten Bild), Rümpfe nach `t_lauf` ohne Heckwelle, Lauf beendet Abdeckung sofort und ignoriert Abdeckungs-Rufe, Besuch
beginnt mit `lauf(true)` und mit `ende()` ohne Lauf.
**Tests**: Karte-Suiten (unit + integration) 162 Tests, Exit 0.
**Test Evidence**: Integrationstest oben (Story-Typ Integration; kein Screenshot verlangt).
**Deviations**:
- ADVISORY: Mit der Zeitraffer-Session abgestimmt (2026-12-22): 16 ruft `ende()` immer; folgt es auf `lauf(true)`, beginnt es
  keinen neuen Besuch. `lauf(false)` beendet nur die Lauf-Darstellung (ohne Besuch, ohne Einsetzen).
- ADVISORY: Im Lauf fehlen auch Abdeckung (13) und Führungsring (14); Abdeckungs-Rufe (Fokus, Linienfilter, Hafenauswahl,
  Hafenwahl, Einstieg) sind im Lauf ohne Wirkung („Lauf schließt alle anderen Darstellungen aus“).
- ADVISORY: Während der 150 ms nach dem Ende bleibt das Lauf-Bild (ohne Namen, Marken, Bahnen) und gleitet nur Breite und
  Grund; Namen und Marken setzen danach ein (Einsetzen 200 ms: Story 015).
- ADVISORY: Neue Werte `petrol_tief` und `lauf_ende_ms` in `assets/data/darstellung/karte.json`; `streifen_b` bleibt die
  Konstante `KarteTransform.STREIFEN_B` (Besitz System 16).
- Neu: `KarteLauf` (`src/anzeige/karte/karte_lauf.gd`), `KarteAbdeckung.leeren_sofort()`. Öffentliche Rufe der Karte unverändert
  (`lauf`, `t_lauf`, `ende`, Signal `tipp_im_lauf`).
