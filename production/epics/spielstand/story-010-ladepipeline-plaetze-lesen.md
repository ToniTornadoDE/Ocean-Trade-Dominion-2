# Story 010: Ladepipeline Schritte 1 bis 3 — Beanspruchen, Plätze lesen, Platz wählen

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-008`, `TR-spielstand-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§9 Schritte 1 bis 3)
**ADR Decision Summary**: Die Ladereihenfolge ist fest: Regeldaten prüfen, Generation beanspruchen, beide Plätze lesen und prüfen, Platz wählen. Vor dem Beanspruchen liest der Spielstand keinen Platz.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Asynchron über Signale des `SpeicherAdapter`; `await` auf Signale, keine Polling-Schleife.

**Control Manifest Rules (Foundation)**:
- Required: Die Ladereihenfolge genau einhalten; kein Journal-Kommando wirkt vor Schritt 11.
- Required: Ein scheiternder Abschnitt lässt das ganze Laden scheitern, ohne ein Byte der Plätze zu ändern.
- Required: Mit Quota- oder Öffnungsfehler siehe Story 022 (L10).

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [x] **AC-22** GIVEN ein Platz mit falscher Kennung und einer mit falscher Länge, WHEN geladen wird, THEN zeigt das Protokoll das Beanspruchen der Generation vor dem ersten Lesen, und die Stub-Systeme erhalten für beide Plätze 0 Aufrufe.
- [x] **AC-45** GIVEN zwei gültige Plätze mit gleicher Sicherungsnummer und den Generationen 5 und 6 beziehungsweise mit gleicher Generation, WHEN geladen wird, THEN gilt der Platz mit Generation 6 beziehungsweise Platz A.
- [x] **AC-37** GIVEN ein Platzschreiben, das `FS` beim Verstecken abbricht beziehungsweise nur halb schreibt, WHEN geladen wird, THEN gilt der andere Platz.

---

## Implementation Notes

- Der Aufruf des Weltdaten-Laders (Schritt 1) geht über einen schmalen Port; hier läuft er gegen einen Stub (Epic weltdaten liefert den echten Lader, ADR-0004).
- Die Datenprüfsumme aus Story 008 entscheidet über „gültig“; ein halb geschriebener Platz fällt dadurch durch.

---

## Out of Scope

- Story 014 und 015: Migration der Abschnitte und des Formats (Schritte 4 und 5).
- Story 030: Übernahme durch den Kern (Schritte 7 bis 11).
- Story 022: Datenbank fehlt, Beanspruchen scheitert.

---

## Files

- `src/spielstand/spielstand.gd`
- `src/spielstand/lade_pipeline.gd`
- `src/spielstand/regeldaten_pruefer.gd` (neu: Port zu Schritt 1)
- `tests/integration/spielstand/spielstand_lade_plaetze_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_lade_plaetze_test.gd` — must exist and pass

**Status**: [x] Created, 14 Tests, Suite Exit 0 (641 Testfälle)

---

## Dependencies

- Depends on: `production/epics/spielstand/story-004-fake-adapter-kern.md`, `production/epics/spielstand/story-005-fake-adapter-fehlerinjektion.md`, `production/epics/spielstand/story-006-lwss-kopf-abschnitte.md`, `production/epics/spielstand/story-008-datenpruefsumme.md`, `production/epics/spielstand/story-009-eigenabschnitte.md`; `production/epics/simulationskern/story-005-ports-uhr-scheibe-speicher.md` (`LadeErgebnis`; falls dort nicht enthalten, klärt `/dev-story` die Story, die es baut)
- Unlocks: Story 014, 015, 022, 030

---

