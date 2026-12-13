# Story 015: Ladepipeline Schritt 4 — Formatmigration

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§8, §9 Schritt 4)
**ADR Decision Summary**: Die Formatversion ist von der Schema-Version getrennt und wird vom Spielstand selbst zuerst migriert, vor allen Abschnitten. Eine neuere Formatversion meldet „Bitte aktualisieren“, ohne ein Byte zu ändern.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine Byte-Logik.

**Control Manifest Rules (Foundation)**:
- Required: Die Formatversion migriert der Spielstand selbst vor allen Abschnitten.
- Required: Ein Platz älterer Formatversion ohne das Feld Sicherungszeit erhält bei der Formatmigration 0, angezeigt als „unbekannt“.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [x] **AC-25** GIVEN eine ältere beziehungsweise neuere Formatversion bei gleicher Schema-Version, WHEN geladen wird, THEN läuft im ersten Fall die Formatmigration vor allen Abschnittsmigrationen, und fehlt dem älteren Kopf die Sicherungszeit, trägt der migrierte Platz 0, angezeigt als „unbekannt“; im zweiten erscheint „Bitte aktualisieren“, und beide Plätze bleiben bytegleich.

---

## Implementation Notes

- Eine Fixture mit einem älteren Kopf (zehn int64-Felder statt elf) entsteht als Hilfsfunktion in `tests/fixtures/spielstand/`; sie ist kein zweites Golden-File.
- Der Zeitpunkt, an dem der migrierte Platz zurückgeschrieben wird, ist Story 030 (AC-24).

---

## Out of Scope

- Story 014: Abschnittsmigration.
- Story 030: Plätze bleiben bis zur ersten Sicherung bytegleich.

---

## Files

- `src/spielstand/format_migration.gd` (neu)
- `src/spielstand/lade_pipeline.gd` (klein geändert: Schritt 4 in `platz_pruefen`, neuere Formatversion in `_platz_auswerten`, Felder `sicherungszeit` und `roh_bytes`)
- `tests/fixtures/spielstand/format_alt_fixture.gd` (neu)
- `tests/integration/spielstand/spielstand_formatmigration_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_formatmigration_test.gd` — must exist and pass

**Status**: [x] Created, 6 Tests grün; Gesamtsuite 935 Tests, Exit 0

---

## Dependencies

- Depends on: `production/epics/spielstand/story-014-abschnittsmigration.md`
- Unlocks: Story 030

---

## Completion Notes

**Completed**: 2026-12-13 — COMPLETE WITH NOTES

- AC-25 belegt durch `spielstand_formatmigration_test.gd`: älterer Kopf wird vor Schritt 5 migriert (Schritt 5 liest nur das neue Layout; alpha migriert 1→2), Sicherungszeit 0, Store bytegleich, `roh_bytes` unverändert; neuere Formatversion ergibt `BITTE_AKTUALISIEREN`, kein Schreibzugriff, Store bytegleich.
- Offener Punkt aus Review erledigt: Ein Platz mit Formatversion über dem Build ergab zuvor `BESCHAEDIGT`; jetzt `BITTE_AKTUALISIEREN`. Gilt auch, wenn nur ein Platz neuer ist und der andere gültig (Entscheidung: sonst überschreibt der ältere Stand später Fortschritt).
- Eigene Entscheidung: Das alte Format trägt die Formatversion 0 (zehn int64-Felder, 84 Byte). `PlatzFormat.FORMAT_VERSION` bleibt 1, weil ein Anheben `platz_st.bin` und die Prüfsummen-Referenz ändern würde. ADR-0002 §7 und das GDD nummerieren die Formate nicht; die Lücke ist gemeldet, nicht in `docs/` eingetragen.
- Eigene Entscheidung: `GelesenerPlatz.bytes` ist nach Schritt 4 der migrierte Block (Schritt 5 braucht das Layout mit elf Feldern); `roh_bytes` hält den gelesenen Block. Story 030 entscheidet über das Zurückschreiben.
- Eigene Entscheidung: Eine neuere Formatversion wird nur an Kennung und Versionsfeld erkannt, das Layout ist unbekannt.
- Offen: „angezeigt als ‚unbekannt‘“ ist UI (Einstieg/Menü); hier belegt ist nur der Wert 0.
- TEU-Beschränkung von `SummeSeitBeginn`: betrifft diese Story nicht.
