# Story 004: Zustandsabschnitt schreiben und lesen

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Vertrag mit dem Simulationskern: Zustandsschlüssel; Edge Cases „Kommandos und Spielstand“; AC-50 bis AC-52, AC-58)
**Requirement**: `TR-liniennetz-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Zustand liegt unter dem Schlüssel `liniennetz`, Version 1. Diese Story baut `abschnitt_schreiben` und `abschnitt_lesen` über den `AbschnittSchreiber` des Kerns. Beim Lesen prüft sie Stufen-Index und Häfen und meldet Scheitern als `false`, damit der Kern das ganze Laden abbricht.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (mit ADR-0005 §2)
**ADR Decision Summary**: Jedes System hat einen Zustandsabschnitt mit Schlüssel und Version im Format `LWSS`; ein scheiternder Abschnitt lässt das ganze Laden scheitern, und beide Plätze bleiben bytegleich.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Schreiber nimmt nur Ganzzahl, Text, Bytes, Liste mit Länge und Tabelle mit aufsteigenden Schlüsseln. Kein `float`, keine `Dictionary`-Iterationsreihenfolge als Quelle der Reihenfolge; sortiert wird ausdrücklich.

**Control Manifest Rules (this layer)**:
- Required: Feste, im Code dokumentierte Feldreihenfolge; derselbe Code schreibt in Prüfsumme und Wertbaum
- Required: `abschnitt_lesen` läuft auf einer Kopie, migriert Version für Version und gibt bei Scheitern `false` zurück
- Forbidden: Abgeleitetes (Caches, Lage) gehört nicht in den Abschnitt

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-58** GIVEN Linien, die in Reihenfolge `quelle` 20971520, 8388609, 8388608 angelegt wurden, Werte −1 und ein Fake-Speicher, WHEN gespeichert, geladen und weitergerechnet wird, THEN liegt der Zustand unter `liniennetz`, Version 1, aufsteigend nach `quelle`, Felder in der Reihenfolge von Regel 1; Prüfsumme und Bytes entsprechen dem ununterbrochenen Lauf.
- [x] **AC-50** GIVEN ein Spielstand aus `R1` mit Stufe 3 und `letzte_abfahrt` 1794100000, `R2` setzt Index 3 auf 14400, WHEN geladen und bei Spielzeit 1794105000 reserviert wird, THEN ist der Index weiter 3, das Ergebnis 1794114400 und wartende Abfahrten bleiben. *(Der Reservierungsteil läuft, sobald Story 011 steht; hier gilt der Ladeteil: Index erhalten, Fenster erhalten.)*
- [x] **AC-51** GIVEN ein Spielstand mit Stufe 3 und Regeldaten `R3` mit nur 3 Stufen, WHEN geladen wird, THEN gibt `abschnitt_lesen` `false` zurück; der Kern bleibt in Laden, beide Plätze bleiben bytegleich.
- [x] **AC-52** GIVEN ein Zustand mit Hafen 3 und Weltdaten ohne Hafen 3, ohne Migration, WHEN geladen wird, THEN liefert `hat_kennung` falsch und `abschnitt_lesen` gibt `false` zurück.
- [x] Eine kleinere Fensterlänge `abstaende_fenster` entfernt beim Laden die ältesten Werte.

---

## Implementation Notes

*Aus ADR-0005 §2 und GDD Edge Cases:*

- `schluessel()` liefert `liniennetz`, `version()` liefert 1. Die Feldreihenfolge steht als Kommentar an der Schreibfunktion und folgt Core Rule 1.
- Beim Lesen: Stufen-Index gegen die Länge von `takt_stufen_s` prüfen; Häfen über die Weltdaten-Lesesicht (`hat_kennung`) prüfen. Beides schlägt als Migration fehl (`false`), nie mit Teilzustand.
- Gespeichert wird der Index, nicht die Sekunden. Wartende Abfahrten werden bei geänderten `takt_stufen_s` nicht neu eingeplant, die Fenster bleiben.
- Der Weltdaten-Zugriff kommt per Konstruktor als schmale API (`WeltdatenApi` o. ä. aus dem Epic `weltdaten`), nicht als konkrete Klasse.
- Der Abschnitt kodiert keine Kommandoart (Befund K1: Kommandoarten stehen als Namen in Journal und Log, nicht hier).

---

## Out of Scope

- Story 003: die Zustandsklassen
- Story 005: Einhängen in `Fachsystem` und `nach_laden_ableiten`
- Epic `spielstand`: Speicher-Port, Sicherung und Journal

---

## Files

- `src/systeme/liniennetz/liniennetz_abschnitt.gd`
- `tests/integration/liniennetz/liniennetz_abschnitt_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/liniennetz/liniennetz_abschnitt_test.gd` — must exist and pass

**Status**: [x] `tests/integration/liniennetz/liniennetz_abschnitt_test.gd` (9 Tests, grün; Suite 1280/1280)

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-001-regeldaten-klasse-a-pruefen.md`, `production/epics/liniennetz/story-003-linie-zustandsklasse-und-kopie.md`, `production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md`, `production/epics/simulationskern/story-032-laden-scheitert-ganz.md` (`AbschnittSchreiber`, Laden scheitert ganz), `production/epics/weltdaten/story-007-welt-leser.md` (`hat_kennung`), `production/epics/simulationskern/story-010-fake-speicher.md` (Fake-Speicher)
- Unlocks: `production/epics/liniennetz/story-005-modulhuelle-api-und-anmeldung.md`, `production/epics/liniennetz/story-026-log-wiedergabe-randfaelle.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: `AbschnittSchreiber` liefert Kern-Story 008; AC-51 (Laden scheitert, beide Plätze bytegleich) braucht Kern-Story 032. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
- Vermerk 2026-12-13 (producer, Planung Sprint 10): Die Abhängigkeiten auf die ganzen Epics `weltdaten` und `spielstand` sind auf die Stories eingeengt, die diese Story fachlich braucht. Grund: `hat_kennung` liefert Weltdaten-Story 007 (Titel „WeltLeser, Regeldaten-Objekt und `hat_kennung`“), gebraucht für AC-52. Der Fake-Speicher aus AC-58 sitzt auf der Kern-Seite des `SpeicherPort` und kommt aus Kern-Story 010 („`FakeSpeicher` erbt von `SpeicherPort` … Der Spielstand-Epic baut den `FakeAdapter` für seine eigene Logik; das ist ein anderer Baustein“). Speicher-Port, Sicherung und Journal des Spielstands stehen laut Out of Scope nicht in dieser Story. Die Epic-Kanten hielten die Story hinter den Blocked- und Gerätestories beider Epics (`weltdaten/story-011`, `023` bis `026`, `spielstand/story-028`, `029`) gesperrt. Muster: Commit c5a6a5ba.

---

## Completion Notes

**Stand**: 2026-12-13, Status Complete (offene Punkte unten gehören zu anderen Stories)
**Files**: `src/systeme/liniennetz/liniennetz_abschnitt.gd` (`LiniennetzAbschnitt`, RefCounted, hält `LiniennetzZustand`; Konstruktor `LiniennetzRegeldaten`, `WeltLeser`), `tests/integration/liniennetz/liniennetz_abschnitt_test.gd`.
**Entscheidungen**: Flaches Format (Anzahl, je Linie Felder nach Regel 1, Listen für `haefen` und `abstaende`). `abschnitt_lesen` baut einen neuen Zustand und ersetzt den eigenen nur bei Erfolg; prüft zusätzlich Version == 1, Status im Enum, mindestens 2 Häfen, `quelle` streng aufsteigend, Anzahl >= 0, Restwerte. `WeltLeser` statt eigener `WeltdatenApi`, weil keine schmale Klasse existiert (`hat_kennung` liegt dort).
**Offen**: (1) AC-50 Reservierungsteil nach Story 011. (2) AC-51 „Kern bleibt in Laden, Plätze bytegleich“ und AC-58 über Fake-Speicher und Kern laufen erst mit der Modulhülle (Story 005); hier belegt der Test Rückgabe `false`, unveränderten Zustand, Bytes- und Prüfsummengleichheit über Kodierer, Dekodierer und `Pruefsumme`. Die Kern-Seite von AC-51 deckt Kern-Story 032 ab.

Koordinator 2026-12-13: Die Kern-Teile von AC-51 (Kern bleibt in Laden, beide Plätze bytegleich) und AC-58 (Lauf über den Kern mit Fake-Speicher) brauchen die Modulhülle aus liniennetz/005, und 005 hängt an dieser Story. Damit kein versteckter Zyklus entsteht, sind diese Teile als AC-B1 und AC-B2 nach liniennetz/005 verschoben; der Reservierungsteil von AC-50 bleibt bei Story 011. Der Abschnitt selbst ist durch 9 Tests belegt; Status Complete.

Review 2026-12-13 (lead-programmer, unabhängig): `/code-review` APPROVED WITH SUGGESTIONS, `/story-done` COMPLETE WITH NOTES. AC-58, AC-52 und der Fensterteil sind durch Tests belegt; AC-50 (Ladeteil) und AC-51 (Rückgabe `false`, Zustand unverändert) ebenfalls. Der Reservierungsteil von AC-50 bleibt bei Story 011, die Kern-Teile von AC-51 und AC-58 sind bei liniennetz/005 (AC-B1/AC-B2, dort grün).
Hinweise: Der Test deckt die Prüfungen Status außerhalb des Enums, weniger als 2 Häfen, nicht aufsteigende `quelle` und Nicht-Ganzzahl in Listen nicht einzeln ab (Code prüft sie). Als Nachtrag in einer späteren Story ergänzen.
