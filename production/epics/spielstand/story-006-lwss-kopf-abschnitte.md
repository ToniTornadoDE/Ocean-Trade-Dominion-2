# Story 006: Binärformat LWSS — Kopf, Abschnittsrahmen und Fixture `ST`

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-002`, `TR-spielstand-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§7)
**ADR Decision Summary**: Der Platz beginnt mit `LWSS` und elf int64-Feldern Little Endian (Kopf 92 Byte, Sicherungszeit nach der Spielzeit); Abschnitte folgen aufsteigend nach UTF-8-Byte-Schlüssel. Gleicher Zustand und gleiche Kopffelder ergeben auf jedem Gerät denselben Block.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: GDScript-`int` ist int64; Bytes über `PackedByteArray.encode_s64`; Sortierung nach UTF-8-Bytes, nicht nach `String`-Vergleich.

**Control Manifest Rules (Foundation)**:
- Required: Binärformat `LWSS` mit elf int64-Feldern (Kopf 92 Byte), Abschnitte aufsteigend nach UTF-8-Byte-Schlüssel.
- Forbidden: Kein Zustand iteriert über ein `Dictionary`; der Kodierer sortiert die Schlüssel, bevor er kodiert.
- Required: Der Wertbaum-Kodierer liegt in `src/gemeinsam/wertbaum/` und hängt von keinem anderen Modul ab.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [ ] **AC-02** GIVEN derselbe Zustand mit umgekehrter Einfügefolge von Abschnitten und Tabellenpaaren, WHEN kodiert wird, THEN sind beide Blöcke byteweise gleich `platz_st.bin`.
- [ ] **AC-03** GIVEN die Abschnittsschlüssel „ä“, „a“ und „Z“ sowie eine Tabelle mit den Ganzzahlschlüsseln 3, −2 und 0, WHEN ein Platz gebaut wird, THEN beginnt er mit `4C 57 53 53`, gefolgt von zehn int64-Feldern und der Abschnittsanzahl als elftem (Kopf 92 Byte); die Abschnitte stehen in der Reihenfolge „Z“, „a“, „ä“, die Tabellenschlüssel in der Reihenfolge −2, 0, 3.
- [ ] Die Fixture `ST` (Stub-Systeme `alpha` Version 2 mit Migration 1→2 und `beta` Version 1, Abschnitte `log`, `verwaltung`, `messung`) wird mit einem festen Wert der Fake-Uhr `U` gebaut; `platz_st.bin` entsteht daraus und ist als Golden-Datei eingecheckt.

---

## Implementation Notes

- **Befund K1 (entschieden 2026-12-12, ADR-0002 §3 und Kommando-Format, ADR-0005 Abschnitt 4):** Die Kommandos im Abschnitt `log` von `ST` tragen die Kommandoart als Namen (Text, etwa `takt_setzen`), nie als Nummer; die Nummer gilt nur im Ereignisstrom, der nie gespeichert wird. `platz_st.bin` ist mit Namen gebaut; ein Test mit Nummer an dieser Stelle wäre falsch.
- Die Datei `platz_st.bin` entsteht neu, weil die Sicherungszeit im Kopf steht (GDD Fixtures, Entscheidung des Nutzers 2026-12-09).
- Die Sicherungszeit setzt der Spielstand selbst aus der injizierten `HostUhr`; ein Wert außerhalb 0 bis 2^33−1 wird als 0 („unbekannt“) geschrieben (ADR-0002 §1).
- Den Kodierer für den Wertbaum baut `production/epics/simulationskern/story-001-wertbaum-kodierer.md` (dort auch AC-01 und der Tabellenpaar-Teil von AC-02); diese Story nutzt ihn und baut Kopf und Abschnittsrahmen. AC-02 gilt hier für die Reihenfolge der Abschnitte und den ganzen Block gegen `platz_st.bin`.

---

## Out of Scope

