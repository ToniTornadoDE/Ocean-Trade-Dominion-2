# Story 008: Basisklasse `Fachsystem`, Systemordnung und `modul_registrieren`

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 26: Abschnitte je System mit Schlüssel und Version; Interactions with Other Systems)
**Requirement**: `TR-kern-002` (Ereignisse nach Phase und Quelle, Ereignisarten der Systeme); mitgedeckt `TR-kern-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Jedes Fachsystem erbt von `Fachsystem` und meldet sich beim Kern mit `modul_registrieren` an. Der Kern führt eine feste Liste in Systemordnung; die Reihenfolge der Anmeldung zählt nicht. Es gibt kein GDD-Kriterium für den Vertrag; die Kriterien stammen aus ADR-0005 §1.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§1, Key Interfaces)
**ADR Decision Summary**: `Fachsystem` ist eine `@abstract`-Basisklasse unter `src/kern/modul/`. Die Systemordnung `identitaet`, `liniennetz`, `schiffe`, `engpass`, `fracht`, `wirtschaft`, `investitionen`, `ki`, `ereignisse` ist eine Konstante im Kern; fehlt eine Stelle oder kommt sie doppelt vor, scheitert der Start.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5) auf Klasse und Methoden; Überschreibungen mit typisiertem `return` (4.7). `mock()` nie auf `Fachsystem` selbst; Tests nutzen die konkreten Testsysteme aus Story 011.

**Control Manifest Rules (this layer)**:
- Required: Systeme erhalten Abhängigkeiten per Konstruktor, nur als schmale API-Objekte
- Required: Fachsysteme schreiben Zustand nur in ihrem Abschnitt
- Forbidden: Referenz eines Systems auf die konkrete Klasse eines anderen

---

## Acceptance Criteria

*Aus ADR-0005 §1 (kein GDD-AC vorhanden, siehe Context):*

- [ ] GIVEN Testsysteme für alle neun Stellen der Systemordnung, registriert in zufälliger Reihenfolge, WHEN der Kern startet, THEN laufen Schreiben, Ableiten und Invariantenprüfung immer in Systemordnung.
- [ ] GIVEN eine Ordnungsstelle ist nicht besetzt oder ein Schlüssel kommt doppelt vor, WHEN der Kern startet, THEN scheitert der Start mit einem Programmfehler.
- [ ] GIVEN ein System mit einem Schlüssel, der nicht in der Ordnung steht, WHEN es registriert wird, THEN scheitert der Start.
- [ ] Die Hooks `startzustand_anlegen`, `nach_laden_ableiten`, `abschluss_nach_aufruf`, `invarianten` und `fehlerzaehler` haben Standardrümpfe laut Key Interfaces.

---

## Implementation Notes

- Dateien laut ADR: `src/kern/modul/fachsystem.gd`, `lesesicht.gd`, `lesesicht_register.gd`. `AbschnittSchreiber` und `AbschnittLeser` bauen auf dem Wertbaum (Story 001) auf.
- Die Systemordnung ist eine Konstante im Kern-Modul, nicht in einer Datendatei (sie bestimmt die Rechenreihenfolge und gehört zur Prüfsumme-Semantik).
- `modul_registrieren` speichert nur; die Prüfung „jede Stelle genau einmal“ läuft beim Start (`bild()` zum ersten Mal oder explizit `starten`). Lege das in einem Doc-Kommentar fest.
- Systeme haben eigene Fehlerzähler (`fehlerzaehler()`), die die CI zusätzlich zu E prüft (ADR-0005 §13).

---

## Out of Scope

- Story 011: konkrete Testsysteme
- Story 042: `startzustand_anlegen` im Gründungsablauf
- die Fachsystem-Epics: die echten Systeme

---

## Files

- `src/kern/modul/fachsystem.gd`, `lesesicht.gd`, `lesesicht_register.gd`, `abschnitt_schreiber.gd`, `abschnitt_leser.gd`
- `src/kern/kern.gd` (nur `modul_registrieren` und die Startprüfung; das Gerüst entsteht in Story 013)
- `tests/unit/simulationskern/simulationskern_modul_registrieren_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_modul_registrieren_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-001-wertbaum-kodierer.md` (Wertbaum, siehe Implementation Notes), `story-006-ports-kommando-lesesicht-strom-nachweis.md`, `story-007-kern-einstellungen.md`
- Unlocks: `story-011-testsysteme-und-ki-stub.md`, `story-013-spielzeit-und-zielzeit.md`, `story-014-pruefsumme.md`, `story-042-welt-gruenden.md`
