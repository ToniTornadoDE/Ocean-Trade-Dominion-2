# Story 005: Platzwahl je Hafen: Sektoren, Bahnenband und Dichte-Stufe

> **Epic**: Karte und Netzdarstellung
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: L
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories karte`)

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 10; Formeln `platz_kosten`, `dichte_stufe`; Edge Cases „Platz“; AC-4, AC-5, AC-16)
**Requirement**: `TR-karte-006` (Rechnung je Hafen; die Aufteilung in Schritte liegt in Story 006)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Platzwahl für genau einen Hafen als reine Funktion: feste Elemente, dann Engpass-Marke, Frachtpunkte, Name samt Ereignis-Winkel, zuletzt Reede-Feld, je über 12 Sektoren nach `platz_kosten`; dazu Dichte-Stufe mit Hysterese und der Fall „Ringstapel überlappen“. Ergebnis je Element: Sektor, Dichte-Stufe, Umbruch oder Kürzung.

**ADR Governing Implementation**: ADR-0007: Darstellung (§6 Platzwahl gegen Rechenscheibe)
**ADR Decision Summary**: Die Platzwahl rechnet Häfen in fester Reihenfolge; ein Hafen ist die kleinste, nie geteilte Einheit, und das Ergebnis muss dem eines Laufs am Stück gleichen.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: reine GDScript-Rechnung; Dauer am Referenzgerät offen (KN OQ-1, ADR-0007 Verification Required 1).

**Control Manifest Rules (this layer)**:
- Required: Ergebnis je Hafen hängt nur von Snapshot-Geometrie, Ausschnitt und Daten ab (Voraussetzung für „gleich einem Lauf am Stück“).
- Forbidden: Platzwahl je Bild oder beim Ziehen starten.

---

## Acceptance Criteria

- [ ] **AC-4** (`platz_kosten`) **GIVEN** Rotterdam mit Routen in den Sektoren 0, 1, 3, 4, 10, Landsektoren 2, 5, 6, Name `land` und einem Engpass, **WHEN** die Platzwahl läuft, **THEN** steht die Marke in Sektor 7 und der Name in Sektor 2. Kollidiert die Marke in allen Sektoren, rückt sie zuerst auf der Winkelhalbierenden von Sektor 7 nach außen, dann in den nächstgrößeren routenfreien Sektor; erst wenn beides scheitert, steht sie im Sektor mit den wenigsten Kollisionen. Ohne Engpass steht der Name ebenfalls in Sektor 2. Sind alle 12 Sektoren für den Namen kollidierend, wird er umgebrochen und erst dann gekürzt.
- [ ] **AC-5** (`dichte_stufe`) **GIVEN** einen Hafen, dessen Korridor eine fremde Route berührt, **WHEN** die Platzwahl läuft, **THEN** ist die Stufe 2. Wird die Route entfernt und ist der Korridor nur ohne `dichte_puffer` frei, bleibt Stufe 2; ist er mit Puffer frei, ist die Stufe beim nächsten Lauf 1. Ankünfte und Abfahrten ohne Platzwahl ändern die Stufe nie. Ohne Platz für Reihe und Reede ist die Stufe 3.
- [ ] **AC-16** (Regel 10, Bahnenband) **GIVEN** Rotterdam mit Engpass, **WHEN** die Platzwahl ohne Prognose und mit 3 bestätigten und 1 gewählten Bahn läuft, **THEN** stehen Marke, Frachtpunkte und Name beide Male im selben Sektor.

---

## Implementation Notes

- `platz_kosten = 1000 · kollisionen + 10 · schritte_vorzug + 0,01 · sektor_nr`; Sektor 0 beginnt rechts, Zählung im Uhrzeigersinn; Bildrand mit 12 dp zählt als ein Element (in der Nahsicht der Rand der Welt).
- Vorzug Name: `namen_seite` `land`/`see` über den Sektormittelpunkt im Abstand `vorzug_r`; Vorzug Marke: Mitte der größten zusammenhängenden routenfreien Folge (bei gerader Länge die kleinere Mitte).
- Fest: Hafenkern, Ringstapel (immer vier Ringe), Routen, Korridor der Abfahrtsreihe, Bahnenband `bahnenband` 14 dp auf der Seite gegenüber den Stundenmarken, immer belegt.
- Frachtpunkte wählen ihren Sektor immer, auch bei 0 Punkten, mit der Ausdehnung von 5 Punkten plus Zahl (Entscheidung des Nutzers 2026-11-21).
- Rückfall der Marke nach Engpass und Grundsätze (Edge Cases); Name: wandern, umbrechen, kürzen (Art Bible); gekürzte Namen protokollieren (für Story 017, AC-32).
- `dichte_stufe`: `korridor_l = 3 · rumpf_l_max + 2 · rumpf_luft` (70 dp); Hysterese über `dichte_puffer`. Die Stufe des letzten Laufs ist Eingabe des nächsten.
- Ringstapel-Überlappung über die Formel aus Story 003: beide Häfen zeigen einen Ring und die Ziffer (Liniennetz und Takt AC-85).

---

## Out of Scope

- Story 006: Auslöser, Schritte über mehrere Bilder, Anmeldung beim Host, Übergang 150 ms
- Story 017: Beleg auf 320 × 568 und Stufe-1-Dichte

---

## Files

- `src/anzeige/karte/platzwahl.gd`, `src/anzeige/karte/platzwahl_hafen.gd` (neu)
- `tests/unit/karte/karte_platzwahl_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/karte/karte_platzwahl_test.gd` — must exist and pass.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-003-massstab-versatz-ringe.md`
- Unlocks: `production/epics/karte/story-006-platzwahl-in-schritten.md`
