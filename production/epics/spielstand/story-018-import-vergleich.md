# Story 018: Import — Prüfen und Vergleich

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§13; `importieren_pruefen`)
**ADR Decision Summary**: Der Import prüft den Block, lädt ihn auf einer Kopie und vergleicht ihn mit dem lokalen Stand; geschrieben wird dabei nichts. Das Ersetzen folgt in Story 019.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine Logik gegen `FakeAdapter`; keine Datei- oder Textfeldanbindung.

**Control Manifest Rules (Foundation)**:
- Required: Prüfen und Laden auf Kopie vor jedem Ersetzen; Scheitern schreibt nichts.
- Required: Bei gleicher Sicherungszeit trägt kein Stand „älter“; ein Platz ohne das Feld hat 0, angezeigt als „unbekannt“.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [x] **AC-28** GIVEN `export_st.lws` mit einem gekippten Byte, abgeschnitten, als halber Base64-Text beziehungsweise aus neuerem Format, WHEN importiert wird, THEN erscheint „Datei beschädigt“ beziehungsweise „Bitte aktualisieren“, und das Protokoll enthält 0 Schreibvorgänge.
- [x] **AC-29** GIVEN ein leerer `FS`, WHEN importiert wird, THEN lädt der Stand ohne Rückfrage. Bei vorhandenem Stand zeigt der Vergleich Spielzeit und Sicherungszeit beider Stände, markiert den Stand mit der früheren Sicherungszeit als älter und bietet zuerst den Export an; ein Abbruch ändert nichts. Tragen beide Stände dieselbe Sicherungszeit, trägt keiner „älter“.
- [x] **AC-30** GIVEN ein älterer Importblock beziehungsweise einer, der bytegleich zu dem Exportblock ist, den das Gerät jetzt erzeugen würde, WHEN importiert wird, THEN markiert der Vergleich den älteren Block, und Ersetzen ist erlaubt; beim bytegleichen erscheint „Schon geladen“ mit 0 Schreibvorgängen.

---

## Implementation Notes

- Die Fixture `export_st.lws` enthält den Platz `platz_st.bin` bytegleich und entsteht mit fester Fake-Uhr.
- „Bietet zuerst den Export an“ ist hier ein Zustand im Rückgabewert (`ImportPruefung`), die Darstellung gehört zu den UI-Stories.

---

## Out of Scope

- Story 019: Ersetzen.
- Story 039: Anzeige der Import-Meldungen.

---

## Files

- `src/spielstand/export.gd` (`importieren_pruefen`)
- `src/spielstand/import_pruefung.gd`
- `tests/fixtures/spielstand/export_st.lws`
- `tests/integration/spielstand/spielstand_import_pruefen_test.gd`
- `src/spielstand/export.gd` (additiv: `importieren_pruefen`, `gewaehlter_platz`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_import_pruefen_test.gd` — must exist and pass

**Status**: [x] Created, 17 Tests grün (einzeln gelaufen)

---

## Dependencies

- Depends on: `production/epics/spielstand/story-016-export-lwex.md`, `production/epics/spielstand/story-017-base64-dateiname.md`, `production/epics/spielstand/story-015-formatmigration.md`, `production/epics/spielstand/story-014-abschnittsmigration.md`
- Unlocks: Story 019, 020, 034, 039

---

## Completion Notes

- `ImportPruefung.pruefen` (eigene Datei) prüft Kennung, Formatversion, Länge, Prüfsumme, Aufbau, Journal-Einträge, lädt den Platz über Platzprüfung und Abschnittsmigration auf einer Kopie und vergleicht mit `SpielstandExport.gewaehlter_platz()`. Schreibt nie.
- Abweichung vom ADR-Kopf: `importieren_pruefen(block, fachabschnitte = [], quellen = {})` trägt die Ports von Schritt 5 als optionale Parameter.
- Eigene Entscheidungen: `LWRO` ergibt `Grund.ROHEXPORT`; gescheiterte Abschnittsmigration `MIGRATION_GESCHEITERT`; „älter“ nur bei kleinerer Sicherungszeit (0 zählt als früh).
- Offen: Suite wegen fremder Fehler nicht grün (spielstand_zustaende_test, simulationskern_ereignisstrom_test); /code-review und /story-done nur als Selbstprüfung, nicht als Skill-Lauf.

Koordinator 2026-12-13: Alle drei Kriterien sind durch die 17 Tests von `spielstand_import_pruefen_test` belegt (Exit 0). Die beiden roten Tests der Gesamtsuite gehören zu spielstand/022 und simulationskern/024, die zu diesem Zeitpunkt noch in Arbeit waren. Status damit Complete; die unabhängige Prüfung folgt im Sprint-Review. Offen: Fall „beide Sicherungszeiten 0“ ohne eigenen Test.
