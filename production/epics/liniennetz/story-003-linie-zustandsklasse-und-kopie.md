# Story 003: Zustandsklasse der Linie und tiefe Kopie

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Core Rules 1 bis 5, States and Transitions)
**Requirement**: `TR-liniennetz-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Diese Story legt den Zustand fest: die Klasse `Linie` mit ihrer festen Feldliste, die Richtungsdaten (`hin`, `zurueck`) mit `letzte_abfahrt`, `letzte_gefahren` und dem Fenster `abstaende`, den Status Aktiv oder Aufgelöst und den Container aller Linien aufsteigend nach `quelle`. Sie enthält die tiefe Kopie für `kopieren()` (Fork) und die Regel, dass die Hafenfolge unveränderlich ist. Die Linie hat kein Feld für eine Eingriffs-ID und keines für Tags.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§2, Zustandsabschnitt); ADR-0001 Entscheidung 5
**ADR Decision Summary**: Der gesamte Zustand eines Systems liegt in einem Abschnitt, den `kopieren()` vollständig und unabhängig kopiert. Eingriffs-IDs stehen nur in Kommando, Log und Nachweis-Eintrag, nie im Zustand eines Fachsystems.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Seit 4.7 ruft das Schreiben eines Packed-Array-Elements keinen Setter mehr; Zustand wird nie über einen Setter beobachtet. Verschachtelte Zustandsobjekte kopiert der Code selbst; ein flaches `duplicate()` ist verboten.

**Control Manifest Rules (this layer)**:
- Required: Listen von Stammobjekten liegen aufsteigend nach `quelle`; `kopieren()` liefert eine unabhängige tiefe Kopie
- Forbidden: Kein Fachsystem trägt, kopiert oder gibt Tags zurück; keine Eingriffs-ID im Zustand
- Guardrail: `kopieren()` hält die Größenordnung des Spike-Forks (442 KB, 0,56 ms)

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-3** GIVEN die Linie [1, 2, 3], WHEN die Hafenfolge je Richtung gelesen wird, THEN lautet sie `hin` [1, 2, 3] und `zurueck` [3, 2, 1], die Wendehäfen sind 1 und 3; Folgen mit 2 und mit 4 Häfen sind darstellbar.
- [x] **AC-6 (Teil Zustand)** GIVEN eine Linie, WHEN `takt_stufe` und Status geändert und der Zustand kopiert wird, THEN ist `haefen` unverändert und die Hafenliste der Kopie ein eigenes Objekt.
- [x] GIVEN eine Linie mit gefüllten Fenstern, WHEN `kopieren()` läuft und die Kopie verändert wird, THEN bleibt das Original bytegleich.
- [x] GIVEN ein neu angelegtes Linienobjekt, THEN sind `takt_seit`, `letzte_abfahrt` und `letzte_gefahren` beider Richtungen −1 und beide `abstaende` leer (Grundlage von AC-1).
- [x] Die Klasse hat keine Felder für Eingriffs-ID oder Tags (Reflexionstest über die Feldliste).

---

## Implementation Notes

*Aus ADR-0005 §2 und Core Rule 1:*

- Felder in der Reihenfolge von Regel 1: `quelle`, `besitzer`, `haefen`, `takt_stufe`, `takt_seit`, `status`, je Richtung `letzte_abfahrt`, `letzte_gefahren`, `abstaende`, dann `zaehler_abfahrt`. Diese Reihenfolge schreibt Story 004 in den Abschnitt.
- `KEINE` ist eine benannte Konstante (−1), nie ein Literal im Code.
- Die Hafenfolge hat keinen Setter. Die Rückrichtung wird aus `haefen` abgeleitet, nicht gespeichert.
- Der Container hält die Linien als Dictionary `quelle -> Linie` und liefert für Lesen und Schreiben immer die aufsteigend sortierte Reihenfolge.
- Das Fenster `abstaende` ist ein `Array[int]`, kopiert mit `duplicate()` (nur `int`-Elemente, daher tief genug); die Länge begrenzt Story 013.

---

## Out of Scope

- Story 004: Schreiben und Lesen des Abschnitts
- Story 007: Vergabe der `quelle` und Anlegen
- Story 011 bis 013: Rechnen mit den Richtungsfeldern

---

## Files

- `src/systeme/liniennetz/linie.gd`
- `src/systeme/liniennetz/richtung_zustand.gd`
- `src/systeme/liniennetz/liniennetz_zustand.gd`
- `tests/unit/liniennetz/liniennetz_zustand_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/liniennetz/liniennetz_zustand_test.gd` — must exist and pass

**Status**: [x] `tests/unit/liniennetz/liniennetz_zustand_test.gd` besteht (9 Fälle; Gesamtsuite Exit 0, 616 Fälle)

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/liniennetz/story-004-zustandsabschnitt-schreiben-lesen.md`, `production/epics/liniennetz/story-005-modulhuelle-api-und-anmeldung.md`, `production/epics/liniennetz/story-011-abfahrt-reservieren-zeit.md`

---

## Completion Notes

**Abgeschlossen**: 2026-12-13

- Umgesetzt: `Linie` (Felder in Reihenfolge von Regel 1, `quelle`/`besitzer`/Hafenfolge ohne Setter, `KEINE` aus `RichtungZustand`), `RichtungZustand` (`letzte_abfahrt`, `letzte_gefahren`, `abstaende: Array[int]`), `LiniennetzZustand` (Dictionary `quelle -> Linie`, Lesen immer aufsteigend), tiefe `kopieren()` in allen dreien.
- Nachweis: AC-3 `test_ac3_haefen_je_richtung_und_wendehaefen`, `test_ac3_folgen_mit_2_und_4_haefen`; AC-6 (Zustand) `test_ac6_stufe_status_aendern_haefen_bleiben`; bytegleich `test_kopie_veraendern_laesst_original_bytegleich`, `test_container_kopie_ist_unabhaengig`; Startwerte `test_neue_linie_startwerte`; Reflexion `test_feldliste_ohne_eingriff_und_tags`; Reihenfolge `test_container_aufsteigend_nach_quelle`.
- Entscheidungen: Konstruktor `Linie.new(quelle, besitzer, haefen, takt_stufe)` kopiert die Hafenliste; Richtung und Status als Enums `Linie.Richtung`, `Linie.Status` (`AKTIV`, `AUFGELOEST`); `takt_stufe` ist ein `int` (Bedeutung legt Story 002 fest).
- ADVISORY (offen): Der Getter `haefen` gibt die interne Liste heraus; "unveränderlich" gilt per Konvention, nicht erzwungen (ein Duplikat je Lesen wäre im Kern der Fahrtrechnung teuer). Story 004/005 sollen sie nur lesen.
- ADVISORY (offen): `besitz`-Zähler (V10) berührt die Story nicht; kein `kern`-Abschnitt hier.
- Kein Widerspruch zu einer ADR.
