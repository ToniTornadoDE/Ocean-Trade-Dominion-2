# Story 004: Sheet-Stapel, Schließen und Oberkante an die Karte

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regeln 1, 5, 6, 8, 20; States and Transitions; AC-8, AC-11, AC-12, AC-24)
**Requirement**: `TR-oberflaeche-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Stapel hat höchstens zwei Ebenen und rückt nach. Jede Änderung meldet `sheet_oben` an die Karte. Dazu prüft die Story, dass auf jeder Oberfläche aus Regel 8 jedes Bedienelement mindestens 44 × 44 dp misst und unter `daumen_oben` liegt.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1)
**ADR Decision Summary**: Offene Sheets sind Darstellungszustand der Oberfläche; die Karte erhält die Oberkante über ihren Ruf-Eingang „Sheet-Oberkante“.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Scrollbereich des Kontors mit `ScrollContainer`; Touch-Scroll im Web prüfen.

**Control Manifest Rules (this layer)**:
- Required: Darstellungszustand nur in der Darstellung; Rufe an die Karte nur über deren Ruf-Eingänge.
- Forbidden: Spielzustand in der Darstellung.
- Guardrail: Bedienelemente ≥ 44 × 44 dp, unter `daumen_oben` außer Hinweisband, Griff und „‹ Zurück“.

---

## Acceptance Criteria

- [x] **AC-8** (Regel 1) **GIVEN** jede Oberfläche aus Regel 8 mit `FAKE_LS` in `EO_REF`, **WHEN** die Bedienelemente vermessen werden, **THEN** misst jedes mindestens 44 × 44 dp, und jedes Bedienelement liegt ganz unter `daumen_oben` außer Hinweisband, Griff und „‹ Zurück“; die Reiter des Grundsätze-Blatts liegen ganz darunter (R). Im Kontor mit 9 Einträgen (offene Schuld) beginnt der Listenbereich bei 555,7 dp, direkt unter dem Kopf, zeigt den ersten Eintrag ganz und scrollt; nach Scrollen bis zum Ende liegt „Spielstand“ ganz unter `daumen_oben`, und kein Eintrag erscheint je darüber. Dasselbe gilt in `EO_SE` mit Listenbereich ab 451,3 dp.
- [x] **AC-11** (Regel 5) **GIVEN** das Brennpunkt-Sheet von `BM_R` in `EO_REF`, `EO_SE` und `EO_KLEIN`, **WHEN** es aufgebaut wird, **THEN** liegt „Hafen ansehen“ als Listeneintrag direkt über dem ersten Feld, 60 dp hoch, ganz unter `daumen_oben` (506 bis 566, 303 bis 363 und 204 bis 264 dp). **GIVEN** dasselbe Sheet aus der Liste (Ebene 2), **WHEN** „Hafen ansehen“ getippt und dann „‹ Zurück“ getippt wird, **THEN** rückt der Stapel nach: Das Brennpunkt-Sheet ist Ebene 1, das Hafen-Panel Ebene 2, die Brennpunktliste ist geschlossen; „‹ Zurück“ führt zum Brennpunkt-Sheet. **GIVEN** Kontor → Investieren → „Neue Linie“ mit 2 gewählten Häfen, **WHEN** „Abbrechen“ getippt wird, **THEN** zeigt das Investieren-Blatt seine Liste, `FAKE_KARTE` erhält das Ende der Hafenwahl, `FAKE_KERN` kein Kommando; **WHEN** stattdessen „‹ Zurück“, **THEN** ist das Kontor offen. Aus „Direkte Linie planen“ führt „‹ Zurück“ zum Brennpunkt-Sheet. Ein Tipp auf „Kontor“ in der Leiste ist bei offenem Stapel nicht möglich, weil die Leiste verdeckt ist; ein Kartentreffer Hafen ersetzt den Stapel durch das Hafen-Panel auf Ebene 1.
- [x] **AC-12** (Regel 6) **GIVEN** ein offenes Linien-Panel, **WHEN** `FAKE_KARTE` „leer“ meldet, **THEN** schließt der Stapel, `FAKE_KARTE` erhält das Ende des Linienfilters und die Oberkante 844 (H).
- [x] **AC-24** (Regel 20) **GIVEN** `FAKE_KARTE` protokolliert Oberkanten, **WHEN** Brennpunkt-Sheet öffnet, Hafen-Panel als Ebene 2 folgt, „‹ Zurück“ getippt und dann geschlossen wird, **THEN** erhält die Karte 4 Meldungen in dieser Reihenfolge, die letzte mit 844.

---

## Implementation Notes

- Stapel als eigene Klasse (`RefCounted`) mit Operationen öffnen (Ebene 1), aufsetzen (Ebene 2, rückt nach), zurück, schließen, ersetzen; jede Operation liefert die neue Oberkante.
- AC-8 und AC-11 brauchen Hüllen aller Oberflächen aus Regel 8 mit Platzhalter-Inhalt aus `FAKE_LS`; die Inhalte selbst bauen Stories 008 bis 018. AC-8 wird mit jeder späteren Oberfläche erneut grün gehalten.
- Die Hafenwahl-Rufe (Ende der Hafenwahl in AC-11) kommen aus Story 011; hier reicht das Protokoll im `FAKE_KARTE`.

---

## Out of Scope

- Story 003: Werte der Oberkante
- Story 011: Hafenwahl im Einzelnen
- Story 019: Systemgeste Zurück

---

## Files

- `src/anzeige/oberflaeche/sheet.gd`
- `src/anzeige/oberflaeche/sheet_stapel.gd`
- `src/anzeige/oberflaeche/oberflaeche.gd`
- `tests/unit/entscheidungs_oberflaeche/sheet_stapel_test.gd`
- `tests/integration/entscheidungs_oberflaeche/leiste_treffer_sperre_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/entscheidungs_oberflaeche/sheet_stapel_test.gd`, grün.

**Status**: [x] Created, grün (2026-12-21)

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-001-leiste-treffer-und-eingabesperre.md`, `production/epics/entscheidung/story-003-formeln-sheet-lage-und-zuziehen.md`
- Unlocks: Stories 005, 010, 016, 019, 020, 021, 022 dieses Epics


