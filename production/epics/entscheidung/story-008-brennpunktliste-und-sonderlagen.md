# Story 008: Brennpunktliste und Sonderlagen im Brennpunkt-Sheet

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regel 8 Brennpunktliste und Brennpunkt-Sheet; Edge Cases; AC-27, AC-43); übernommen aus `design/gdd/brennpunkte-und-massnahmen.md` AC-34, AC-36 und TR-brennpunkte-009 (Übertrag im Epic Brennpunkte)
**Requirement**: `TR-oberflaeche-002`; übernommen `TR-brennpunkte-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Brennpunktliste übernimmt eine neue Liste nur beim Öffnen, beim Schließen eines Sheets und nach jeder angenommenen Maßnahme. Das Sheet zeigt die Sonderlage „Hier klemmt nichts mehr.“, wenn der Brennpunkt verschwindet, und den Ablauf nach dem Bestätigen mit „wird gerechnet“.

**ADR Governing Implementation**: ADR-0007: Darstellung (§2); ADR-0006: Prognose- und Nachweis-Pipeline (§2)
**ADR Decision Summary**: Lesesichten sind immer aktuell, die Darstellung entscheidet, wann sie eine Liste übernimmt; Prüfen je Snapshot; ein verworfener Lauf wird nicht angezeigt.
**ADR Version**: ADR-0007 2026-12-11; ADR-0006 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: keine besonderen.

**Control Manifest Rules (this layer)**:
- Required: Lesen nur über Snapshots; Inhalte und Wortlaute aus Brennpunkte und Maßnahmen.
- Forbidden: eigene Sortierung der Brennpunkte.
- Guardrail: erstes Bild des Sheets ≤ 100 ms nach dem Tipp (TR-brennpunkte-009).

---

## Acceptance Criteria

- [x] **AC-27** **GIVEN** offenes Sheet von `BM_R`, **WHEN** `FAKE_LS` den Brennpunkt entfernt, **THEN** steht „Hier klemmt nichts mehr.“, alle Felder, der Verweis und der Primärknopf sind gesperrt, der Lauf ist verworfen, und `FAKE_KARTE` erhält kein Ende des Fokus, bis der Spieler schließt.
- [x] **AC-43** **GIVEN** die offene Brennpunktliste, **WHEN** `FAKE_LS` einen neuen Brennpunkt meldet, **THEN** bleibt die Liste unverändert, bis sie neu geöffnet, ein Sheet geschlossen oder eine Maßnahme angenommen wird; danach steht er in der Reihenfolge von Brennpunkte und Maßnahmen (K8).
- [x] **Brennpunkte AC-34** (UI) **GIVEN** die Liste ist offen, **WHEN** per Test-Hook ein neuer Brennpunkt entsteht, **THEN** ändert sich die angezeigte Liste nicht. Sie aktualisiert sich erst beim Schließen eines Sheets, beim erneuten Öffnen oder nach einer angenommenen Maßnahme (`bm-liste-aktualisiert.png`).
- [x] **Brennpunkte AC-36** (UI) **GIVEN** das `Kern-Double` sichert mit 50 ms beziehungsweise 300 ms, und das `Prognose-Double` antwortet nach 200 ms, **WHEN** eine Maßnahme gewählt und bestätigt wird, **THEN** zeigt der Eintrag ab 150 ms „wird gerechnet“ ohne Spinner. „Wird gesichert“ erscheint bei 50 ms nie und bei 300 ms ab `sichern_verzug_ms` (100 ms). Der Knopf ist ab dem Tipp gesperrt. Nach der Annahme ist das Sheet offen, das Feld trägt „Maßnahme gesetzt“, und die Wahl ist aufgehoben. **GIVEN** das `Kern-Double` lehnt mit einem Grund ab, **THEN** steht der Grund als Satz am Eintrag, die Wahl bleibt, und kein Element bewegt sich (K1–K3; Entscheidungs-Oberfläche AC-16).

---

## Implementation Notes

- Liste hält eine eigene übernommene Kopie; Übernahme nur bei den drei Auslösern.
- „und N weitere“ und „Alles bearbeitet. Das Netz läuft.“ aus der Lesesicht von Brennpunkte und Maßnahmen.
- Der Screenshot `bm-liste-aktualisiert.png` entsteht in Story 025; hier der automatische Test.

---

## Out of Scope

- Story 025: Belege der Liste und Sonderlagen (Brennpunkte AC-31 bis AC-33)
- Story 022: Fokus der echten Karte

---

## Files

- `src/anzeige/oberflaeche/brennpunktliste.gd` (neu), `src/anzeige/oberflaeche/brennpunkt_sheet.gd` (neu)
- `tests/unit/entscheidungs_oberflaeche/brennpunktliste_sheet_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/entscheidungs_oberflaeche/brennpunktliste_sheet_test.gd`, grün.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-005-pruefen-waehlen-senden-warten.md`, `production/epics/entscheidung/story-007-prognose-steuerung-und-zeile.md`
- Unlocks: `production/epics/entscheidung/story-023-beleg-ruhe-sheet-klein-querformat.md`, `production/epics/entscheidung/story-025-beleg-brennpunkte-und-prognose.md`


## Completion Notes
**Completed**: 2026-12-21
**Criteria**: AC-27, AC-43, Brennpunkte AC-34 und AC-36, TR-oberflaeche-002 mit Tests
**Deviations**: ADVISORY: Nicht in `oberflaeche.gd` eingehängt (Quelle `BrennpunktListe` als neuer Parameter in `einrichten`; Einhängen mit Story 023). `KommandoWeg.snapshot(id)` ohne neuen Katalog (Nachzug Story 006). Erstes Bild ≤ 100 ms (TR-brennpunkte-009) misst Story 026.
**Test Evidence**: `tests/unit/entscheidungs_oberflaeche/brennpunktliste_sheet_test.gd`, 16 Tests grün (2026-12-21)
**Reviewed by**: self (Orchestrator), Bericht und Testlauf geprüft; keine unabhängige Code-Review

## Calls beyond the design
- Klassenname `EoBrennpunktliste` (Abgrenzung zu `BrennpunktListe` im System) · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Gleicher Brennpunkt = gleiche Art, Hafen, Linie · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Unter „und N weitere“ gerutscht gilt als verschwunden (Designer-Bestätigung offen) · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Platzhalter `{n}` in `bm_weitere`; Texteintrag `bm_*` fehlt (Story 023) · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Sonderlage verwirft den Lauf mit `schliessen` · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Zeitbasis „wird gerechnet“ nach Annahme = Tipp auf Bestätigen · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Verweise auch während des Journal-Wartens gesperrt · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)

## Nachtrag 2026-12-22 (Review vor dem Push)
- Offen: Ein Listeneintrag ersetzt den Stapel, statt das Brennpunkt-Sheet als Ebene 2 aufzusetzen. Darum laufen `EoBrennpunktliste.massnahme_angenommen` und `sheet_geschlossen` nie, und die Liste liest nach einer Maßnahme nicht neu.
- Offen: `EoBrennpunktSheet.geloest_gemeldet` und `Oberflaeche.hervorhebung_gewechselt` haben keinen Empfänger; die Karte hebt das Ziel des Sheets nicht hervor.
- Die offenen Punkte übernimmt [Story 031](story-031-liste-ebene-2-und-nach-dem-kauf.md).
