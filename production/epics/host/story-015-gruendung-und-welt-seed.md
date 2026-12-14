# Story 015: Gründung und Welt-Seed

> **Epic**: Host
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 26, Nachzug 2026-12-11) und `design/gdd/einstieg.md` (Regel 4)
**Requirement**: `TR-kern-015` (Host-Teil; die Anforderung steht im Epic Simulationskern)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Die Bestätigung im Gründungsblatt ruft `gruendung_bestaetigen(name, hausfarbe, heimathafen)`. Der Host merkt die Gründung vor, erzeugt den Welt-Seed (`Crypto.generate_random_bytes`, 4 Byte als int) und ruft zu Beginn des nächsten `_process`, vor `Kern.bild()`, `Kern.welt_gruenden(gruendung)`. Ist schon eine Gründung vorgemerkt oder offen, liefert der Dienst `false`.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `Crypto.generate_random_bytes` ist hier die einzige Zufallsquelle des Hosts; die 4 Byte werden ohne Vorzeichen als int von 0 bis 2^32−1 gelesen.

**Control Manifest Rules (this layer)**:
- Required: Eine neue Welt wird nur über `Host.gruendung_bestaetigen` angestoßen, nur aus der Bestätigung; Abbrechen ruft ihn nie.
- Required: `Kern.welt_gruenden` zu Beginn des nächsten `_process`, vor `Kern.bild()`.
- Forbidden: Der Kern nutzt keinen freien Zufall; Tests geben den Seed im Fixture vor.

---

## Acceptance Criteria

- [ ] `gruendung_bestaetigen(name, hausfarbe, heimathafen)` liefert `true` und merkt die Gründung vor; ein zweiter Aufruf davor liefert `false`, ebenso während eine Gründung offen ist.
- [ ] Zu Beginn des nächsten `_process` ruft der Host `Kern.welt_gruenden(gruendung)` mit einem Seed aus einer injizierbaren Quelle, und zwar vor `Kern.bild()` (Aufruf-Protokoll).
- [ ] Der Seed liegt zwischen 0 und 2^32−1 (Test mit festen Bytes 00 00 00 00 und FF FF FF FF).
- [ ] Während die Gründung läuft, läuft die Hauptschleife weiter (`bild()` wird weiter gerufen); die Sperre der Spielerkommandos liegt im Kern.

---

## Implementation Notes

- Die Zufallsquelle ist eine Callable, im Standard `Crypto.generate_random_bytes(4)`.
- Das Gründungsobjekt (`name`, `hausfarbe`, `heimathafen`) definiert das Epic Simulationskern; die Story nutzt dessen Typ.

---

## Out of Scope

- Das Gründungsblatt (Presentation) und die Prüfung der Eingaben
- Anlegen der Plätze im Spielstand (Epic Spielstand)

---

## Files

- `src/host/host.gd`
- `tests/unit/host/host_gruendung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/host/host_gruendung_test.gd` — must exist and pass.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/host/story-009-host-verdrahtung-kern.md`, `production/epics/host/story-010-host-anmeldungen-vor-dem-laden.md`; `production/epics/simulationskern/story-042-welt-gruenden.md`, `production/epics/simulationskern/story-051-kern-zusammenfuehrung-gruendung-journal.md` (`welt_gruenden`)
- Unlocks: None
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: `welt_gruenden` liefern Kern-Story 042 und die Zusammenführung 051. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.