## Completion Notes
**Completed**: 2026-12-13 | **Verdikt**: COMPLETE WITH NOTES
**Criteria**: 3/3 passing
- AC-22: `test_beanspruchen_steht_im_protokoll_vor_dem_ersten_lesen` (Protokoll: Beanspruchen vor erstem `lesen_alle`; Quelle mit 0 Aufrufen; Status BESCHAEDIGT).
- AC-45: `test_gleiche_nummer_hoehere_generation_gewinnt` (5 gegen 6 gilt B), `test_gleiche_nummer_gleiche_generation_gilt_platz_a`; dazu `test_hoechste_sicherungsnummer_schlaegt_hoehere_generation`.
- AC-37: `test_abgebrochenes_schreiben_laesst_den_anderen_platz_gelten` (ONABORT), `test_halb_geschriebener_platz_faellt_durch_und_der_andere_gilt` (HALB).
- Schritt 1: `test_ungueltige_regeldaten_beenden_ohne_beanspruchen_und_ohne_schreiben`; Schritt 3 `klein`: `test_zuletzt_aktiv_und_zielzeit_kommen_aus_klein`.
**Deviations**: None gegen ADR-0002 §9. Neue Datei `regeldaten_pruefer.gd` (nicht in der Files-Liste): der schmale Port aus den Implementation Notes.
**Eigene Entscheidungen**: (1) Plätze liegen unter den Text-Schlüsseln `A` und `B` im Store `plaetze` (ADR-0002 §2). (2) Formatversion gilt als gültig von 1 bis `PlatzFormat.FORMAT_VERSION`; eine neuere Version gilt als ungültiger Platz (Behandlung zu neuer Formate bleibt Story 015). (3) Die Pipeline endet mit eigenem `LadePipeline.Status` (GEWAEHLT, REGELDATEN_UNGUELTIG, BEANSPRUCHEN_GESCHEITERT, LESEN_GESCHEITERT, LEER, BESCHAEDIGT); die Abbildung auf L1 bis L10 bleibt Story 022/030. (4) Zustandsautomat über das Signal `fertig` des Adapters, kein `await`: funktioniert mit dem synchronen FakeAdapter und dem asynchronen IdbAdapter. (5) Beanspruchen läuft mit `ersetzen_marke=false`; die gelesene Marke steht in `Ergebnis.marke_generation` (Auswertung §18 gehört zu Story 019/030). (6) `Spielstand.lade_pipeline_bauen(adapter, pruefer)` als dünne Fabrik.
**Offen**: Der Kopf-Abschnitt `kern` und V10 (Besitz) berührt diese Story nicht. Story 027 stellt `FakeAdapter.oeffnen()` auf asynchron um; die Pipeline ruft `oeffnen` noch nicht auf (Öffnen und Beanspruchen-Wiederholung von §17 gehören zu Story 022). Weiterhin offen aus Story 009: Rückschreiben reservierter Abschnitte ohne Quelle (Story 012/030).
**Test Evidence**: `tests/integration/spielstand/spielstand_lade_plaetze_test.gd` (14 Tests)
**Reviewed by**: Selbstprüfung nach /code-review (Kernphasen: Standards, Typisierung, Namensregeln, Grep auf verbotene Wörter); keine Agenten-Gates gestartet.

**Unabhängiges Review 2026-12-13 (lead-programmer)**: Verdikt COMPLETE WITH NOTES, Status bleibt Complete.
- Reihenfolge, Platzwahl (Sicherungsnummer, Generation, Platz A) und Einmaligkeit von `fertig` stimmen mit ADR-0002 §9 und Spielstand Regel 11 überein; AC-22, AC-37, AC-45 sind durch Tests belegt.
- Behoben im Review: fehlende Doc-Kommentare an den Feldern von `GelesenerPlatz` und `Ergebnis.status`.
- Advisory, offen: Eine Formatversion über `PlatzFormat.FORMAT_VERSION` gilt als ungültiger Platz (BESCHAEDIGT). Spielstand Edge Case „Version größer als im Build“ verlangt „Bitte aktualisieren“; die Unterscheidung gehört zu Story 015. `Ergebnis` kennt kein eigenes Merkmal dafür.
- Advisory: Die Story nennt in `## Files` `spielstand.gd` und `regeldaten_pruefer.gd`; beide sind geändert/neu und gelistet, in den Completion Notes steht die Datei zusätzlich als „nicht in der Files-Liste“ (veraltet).
