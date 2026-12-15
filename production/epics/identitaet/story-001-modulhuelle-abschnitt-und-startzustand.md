# Story 001: Modulhülle `Identitaet`, Abschnitt `identitaet` v1 und Startzustand

> **Epic**: Reederei-Identität
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch technical-director, Entscheidung zu host/024 AC-2, Lücke A)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Regeln 6 und 8; Edge Cases „Laden und Versionen“)
**Requirement**: TR-identitaet-001 bis -009, soweit Abschnitt, Startzustand und Lesesicht betroffen (`docs/architecture/tr-registry.yaml` frisch lesen)
**ADR Governing Implementation**: ADR-0005 (§1, §2, §3, §6); ADR-0002 (Abschnitt, Laden)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5) steht in eigener Zeile vor `class_name`; jede Überschreibung mit typisierter Rückgabe hat in allen Pfaden ein explizites `return` (4.7).

Entscheidung technical-director (2026-12-15): Die Stelle `identitaet` der `Kern.SYSTEMORDNUNG` wird mit einer echten Modulhülle besetzt, nicht mit einem Platzhalter und nicht über optionale Stellen im Kern. Die Hülle schreibt schon das endgültige Format v1, damit später keine Migration von einem Wegwerf-Format nötig ist. Muster: `wirtschaft/008`.

---

## Acceptance Criteria

- [ ] **AC-1** `src/systeme/identitaet/identitaet.gd` erbt von `Fachsystem`, `schluessel()` ist `identitaet`, `version()` ist 1; `kommandoarten()` und `ereignisarten()` sind leer.
- [ ] **AC-2** `startzustand_anlegen` legt den Abschnitt mit `name`, `hausfarbe` (aus der `Gruendung`) und `heimathafen` (aus dem Regeldaten-Wert `spieler_heimathafen`) an; ohne Gründungsparameter ein Fehler, kein stiller Vorgabewert.
- [ ] **AC-3** `abschnitt_schreiben`/`abschnitt_lesen` sind bitgleich im Rundlauf; `abschnitt_lesen` mit unbekannter Version liefert `false`.
- [ ] **AC-4** `IdentitaetApi` bzw. Lesesicht mit `identitaet_lesen()` (Name, Hausfarbe, Heimathafen, Heimatregion über die Weltdaten-Lesesicht); Rückgabe ist eine Kopie.
- [ ] **AC-5** `spieler_heimathafen` steht als Abschnitt `identitaet` in den Regeldaten (über die Quelldatei und das Bauwerkzeug wie weltdaten/029) und wird beim Laden gegen die Hafenkennungen geprüft.
- [ ] **AC-6** Der Architektur-Scan (simulationskern/059) findet in `src/systeme/identitaet/` keine konkrete Klasse eines anderen Systems.

---

## Implementation Notes

- Abgrenzen: Namensprüfung, Normalisierung, Gründungsblatt und Ladeabbruch ohne Abschnitt sind spätere Stories.
- `assets/data/regeldaten/**` gehört Bahn D: AC-5 läuft dort, seriell nach weltdaten/030.

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/systeme/identitaet/**` (neu)
- `assets/data/regeldaten/quelle/regeldaten_quelle.json`, erzeugte `regeldaten.json` und `abdruecke.json` (AC-5, Bahn D)
- `tests/unit/identitaet/` (neu)

## Test Evidence

**Story Type**: Integration
**Status**: [ ] offen

## Dependencies

- Depends on: `production/epics/weltdaten/story-030-regeldaten-abschnitte-der-fachsysteme-und-ladepfad.md`, `production/epics/wirtschaft/story-008-modulhuelle-api-und-startzustand.md`
- Unlocks: `production/epics/host/story-026-spielstart-mit-echten-systemen-und-regeldaten.md`
