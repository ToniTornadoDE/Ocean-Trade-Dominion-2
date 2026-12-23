# Story 013: Kredit und Tilgen: Ablehnung, Warten auf das Journal, Stichtag im Besuch

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regeln 11, 12; Edge Cases); übernommen aus `design/gdd/wirtschaft-und-abrechnung.md` AC-53, AC-54, AC-55 und `TR-wirtschaft-010` (Epic Wirtschaft)
**Requirement**: `TR-oberflaeche-003`; übernommen `TR-wirtschaft-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Sonderlagen der Kredit-Sheets: Ablehnungstexte von Wirtschaft am Sheet, Anzeige erst nach der Journal-Bestätigung, und ein Stichtag während des offenen Sheets rechnet Rahmen und Stufen neu, ohne das Sheet zu schließen.

**ADR Governing Implementation**: ADR-0007: Darstellung (§2)
**ADR Decision Summary**: Nach `kommando_senden` sperrt die EO bis Bestätigung oder Ablehnung; Beträge ändern sich in der Anzeige erst mit dem neuen Snapshot nach der Bestätigung.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: keine besonderen.

**Control Manifest Rules (this layer)**:
- Required: Ablehnungstexte aus Wirtschaft; Prüfen je neuer `snapshot_id`.
- Forbidden: Beträge vor der Bestätigung vorab anzeigen.
- Guardrail: Tippantwort ≤ 100 ms (TR-wirtschaft-010).

---

## Acceptance Criteria

- [ ] **Wirtschaft AC-53** (UI) **GIVEN** einen Test-Seam, der die Kommandos mit den Gründen aus AC-17 und AC-18 auslöst, **WHEN** das Sheet die Ablehnung erhält, **THEN** steht der Satz am Sheet: `rahmen_ueberschritten` „Der Kreditrahmen reicht dafür nicht.“, `kasse_reicht_nicht` „Die Kasse reicht dafür nicht.“, `keine_schuld` „Es ist kein Kredit offen.“, `schuld_kleiner` „Der Betrag ist größer als der offene Kredit.“, `betrag_ungueltig` „Der Betrag muss größer als null sein.“ Kasse und Schuld bleiben in jedem Fall unverändert.
- [ ] **Wirtschaft AC-54** (UI) **GIVEN** das Kredit-Sheet aus AC-49 und eine um 2 s verzögerte Journal-Bestätigung, **WHEN** der Spieler die Stufe 18 000 bestätigt, **THEN** reagiert die Schaltfläche innerhalb von 100 ms sichtbar und ist gesperrt; Kasse und Schuld zeigen bis zur Bestätigung 100 000 und 0; erst nach der Bestätigung schließt das Sheet zur Herkunft, und dort zeigen sie 118 000 und 18 000 (KZ1). Scheitert die Sicherung, bleiben 100 000 und 0 stehen, und der Grund `nicht_gesichert` erscheint.
- [ ] **Wirtschaft AC-55** (UI) **GIVEN** ein offenes Kredit-Sheet mit `schuld` 3 600 000, 1 K und dem Szenario aus AC-20, **WHEN** während des Besuchs der Stichtag +64 800 läuft, **THEN** bleibt das Sheet offen, die Kasse springt ohne Unterbrechung auf 141 002, und der freie Rahmen wird neu gerechnet auf rund_div(229 800, 100) = 2 298 Geld, die Stufen auf 575, 1 149, 1 724 und 2 298 (Stufenrundung nach UI Requirements).

---

## Implementation Notes

- Fixtures „AC-17“, „AC-18“, „AC-20“ meinen die Lagen aus `design/gdd/wirtschaft-und-abrechnung.md`.
- Neuer Snapshot bei offenem Sheet: Stufen neu aus der Lesesicht, gewählte Stufe verwerfen, wenn sie nicht mehr angeboten wird.

---

## Out of Scope

- Story 012: Aufbau der Sheets
- Story 026: Tippantwort am Gerät

---

## Files

- `src/anzeige/oberflaeche/kredit_sheet.gd`
- `tests/unit/entscheidungs_oberflaeche/kredit_sonderlagen_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: Screenshots `eo-kredit-ablehnung-[grund].png`, `eo-kredit-wird-gesichert.png` in `production/qa/evidence/`; dazu der Unit-Test oben.

**Status**: [x] Vorhanden, 2026-12-23: fünf Ablehnungen und „Wird gesichert“, aus der Testszene `eo_blaetter`. Protokoll: `production/qa/evidence/eo-belege-2026-12-23.md`.

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-012-kredit-und-tilgen-sheet.md`
- Unlocks: None


## Stand 2026-12-21 (vor `/story-done`)
- Umgesetzt: `src/anzeige/oberflaeche/kredit_sheet_sonderlagen.gd` (Unterklasse `KreditSheetSonderlagen extends KreditSheet`, weil `kredit_sheet.gd` während paralleler Arbeit gesperrt war), `assets/data/darstellung/kredit_gruende.json`, `tests/unit/entscheidungs_oberflaeche/kredit_sonderlagen_test.gd` (11 Tests grün); EO-Gesamtlauf 284 grün.
- **Offen, blockiert:** Screenshots `eo-kredit-ablehnung-[grund].png`, `eo-kredit-wird-gesichert.png` (Rendern hängt, siehe Story 016).
- **Technische Schuld:** Die Unterklasse greift auf private Felder der Basis zu (`_lage`, `_kandidaten`, `_chips`, `_weg`, `_modus`, `_werte`, `_zeigen()`) und auf die Kinder-Reihenfolge von `_aufbauen`. Vor dem Einhängen in `kredit_sheet.gd` zusammenführen.
- Offen: Einhängen (`KreditSheetSonderlagen` statt `KreditSheet`, `lage_melden` je Snapshot, Gründe-Quelle über `grund_texte_setzen`); Sätze gehören eigentlich Wirtschaft (`kredit_gruende.json` als Übergang).
- Eigene Entscheidungen: Satz am Primärknopf über `knopf_text()`; Kasse nicht im Sheet, Tests prüfen Lage und Betrag; nicht mehr angebotene Stufe wird verworfen.


## Wortlaut-Prüfung 2026-12-21
- kredit_gruende.json: alle fünf Sätze GDD-fest (wirtschaft-und-abrechnung.md:782–786). Vorläufige Wortlaute sind Vorschläge, bis GDD oder UX sie festlegen (Prüfung durch writer-Subagent, kein Widerspruch zum GDD).
