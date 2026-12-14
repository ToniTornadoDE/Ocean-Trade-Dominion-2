# Story 011: Ereignis `nachfrage_wandel`: Wachstum und Tageszähler

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regeln 6 und 14; Formulas `wachstum`; AC-19, AC-20, AC-73)
**Requirement**: `TR-fracht-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story behandelt das Ereignis `nachfrage_wandel` (Phase 5, 00:00 Weltzeit, je Spieltag einzeln nachgeholt): Sie setzt die Tageszähler abgelieferter TEU auf 0, wendet das Wachstum auf alle `aufkommen` an, schreibt die Anziehung des Tages in den Zustand und plant das nächste Ereignis auf den folgenden Tag.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5 Ereignisarten, Phase 5)
**ADR Decision Summary**: Ereignisarten haben eine feste Phase in den Regeldaten; innerhalb einer Sekunde läuft Phase 5 vor Phase 10. Ein Ereignis, das lange rechnen kann, teilt das besitzende System, hier nicht nötig.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Ereignisart nur mit Namen; Behandlung in `ereignis_behandeln`
- Forbidden: IDs und Phasen im Code
- Guardrail: Jede Behandlung bleibt unter `c_max_us`

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-19** GIVEN Hamburg `aufkommen` 480, `aufkommen_max` 960, `wachstum_pm` 50, WHEN `nachfrage_wandel` an den Tagen 1 bis 20 je einmal läuft, THEN ist `aufkommen` nach Tag d: 1 → 504, 2 → 529, 3 → 555, 4 → 583, 5 → 612, 10 → 781, 14 → 949, 15 → 960, 16 bis 20 → 960.
- [x] **AC-20** GIVEN `FN-Welt12`, `R0`, WHEN 14 beziehungsweise 15 `nachfrage_wandel` laufen, THEN ist die Summe aller `aufkommen` 8919 beziehungsweise 9000; mit `wachstum_pm` 0 bleibt jedes `aufkommen` unverändert.
- [x] **AC-73** GIVEN Besitzer 1 hat heute an Hafen 3 150 TEU und insgesamt 900 TEU abgeliefert, WHEN `nachfrage_wandel` um 00:00 Weltzeit läuft, THEN ist der Tageszähler für (1, 3) 0 und der Gesamtzähler bleibt 900; eine Ablieferung von 40 TEU in derselben Sekunde nach `nachfrage_wandel` setzt den Tageszähler auf 40.

---

## Implementation Notes

- Reihenfolge im Ereignis: Tageszähler auf 0, dann Wachstum, dann Anziehung des neuen Tags (Regel 14).
- `aufkommen' = min(aufkommen_max, aufkommen + rund_div(aufkommen · wachstum_pm, 1000))`.
- Das Ereignis ist der erste von drei Stellen für `ab_div` (Spieltag); die Planung des nächsten Ereignisses rechnet den nächsten 00:00-Zeitpunkt aus der Weltzeit.
- Das Nachholen mehrerer Tage prüft Story 025; hier genügt Einzelbehandlung.

---

## Out of Scope

- Story 013: Einplanung des ersten `nachfrage_wandel` beim Anlegen der Welt
- Story 020: Zählen der Ablieferung

---

## Files

- `src/systeme/fracht/fracht.gd` (Ereignisbehandlung)
- `src/systeme/fracht/ereignisse/nachfrage_wandel.gd`
- `tests/unit/fracht/fracht_nachfrage_wandel_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_nachfrage_wandel_test.gd` — must exist and pass

**Status**: [x] `tests/unit/fracht/fracht_nachfrage_wandel_test.gd`, 6 Fälle grün

---

## Dependencies

- Depends on: `production/epics/fracht/story-002-modulgeruest-und-api.md`, `production/epics/fracht/story-009-formel-anziehung-und-welle.md`, `production/epics/fracht/story-010-nachfrage-faktor.md`; `production/epics/simulationskern/story-013-spielzeit-und-zielzeit.md`, `production/epics/simulationskern/story-016-ereignisschluessel-und-warteschlange.md` (Spielzeit, Ereigniswarteschlange)
- Unlocks: Stories 013, 025
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Die Klammer nannte schon die Kern-Stories 013 und 016. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

---

## Completion Notes

**Completed**: 2026-12-14. Belege: AC-19 `test_ac19_wachstum_hamburg`; AC-20 `test_ac20_summe_14_und_15`, `test_ac20_wachstum_null_laesst_aufkommen`; AC-73 `test_ac73_tageszaehler`. Zusatz: `test_anziehung_und_naechster_tag`, `test_kein_fehler_in_e`.

- Neu: `src/systeme/fracht/ereignisse/nachfrage_wandel.gd` (statische Rechnung). `fracht.gd`: Behandlung, `phasen_setzen`, `wandel_planen`, `naechster_wandel_s`, `geplante_ereignisse`; `_phasen` und `_wandel_s` sind abgeleitet, nicht im Abschnitt, und gehen in `kopieren()` mit.
- Entscheidung: `FrachtZustand` hat kein Leeren der Tageszähler und liegt außerhalb der Dateirechte; die Zähler werden auf 0 gesetzt (Einträge mit 0 bleiben im Abschnitt). Empfehlung: `abgeliefert_heute_leeren()` nachziehen (Story 020 oder 013).
- Offen für Story 013: Phasen bei Gründung und Laden setzen, erstes `wandel_planen`, Einreihen über `geplante_ereignisse()`; die Behandlung plant den Folgetag nur im Merker, nicht in der Warteschlange.
- Kein Bezeichner `tag` (Architektur-Scan).
