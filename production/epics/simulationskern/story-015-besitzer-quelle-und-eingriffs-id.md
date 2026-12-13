# Story 015: Besitzer, `quelle` und Eingriffs-ID

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 15 und 16; Edge Cases „Wert verlässt Bereich“, „Entität ohne gültigen Besitzer“)
**Requirement**: `TR-kern-004`, `TR-kern-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Jedes Objekt hat einen Besitzer; Stammobjekte tragen eine `quelle = besitzer · 2^23 + laufnummer`. Bit 22 der Laufnummer trennt zwei Zähler je Besitzer: Bereich 0 für Spielerkommandos, Bereich 1 für KI, Ereignisse und Startzustand. Eingriffe erhalten eine ID von 1 bis 2^32−1, nur im Kommando, im Log und im Nachweis-Eintrag.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 1 und 5); IDs: ADR-0005 §6
**ADR Decision Summary**: Besitzer und `quelle` sind stabile, nie wiederverwendete IDs im Zustand; Kausal-Tag-Listen entfallen im MVP, die Eingriffs-ID steht nur in Kommando, Log und Nachweis-Eintrag.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Alle IDs sind `int` im Bereich 0 bis 2^31−1 (`quelle`) beziehungsweise 1 bis 2^32−1 (Eingriff). Zähler je Besitzer liegen in sortierten Arrays, nicht in einer `Dictionary`-Iteration.

**Control Manifest Rules (this layer)**:
- Required: Besitzer 0 bis 255, 0 ist die Welt; Laufnummer 0 bis 2^23−1; eine ID wird nie wiederverwendet
- Required: Die letzte Laufnummer 2^23−1 jedes Besitzers ab 1 ist dem Konto vorbehalten
- Forbidden: Tag-Listen an Ereignissen, Abfahrten, Ladungen und Buchungen

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-22** GIVEN Eingriff X löst Abfahrt, Ladung und Buchung aus, WHEN die Kette läuft, THEN steht die Eingriffs-ID von X nur im Kommando und im Log, Abfahrt, Ladung und Buchung tragen keine Eingriffs-ID, jedes Objekt hat einen Besitzer, und der Zustand führt geteilte Welt und Besitz getrennt.
- [x] **AC-23** GIVEN eine Entität ohne gültigen Besitzer, WHEN sie angelegt werden soll, THEN existiert sie danach nicht, und E steigt um 1.
- [x] **AC-56** GIVEN Besitzer 255 und Laufnummer 2^23−1, WHEN die `quelle` gebildet wird, THEN ist sie 2^31−1; ein weiteres Stammobjekt dieses Besitzers aus einem Ereignis wird nicht angelegt, und E steigt um 1; ein Stammobjekt aus einem Spielerkommando bleibt möglich, solange Bereich 0 frei ist.

---

## Implementation Notes

- Die Prüfung beim Vormerken (Story 018) legt die IDs neuer Stammobjekte in die Nutzdaten des Kommandos; hier entstehen die Vergabefunktionen und Zähler.
- Bewegungsobjekte (Ladung, Reise, Abfahrt, Buchung) haben als Kennung das Paar aus `quelle` des Stammobjekts und einem Zähler je Stammobjekt und Art (0 bis 2^32−1).
- Bei erschöpftem Zähler entsteht weder Objekt noch Ereignis, und E steigt.
- Das AC-22 ist als Test mit den Testsystemen zu prüfen; die echten Fachsysteme kommen später.

---

## Out of Scope

- Story 018: Vormerken und Log-Eintrag
- Story 034: Verhalten der Kennungen im Kontrollverlauf (AC-55, AC-65)
- Story 021: Scan auf Tag-Listen (AC-58)

---

## Files

- `src/kern/kennungen.gd`
- `src/kern/besitz.gd`
- `tests/unit/simulationskern/simulationskern_kennungen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_kennungen_test.gd` — must exist and pass

**Status**: [x] Created and passing (15 Tests, `bash tools/ci/run-tests.sh` Exit 0)

---

## Dependencies

- Depends on: `story-002-festkomma-arithmetik.md`, `story-013-spielzeit-und-zielzeit.md`
- Unlocks: `story-018-kommando-log-und-annahme.md`, `story-034-kennungen-im-kontrollverlauf.md`

---

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 3/3 passing (AC-22, AC-23, AC-56), nichts DEFERRED
**Deviations**: None (nur Hinweise, siehe unten)
**Test Evidence**: `tests/unit/simulationskern/simulationskern_kennungen_test.gd` (15 Tests, grün; Suite gesamt 470 Tests, Exit 0)
**Reviewed by**: /code-review manuell nach SKILL.md am 2026-12-13 (kein Engine-Helfer, kein Director-Gate; skill-gates=skip); Verdikt APPROVED WITH SUGGESTIONS

Belege: AC-22 `test_ac22_eingriff_id_nur_in_kommando_und_log_bewegungsobjekte_tragen_keine` und `test_ac22_besitz_und_geteilte_welt_sind_getrennte_zaehler`; AC-23 `test_ac23_ungueltiger_besitzer_legt_nichts_an_und_e_steigt`; AC-56 `test_quelle_bilden_besitzer_255_letzte_laufnummer_ist_2_hoch_31_minus_1` und `test_ac56_letzte_laufnummer_des_besitzers_255_ist_dem_konto_vorbehalten`.

Code-Review (Selbstprüfung): ADR-0001/ADR-0005 §6 konform, Kern-Verbotswörter per grep frei, Doc-Kommentare, statische Typen, keine `Dictionary`-Iteration im Zustand. Hinweis behoben im Nach-Review: Treffer-Prüfung der Bewegungszähler in `_bew_vorhanden` zusammengeführt. Offen (advisory): AC-22 nutzt Testwerte statt echter Fachsysteme (laut Story vorgesehen).

Sprint-4-Nachtrag: ADR-Vorbedingungen V2 bis V7 waren offen; keine davon berührt diese Story.

## Calls beyond the design
- Besitz-Zustandsabschnitt ist eine eigene Klasse `Besitz` mit `ABSCHNITT_VERSION = 1`, dichten Feldern (512 Einträge je Besitzer und Bereich) statt `Dictionary` · kept 2026-12-13
- `vormerken`-Funktionen ändern nichts und zählen keinen Fehler (Regel 11); `vergeben` zählt E bei jedem Fehlschlag · kept 2026-12-13
- Besitzer 0 (Welt): Bereich 0 beginnt bei Laufnummer 1 (`quelle` 0 bleibt vorbehalten), Bereich 1 reicht bis 2^23−1, weil das Konto erst ab Besitzer 1 die letzte Nummer belegt · kept 2026-12-13
- Eingriffs-Zähler startet bei 1; erschöpft liefert `eingriff_vergeben` 0 und E+1 · kept 2026-12-13
- Bewegungsart ist eine Ganzzahl 0 bis 2^32−1 (nicht `StringName`), wie bei `ZufallZustand`; Kennung ist das Paar (`quelle`, Zähler) · kept 2026-12-13
- `zaehler_laden`, `eingriff_laden`, `bewegung_laden` für Spielstand und Tests (AC-56 ohne 4 Mio. Vergaben); `duplizieren()` für Fork · kept 2026-12-13
- Kern (`kern.gd`) nicht angefasst: Anbindung von `Besitz` an den Zustand und Kommando-Annahme gehören zu Story 018 · kept 2026-12-13
