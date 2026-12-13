# Story 004: Regeldaten laden und prüfen

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 1; Formulas `menge`, `anziehung`, `deckel_teu`; Tuning Knobs; AC-7, AC-18)
**Requirement**: `TR-fracht-005`, `TR-fracht-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Alle Stellschrauben von Fracht und Nachfrage stehen in der Regeldatei. Diese Story baut das Objekt `FrachtRegeln`, das die geparsten Werte übernimmt, mit den Grenzen aus dem GDD prüft und die Startwerte je Hafenkennung in den Zustand legt. Das Lesen der Datei selbst gehört dem Lader der Regeldaten (ADR-0004), nicht dieser Story.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5 Ereignisarten und Regeldaten, Implementation Guidelines); ergänzend ADR-0004: Regeldaten, Weltdaten und Datenformat (Accepted, im Epic nicht als Governing ADR geführt)
**ADR Decision Summary**: Ereignisart-IDs und Phasen stehen in den Regeldaten, nie im Code; ungültige Regeldaten werden beim Laden abgelehnt. Gameplay-Werte sind datengetrieben.
**ADR Version**: ADR-0005 2026-12-11 · ADR-0004 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs; Werte kommen als `Dictionary` mit Ganzzahlen, kein `float`.

**Control Manifest Rules (this layer)**:
- Required: Konfigurationswerte aus Datei, nie hartcodiert; Ganzzahl-Pflicht
- Forbidden: Fließkomma-Literale, Werte im Code
- Guardrail: Laden scheitert mit klarer Fehlermeldung, nie mit stillem Rückfall

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-7** GIVEN `deckel_teu` 120 beziehungsweise 3000, WHEN die Regeldaten geladen werden, THEN werden beide angenommen; mit 120 ergibt AC-4 Zeile 1 bei `wartend_ij` 110 eine Menge von 10.
- [x] **AC-18 (Regeldaten)** GIVEN Dakar `basis` 40 und Paar Rotterdam–Dakar amp 16, WHEN die Regeldaten geladen werden, THEN werden sie abgelehnt (40 − 16 < `anz_min` 25); mit amp 15 werden sie angenommen. Ein Hafen in zwei Paaren oder in keinem lässt das Laden ebenfalls scheitern. Ein `schritt`, der die Spanne `menge_max − menge_min` nicht ohne Rest teilt, wird abgewiesen.
- [x] **AC-18 (Startwerte)** GIVEN `R0`, WHEN die Startwerte geladen werden, THEN stehen `aufkommen` und `anziehung` je Hafenkennung im Zustand wie in der Tabelle der Startwerte; eine Hafenkennung, die die Weltdaten nicht kennen, lässt das Laden scheitern.

---

## Implementation Notes

- `FrachtRegeln` ist ein unveränderliches Objekt; Grenzen laut GDD-Tabellen (`region_faktor` 1 bis 8, `menge_min` 10 bis 100, `schritt` 1 bis 50, `T_min_s` 600 bis 7200 und so weiter).
- Die Regeldaten `R0` und die Startwerte-Tabelle stehen als Testdaten in `tests/fixtures/fracht_und_nachfrage/` (Story 005); bis dahin baut der Test sie inline mit Konstanten aus einer Fabrikfunktion.
- Den Weltdaten-Zugriff bekommt die Prüfung als Parameter (Lesesicht), nicht über eine konkrete Klasse.

---

## Out of Scope

- Story 006 bis 010: Formeln, die diese Werte nutzen
- Der Datei-Lader der Regeldaten (Epic `weltdaten`)

---

## Files

- `src/systeme/fracht/fracht_regeln.gd`
- `tests/unit/fracht/fracht_regeldaten_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_regeldaten_test.gd` — must exist and pass

**Status**: [x] Erstellt, 16 Tests grün (Suite gesamt 780/780)

---

## Dependencies

- Depends on: `production/epics/fracht/story-001-ladung-kennung-zustand.md`; Epic `production/epics/weltdaten/EPIC.md` (Hafenkennungen)
- Unlocks: Stories 006 bis 010, 013

---

## Completion Notes

**Abgeschlossen**: 2026-12-13. Dateien: `src/systeme/fracht/fracht_regeln.gd`, `tests/unit/fracht/fracht_regeldaten_test.gd`.

**Belege**: AC-7: `test_ac7_deckel_grenzen`, `test_ac7_deckel_120_minus_wartend_110_ist_10` (nur die Kappung min(10, 120-110); die Formel selbst baut Story 006). AC-18 Regeldaten: `test_ac18_amp_16_bei_dakar_abgelehnt`, `test_ac18_hafen_in_zwei_paaren_scheitert`, `test_ac18_hafen_in_keinem_paar_scheitert`, `test_ac18_schritt_teilt_spanne_nicht`. AC-18 Startwerte: `test_ac18_startwerte_im_zustand`, `test_ac18_unbekannte_hafenkennung_scheitert`.

**Entscheidungen**: (1) Form des Abschnitts `fracht`: Skalare als Text, `paare` als Liste `{a,b,amp,periode}`, `startwerte` als Dictionary Hafenkennung(Text) -> `{aufkommen,basis,aufkommen_max}`; Weltdaten-Lesesicht = `Array[int]` der Hafenkennungen. (2) `aufkommen_max` je Hafen ist Pflichtwert (Startwert bis 2x). (3) Startanziehung im Zustand = `basis`. (4) Zusätzliche Prüfungen aus GDD: Summe `basis` = 1000, `T_min_s` <= `T_max_s`, `menge_min` <= `menge_max`, Periode gerade, Hafen ohne Startwerte scheitert. (5) Fehler nennen Namen (`paar.N`, `paarung.<Kennung>`, `startwerte.<Kennung>`). (6) `anz_min` 40 nicht als Skalar-Randfall getestet (verletzt Paar-Grenze).

**Offen**: Fixture R0 und Abschnittsform festlegen in Story 005; Datei-Lader (Epic weltdaten) muss die Form übernehmen.

**Unabhängiges Review (2026-12-13)**: Urteil APPROVED WITH SUGGESTIONS, story-done COMPLETE WITH NOTES. Die ergänzten Prüfungen (`aufkommen_max` Startwert bis 2x, Summe `basis` 1000, `basis` 40 bis 140, `P_p` 2 bis 365 gerade, `teu_je_punkt` 60 bis 240, `T_min_s` <= `T_max_s`) stehen alle im GDD (Formulas, Tuning Knobs); keine widerspricht ihm. Zahlen kommen als Text über `Ganzzahl.lesen` (ADR-0004). Behoben: `pruefen` (rund 60 Zeilen) und `aus_abschnitt` (rund 45 Zeilen) überschritten die 40-Zeilen-Grenze; aufgeteilt in `_pruefe_skalare`, `_pruefe_startwerte`, `_start_ok`, `_pruefe_paare`, `_lese_paare`, `_lese_startwerte`, Verhalten und Fehlerreihenfolge unverändert, alle 16 Tests grün.
**Offen (ADVISORY)**: ADR-0004 Abschnitt 5 Stufe 2 verlangt vom Lader den ersten Verstoß mit Art (`feld_fehlt`, `nicht_ganzzahlig`, `bereich`) und Reihenfolge; `FrachtRegeln` meldet nur Namen ohne Art, alle Verstöße. Der Lader (Epic weltdaten) muss die Art ableiten oder `Pruefung` um sie erweitern.
