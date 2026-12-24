# Story 025: Zielauswahl und Fortschritt

> **Epic**: Einstieg
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (erstes Ziel „Dichterer Takt“ eingearbeitet)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 15 und 17; Formulas `ziel_fortschritt`; AC-33, AC-34, AC-35, AC-38)
**UX**: `design/ux/einstieg.md` (Tabelle „Texte der Ziele“)
**Requirement**: `TR-einstieg-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Welches Ziel gerade gilt, in welcher Stufe, mit welchem Fortschritt; abgeleitet aus Lesesichten, nichts gespeichert. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**ADR Governing Implementation**:
ADR-0007: Darstellung, Lesesichten, Ereignisstrom. Darstellung liest je Bild einen Snapshot über Lesesichten (§2); Einstieg hält nie `KommandoPort`; die Eingabe sperrt die zentrale `EingabeSperre` (§7). (Version 2026-12-24)

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [x] **AC-1 Auswahl (GDD AC-33).** Alle Zeilen der Tabelle in GDD AC-33 ergeben Ziel, Stufe und Segmente wie dort. Eine andere `ziel_reihenfolge` in den Regeldaten ändert die Reihenfolge ohne Codeänderung.
- [x] **AC-2 Fernlinie (GDD AC-34).** Fortschritt und Stufen (a) bis (d) stimmen mit GDD AC-34 überein; ein freies Schiff zählt als bezahlt, offene Erlöse ändern nie etwas.
- [x] **AC-3 Kein vorgetäuschter Engpass (GDD AC-35).** Z2 mit leerer Liste liefert weder Ort noch Zeit noch Fortschritt. Mit einem Brennpunkt ohne annehmbare Maßnahme liefert es die Stufe „Ansehen“.
- [x] **AC-4 Ohne Speicher (GDD AC-38).** Bei L10 liefert die Auswahl statt eines Ziels die Ersatzkarte.

---

## Implementation Notes

- Reine Funktion über einen Snapshot und `teil2_fertig`; Preise aus Weltdaten und Lesesicht, nicht aus Konstanten.
- Z1 prüft jede eigene aktive Linie mit mindestens einem zugeteilten Schiff: `takt_h · 3600 < takt_stufen_s[start_takt_stufe]`. `start_takt_stufe` ist ein Index, `takt_h` sind Stunden. Z1 hat keinen Fortschritt.
- Die Auswahl liefert neben Ziel und Stufe die Textwerte aus den Lesesichten: Wartezeit aus `t_abfahrt`, nächste freie Abfahrt aus `frei_ab_hin`, Bedarf und Zahl der Schiffe, Preise. Fehlt ein Wert, meldet sie „kein Wert“, nie 0.

---

## Out of Scope

- Anzeige (026), Rufe an 17 (034), Vorschau (035)

---

## Files

- `src/anzeige/einstieg/ziele.gd` (Klasse `EinstiegZiele`), `src/anzeige/einstieg/ziele_werte.gd`
- `assets/data/darstellung/ziele.json` für `ziel_reihenfolge` und `ziel_fernhafen`: Klasse B (GDD Tuning Knobs), deshalb bei den Darstellungsdaten und nicht im Regeldatenbündel
- `tests/unit/einstieg/einstieg_ziele_test.gd`, `tests/integration/einstieg/einstieg_ziele_lesesicht_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- `tests/unit/einstieg/einstieg_ziele_test.gd` — must exist and pass

**Status**: [x] Created, green (2026-12-24)
- `tests/unit/einstieg/einstieg_ziele_test.gd`: AC-1 bis AC-4 über feste Sichten, 25 Fälle
- `tests/integration/einstieg/einstieg_ziele_lesesicht_test.gd`: Lesewege an den echten Systemen nach der Gründung, 4 Fälle

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/einstieg/story-026-zielkarte-und-zielzeile.md`, `production/epics/einstieg/story-034-ziele-im-spiel.md`
