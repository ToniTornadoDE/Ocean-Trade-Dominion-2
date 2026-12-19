# Story 002: Stellschrauben der Klasse B und Ladeprüfung

> **Epic**: Prognose
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Tuning Knobs, „Prüfung beim Laden“; AC-23 Ladeteil, AC-50 Ladeteil)
**Requirement**: `TR-prognose-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Alle Stellschrauben der Prognose sind Klasse B. Heute führt `WeltSchema.HORIZONT_S_VORGABE` die Vorgabe von `horizont_s` ausdrücklich nur, „bis die Klasse B der Prognose sie führt“; `Lader` prüft INV-2 (`vorlauf_s` > `horizont_s`) gegen diese Vorgabe. Diese Story legt die Werte `P0` in die Klasse-B-Daten und prüft sie beim Laden gemeinsam mit Klasse A.

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat (Abschnitte 1, 5 und 6)
**ADR Decision Summary**: Stellschrauben der Klasse B ändern die Regeldaten-Version nicht. Die Ladeprüfung korrigiert nie still: Verletzt die aktive Klasse-B-Datei eine Bedingung, wird sie ganz abgelehnt und die Vorgaben gelten; verletzen schon Vorgaben oder Klasse A sie, startet das Spiel nicht. Zahlen liest der eigene Zahlenparser, nicht JSON.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH (JSON-Verhalten)
**Engine Notes**: Godot-JSON liest Zahlen als Fließkomma; Ganzzahlen über den eigenen Parser (`Ganzzahl.lesen`).

**Control Manifest Rules (Feature)**:
- Required: Rechner und Werte der Prognose stammen aus Klasse B; keine Gameplay-Werte im Code (Coding Standards).
- Forbidden: Keine stille Korrektur ungültiger Werte (ADR-0004).

---

## Acceptance Criteria

- [ ] **AC-1 Vorgaben `P0`.** Die Klasse-B-Daten führen `horizont_s` 172 800, `messpunkte_s` [3600, 14400, 43200, 86400, 172800] mit je einem Sprachschlüssel für „lohnt …“, `stufe_klein_pm` 20, `stufe_mittel_pm` 80, `stufe_gross_pm` 200, `ablage_max` 256 und `abschluesse_max` 3. Ein Leser im Modul liefert diese Werte. Die Vorgabe von `horizont_s` für INV-2 im `Lader` kommt aus diesen Daten statt aus `WeltSchema.HORIZONT_S_VORGABE`.
- [ ] **AC-2 Aktive Datei abgelehnt (GDD AC-23 und AC-50, je Ladeteil).** Eine aktive Klasse-B-Datei mit einer dieser Verletzungen wird ganz abgelehnt, die Vorgaben gelten, ein Protokolleintrag nennt Bedingung und Werte, und das Spiel startet: Schwellen 80 / 80 / 200; eine Schwelle außerhalb des sicheren Bereichs; `abschluesse_max` 0, 7 oder kleiner als `eingriffe_nachweis_max`; `messpunkte_s` nicht streng steigend, mit 1 oder 6 Punkten, erster Punkt unter 900 oder letzter ungleich `horizont_s` oder `fenster_max_s`; ein Messpunkt ohne Sprachschlüssel.
- [ ] **AC-3 Vorgaben oder Klasse A verletzt.** Verletzen schon die Vorgaben eine dieser Bedingungen, oder ist `vorlauf_s` aus Ereignisse (klein) nicht größer als `horizont_s` (INV-2), startet das Spiel nicht, und der Startfehler nennt die Bedingung.

---

## Implementation Notes

*Aus ADR-0004 Abschnitte 5 und 6:*

- Die Prüfung läuft gemeinsam mit Klasse A (Stufen 3 bis 5 der Ladeprüfung). Vorbild: die Klasse-B-Prüfung des Kerns (`Kern.klasse_b_uebernehmen`, `KontrollPlaner.protokoll`).
- `massnahmen_je_brennpunkt`, `eingriffe_nachweis_max`, `fenster_max_s`, `prognose_erstanzeige_us` und `kontroll_anteil_min` werden nur gelesen, nicht hier geführt (GDD Tuning Knobs).
- `ART_PROGNOSE_SEED` ist eine Konstante, keine Stellschraube.

---

## Out of Scope

- Story 005: Überlauffreiheit von `stufe` zur Laufzeit (GDD AC-23 Formelteil)
- Story 014: `abschluesse_max` zur Laufzeit (GDD AC-50 Laufzeitteil)

---

## Files

- `assets/data/regeldaten/kern_klasse_b.json` (oder eigene Klasse-B-Datei der Prognose; Entscheidung in `/dev-story`)
- `src/systeme/prognose/prognose_einstellungen.gd` (neu)
- `src/welt/lader.gd`, `src/welt/welt_schema.gd` (Vorgabe `horizont_s`)
- `tests/unit/prognose/prognose_einstellungen_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_einstellungen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/prognose/story-015-ablage-inhalt-ueberlauf.md`
