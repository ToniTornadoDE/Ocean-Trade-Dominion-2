# Story 013: Integration mit echter Fracht und geänderten Daten

> **Epic**: Ereignisse (klein)
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/ereignisse.md` (Core Rules 2, 7 und 13; Edge Cases „Beginn um 00:00“, „andere Regeldaten“, „Anlass fehlt“, „Hafen unbekannt“; AC-29, AC-32, AC-33)
**Requirement**: `TR-ereignisse-002`, `TR-ereignisse-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Drei Abläufe mit der echten Fracht und Nachfrage: Phasenfolge 4, 5, 10 in der Sekunde um 00:00; ein Spielstand mit geänderten Regeldaten (Anlass fehlt, anderer Takt); ein Spielstand mit einem Hafen, den die Weltdaten nicht mehr kennen.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5 Phasen, §8 Fachaufrufe); ADR-0004 (Regeldaten beim Laden)
**ADR Decision Summary**: Phasen aus der Regeldatei bestimmen die Reihenfolge innerhalb einer Sekunde; neue Regeldaten gelten ab der nächsten Planung, gespeicherte Ziehungen bleiben.
**ADR Version**: 2026-12-11 (ADR-0005), 2026-11-23 (ADR-0004)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API.

**Control Manifest Rules (this layer)**:
- Required: Aufruf nur Ereignisse → Fracht; `ereignis_ende` ruft Fracht nicht
- Forbidden: Korrektur gespeicherter Ereignisse beim Laden
- Guardrail: Laden innerhalb `load_first_ms`

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [x] **AC-29** GIVEN echte Fracht und Nachfrage, in Sekunde T (00:00 Weltzeit) `ereignis_beginn` für Hamburg mit Faktor 1600 und Dauer 86 400 sowie `nachfrage_wandel` und `fracht_entsteht` für Hamburg in derselben Sekunde, WHEN T läuft, THEN ist die Reihenfolge Phase 4, 5, 10, `fracht_entsteht` rechnet mit f = 1600 auf dem `aufkommen` nach dem Wachstum, und ab T + 86 400 gilt f = 1000, ohne dass Ereignisse (klein) Fracht aufruft.
- [x] **AC-32** GIVEN einen Spielstand mit (W, 5) angekündigt (hafenstreik, 550, 172 800) und der nächsten Planung bei S + 103 550, geladen mit Regeldaten ohne `hafenstreik` und mit `ereignis_takt_s` 43 200, WHEN die Zeit läuft und w_t dieser Planung 3 000 000 000 ist, THEN nennt die Lesesicht für (W, 5) den Sprachschlüssel `ereignis.richtung.flaute`, der Beginn ruft `nachfrage_faktor(9, 550, 172800)`, die Planung läuft bei S + 103 550, und die folgende liegt bei S + 155 325 (a_lo 21 600, n 43 201, Zug 30 175).
- [x] **AC-33** GIVEN einen Spielstand mit einem angekündigten Ereignis an Hafen 12, geladen mit Weltdaten ohne Hafen 12, sonst kein Hafen gesperrt, WHEN die nächste Planung und danach der Beginn des Ereignisses laufen, THEN ist bei der Planung n_f = 11, und beim Beginn lehnt die echte Fracht ab: Das Ereignis wird Beendet, F steigt um 1, und kein `ereignis_ende` ist geplant.

- [x] **AC-B1** (Übertrag aus Story 002, 2026-12-14) GIVEN die Liste `ereignisarten` im Abschnitt `ereignisse` der Regeldaten, WHEN der Lader das Bündel lädt, THEN reicht er die Phasen an `Regeldaten.ereignisphasen()` weiter, und doppelte ID oder doppelter Name, Phase 255, ID 65535 und ein fehlender Name sind Lader-Verstöße (ADR-0005 §5). Umgesetzt in Bahn V (Sprint 16) vorab: `src/welt/lader.gd`, `src/welt/welt_schema.gd`, `EreignisRegelnPruefung`; Beleg `tests/unit/ereignisse/ereignisse_arten_lader_test.gd` (16 Tests). Offen für den Kern: die Gegenprobe „angemeldeter Name fehlt in der Datei“ (ADR-0005 §5) kennt nur der Kern, der die Module sieht; der Lader hat keine Modulliste.

