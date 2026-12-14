# Story 024: `SR-Double` und Szenario `LT`

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Acceptance Criteria „Testvoraussetzungen“; AC-12, AC-17)
**Requirement**: `TR-liniennetz-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Solange Schiffe und Reisen nicht gebaut ist, ersetzt das `SR-Double` es: feste Bereit-Zeiten, `schiffe_zugeteilt`, Aufrufe von `abfahrt_reservieren` und `abfahrt_erfolgt`, Empfang von `takt_geaendert` und `linie_aufgeloest`, je Richtung `abfahrten_neu` und `abfahrt_storniert`, mit Protokoll der Aufrufe und Rückgaben. Es liefert die Aufruffolge, kein Schiffsverhalten. Diese Story baut das Double und das Szenario `LT` als Fixture und belegt AC-12 und AC-17 damit.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Fakes, Fixtures, Golden-Run)
**ADR Decision Summary**: Fachsysteme werden in Tests gegen Fakes und feste Fixtures geprüft; Läufe sind deterministisch und haben ein Aufrufprotokoll für die Matrix.
**ADR Version**: 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Das Double implementiert `SchiffeApi` (Empfänger) und ruft `LiniennetzApi`; es nennt nie die konkrete Klasse `Liniennetz` außer im Aufbau des Tests.

**Control Manifest Rules (this layer)**:
- Required: Fixtures als Dateien unter `tests/fixtures/liniennetz-und-takt/`, keine Zahlen im Testcode außer an der Grenze
- Forbidden: Zufall und `Time` im Double
- Guardrail: Das Aufrufprotokoll erlaubt nur Paare der Matrix aus ADR-0005 §8

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-12** GIVEN `letzte_abfahrt` −1 und zwei Schiffe, die im `SR-Double` in Sekunde 1794090000 bereit werden, WHEN ihre Ereignisse in Schlüsselreihenfolge laufen, THEN erhält das erste 1794090000 und das zweite 1794111600; bei vertauschter Einfügefolge bleibt das Ergebnis je Ereignisschlüssel gleich.
- [x] **AC-17** GIVEN eine aktive Linie ohne zugeteilte Schiffe, WHEN 7 Spieltage laufen, THEN entsteht keine Abfahrt, das `SR-Double` protokolliert keinen Aufruf, E und der Abschnitt `liniennetz` bleiben unverändert und `lage` ist `ohne_schiffe`.
- [x] Das Szenario `LT` liegt als Fixture vor: Regeldaten `R1`, Bereit-Zeiten alle 30000 s je Richtung, dazu in der letzten Stunde vor dem Taktwechsel drei Bereit-Zeiten `hin` und zwei `zurueck`; Tag 0 Linien [1, 2] und [2, 3, 4] für Besitzer 1 und [5, 6] für Besitzer 2, alle Stufe 3; Tag 2 `takt_setzen` [1, 2] auf Stufe 1 mit 2 Wartenden `hin` und 1 `zurueck`; Tag 3 `linie_aufloesen` [2, 3, 4]; Tag 4 `linie_anlegen` Besitzer 1 [1, 3]; Ende nach Tag 5.
- [x] Das Protokoll des Doubles enthält jeden Aufruf mit Argumenten und Rückgabe in der Reihenfolge des Auftretens.

---

## Implementation Notes

*Aus „Testvoraussetzungen“ der GDD:*

- Hafenfixtures 1 bis 6 mit Kennung 99 unbekannt; Besitzer 1 ist der Spieler, Besitzer 2 die KI.
- Das Double ist absichtlich dumm: Es kennt keine Kaiplätze, keine Reisen und keinen Frachtfluss. Wer mehr braucht, wartet auf das echte System (AC-18 bis AC-20, AC-66).
- Die Fixtures liegen als Daten, das Szenario als Folge von Kommandos mit Sekunde, die der Test über den Kern abspielt.

---

## Out of Scope

- Story 025 und 026: Auswertung von `LT`
- Epic `schiffe`: die echten Vertragskriterien AC-18 bis AC-20

---

## Files

- `tests/integration/liniennetz/doubles/sr_double.gd`
- `tests/fixtures/liniennetz-und-takt/szenario_lt.json`
- `tests/fixtures/liniennetz-und-takt/welt_haefen_1_bis_6.json`
- `tests/integration/liniennetz/liniennetz_sr_double_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/liniennetz/liniennetz_sr_double_test.gd` — must exist and pass

**Status**: [x] `tests/integration/liniennetz/liniennetz_sr_double_test.gd` besteht (7 Fälle)

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-007-linie-anlegen-wirkung.md`, `production/epics/liniennetz/story-015-abfahrten-neu-taktwechsel.md`, `production/epics/liniennetz/story-017-abfahrt-storniert.md`, `production/epics/liniennetz/story-018-linie-aufloesen-wirkung.md`, `production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md`, `production/epics/simulationskern/story-016-ereignisschluessel-und-warteschlange.md` (Testgerüst, Ereignisschlüssel)
- Unlocks: `production/epics/liniennetz/story-025-determinismus-live-nachholen-fork.md`, `production/epics/liniennetz/story-026-log-wiedergabe-randfaelle.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Testgerüst liefert Kern-Story 011, Ereignisschlüssel Kern-Story 016. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

---

## Completion Notes

**Abgeschlossen**: 2026-12-14
**Dateien**: `tests/integration/liniennetz/doubles/sr_double.gd`, `tests/integration/liniennetz/liniennetz_sr_double_test.gd`, `tests/fixtures/liniennetz-und-takt/szenario_lt.json`, `tests/fixtures/liniennetz-und-takt/welt_haefen_1_bis_6.json` (alle neu).
**Belege**: AC-12: `test_ac12_zwei_schiffe_gleiche_sekunde_in_schluesselreihenfolge`, `test_ac12_vertauschte_einfuegefolge_liefert_je_schluessel_dasselbe`; AC-17: `test_ac17_linie_ohne_schiffe_sieben_tage_ohne_aufruf` (Protokoll leer, E 0, Abschnittsbytes gleich, `lage` ohne_schiffe über `LiniennetzLesesicht`); Szenario: `test_szenario_lt_liegt_als_fixture_vor`, `test_welt_fixture_hat_haefen_1_bis_6_und_99_ist_unbekannt`; Protokoll und Matrix-Paare: `test_protokoll_hat_aufrufe_mit_argumenten_und_rueckgabe_in_reihenfolge`.
**Entscheidungen**:
- Klassenname `LiniennetzSrDouble`, weil `SrDouble` schon im Fracht-Fixture (`tests/fixtures/fracht_und_nachfrage/sr_double.gd`) vergeben ist.
- Das Double treibt die `LiniennetzApi` direkt an, ohne den Kern. Die Wiedergabe des Szenarios `LT` über den Kern und seine Auswertung gehören zu Story 025 und 026 (Out of Scope); hier liegt das Szenario nur als Fixture vor und der Test prüft seine Form.
- Szenario-Zahlen als Strings (ADR-0004 §2), Linien nach Hafenfolge benannt; die `quelle` vergibt die Wiedergabe. Die Bereit-Zeiten der letzten Stunde vor dem Taktwechsel stehen als Sekunden vor dem Wechsel (`hin_s_vorher` 3, `zurueck_s_vorher` 2); das Raster „alle 30000 s“ erzeugt `bereit_im_abstand`.
- Hafenfixture: 6 Häfen in 2 Regionen, Kennung 99 unbekannt, eigene Distanzen.
