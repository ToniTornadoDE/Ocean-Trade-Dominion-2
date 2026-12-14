# Story 010: Verteilung, Höchstzahl je Sekunde und Grenze von k

> **Epic**: Ereignisse (klein)
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/ereignisse.md` (Core Rules 5 und 7; Edge Cases „Höchstzahl je Spielsekunde“, „Planung mit k = 2^29 − 1“; AC-13, AC-30, AC-31)
**Requirement**: `TR-ereignisse-003`, `TR-ereignisse-004`, `TR-ereignisse-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Drei Randfälle des Ablaufs: Über 2000 Planungen bleiben alle Ziehungen im Raster ihres Anlasses. Schiebt die Höchstzahl je Sekunde `ereignis_beginn` oder `ereignis_planen` um eine Sekunde, rückt die Kette ab der tatsächlichen Sekunde nach. Die Planung mit k = 2^29 − 1 legt ihr Ereignis an, plant aber kein weiteres `ereignis_planen` und erhöht F.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Entscheidung 1, Überlauf nach t + 1); ADR-0005 (§13, Zähler F)
**ADR Decision Summary**: Überzählige Ereignisse wandern mit unveränderter Phase, Quelle und Nummer nach t + 1, E steigt; die Höchstzahl ist im Testbau einstellbar.
**ADR Version**: 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Index 4 294 967 292 passt in den 64-Bit-`int`; `zufall_wert` erwartet den Index unter 2^32.

**Control Manifest Rules (this layer)**:
- Required: Beginn im Zustand ist die tatsächliche Laufsekunde
- Forbidden: Ausnahme von der Höchstzahl für dieses System
- Guardrail: CI prüft E und F einzeln

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [x] **AC-13** GIVEN `EV-R0` und die Rückfallwerte des `ZW-Stub`, WHEN 2000 Planungen laufen und vor jeder Planung alle Häfen frei sind, THEN hat jedes Ereignis einen Anlass mit Gewicht > 0; ein Schub hat einen Faktor von 1001 bis 3000, eine Flaute von 250 bis 999; (faktor − f_min) mod 50 = 0 und (dauer − d_min) mod 21 600 = 0; Faktor und Dauer liegen im Bereich ihres Anlasses.
- [x] **AC-30** GIVEN AC-10, eine Höchstzahl von 1 Ereignis je Sekunde (Test-Seam) und ein anderes Kern-Ereignis mit kleinerem Schlüssel bei S + 176 400, WHEN die Zeit läuft, THEN läuft `ereignis_beginn` (W, 5) in S + 176 401, der Beginn im Zustand ist S + 176 401, `FN-Double` protokolliert `(9, 550, 172800)` in S + 176 401, `ereignis_ende` ist für S + 349 201 geplant, und der Fehlerzähler des Kerns ist gestiegen. Läuft stattdessen `ereignis_planen` k 5 durch die Höchstzahl erst in S + 1, liegen die nächste Planung bei S + 103 551 und der Beginn von (W, 5) bei S + 176 401.
- [x] **AC-31** GIVEN k = 536 870 911 und einen freien Hafen, WHEN diese Planung läuft, THEN nutzt sie die Indizes 4 294 967 288 bis 4 294 967 292, legt ihr Ereignis normal an, plant kein weiteres `ereignis_planen`, k bleibt 536 870 911, und F ist um genau 1 gestiegen.

---

## Implementation Notes

- „Alle Häfen frei“ in AC-13 über `ereignisse_setzen` vor jeder Planung herstellen.
- AC-30 nutzt die Höchstzahl-Seam aus dem Kern, nicht eine eigene.

---

## Out of Scope

- Story 014: Unabhängigkeit vom Spieler ohne Höchstzahl (AC-17)

---

## Files

- `src/systeme/ereignisse/ablauf/ereignis_planung.gd` (k-Grenze, `KEINE_PLANUNG`)
- `src/systeme/ereignisse/ereignisse.gd` (`geplante_ereignisse()` reiht nach der k-Grenze keine Planung ein)
- `tests/unit/ereignisse/ereignisse_randfaelle_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ereignisse/ereignisse_randfaelle_test.gd` — must exist and pass

**Status**: [x] `tests/unit/ereignisse/ereignisse_randfaelle_test.gd` besteht (4 Tests)

---

