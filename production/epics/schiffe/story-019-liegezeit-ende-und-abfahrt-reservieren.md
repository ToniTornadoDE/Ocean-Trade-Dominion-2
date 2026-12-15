# Story 019: Ereignis `liegezeit_ende`, Kai freigeben und Abfahrt reservieren

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 11; States and Transitions; AC-24, AC-35 Zeilen 13 bis 15)
**Requirement**: `TR-schiffe-002`, `TR-schiffe-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Am Ende der Liegezeit gibt das Schiff den Kai frei (`kai_freigeben`). Am Zwischenhafen legt es in derselben Sekunde ab, ohne Takt (Zustand Fährt). Am Wendehafen wechselt es die Richtung und ruft `abfahrt_reservieren` bei Liniennetz; liegt `t_abfahrt` später, wartet es auf Reede in Wartet auf Abfahrt und belegt keinen Kai. Es legt auch teilweise oder ganz leer ab.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5 Phasen, §8 Fachaufrufe)
**ADR Decision Summary**: `liegezeit_ende` läuft in Phase 20, `abfahrt` in Phase 30; ein Reservieren in Phase 20 mit Ergebnis t führt zur Abfahrt in Phase 30 derselben Sekunde. Fachaufrufe laufen synchron.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Wenn das Ergebnis der Reservierung kleiner oder gleich dem Schlüssel des laufenden Ereignisses wäre, lehnt der Kern die Planung ab (E steigt); der Test deckt den Fall ab, dass Phase 30 größer ist als Phase 20 und er deshalb zulässig bleibt.

**Control Manifest Rules (this layer)**:
- Required: Aufrufe nur über `LiniennetzApi` und `EngpassApi`
- Forbidden: Planung eines Ereignisses mit kleinerem oder gleichem Schlüssel
- Guardrail: `liegezeit_ende` und `abfahrt` je Schiff und Sekunde höchstens 2 Ereignisse

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-24** GIVEN 2 Kais an Hafen 1, S1 aus AC-23 und S2 mit K, das bei T + 800 zugeteilt wird, WHEN die Liegezeit von S2 bei T + 2000 endet, THEN ruft S2 `kai_freigeben`, ist Wartet auf Abfahrt mit `t_abfahrt` T + 22800 und belegt 0 Kaiplätze; bei T + 22800 legt S2 in Phase 30 ab (Story 020) und hat `t_ankunft` T + 37800.
- [x] GIVEN ein Schiff Am Kai am Zwischenhafen, WHEN `liegezeit_ende` läuft, THEN ruft es `kai_freigeben` und ist in derselben Sekunde Fährt, ohne `abfahrt_reservieren` (Zeile 13).
- [x] GIVEN ein Schiff Am Kai am Wendehafen, WHEN `liegezeit_ende` läuft, THEN ist es bei `t_abfahrt` gleich der aktuellen Sekunde Fährt (Zeile 14) und bei späterer Zeit Wartet auf Abfahrt (Zeile 15), jeweils nach genau einem `abfahrt_reservieren`.
- [x] GIVEN `liegezeit_ende` eines Schiffs und `ankunft` eines anderen in derselben Sekunde am selben Hafen mit einem Kai, WHEN die Sekunde läuft, THEN kommt `kai_freigeben` vor `kai_anfragen`, und das ankommende Schiff findet den freien Kai vor.

---

## Implementation Notes

- Die Richtung des Schiffs wechselt am Wendehafen vor dem Aufruf `abfahrt_reservieren`; die Reservierung gilt für die neue Richtung (Hafenfolge hin oder zurück).
- `abfahrt_reservieren` liefert die Zeit `t_abfahrt`; das Schiff plant daraus ein `abfahrt`-Ereignis mit seiner aktuellen `planungsnummer` (Story 020).
- Hat ein Schiff nichts zu löschen oder zu laden, ist `liegezeit_s` gleich `grund_s` (Story 002).
- Das Weiterreichen des Kais durch `kai_freigeben` kann `kai_zugewiesen` für ein anderes Schiff auslösen (Story 017).

---

## Out of Scope

- Story 020: Ereignis `abfahrt` selbst
- Story 024: `liegezeit_ende` eines ausscheidenden Schiffs
- Story 025: Taktänderung während der Liegezeit

---

## Files

- `src/systeme/schiffe/schiffe_liegezeit_ende.gd`
- `src/systeme/schiffe/schiffe_liegezeit_ende.gd.uid`
- `src/systeme/schiffe/schiffe_system.gd` (Erweiterung)
- `src/systeme/schiffe/schiff.gd` (Konstante `KEINE_ZEIT`)
- `tests/integration/schiffe/schiffe_liegezeit_ende_test.gd`
- `tests/integration/schiffe/schiffe_liegezeit_ende_test.gd.uid`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_liegezeit_ende_test.gd` — must exist and pass

