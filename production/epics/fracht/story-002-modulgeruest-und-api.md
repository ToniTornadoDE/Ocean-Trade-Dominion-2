# Story 002: Modulgerüst `Fracht`, `FrachtApi` und Fehlerzähler

> **Epic**: Fracht und Nachfrage
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Interactions with Other Systems; Regel 13)
**Requirement**: `TR-fracht-001`, `TR-fracht-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut die Klasse `Fracht` als Unterklasse von `Fachsystem` mit dem Schlüssel `fracht`, Version 1 und den Ereignisarten `nachfrage_wandel`, `fracht_entsteht`, `fracht_start`, `nachfrage_phase` (nur Namen). Sie legt außerdem die abstrakte `FrachtApi` an, über die Schiffe und Reisen, Ereignisse und Wirtschaft Fracht rufen, und den Fehlerzähler F. Fracht besitzt keine Kommandoart.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§1, §5, §8, §13)
**ADR Decision Summary**: Jedes Fachsystem erbt von der `@abstract`-Basisklasse `Fachsystem`, wird über `modul_registrieren` angemeldet und erhält Abhängigkeiten per Konstruktor als schmale `*Api`-Objekte nur in den Richtungen der Matrix. Ereignisarten gehen nur mit Namen an den Kern; IDs und Phasen stehen in den Regeldaten.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` steht in eigener Zeile vor `class_name`; abstrakte Methoden haben keinen Rumpf. Jede Überschreibung mit typisierter Rückgabe hat in allen Pfaden ein explizites `return` (4.7).

**Control Manifest Rules (this layer)**:
- Required: Pflichtmethoden von `Fachsystem` überschreiben; Fehler über `Kern.fehler_melden`, F nie in E
- Forbidden: Signale, Autoloads, konkrete Klassen anderer Fachsysteme, Ereignisart-IDs und Phasen im Code
- Guardrail: nur Aufrufe der Matrix aus ADR-0005 §8

---

## Acceptance Criteria

*Aus ADR-0005 und GDD Regel 13; das GDD hat kein AC für das Gerüst. Das Registrierungsverhalten folgt AC-47 (nur Fehlerzähler F bleibt 0):*

- [ ] `Fracht` meldet sich mit dem Schlüssel `fracht` und Version 1 über `modul_registrieren` an; `Fracht.kommandoarten()` ist leer, `ereignisarten()` nennt die vier Namen ohne IDs und Phasen.
- [ ] `FrachtApi` stellt `ladung_holen`, `ladung_abgeben`, `ladung_zurueck`, `linie_bedient` und `nachfrage_faktor` bereit, ohne variadische Argumente; ein Scan-Test findet in `src/systeme/fracht/` keine konkrete Klasse eines anderen Fachsystems.
- [ ] Der Fehlerzähler F ist über `fehlerzaehler()` lesbar, startet bei 0 und zählt nicht zusätzlich in E.

---

## Implementation Notes

- Sechs unbenutzte Hooks bleiben beim Standardrumpf; `startzustand_anlegen`, `nach_laden_ableiten` und `abschluss_nach_aufruf` werden in den Stories 013, 015 und 017 gefüllt.
- Die Konstruktoren nehmen `KernEinstellungen` und die erlaubten APIs (`LiniennetzApi`, `EngpassApi`, `WirtschaftApi`) als Parameter; in Tests setzen Doubles die APIs ein.
- Die Rückrufe an Wirtschaft laufen über einen schmalen Port, nicht über eine konkrete Klasse.

---

## Out of Scope

- Story 003: Abschnitt schreiben und lesen
- Story 011 und 012: Ereignisbehandlung
- Story 018 bis 021: Rumpf der API-Methoden

---

## Files

- `src/systeme/fracht/fracht.gd`
- `src/systeme/fracht/api/fracht_api.gd`
- `tests/integration/fracht/fracht_modul_registrierung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/fracht/fracht_modul_registrierung_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fracht/story-001-ladung-kennung-zustand.md`; `production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md` (Fachsystem-Basis und `modul_registrieren`); `production/epics/liniennetz/story-005-modulhuelle-api-und-anmeldung.md` (`LiniennetzApi`)
- Unlocks: Stories 003, 011, 012, 018
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Fachsystem-Basis und `modul_registrieren` liefert Kern-Story 008. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `liniennetz` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.