## Dependencies

- Depends on: `production/epics/ereignisse/story-008-beginn-ende-und-aufraeumen.md`, `production/epics/simulationskern/story-017-terminkalender-und-sekundengrenze.md`
- Unlocks: keine


## Completion Notes
**Completed**: 2026-12-14 (Lane V, Sprint 18, S18-09)
**Criteria**: 3/3 passing, nichts aufgeschoben
**Deviations**: ADVISORY: Die Story nennt nur `ereignis_planung.gd`; die k-Grenze brauchte zusätzlich `ereignisse.gd` (siehe Entscheidung 1).
**Test Evidence**: `tests/unit/ereignisse/ereignisse_randfaelle_test.gd`; `tests/unit/ereignisse` gesamt 142 Tests grün
**Reviewed by**: self, no independent review (Phasen von /code-review und /story-done aus den SKILL.md selbst ausgeführt, kein Helfer-Agent)

- AC-13 `test_ac13_verteilung_bleibt_im_raster_des_anlasses` (reine Logik, 2000 Planungen, Rückfallwerte des `ZW-Stub`); AC-30 `test_ac30_hoechstzahl_schiebt_beginn_um_eine_sekunde` und `test_ac30_hoechstzahl_schiebt_planung_und_kette_rueckt_nach` (echter Kern, `ereignisse_je_sekunde_setzen(1)`, `EvFnDouble`); AC-31 `test_ac31_k_grenze_im_echten_kern`.
- Über Commit 89d4552f hinaus fehlte: `geplante_ereignisse()` reihte nach der k-Grenze weiter die Planung (W, K_MAX) ein, weil `naechste_planung` unverändert blieb. Folge im Kern: zweiter Lauf, F = 2, Kern-E = 1. Rot belegt: ohne `naechste_planung = KEINE_PLANUNG` schlägt AC-31 fehl (F 2 statt 1, E 1 statt 0).
- Eigene Entscheidungen: (1) Marke `EreignisPlanung.KEINE_PLANUNG = EreignisSchluessel.ZEIT_MAX` in `naechste_planung`, ohne neues Feld im Abschnitt v1 (0 ist in Tests eine echte Zeit, negative Werte lehnt `abschnitt_lesen` ab). (2) AC-31 protokolliert die Indizes im Test selbst: das Protokoll des `ZW-Stub` ist ein `Vector3i` und kürzt Indizes ab 2^31 (4 294 967 288 wird -8); der Stub ist fremde Fixture und blieb unberührt. (3) AC-30 baut das Ereignis kleineren Schlüssels als Testart `test_zug` (Phase 2) im Slot `schiffe`; die Häfen sind dort alle gesperrt, damit die erste Planung kein zweites Ereignis in S + 176 400 anlegt.
- Offen: Die Marke ist eine Annahme zum Abschnittsformat; ein ADR-0005-Nachtrag zu `naechste_planung` nach der k-Grenze steht aus (Hinweis an TD).
- **TD-Entscheidung 2026-12-14:** Die Marke `EreignisPlanung.KEINE_PLANUNG = EreignisSchluessel.ZEIT_MAX` in `naechste_planung` ist bestätigt, im Abschnitt `ereignisse` v1 ohne neues Feld und ohne Versionssprung. Gründe: Der Wert liegt im gültigen Bereich (`abschnitt_lesen` lehnt nur negative ab), Prüfsumme und Feldreihenfolge bleiben gleich, und `geplante_ereignisse()` lässt die Marke aus. Ein echter Termin bei `ZEIT_MAX` kann nicht mehr laufen, also gibt es keine Verwechslung. Auflage: Jeder weitere Leser von `naechste_planung` (Lesesicht, Oberfläche) muss die Marke als „keine Planung“ behandeln und darf sie nie als Zeitpunkt zeigen. Kein ADR-Nachtrag nötig: ADR-0005 §2 legt Schlüssel, Version und Feldreihenfolge fest, nicht die Bedeutung einzelner Werte. Der Punkt „Offen“ oben ist damit erledigt.
- Gesamtsuite: Exit 100 durch fremden Test `tests/integration/schiffe/schiffe_zuteilen_ueberfuehrung_test.gd` (`geplante_ereignisse` fehlt in `SchiffeSystem`, Lane S in Arbeit); nicht geändert.
