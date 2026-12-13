# Story 016: Export `LWEX` aus gespeicherten Bytes

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§13)
**ADR Decision Summary**: Der Exportblock beginnt mit `LWEX`, gefolgt von Formatversion, Länge, Datenprüfsumme, Länge des Platzes und Anzahl der Journal-Einträge; dann der Platz bytegleich und je Eintrag Länge und Bytes. Der Export arbeitet auf den zuletzt bestätigten oder geladenen Bytes und braucht weder Regeldaten noch Kern.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine Byte-Logik; Download und Teilen sind Story 017 und die UI-Stories.

**Control Manifest Rules (Foundation)**:
- Required: Export `LWEX` arbeitet auf den zuletzt bestätigten oder geladenen Bytes, ohne Regeldaten und Kern.
- Required: Lesen, Kürzen und Export des Journals überspringen die Text-Schlüssel `waechter` und `ersetzen_offen`.
- Required: Journal-Einträge bleiben im Export unverändert; die Kommandoart steht darin als Name (Befund K1, 2026-12-12).

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story (AC-27, Teil 1; Dateiname und Base64 in Story 017):*

- [x] **AC-27** GIVEN die Plätze 5 und 6, dahinter die Journal-Einträge 101 und 102 (gültig), 103 (beschädigt) und 104 (gültig) mit Generation ab der `journal_basis` von Platz 6, einen weiteren Eintrag 102 mit kleinerer Generation, einen scheiternden Weltdaten-Lader und keinen Kern, WHEN exportiert wird, THEN beginnt der Block mit `LWEX` und enthält Platz 6 bytegleich und genau die Einträge 101 und 102 mit gültiger Generation; 103, 104 und der ältere Eintrag 102 fehlen.
- [x] **AC-27** (Rohexport) Ohne gültigen Platz entsteht ein Rohexport beider Plätze und des Journals.
- [x] **AC-27** (Warten) Während eines Platzschreibens, auf das `FS` nicht antwortet, gelingt der Export ohne Warten und nimmt den neuesten bestätigten Platz.

---

## Implementation Notes

- Der Export löst nie selbst einen Download aus; das tut ein Tipp des Spielers (Story 017, UI-Stories).
- Die Datenprüfsumme im Kopf von `LWEX` kommt aus Story 008.

---

## Out of Scope

- Story 017: Dateiname, Base64-Text.
- Story 018: Import.

---

## Files

src/spielstand/export.gd
tests/integration/spielstand/spielstand_export_test.gd

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_export_test.gd` — must exist and pass

**Status**: [x] Created, 8 Tests grün (2026-12-13)

---

## Dependencies

- Depends on: `production/epics/spielstand/story-008-datenpruefsumme.md`, `production/epics/spielstand/story-013-journal-kuerzen.md`, `production/epics/spielstand/story-005-fake-adapter-fehlerinjektion.md`
- Unlocks: Story 017, 018, 022

---

## Completion Notes

**Completed**: 2026-12-13. Alle drei AC-27-Teile durch `tests/integration/spielstand/spielstand_export_test.gd` belegt (8 Tests, grün). Review: `/code-review`-Kernphasen als Selbstprüfung, keine BLOCKING-Befunde.

**Eigene Entscheidungen** (ADR/GDD sagen dazu nichts):
- Klasse `SpielstandExport` (Datei `export.gd`; `Export` wäre als Klassenname zu allgemein). Der Export hält die Bytes im Speicher und wird über `platz_merken(name, bytes, log_ende)` und `eintrag_merken(log_index, generation, bytes)` gefüttert; `exportieren()` liest nur diesen Stand und wartet nie.
- `LWEX`-Kopf: Kennung + int64 Formatversion (1), Länge des Blocks, Datenprüfsumme (Feld zählt als Nullen, wie beim Platz), Länge des Platzes, Anzahl der Einträge = 44 Byte.
- Rohexport hat eigene Kennung `LWRO` (Kopf 52 Byte: Formatversion, Länge, Prüfsumme, Länge A, Länge B, Anzahl; dann A, B, alle Einträge unverändert). Die ADR legt den Rohexport nicht fest; Story 018 (Import) muss `LWRO` erkennen und ablehnen.
- Das Log-Ende je Platz kommt vom Aufrufer (steht nicht im `LWSS`-Kopf; es liegt im Kern-Abschnitt und der Export braucht den Kern nicht).
- Platz im Export ist `roh_bytes` (bytegleich zum Gespeicherten, auch bei älterer Formatversion). Platzwahl über `LadePipeline.platz_pruefen`/`platz_waehlen`.
- Eintrag, dessen Wertbaum-Kopf (Log-Index, Generation) vom Schlüssel abweicht, gilt als beschädigt.

**Offen**:
- Die Speisung im laufenden Betrieb fehlt noch: `PlatzSchreiber` und `Journal` rufen `platz_merken`/`eintrag_merken` noch nicht, und das Laden (ADR §9 Schritt 6, Journal lesen) ist noch nicht gebaut. Der Test speist den Export über das Signal `platz_bestaetigt`. Kleine Verdrahtung beim Host oder in Story 017/018/022 nötig. Beim Kürzen soll `eintraege_bis_vergessen` laufen.
- Fremder Test rot: `simulationskern_architektur_scan_test.gd::test_quelltext_hat_keine_verletzung` meldet `src/gemeinsam/wertbaum/wertbaum_kodierer.gd:107:fliesskomma`. Nicht von dieser Story.

**Unabhängiges Review (lead-programmer, 2026-12-13)**: APPROVED WITH SUGGESTIONS, story-done COMPLETE WITH NOTES, Status bleibt Complete. ADR-0002 §13 hatte eine Lücke (LWRO, Herkunft von Log-Ende und Generation, 44-Byte-Kopf); Nachtrag in ADR-0002 geschrieben, Freigabe durch den Nutzer offen. Advisory: `export.gd` hat keine Doc-Kommentare an den privaten Helfern und ist im Betrieb noch nicht verdrahtet (siehe Offen); `_gueltige_eintraege` bricht bei Lücken im Log-Index nicht ab, nur bei beschädigten Einträgen (Regel 15 nennt nur diese).