**Status**: [x] Created and passing (9 Tests)

---

## Dependencies

- Depends on: `story-017-kai-zugewiesen-loeschen-und-laden.md`; `production/epics/liniennetz/story-011-abfahrt-reservieren-zeit.md` (`abfahrt_reservieren`); `production/epics/engpass/story-003-modulhuelle-api-und-anmeldung.md` (`EngpassApi` mit `kai_freigeben`)
- Unlocks: `story-020-abfahrt-ereignis-und-reise.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `liniennetz` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `engpass` ist auf `production/epics/engpass/story-003-modulhuelle-api-und-anmeldung.md` eingeengt. Diese Story braucht nur die Schnittstelle `EngpassApi`; im Test spricht sie mit dem `EG-Double` aus Story 006. Das ganze Epic enthielt Stories, die selbst auf Stories dieses Epics warten (Engpass Story 004 auf Story 006, Engpass Story 025 auf Story 017), und schloss damit Zyklen über Epic-Grenzen.

---

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 4/4 passing. Der Teil von AC-24 „bei T + 22800 legt S2 in Phase 30 ab, `t_ankunft` T + 37800“ gehört laut Story-Text zu Story 020 und ist hier nicht belegt; AC-24 deckt hier Kai freigeben, Wartet auf Abfahrt, `t_abfahrt` aus der Reservierung und 0 belegte Kaiplätze (`test_ac24_...`).
**Tests**: AC-24 `test_ac24_wendehafen_spaetere_abfahrt_wartet_ohne_kai`; Zeile 13 `test_zwischenhafen_faehrt_sofort_ohne_reservierung`; Zeile 14 `test_wendehafen_abfahrt_jetzt_faehrt_in_neuer_richtung`; Zeile 15 `test_wendehafen_spaetere_abfahrt_belegt_keinen_kai`; Reihenfolge `test_freigeben_kommt_vor_anfragen_und_der_kai_ist_frei`. Dazu Fehlaufrufe, leeres Schiff, erster Hafen, fehlende Nachbarn.
**Deviations**: None. Keine Regeldaten geändert (`liegezeit_ende` Ph20 und `abfahrt` Ph30 standen schon in `regeldaten_quelle.json`).
**Test Evidence**: tests/integration/schiffe/schiffe_liegezeit_ende_test.gd
**Reviewed by**: self, no independent review (Engine-Helfer nicht startbar in dieser Bahn)

## Calls beyond the design
- (ersetzt am 2026-12-15, siehe letzter Vermerk) Ablegen (Fährt) setzte hier schon `t_start`, `t_ankunft` (`reise_s` zum Nachbarhafen), zählt `reisezaehler` hoch und löscht `t_abfahrt`; die Ereignisse `abfahrt` und `abfahrt_erfolgt` bleiben Story 020 (`schiffe_liegezeit_ende.gd`) · kept 2026-12-15
- Fehlende Distanz oder Geschwindigkeit: Fehlaufruf `schiffe_liegezeit_ende_fehlaufruf`, Kai bleibt belegt, Schiff Am Kai (`schiffe_liegezeit_ende.gd`) · kept 2026-12-15
- Neue Konstante `Schiff.KEINE_ZEIT` statt `Linie.KEINE` in der neuen Klasse (Scan fremder Klassen) · kept 2026-12-15
- Vermerk 2026-12-15 (Entscheidung des Koordinators, nach GDD Regel 11, AC-23, AC-37 und ADR-0005): Nach `liegezeit_ende` ist das Schiff immer Wartet auf Abfahrt mit `t_abfahrt >= jetzt` (Zwischenhafen: jetzt, ohne Reservierung); das Ablegen läuft nur über `abfahrt` (Story 020). Das frühere „Fährt sofort“ entfällt; Zeilen 13 und 14 der Zustandstabelle sind angepasst (`schiffe_liegezeit_ende.gd`) · kept 2026-12-15