- Story 007: Wertbaum-Einbindung, Kodierfehler und int64-Grenzfälle (AC-01, AC-04).
- Story 008: Datenprüfsumme im Kopf.

---

## Files

- `src/spielstand/platz_format.gd`
- `tests/fixtures/spielstand/platz_st.bin`
- `tests/fixtures/spielstand/st_fixture.gd`
- `tests/unit/spielstand/spielstand_lwss_kopf_test.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/spielstand/spielstand_lwss_kopf_test.gd` — must exist and pass

**Status**: [x] `tests/unit/spielstand/spielstand_lwss_kopf_test.gd` — 11 Tests, bestanden

---

## Dependencies

- Depends on: `production/epics/spielstand/story-003-rollback-fall-b-auswertung.md` (Gate „bestanden“); `production/epics/simulationskern/story-001-wertbaum-kodierer.md` (Wertbaum-Kodierer)
- Unlocks: Story 007, 008, 010, 014, 016, 019

## Completion Notes
**Completed**: 2026-12-13 (nachgeholt: /code-review und /story-done nach SKILL.md)
**Criteria**: 3/3 passing (AC-02, AC-03, Fixture ST und `platz_st.bin`)
**Deviations**: None gegen GDD und ADR-0002 §7. Advisory (behoben): `PlatzFormat.bauen` war 42 Zeilen lang (Grenze 40); Kopf und Abschnittsrahmen sind in `_kopf_bytes` und `_haenge_abschnitt` ausgelagert, Bytes unverändert (Golden-Test grün).
**Golden-Datei**: `platz_st.bin` stammt vom eigenen Kodierer. Unabhängig geprüft: alle elf Kopffelder von Hand gegen ADR-0002 §7 und GDD Regel 4 (`test_golden_kopf_steht_unabhaengig_fest`); zusätzlich Dekodierung der Datei mit einem getrennten Python-Leser (Länge 721 gleich Dateigröße, 5 Abschnitte aufsteigend nach UTF-8-Bytes, Rahmenlängen stimmen, alle Tabellen sortiert, Sicherungszeit 1797163200, Kommandoart als Name). Rest-Zirkularität: Der Wertbaum-Inhalt der Abschnitte ist Ausgabe des Kodierers von Kern-Story 001; seine Korrektheit sichern dessen Tests, nicht diese Datei. Die Datenprüfsumme steht 0: Story 008 muss `platz_st.bin` neu erzeugen.
**Test Evidence**: `tests/unit/spielstand/spielstand_lwss_kopf_test.gd` (11 Tests), Suite `bash tools/ci/run-tests.sh` Exit 0 (417 Testfälle)
**Reviewed by**: lead-programmer (/code-review nach SKILL.md, APPROVED WITH SUGGESTIONS, Suggestion behoben; Agenten-Gates QL-TEST-COVERAGE und LP-CODE-REVIEW nicht als eigene Helfer gestartet)

## Calls beyond the design
- Feld „Länge“ im Kopf ist die Länge des ganzen Blocks inklusive Kopf (`PlatzFormat.bauen`); GDD Edge Case „Länge passt nicht zum Block“ stützt das · kept 2026-12-13
- Datenprüfsumme steht als 0, bis Story 008 sie füllt (`PlatzFormat.bauen`) · kept 2026-12-13
- Formatversion dieses Builds ist 1 (`PlatzFormat.FORMAT_VERSION`) · kept 2026-12-13
- Abschnittsrahmen: Schlüssel als Text-Wert (Typmarke 1, Länge, UTF-8), Version int64, Inhaltslänge int64, Inhalt (GDD Regel 4) · kept 2026-12-13
- Inhalte und Kopfwerte von `ST` (Seed, Kommandos `takt_setzen`/`schiff_kaufen`, Uhr 1797163200) sind frei gewählt (`tests/fixtures/spielstand/st_fixture.gd`) · kept 2026-12-13
