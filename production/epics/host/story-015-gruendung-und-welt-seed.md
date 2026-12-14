# Story 015: Gründung und Welt-Seed

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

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

- [x] `gruendung_bestaetigen(name, hausfarbe, heimathafen)` liefert `true` und merkt die Gründung vor; ein zweiter Aufruf davor liefert `false`, ebenso während eine Gründung offen ist.
- [x] Zu Beginn des nächsten `_process` ruft der Host `Kern.welt_gruenden(gruendung)` mit einem Seed aus einer injizierbaren Quelle, und zwar vor `Kern.bild()` (Aufruf-Protokoll).
- [x] Der Seed liegt zwischen 0 und 2^32−1 (Test mit festen Bytes 00 00 00 00 und FF FF FF FF).
- [x] Während die Gründung läuft, läuft die Hauptschleife weiter (`bild()` wird weiter gerufen); die Sperre der Spielerkommandos liegt im Kern.
- [x] **AC-B1** (Entscheidung TD 2026-12-14, Sprint 17 V1) Jede Stelle in `host.gd`, die `Ergebnis.fehler` setzt (`FEHLER_DATEN`, `FEHLER_TAGS`, `FEHLER_SCHEIBEN`, `FEHLER_HOST_WERTE`, `FEHLER_ANMELDUNG`, `FEHLER_NACHWEIS`), setzt ihn über eine einzige private Hilfe, die die Fehlerart genau einmal an eine injizierbare Senke `Eingaben.fehler_senke` (`func(art: StringName) -> void`, Standard `push_error`) meldet. Test mit Senken-Double: je Fehlerart genau ein Aufruf mit dieser Art; ein gelungener Start ruft die Senke nicht; kein Startfehler erreicht `Kern.fehler_melden` oder einen `FehlerPort` (E bleibt 0, auch wenn ein Kern gebaut wurde). Der Fehlerweg von `gruendung_bestaetigen` bleibt der Rückgabewert `false`; er setzt kein `Ergebnis.fehler`.

---

## Implementation Notes

- Die Zufallsquelle ist eine Callable, im Standard `Crypto.generate_random_bytes(4)`.
- Das Gründungsobjekt (`name`, `hausfarbe`, `heimathafen`) definiert das Epic Simulationskern; die Story nutzt dessen Typ.
- **Entscheidung TD 2026-12-14 (Sprint 17 V1): Startfehler des Hosts melden über `Ergebnis.fehler` und zusätzlich einmal über eine Protokoll-Senke; nie über den FehlerPort.**
  - `Ergebnis.fehler` bleibt der einzige maschinenlesbare Weg; Aufrufer und Tests verzweigen nur darauf. Die Senke ist Diagnose für Entwickler, ohne Wirkung auf den Ablauf.
  - Kein FehlerPort: Der Port gehört einem Verlauf und erhöht E, und E steht in der Prüfsumme (Kern Regel 7, ADR-0005 §13). Ein Startfehler ist kein Fehlaufruf eines Verlaufs; bei `FEHLER_DATEN`, `FEHLER_TAGS`, `FEHLER_SCHEIBEN` und `FEHLER_HOST_WERTE` gibt es noch gar keinen Kern. Ein Startfehler in E würde die Prüfsumme von Plattform und Build abhängig machen.
  - Nur `Ergebnis.fehler` reicht nicht: Headless und im Web sieht ohne Protokollzeile niemand, warum der Start scheiterte, wenn der Aufrufer das Ergebnis nicht auswertet (gleiche Lage wie host/013 „nicht angemeldet“). Die Senke folgt dem Muster von `protokoll_senke`.
  - Umsetzung in dieser Story (erster Slot in Bahn H), damit `host.gd` nur einmal umgebaut wird; host/013 und spätere Host-Stories nutzen die Hilfe.
  - Verworfen: (a) nur `Ergebnis.fehler`, aus dem Grund oben; (b) FehlerPort, aus dem Prüfsummen-Grund oben.
  - Folge: Nachtrag in ADR-0003 (Key Interfaces, `Eingaben.fehler_senke`), vom Nutzer freigegeben am 2026-12-14.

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

**Status**: [x] `tests/unit/host/host_gruendung_test.gd`, 18 Tests, grün

---

## Dependencies

- Depends on: `production/epics/host/story-009-host-verdrahtung-kern.md`, `production/epics/host/story-010-host-anmeldungen-vor-dem-laden.md`; `production/epics/simulationskern/story-042-welt-gruenden.md`, `production/epics/simulationskern/story-051-kern-zusammenfuehrung-gruendung-journal.md` (`welt_gruenden`)
- Unlocks: None
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: `welt_gruenden` liefern Kern-Story 042 und die Zusammenführung 051. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.

---

## Completion Notes

**Abgeschlossen**: 2026-12-14. Review: APPROVED (Selbstprüfung nach den Kernphasen von /code-review). story-done: COMPLETE.

- Umgesetzt in `src/host/host.gd`: `gruendung_bestaetigen`, `_gruendung_ausfuehren` (vor `Kern.bild()`), `_seed_ziehen`, `_fehler_setzen` (einzige Stelle für `Ergebnis.fehler`), `Eingaben.fehler_senke`, `Eingaben.zufall_quelle`.
- AC-1 bis AC-4 und AC-B1: `tests/unit/host/host_gruendung_test.gd` (je AC im Test kommentiert).
- Entscheidungen: Seed Big-Endian aus 4 Byte; "offen" = `Kern.gruendung_ablauf().laeuft()`; liefert der Kern -1, ist die Gründung sofort wieder frei; vor `verdrahten` liefert der Dienst `false`; Standard der Senke ist `push_error("Host-Startfehler: <art>")`.
- Bekannt: Setzt ein Start zwei Fehlerarten nacheinander (`FEHLER_NACHWEIS`, dann `FEHLER_ANMELDUNG`), meldet die Senke beide; `Ergebnis.fehler` behält die letzte (bisheriges Verhalten).
- Offen: ADR-0003-Nachtrag für `Eingaben.fehler_senke` und `zufall_quelle` (Key Interfaces) — `docs/` nicht angefasst.
