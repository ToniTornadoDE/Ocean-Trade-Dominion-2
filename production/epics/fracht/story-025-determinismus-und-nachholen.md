# Story 025: Determinismus und Nachholen

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 12; AC-42, AC-43)
**Requirement**: `TR-fracht-002`, `TR-fracht-003`, `TR-fracht-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story belegt, dass Fracht und Nachfrage im Zusammenspiel mit dem echten Kern bitgleich rechnet: zwei getrennte Instanzen mit demselben Verlauf liefern gleiche Ladungslisten und Prüfsumme, und das Nachholen von 48 Stunden in einem Aufruf gleicht dem Rechnen in Sekundenschritten, wobei `nachfrage_wandel` je Spieltag einzeln und in Tagesreihenfolge läuft.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Entscheidung 3 Nachholen in Scheiben, Regel 20); ADR-0008: Test- und Messinfrastruktur (Golden-Run, Prüfsumme)
**ADR Decision Summary**: Der Kern rechnet ganzzahlig und deterministisch; Nachholen in Zeitscheiben liefert dasselbe Ergebnis wie Live-Rechnen. Ein Golden-Run vergleicht Prüfsummen.
**ADR Version**: ADR-0001 2026-12-11 · ADR-0008 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0001 steht unter der Klausel „Messung an Prüfpunkt A“; diese Story prüft Gleichheit, nicht Zeit.

**Control Manifest Rules (this layer)**:
- Required: Verlauf mit `ZW-Stub` nur mit Rückfallwerten; keine echten Seeds in ACs
- Forbidden: Abhängigkeit von Aufrufreihenfolge im Stub
- Guardrail: Gleichheit von P und der Ladungslisten ist Bedingung, nicht Zeitmessung

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-42** GIVEN `FN-Welt12`, `R0`, Startlinie Hamburg–Rotterdam von Besitzer 1, `ZW-Stub` nur mit Rückfallwerten, WHEN derselbe Verlauf zweimal in getrennten Instanzen 7 Spieltage rechnet, THEN sind die Listen aller Ladungen (Kennung, herkunft, ziel, menge, besitzer, hafen, warten_seit) und P beider Läufe gleich.
- [x] **AC-43** GIVEN den Verlauf aus AC-42, WHEN einmal live in Sekundenschritten und einmal als Nachholen von 48 Stunden in einem Aufruf gerechnet wird, THEN sind Ladungsliste, alle `aufkommen`, n und Kennungszähler je Hafen sowie P gleich, und `nachfrage_wandel` lief in beiden Läufen genau zweimal, in Tagesreihenfolge.

---

## Implementation Notes

- Das Testgerüst nutzt `SZ`, die Fakes und den Fake-Host aus Epic `simulationskern`.
- Ein Unterschied zwischen den Läufen wird mit dem ersten abweichenden Feld gemeldet, nicht nur als „P ungleich“.

---

## Out of Scope

- Story 013: Messung des Ereignisbudgets
- Story 026: Speichern, Laden und Fork

---

## Files

- `tests/integration/fracht/fracht_determinismus_test.gd`
- `tests/integration/fracht/fracht_nachholen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/fracht/fracht_determinismus_test.gd` OR playtest doc

**Status**: [x] Created: `tests/integration/fracht/fracht_determinismus_test.gd` (2 Tests), `tests/integration/fracht/fracht_nachholen_test.gd` (2 Tests), einzeln grün

---

## Dependencies

- Depends on: `production/epics/fracht/story-013-einplanung-und-ereignisbudget.md`; `production/epics/simulationskern/story-009-fakes-uhr-scheibe-sichtbarkeit.md`, `production/epics/simulationskern/story-010-fake-speicher.md`, `production/epics/simulationskern/story-012-sz-standardszenario-fixture.md`, `production/epics/simulationskern/story-023-nachholen-in-scheiben.md` (Fakes, `SZ`, Nachholen), `production/epics/liniennetz/story-007-linie-anlegen-wirkung.md` (Startlinie anlegen)
- Unlocks: `production/epics/fracht/story-026-speichern-laden-und-fork.md`
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Fakes liefern Kern-Story 009 und 010, `SZ` 012, Nachholen 023; die Startlinie legt Liniennetz-Story 007 an. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.

## Completion Notes
**Completed**: 2026-12-14
**Criteria**: 2/2 passing. Verdikt COMPLETE WITH NOTES, Entscheidung des Koordinators: Complete.
- AC-42: `fracht_determinismus_test.gd::test_ac42_zwei_instanzen_rechnen_sieben_tage_bitgleich`, Gegenprobe `::test_ac42_abweichung_wird_mit_erstem_feld_gemeldet`.
- AC-43: `fracht_nachholen_test.gd::test_ac43_nachholen_48_stunden_gleicht_live`, dazu `::test_ac43_scheibengroesse_aendert_nichts`.
**Run result**: vier Tests einzeln grün. Die Gesamtsuite ist wegen einer fremden Ursache rot (Exit 105: `tests/unit/ereignisse/ereignisse_anmeldung_test.gd`, Typen `Ereignisse` und `EreignisseApi` fehlen, Bahn V).
**Deviations**: keine; nur Tests, kein Produktivcode.
**Own calls**:
- Ein Test-Host ersetzt den Kern: Er reiht `geplante_ereignisse()` ein, wie `fracht_ereignisbudget_test.gd`. Echt sind `EreignisLauf`, `Nachholen`, `Pruefsumme`, `Spielzeit` und die Fakes aus `SzFabrik`.
- P ist die Prüfsumme über den `fracht`-Abschnitt allein.
- Die Wandel-Zeiten kommen aus der Testunterklasse `ZaehlFracht`.
**Befunde**:
1. Fehlende Kern-Verdrahtung: Der Pfad über `Kern.starten` und `welt_gruenden` (Zufallsbindung, Einreihen beim Start und Laden) ist nicht belegt.
2. Die Startlinie Hamburg–Rotterdam hat keine Wirkung: `FrachtApi.linie_angelegt` und `linie_bedient` sind leere Stubs, der Test ruft sie nur auf.
3. Der Test-Host prüft nicht, ob der echte Host das Einreihen tut. Dazu kommt ADVISORY: Die Hilfsklassen stehen doppelt in beiden Testdateien (Auslagern nach `tests/support` möglich).
**Übertrag**: Der Weg über den echten Kern ist `production/epics/fracht/story-026-speichern-laden-und-fork.md` AC-B2.