## Completion Notes
**Completed**: 2026-12-21
**Criteria**: 4/4 (AC-8, AC-11, AC-12, AC-24)
**Deviations**: ADVISORY: Host muss `masse` und `bild_setzen(bild, kf_oben)` übergeben, sonst stimmen die gemeldeten Oberkanten in Produktion nicht (Nachzug mit Story 023). Scroll im Kontor nur als Modell (`scroll_max`), kein echter ScrollContainer. Ende-Rufe `fokus([])`, `hafenauswahl(-1)`, `hafenwahl([])` von der Karte-Session bestätigt (2026-12-21).
**Test Evidence**: `tests/unit/entscheidungs_oberflaeche/sheet_stapel_test.gd` 12 Tests, grün im EO-Gesamtlauf 2026-12-21 (73 Tests, Exit 0)
**Reviewed by**: self (Orchestrator), Bericht und Testlauf geprüft; keine unabhängige Code-Review

## Calls beyond the design
- Ende der Karten-Rufe als `linienfilter(-1)`, `fokus([])`, `hafenauswahl(-1)`, `hafenwahl(PackedInt64Array())` · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Ohne Host: leeres `OberflaecheMasse`, Bild = Viewport ohne Safe Area, `kf_oben` 0 · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Listenbereich oben `max(daumen_oben, H − safe_u − unten_h)` · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Trefferfläche Griff ganze Breite × (griff_h + titel_h); „‹ Zurück“ bedien_min × titel_h · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Platzhalter-Hüllen für AC-8 (Einträge 48 dp, Felder 60 dp) nur im Test · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- `offene_oberflaeche()` liefert die oberste Ebene · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)

## Nachtrag 2026-12-22: Ziehen am Griff
- Der Griff war nur gezeichnet, AC-7 nur als Formel geprüft. Jetzt zieht `src/anzeige/oberflaeche/sheet_zug.gd`: Das Sheet folgt dem Finger 1:1, schließt ab `zieh_zu` und fährt darunter in 150 ms ease-out zurück (bei reduzierter Bewegung sofort). Im Abrechnungsbogen der Folge wirkt der Griff wie „Weiter“, weil er über `schliessen()` geht.
- Nicht unter einer Sperre, nicht solange ein Kommando wartet, nicht unter einer Fläche, die über der Oberfläche liegt (Logbuch).
- Eigene Entscheidungen: Beginnt der Zug auf einem Knopf im Kopf, übernimmt er erst ab `zug_ab` (8 dp, `oberflaeche.json`); darunter bleibt es ein Tipp. Die Schwelle rechnet mit der gezeichneten Oberkante des Sheets.
- Offen: Das Schließen über der Schwelle geschieht ohne die 150 ms nach unten (`brennpunkt.md`), wie bei den anderen Wegen auch. Bildversatz am Gerät nicht gemessen.
- Tests: `tests/integration/entscheidungs_oberflaeche/sheet_griff_test.gd` (11 Tests; vor dem Einhängen 9 davon rot).
- Web-Lauf, Export „Spieler“, Chromium 390 × 844 mit Touch-Ereignissen: Linien-Panel 80 dp gezogen bleibt offen, 100 dp schließt; im Menü Spielstand löst ein Zug über „Exportieren“ den Knopf nicht aus, ein Tipp schon; ein Zug im Logbuch über dem Kontor bewegt nichts. Bilder: `production/qa/evidence/eo-griff-*.png`.
- Behoben: Ersetzte ein anderes Sheet ein Panel der Karte (Hinweisband über Hafen-Panel), endete dessen Ruf auch beim Schließen nicht, und die Karte blieb abgedunkelt. `_oeffnen` behält den Ruf jetzt, bis der Stapel schließt; AC-21 bleibt unverändert. Test in `hinweisband_eingehaengt_test.gd`.
