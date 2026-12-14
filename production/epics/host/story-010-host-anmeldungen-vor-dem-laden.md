# Story 010: Adapterwahl und Anmeldungen vor dem Laden

> **Epic**: Host
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/simulationskern.md` (Laden, Nachweis) und ADR-0002 §15
**Requirement**: Anmeldungen nach ADR-0003 §2; kein eigenes Host-TR

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Bevor der Kern das Laden startet (`laden_starten`), meldet der Host beim Spielstand mit `eigenabschnitt_anmelden` die Quellen von Einstieg, Zeitraffer/Rückkehr/Logbuch (nur Web-Build) und Test-Messung an und meldet den Nachweis genau einmal mit `Kern.nachweis_anmelden(port)` beim Kern an.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `OS.has_feature("web")` wählt den Adapter (`IdbAdapter` im Web, `FakeAdapter` headless und in Tests).

**Control Manifest Rules (this layer)**:
- Required: Der Host meldet jede Quelle vor `laden_starten` mit `eigenabschnitt_anmelden` an; nur die drei reservierten Schlüssel, je einer. Ein anderer Schlüssel oder eine zweite Quelle lässt den Start scheitern.
- Required: `Kern.nachweis_anmelden(port)` vor dem Start des Ladens, genau einmal; ein zweiter Aufruf ist ein Programmfehler.
- Forbidden: Der Host ruft `SpeicherPort` für Sicherungen nicht selbst.

---

## Acceptance Criteria

- [ ] Der Host wählt im Web-Build den `IdbAdapter`, sonst den `FakeAdapter` (Quelle des Web-Merkmals injiziert, im Test beide Zweige).
- [ ] Mit Fakes ordnet ein Aufruf-Protokoll alle `eigenabschnitt_anmelden` und `Kern.nachweis_anmelden` vor `laden_starten`; die Logbuch-Quelle fehlt außerhalb des Web-Builds.
- [ ] Der Nachweis wird genau einmal angemeldet; ein zweiter Versuch lässt den Start scheitern.
- [ ] `laden_starten` wird erst nach den Anmeldungen und nur einmal je Start gerufen.

---
- [ ] **AC-B1** (aus host/009, Koordinator 2026-12-14) `platz_schreiber_bauen` erhält dieselbe `HostUhr`-Instanz, die der Kern bekam (`Host.Ergebnis.uhr`); Identitätsvergleich im Test.
- [ ] **AC-B2** (Review Sprint 15, aus host/009, weltdaten/023, brennpunkte/001, ereignisse/001) `Host.starten` reicht `LadeBefund.brennpunkte_regeln`, `LadeBefund.ereignis_regeln` und `LadeBefund.protokoll` (Stufe 5/6 und Prüfung 7) heute an niemanden weiter; nur `befund.regeln` erreicht den Kern. Festlegen und im Test belegen, wer die Klasse-B-Befunde erhält (Fachsysteme per Konstruktor oder Anmeldung) und wohin das Entwicklerprotokoll geht. Der Kern-Teil (Konstruktorparameter von `Kern`) gehört zu Bahn K / simulationskern/055.

## Implementation Notes

- Die Quellen selbst liefern ihre Epics (Einstieg, Zeitraffer, Rückkehr, Logbuch, Messung); die Story nutzt Fakes mit demselben Schnittstellen-Typ.
- Im Testgerüst übernimmt das Testgerüst diese Anmeldung, nicht der Host.

---

## Out of Scope

- Verdrahtung von Kern und Ports: Story 009
- Inhalt der Eigenabschnitte und des Nachweises (Epics der Fachsysteme)

---

## Files

- `src/host/host.gd`
- `tests/integration/host/host_anmeldungen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/host/host_anmeldungen_test.gd` — must exist and pass.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/host/story-009-host-verdrahtung-kern.md`; `production/epics/spielstand/story-009-eigenabschnitte.md`, `production/epics/spielstand/story-027-idb-adapter.md`, `production/epics/spielstand/story-004-fake-adapter-kern.md` (`eigenabschnitt_anmelden`, `IdbAdapter`, `FakeAdapter`), `production/epics/simulationskern/story-013-spielzeit-und-zielzeit.md`, `production/epics/simulationskern/story-049-kern-zusammenfuehrung-laden.md` (`nachweis_anmelden`, `laden_starten`)
- Unlocks: `production/epics/host/story-015-gruendung-und-welt-seed.md`
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Eigenabschnitte liefert Spielstand-Story 009, die Adapter 027 und 004, `nachweis_anmelden` Kern-Story 013, `laden_starten` Kern-Story 049. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.