---

## Implementation Notes

- AC-32 und AC-33 laden über den Ladeweg des Kerns mit geänderten Regel- bzw. Weltdaten; kein eigener Migrationspfad.
- Ein angekündigtes Ereignis an einem unbekannten Hafen sperrt keinen anderen Hafen.

---

## Out of Scope

- Story 015: Laden ohne Datenwechsel (AC-28)

---

## Files

- `tests/integration/ereignisse/ereignisse_fracht_und_datenwechsel_test.gd` (neu, 3 Tests)
- AC-B1 (bereits umgesetzt): `src/welt/lader.gd`, `src/welt/welt_schema.gd`, `src/systeme/ereignisse/regeln/ereignis_regeln_pruefung.gd`, `tests/unit/ereignisse/ereignisse_arten_lader_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/ereignisse/ereignisse_fracht_und_datenwechsel_test.gd` — must exist and pass

**Status**: [x] Created, 3 Tests grün (Gesamtsuite 2714 Fälle, Exit 0)

---

## Dependencies

- Depends on: `production/epics/ereignisse/story-009-lesesicht-und-ereignisstrom.md`, `production/epics/fracht/story-011-ereignis-nachfrage-wandel.md`, `production/epics/fracht/story-012-ereignis-fracht-entsteht.md`, `production/epics/simulationskern/story-041-regeldaten-aenderung-beim-laden.md`
- Unlocks: `production/epics/ereignisse/story-014-integration-unabhaengigkeit-und-determinismus.md`

## Completion Notes
**Stand**: 2026-12-14, Status In Progress (kein COMPLETE, siehe Abweichung)
**Criteria**: AC-29, AC-32, AC-33 bestehen (Test `tests/integration/ereignisse/ereignisse_fracht_und_datenwechsel_test.gd`), AC-B1 schon vorher erledigt; 4/4.
**Verdikt story-done**: COMPLETE WITH NOTES. Status bleibt In Progress, bis der Koordinator die Abweichung annimmt.
**Abweichung (advisory)**: Die Implementation Notes verlangen für AC-32/33 den Ladeweg des Kerns. Der Test nutzt echte Fracht und echte Ereignisse im `EreignisLauf` und lädt über den Abschnitt `ereignisse` (schreiben, in ein Modul mit anderen Regeldaten lesen). Der Kern-Ladeweg mit Regeldatenwechsel ist in Simulationskern Story 041 belegt, hier aber nicht gefahren.
**Weitere Entscheidungen**: AC-32 prüft "ruft nachfrage_faktor(9, 550, 172800)" am echten Fracht-Zustand (`faktor_pm(9)` = 550, Ende = Beginn + 172800). AC-33: Fracht kennt nur die Häfen 1 bis 11 (Gewichte von Hand gesetzt), die Weltdaten des Ereignis-Moduls ebenso; n_f = 11 über `EreignisPlanung.freie_haefen`. Geänderte Regeldaten: Anlass `hafenstreik` entfernt, Takt 43200, Abdruck des Abschnitts mit `Abdruck.rechnen` neu gesetzt.
**Test Evidence**: Integrationstest oben, grün.
**Review**: /code-review als Selbstprüfung der Phasen 3 bis 8, kein Engine-Helper gestartet (NOT ASSESSED für diesen Teil).

**Koordinator-Entscheidung (2026-12-14):** Die Abweichung ist angenommen.
AC-32 und AC-33 laden über den Abschnitt `ereignisse` statt über den
Ladeweg des Kerns. Der Kern-Ladeweg mit Regeldatenwechsel ist in
simulationskern/041 belegt; ein zusätzlicher Kern-Ladetest ist nicht
nötig. Damit ist die Story Complete.
