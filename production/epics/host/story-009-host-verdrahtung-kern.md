# Story 009: Verdrahtung von Kern, Ports und Einstellungen

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/simulationskern.md` (Dependencies, Host-Eingänge)
**Requirement**: Verdrahtung nach ADR-0003 §2; stützt TR-messung-002 (Eingänge erreichen Kern und Spielstand); kein eigenes Host-TR

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Der Host erzeugt Regeldaten, Spielstand-Adapter und Kern (`RefCounted`, ohne Knoten) und injiziert `HostUhr` und `HostScheiben`. Dieselbe `HostUhr`-Instanz erhält der Spielstand. Der Kern bekommt den `HausfarbenLeser` und als letzten Parameter `KernEinstellungen` mit `testbau = false` und `messbau` aus dem Feature-Tag.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `OS.has_feature("messbau")` liest das Feature-Tag aus Story 001; im Editor und headless fehlt es.

**Control Manifest Rules (this layer)**:
- Required: Der Host übergibt `testbau` immer als `false`; `messbau` setzt er aus `OS.has_feature("messbau")`; beide zugleich sind ein Programmfehler und der Start scheitert.
- Required: Dieselbe `HostUhr`-Instanz geht an Kern und Spielstand.
- Required: Der Host übergibt den `HausfarbenLeser` aus `Darstellung.hausfarben()`, nie den Leser `Darstellung`.

---

## Acceptance Criteria

- [x] Der Host erzeugt `Kern` mit `Kern._init(uhr, scheiben, speicher, regeln, hausfarben, einstellungen)`; im Test mit Fake-Kern prüft ein Aufruf-Protokoll die Parameter und ihre Reihenfolge.
- [x] Kern und Spielstand halten (Kern per Identität belegt; Spielstand erhält die Uhr erst im Platzschreiber, Story 010; siehe Completion Notes) dieselbe `HostUhr`-Instanz (Identitätsvergleich).
- [x] `KernEinstellungen.testbau` ist immer `false`; `messbau` ist `true` genau dann, wenn das Feature-Tag gesetzt ist (Tag-Quelle im Test injiziert).
- [x] Meldet die Tag-Quelle `testbau` und `messbau` zugleich, scheitert der Start mit einem Fehler.
- Übertrag 2026-12-14 (kein AC dieser Story mehr, Plan Sprint 15 V1): Der Screenshot der Startfehler-Meldung (AC-B1) geht an ein künftiges Epic „Einstieg“, Gestaltung nach `design/ux/einstieg.md`. Diese Story liefert Befund und Wortlaut als Daten (`Host.Ergebnis.verstoss`, `Host.MELDUNG_DATEN_BESCHAEDIGT`, `Host.startmeldung()`) und testet sie; einen Bildschirm baut sie nicht.

---

## Implementation Notes

- Reihenfolge der Erzeugung: Regeldaten (Lader aus ADR-0004), Spielstand-Adapter, Uhr, Scheiben, Einstellungen, Kern.
- Der Adapter und die Anmeldungen vor dem Laden folgen in Story 010; der Welt-Seed in Story 015.
- Die Fachsysteme erhalten dieselbe `KernEinstellungen`-Instanz im Konstruktor (Registrierung mit `Kern.modul_registrieren` gehört zu den Epics der Fachsysteme).

---

## Out of Scope

- Wahl des Spielstand-Adapters und Anmeldung von Eigenabschnitt und Nachweis: Story 010
- Gründung: Story 015
- Inhalt von `Kern`, `KernEinstellungen`, Spielstand und Lader (Epics Simulationskern, Spielstand, Weltdaten)

---

## Files

- `src/host/host.gd`
- `tests/integration/host/host_verdrahtung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/host/host_verdrahtung_test.gd` — must exist and pass.

**Status**: [x] `tests/integration/host/host_verdrahtung_test.gd` erstellt, 12 Tests grün (2026-12-14)

---

## Dependencies

- Depends on: `production/epics/host/story-004-host-uhr.md`, `production/epics/host/story-005-host-eingaenge-zeitzone-build-kennung.md`, `production/epics/host/story-008-host-knoten-hauptschleife.md`; `production/epics/simulationskern/story-005-ports-uhr-scheibe-speicher.md`, `production/epics/simulationskern/story-007-kern-einstellungen.md`, `production/epics/simulationskern/story-013-spielzeit-und-zielzeit.md` (`SpeicherPort`, `KernEinstellungen`, Kern-Konstruktor), `production/epics/spielstand/story-009-eigenabschnitte.md` (Spielstand mit gemeinsamer Uhr), `production/epics/weltdaten/story-008-lader-pflichtfelder-und-abdruck.md`, `production/epics/weltdaten/story-010-lader-tabellen-und-reihenfolge.md` (Lader)
- Unlocks: `production/epics/host/story-010-host-anmeldungen-vor-dem-laden.md`, `production/epics/host/story-015-gruendung-und-welt-seed.md`, `production/epics/host/story-018-messbau-steuerung-grundlage.md`
- Vermerk 2026-12-14 (technical-director): Die Kanten „Epics Simulationskern, Spielstand, Weltdaten“ sind auf die Stories eingeengt, die Kern, `KernEinstellungen`, `SpeicherPort` und den Lader liefern (Klammerangabe); alle sind Complete. Neu ist AC-B1, der Screenshot der Startfehler-Meldung aus Weltdaten-Story 023.

---

## Completion Notes

- Umsetzung: `Host.starten(eingaben: Host.Eingaben) -> Host.Ergebnis` in `src/host/host.gd`. Alle Außenwelt-Quellen (Regeldaten-Texte, Speicher, Uhr, Tags, Kern-Fabrik) sind injiziert. Reihenfolge: Regeldaten, Darstellung, Tags, Uhr, Scheiben, Einstellungen, Kern, Spielstand, `verdrahten`.
- Verstoß in Klasse A: kein Kern, kein Spielstand, Speicher unberührt; `Ergebnis.verstoss` trägt Art und Kennung, `Host.startmeldung()` den Wortlaut.
- Offen: Der Spielstand erhält die Uhr erst beim Platzschreiber (`platz_schreiber_bauen(adapter, uhr, ...)`, Story 010). Story 009 belegt nur, dass `Ergebnis.uhr` dieselbe Instanz ist, die der Kern erhielt. Die Weitergabe an den Platzschreiber gehört in Story 010.
- Offen aus 008: Die Klasse-B-Werte des Scheibenbudgets (`HostScheiben.Werte`) hat kein Feld in `LadeBefund` und keine Datei in `assets/data/`; die Story verlangt es nicht. `Eingaben.scheiben_werte` nimmt sie vom Aufrufer. Quelle der Werte klärt ein Folge-Task (Weltdaten/Host).
- Spielstand-Adapter, Anmeldungen und Gründung: Stories 010 und 015.
