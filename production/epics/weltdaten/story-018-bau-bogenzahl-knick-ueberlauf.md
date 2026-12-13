# Story 018: Bauwerkzeug, Bogenzahl, Knick und Überlauf-Warnung

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Das Werkzeug prüft nur die gesetzten Bögen: höchstens zwei, bei zwei ohne Knick über `knick_max` am Verbindungspunkt, und warnt bei Kontrollpunkten in Verlängerung hinter einem Hafen. Zwei Bögen über Land oder drei Bögen sind unzulässig.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Headless-Lauf; keine post-cutoff APIs.

**Control Manifest Rules (this layer)**:
- Required: `knick_max` aus `werkzeug.json`; Abbruch nennt Paar und Winkel; Warnung läuft ohne Abbruch.
- Forbidden: Prüfung auf dem Gerät.
- Guardrail: Die Arbeitsregel „zwei Bögen nur, wo einer nicht reicht“ prüft das Werkzeug nicht.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Regel 11, AC-07, AC-30, AC-09):*

- [x] Ein Paar mit drei Bögen oder mit zwei Bögen über Land bricht den Build ab; ein oder zwei Bögen über Wasser bestehen, auch wenn einer gereicht hätte.
- [x] Zwei Bögen mit Verbindungspunkt (200,200) und erstem Kontrollpunkt (100,200): zweiter Kontrollpunkt (300,200) und (300,208) bestehen, (300,210) bricht den Build mit Paar und Winkel ab.
- [x] Ein Kontrollpunkt in Verlängerung der Strecke hinter einem Hafen lässt den Build gelingen, und eine Warnung nennt das Paar; ein Kontrollpunkt auf dem Verbindungspunkt bricht ab.

---

## Implementation Notes

*Aus GDD Regel 11 und Edge Cases:*

`tools/weltdaten/bogen_pruefung.gd` mit `bogenzahl_pruefen`, `knick_pruefen`, `ueberlauf_pruefen`. Der Winkel am Verbindungspunkt ist die Richtungsabweichung zwischen Strecke (erster Kontrollpunkt → Verbindungspunkt) und Strecke (Verbindungspunkt → zweiter Kontrollpunkt) in Grad; Rechnung in Double, Vergleich mit `knick_max` 5.

---

## Out of Scope

- Story 022: Warnungen im Lauf ausgeben.

---

## Files

- `tools/weltdaten/bogen_pruefung.gd`
- `tools/weltdaten/werkzeug.json` (+ `knick_max` 5) und `werkzeug_konstanten.gd` (+ Feld, Bereich 2 bis 15)
- `tests/unit/weltdaten_bau/weltdaten_bau_boegen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten_bau/weltdaten_bau_boegen_test.gd` — must exist and pass

**Status**: [x] Created, passing (Suite Exit 0)

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-014-bau-kartenlaenge-startwert.md`, `production/epics/weltdaten/story-017-bau-land-kollision.md`
- Unlocks: `production/epics/weltdaten/story-022-bau-werkzeug-lauf.md`

---

## Completion Notes

**Completed**: 2026-12-13. Suite `tools/ci/run-tests.sh` Exit 0; Review: APPROVED.

- Prüfklasse `BogenPruefung` mit inneren Klassen `BogenBefund` und `BogenErgebnis` (Verstöße und Warnungen getrennt).
- Zwei Bögen über Land prüft `LandPruefung` (Story 017); `bogenzahl_pruefen` zählt nur (>2 bricht ab). AC 1 belegt der Test über beide.
- Entscheidungen: Winkel per `atan2` in Double, Vergleich `> knick_max`. Kontrollpunkt auf dem Verbindungspunkt (einer der beiden) bricht ab. Verbindungspunkte ungleich bricht ab (ADR-0004). Überlauf: exakte Ganzzahlrechnung, nur Hafenenden (erster Bogen hinter A, letzter hinter B), K auf Endpunkt warnt nicht.
- Offen: Ausgabe der Warnungen im Lauf (Story 022).

## Review-Nachtrag (unabhängig, 2026-12-13)
**Code-Review**: APPROVED WITH SUGGESTIONS. **story-done**: COMPLETE WITH NOTES, Status bleibt Complete. Reviewed by: lead-programmer.
- AC 1 bis 3 durch `weltdaten_bau_boegen_test.gd` belegt (Knick 0, 8 gültig, 210 bricht mit Paar und Winkel; Überlauf warnt ohne Abbruch; Kontrollpunkt auf Verbindungspunkt bricht ab). AC 1 „zwei Bögen über Land“ liegt in `LandPruefung` (Story 017), der Test ruft sie auf.
- Hinweis: Eine Beispielrechnung der AC (Winkel 4,57 und 5,71 Grad) stimmt mit `atan2` überein. Keine Randfälle offen; K auf Endpunkt A oder B warnt bewusst nicht.
- Eigene Entscheidungen bleiben wie in den Completion Notes (Kontrollpunkt auf Verbindungspunkt bricht ab; ungleiche Verbindungspunkte brechen ab) · kept 2026-12-13
