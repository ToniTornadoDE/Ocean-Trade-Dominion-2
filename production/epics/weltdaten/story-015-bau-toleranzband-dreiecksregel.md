# Story 015: Bauwerkzeug, Toleranzband und Dreiecksregel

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
**ADR Decision Summary**: Das Bauwerkzeug prüft Toleranzband und Dreiecksregel offline, bricht bei jedem Verstoß ab und nennt Paar, Länge und Bereich beziehungsweise die drei Häfen und beide Summen. Beide Regeln gelten ohne Vorrang und ohne Ausnahme.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Headless-Lauf; keine post-cutoff APIs.

**Control Manifest Rules (this layer)**:
- Required: `toleranz_pm` aus `werkzeug.json`; Verstoß bricht den Build ab und nennt die Betroffenen.
- Forbidden: Wiederholung der Prüfungen auf dem Gerät.
- Guardrail: Dreiecksprüfungen: 660 bei 12 Häfen, 6900 bei 25 Häfen.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Regeln 9 und 12, AC-02, AC-03):*

- [ ] `M`, Paar 1–4, Länge 10000, `toleranz_pm` 150: Die Distanzen 85 und 115 bestehen, 84 und 116 brechen den Build mit Paar, Länge und Bereich ab; das gilt auch bei reiner Darstellungsänderung, die Version bleibt dann gleich.
- [ ] `D`, d(1,2) = 185 und d(2,3) = 220: d(1,3) = 405 besteht, 406 bricht den Build mit den drei Häfen und beiden Summen ab; beide Werte liegen im Band.
- [ ] Die Ausgabe `dreiecke_geprueft` nennt 660 bei einem erzeugten Katalog mit 12 Häfen und 6900 bei 25 Häfen.

---

## Implementation Notes

*Aus GDD Formeln Toleranzband und Dreiecksregel:*

`tools/weltdaten/pruefung_distanz.gd` mit `toleranzband_pruefen` und `dreiecksregel_pruefen`; Ergebnisse als Verstoß-Objekte, die der Lauf in Story 022 zu einem Abbruch macht. Die Formeln stehen im GDD unter „Toleranzband“ und „Dreiecksregel“; dort nachlesen, nicht aus der ADR ableiten. Den Katalog mit 12 und 25 Häfen erzeugt `tests/fixtures/weltdaten/welt_katalog_fabrik.gd` (Story 011); bis dahin baut der Test ihn lokal.

---

## Out of Scope

- Story 022: Aufruf mit allen Optionen und AC-05 (keine Ausnahme).

---

## Files

- `tools/weltdaten/pruefung_distanz.gd`
- `tests/fixtures/weltdaten/geometrie_d.gd` (Fixture `D`)
- `tests/unit/weltdaten_bau/weltdaten_bau_distanz_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten_bau/weltdaten_bau_distanz_test.gd` — must exist and pass

**Status**: [x] Created, 9 Tests grün

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-014-bau-kartenlaenge-startwert.md`
- Unlocks: `production/epics/weltdaten/story-022-bau-werkzeug-lauf.md`

---

## Completion Notes

**Completed**: 2026-12-13
**Kriterien**: 3/3 durch `tests/unit/weltdaten_bau/weltdaten_bau_distanz_test.gd` belegt (9 Tests grün).
- AC-1: `test_band_grenzen_bestehen`, `test_band_ausserhalb_meldet_paar_laenge_bereich`. Der Teil "Version bleibt gleich" gehört zum Versionsspeicher (Story 021, `weltdaten_bau_version_test.gd`); hier ist die Prüfung zustandslos (`test_band_ist_zustandslos_und_wiederholbar`).
- AC-2: `test_dreieck_405_besteht_und_beide_im_band`, `test_dreieck_406_meldet_drei_haefen_und_summen`.
- AC-3: `test_dreiecke_geprueft_12_haefen` (660), `test_dreiecke_geprueft_25_haefen` (6900); der Katalog wird lokal im Test gebaut (Story 011 noch offen).
**Entscheidungen**: Verstöße als innere Klassen `DistanzVerstoss` und `DistanzErgebnis` (globales `Verstoss` in `src/welt/` ist belegt); Ergebnis sammelt alle Verstöße, der Abbruch bleibt Story 022; Paar ohne Länge oder Distanz ergibt Art `fehlt`; Bandgrenzen in der Meldung sind kleinste und größte erlaubte ganze Distanz.
**Offen**: Aufruf aus dem Lauf und Ausgabe `dreiecke_geprueft` im Werkzeugprotokoll (Story 022).

**Review 2026-12-13 (unabhängig)**: Urteil APPROVED WITH SUGGESTIONS, story-done COMPLETE WITH NOTES, Status bleibt Complete. Behoben: `verstoesse` jetzt `Array[DistanzVerstoss]`; `dreiecksregel_pruefen` hatte Zyklomatik 12, die Dreiecksprüfung steht nun in `_dreieck_pruefen`; eine Länge ohne Distanz wird als `fehlt` gemeldet (die Notiz oben behauptete das schon); neue Tests für das Runden der Bandgrenzen (GDD Dakar–Durban 287 bis 387), für die Deckung von gemeldetem Bereich und `im_band` und für Länge ohne Distanz (12 Tests). Offen: Wertebereich der Distanz (30 bis 1000) prüft weder diese Funktion noch ein anderes Werkzeugteil bisher; gehört zu Story 022.
