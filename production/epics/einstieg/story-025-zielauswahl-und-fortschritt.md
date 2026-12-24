# Story 025: Zielauswahl und Fortschritt

> **Epic**: Einstieg
> **Status**: Blocked — BLOCKED: wartet auf die Entscheidung des Nutzers zu GDD OQ-10 (erstes Ziel)
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (angelegt)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 15 und 17; Formulas `ziel_fortschritt`; AC-33, AC-34, AC-35, AC-38)
**UX**: `design/ux/einstieg.md` (Tabelle „Texte der Ziele“)
**Requirement**: keine TR-ID; Nachtrag im Register steht aus (EPIC.md, Untraced Requirements)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Welches Ziel gerade gilt, in welcher Stufe, mit welchem Fortschritt; abgeleitet aus Lesesichten, nichts gespeichert. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**ADR Governing Implementation**:
ADR-0007: Darstellung, Lesesichten, Ereignisstrom. Darstellung liest je Bild einen Snapshot über Lesesichten (§2); Einstieg hält nie `KommandoPort`; die Eingabe sperrt die zentrale `EingabeSperre` (§7). (Version 2026-12-11)

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [ ] **AC-1 Auswahl (GDD AC-33).** Alle Zeilen der Tabelle in GDD AC-33 ergeben Ziel und Segmente wie dort. Mit zwei Schiffen, davon einem auf Reede, gilt Z1 Stufe (b), mit einer eigenen Linie ohne Schiff Stufe (c). Eine andere `ziel_reihenfolge` in den Regeldaten ändert die Reihenfolge ohne Codeänderung.
- [ ] **AC-2 Fortschritt (GDD AC-34).** Die Werte aus GDD AC-34 stimmen; offene Erlöse ändern den Fortschritt nie, und der Kauf der Region setzt ihn nicht zurück.
- [ ] **AC-3 Kein vorgetäuschter Engpass (GDD AC-35).** Z2 mit leerer Liste liefert weder Ort noch Zeit noch Fortschritt. Mit einem Brennpunkt ohne annehmbare Maßnahme liefert es die Stufe „Ansehen“.
- [ ] **AC-4 Ohne Speicher (GDD AC-38).** Bei L10 liefert die Auswahl statt eines Ziels die Ersatzkarte.

---

## Implementation Notes

- Reine Funktion über einen Snapshot und `teil2_fertig`; Preise aus Weltdaten und Lesesicht, nicht aus Konstanten.
- **Vor dem Bau klären:** GDD OQ-10 (ist das zweite Schiff das richtige erste Ziel?). Eine andere Antwort ändert Bedingung, Stufen, Fortschritt und Texte von Z1.

---

## Out of Scope

- Anzeige (026), Rufe an 17 (034), Vorschau (035)

---

## Files

- `src/anzeige/einstieg/ziele.gd`, Regeldaten für `ziel_reihenfolge` und `ziel_fernhafen`
- `tests/unit/einstieg/einstieg_ziele_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- `tests/unit/einstieg/einstieg_ziele_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/einstieg/story-026-zielkarte-und-zielzeile.md`, `production/epics/einstieg/story-034-ziele-im-spiel.md`
