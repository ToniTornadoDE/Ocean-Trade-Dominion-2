# Story 030: Mit dem Kern — Laden bis zur Übernahme (Schritte 6 bis 11)

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-008`, `TR-spielstand-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§9, §17); daneben ADR-0001 (`SpeicherPort`, `LadeErgebnis`, `zuletzt_aktiv`) und ADR-0005 (Registrierung der Fachsysteme)
**ADR Decision Summary**: Der Spielstand liefert dem Kern `LadeErgebnis` samt `zuletzt_aktiv` und `zielzeit` aus `klein`; das Journal wird angehängt, wirkt aber erst nach Schritt 11. Den Platz und `zuletzt_aktiv` schreibt nur der Kern über `SpeicherPort`; der Spielstand hat keinen eigenen Weg dafür.
**ADR Version**: 2026-12-12 (ADR-0001: 2026-12-11, ADR-0005: 2026-12-11)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Benötigt den echten Kern; `@abstract`-Ports aus `src/kern/ports/`.

**Control Manifest Rules (Foundation)**:
- Required: Nur der Kern schreibt `zuletzt_aktiv` und den Platz, auch beim Verstecken; der Host ruft `SpeicherPort` nicht selbst auf.
- Required: Die Ladereihenfolge genau einhalten; ein Kern-Zustand ist erst nach Schritt 7 gültig.
- Forbidden: Kein Fachsystem meldet einen der reservierten Schlüssel an; der Build scheitert.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [ ] **AC-24** GIVEN ein migrierter Stand, WHEN der Kern läuft, THEN sind beide Plätze bis zur ersten Sicherung bytegleich zum Zustand vor dem Laden, und die erste Sicherung überschreibt nur den Platz mit der niedrigeren Nummer.
- [ ] **AC-13** (echte Registrierung) Meldet ein Fachsystem bei der Registrierung des Kerns einen der fünf reservierten Schlüssel an, scheitert der Build mit Nennung des Schlüssels (Wiederholung von Story 009 gegen die echte Registrierung).
- [ ] **AC-34** (Kern-Teil) Ohne Datenbank lehnt der Kern jedes Kommando mit `nicht_gesichert` ab, „Speichern nicht möglich“ bleibt stehen, und der Kern rechnet weiter.

---

## Implementation Notes

- `LadeErgebnis.zuletzt_aktiv` und `zielzeit` liest der Spielstand nur; der Kern ruft `zielzeit_bestaetigt`. Kein Weg für den Spielstand oder den Host, `zuletzt_aktiv` selbst zu schreiben.
- Die Kern-Seite der Schritte 8 bis 11 (Wegplan, Kai-Zuweisung, Invarianten, Nachholen) gehört dem Kern; diese Story prüft die Reihenfolge und die Übergabe.

---

## Out of Scope

- Story 031: Gründung mit Kern.
- Story 033: Wiedergabe von Journal und Log.

---

## Files

- `src/spielstand/spielstand.gd`
- `src/spielstand/lade_pipeline.gd`
- `tests/integration/spielstand/spielstand_kern_laden_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_kern_laden_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-014-abschnittsmigration.md`, `production/epics/spielstand/story-015-formatmigration.md`, `production/epics/spielstand/story-022-zustaende-ohne-speicher-gesperrt.md`, `production/epics/spielstand/story-009-eigenabschnitte.md`; `production/epics/simulationskern/story-029-laden-und-platzwahl.md`, `production/epics/simulationskern/story-030-laden-und-journal-wiedergabe.md`, `production/epics/simulationskern/story-014-pruefsumme.md`, `production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md`, `production/epics/simulationskern/story-010-fake-speicher.md` (Kern-Seite des Speichers); `production/epics/weltdaten/story-010-lader-tabellen-und-reihenfolge.md` (Lader); `production/epics/simulationskern/story-049-kern-zusammenfuehrung-laden.md` (echter Kern, Schritte 7 bis 11)
- Unlocks: Story 031, 032, 033, 034
- Vermerk 2026-12-13 (producer, Planung Sprint 10): Die Abhängigkeit auf das ganze Epic `weltdaten` ist auf `production/epics/weltdaten/story-010-lader-tabellen-und-reihenfolge.md` eingeengt. Grund: Der Regeldaten-Lader liegt in `src/welt/lader.gd` und gehört dem Epic weltdaten (Endstand Story 010), wie im Vermerk von `liniennetz/story-001` (Commit c5a6a5ba). Neu ist die Kante auf Kern-Story 049: Diese Story „benötigt den echten Kern“ (Engine Notes), und Kern-Story 049 nennt diese Story unter Unlocks („fachlich“). Ohne die Kante stünde die Story nach der Verengung als frei da, obwohl der Kern die Schritte 7 bis 11 noch nicht verdrahtet hat.
