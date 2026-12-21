# Story 013: Einstieg: Element-Rechtecke, Führungsring und Ruf „Welt“ von System 19

> **Epic**: Karte und Netzdarstellung
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories karte`)

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (States „Einstieg“, Übergang „Welt“ von 19, Nachzug N9; Ebenen 13 und 14; AC-27, AC-40)
**Requirement**: `TR-karte-008` (Ruf-Eingänge Einstieg und Welt von 19; Ausgang Element-Rechtecke in Bildschirm-dp, auch für Rumpf und Frachtpunkte)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

System 19 ruft Abdeckung und Führungsring für ein Element (Hafen, Linie, Rumpf, Frachtpunkte eines Hafens, Brennpunkt-Marke oder keines) und vor einem Teil „Welt“. Die Karte liefert das Rechteck des Elements in Bildschirm-dp, legt die neutrale, höhere Abdeckung und lässt nur das Element samt Ring frei.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1, Ruf-Schnittstellen; §7 Eingabe-Sperre über `EingabeSperre`)
**ADR Decision Summary**: Der Einstieg sendet keine Kommandos und liest nur; die Karte antwortet mit Darstellungsdaten (Rechteck) und hält den Einstieg-Zustand selbst.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Rechtecke in Bildschirm-dp nach Versatz und Maßstab; keine Engine-API nach dem Stichtag außer der Eingabe-Sperre (`focus_behavior_recursive`, 4.5).

**Control Manifest Rules (this layer)**:
- Required: Lesen nur über Snapshots; ein zentraler Knoten `EingabeSperre` regelt den Vorrang der Sperren.
- Forbidden: Referenz auf `KommandoPort`.

---

## Acceptance Criteria

- [ ] **AC-27** (Einstieg, 19) **GIVEN** `FAKE_19` ruft den Führungsring für Hafen Hamburg, **WHEN** die Karte antwortet, **THEN** liefert sie das Element-Rechteck von Hamburg samt Ringen und Name, und Fokus oder Linienfilter enden (der letzte Ruf gilt).
- [ ] **AC-40** (Integration, Einstieg 19, Nachzug N9) **GIVEN** `KN_M` in der Nahsicht, `FAKE_19`, ein fahrender und ein stehender eigener Rumpf, Hamburg mit 360 TEU wartend, Rotterdam mit 0 TEU, **WHEN** `FAKE_19` „Welt“ ruft, **THEN** steht nach 250 ms die Übersicht. **WHEN** `FAKE_19` danach nacheinander „Einstieg“ mit dem fahrenden Rumpf, dem stehenden Rumpf, den Frachtpunkten von Hamburg, den Frachtpunkten von Rotterdam und ohne Element ruft, **THEN** liefert die Karte je ein Rechteck in Bildschirm-dp: um den Rumpf an seinem `rumpf_ort` zum Zeitpunkt des Rufs, um den Frachtpunkt-Platz von Hamburg und um den von Rotterdam. Die Abdeckung liegt jeweils auf den Ebenen 3 bis 12; frei bleibt nur das gerufene Element samt Führungsring, ohne Element ist nichts frei. Mit 100 TEU und mit 130 TEU in Rotterdam ist dessen Rechteck gleich, und der Zähler der Platzwahl-Läufe bleibt 0. Ein Tipp auf Rumpf oder Frachtpunkte meldet an `FAKE_17` nur Ziele nach Regel 15 (Linie, Hafen), nie Rumpf oder Frachtpunkte. Ob der Ring einem fahrenden Rumpf folgt, prüft dieses AC nicht.

---

## Implementation Notes

- Rechteck der Frachtpunkte ist der Platz aus der Platzwahl (5 Punkte plus Zahl, auch bei 0 TEU); er ändert sich nicht mit der Menge (Story 005).
- Führungsring als Ebene 14, Abdeckung als Ebene 13 mit Freistellungsmaske.
- Einstieg ersetzt Fokus, Linienfilter, Hafenauswahl und Hafenwahl (der letzte Ruf gilt).

---

## Out of Scope

- Einstieg-Epic: Schrittfolge, Texte, Sperre der EO
- Story 010: Nahsicht und Welt von 17

---

## Files

- `src/anzeige/karte/karte_einstieg.gd` (neu), `src/anzeige/karte/karte_abdeckung.gd`
- `tests/integration/karte/karte_einstieg_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/karte/karte_einstieg_test.gd` mit `FAKE_17` und `FAKE_19`, grün.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-010-nahsicht-welt-und-bildmass.md`, `production/epics/karte/story-012-abdeckung-hafenauswahl-hafenwahl-linienfilter.md`
- Unlocks: Einstieg-Epic (Folge-Stories, die die Karte brauchen)
