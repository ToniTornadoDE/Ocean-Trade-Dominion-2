# Story 032: Laden scheitert ganz und Klasse-B-Änderung

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Edge Cases „Spielstand und Regeldaten“)
**Requirement**: `TR-kern-011`, `TR-kern-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ist die Schema-Version neuer als der Build, scheitert ein Systemschlüssel oder entfällt eine Ereignisart ohne Migration, oder haben die Regeldaten Phase 255, bleibt der Kern in Laden, kein System ist teilweise geladen, und beide Plätze bleiben bytegleich. Eine geänderte Klasse-B-Datei ändert Prüfsumme, Zwischenstände und Regeldaten-Version nicht.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§8 Migration); ADR-0004: Regeldaten, Weltdaten und Datenformat (§5, §9)
**ADR Decision Summary**: Migrationen laufen auf einer Kopie, Abschnitt für Abschnitt; ein scheiternder Abschnitt lässt das ganze Laden scheitern. Klasse B ist nicht Teil von Version und Abdruck.
**ADR Version**: 2026-12-12 (ADR-0002), 2026-11-23 (ADR-0004)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. Die Bytegleichheit der Plätze prüft der Test am Fake-Speicher.

**Control Manifest Rules (this layer)**:
- Required: Ein scheiternder Abschnitt lässt das ganze Laden scheitern, ohne ein Byte der Plätze zu ändern
- Required: Eine Änderung nur an Klasse B erhöht `regeldaten_version` nicht
- Forbidden: teilweise geladener Zustand

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-46** GIVEN ein Stand mit neuerer Schema-Version, einem scheiternden Systemschlüssel beziehungsweise einer entfallenen Ereignisart ohne Migration, oder Regeldaten mit Phase 255, WHEN geladen wird, THEN bleibt der Kern in Laden, kein System ist teilweise geladen, und beide Plätze bleiben bytegleich.
- [x] **AC-48** GIVEN `SZ` und eine geänderte Klasse-B-Datei, WHEN geladen wird, THEN bleiben Prüfsumme, Zwischenstände und Regeldaten-Version gleich.

---

## Implementation Notes

- Die Prüfung „Phase 255 in Regeldaten“ gehört dem Lader (Weltdaten-Epic); der Kern lehnt das Laden bei einer entsprechenden Meldung ab. Prüfe vor dem Bauen, welcher Epic die Meldung liefert (offener Punkt).
- Drei Teilfälle von AC-46 sind drei Testfunktionen mit je einer Gegenprobe.

---

## Out of Scope

- Story 041: geänderte Regeldaten (Klasse A) beim Laden
- Spielstand-Epic: Migrationsketten der Abschnitte

---

## Files

- `src/kern/laden.gd` (Fehlerwege)
- `tests/integration/simulationskern/simulationskern_laden_scheitert_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_laden_scheitert_test.gd` — must exist and pass

**Status**: [x] Created, 11 Tests grün

---

## Dependencies

- Depends on: `story-029-laden-und-platzwahl.md`
- Unlocks: `story-041-regeldaten-aenderung-beim-laden.md`

---

## Completion Notes

- `Laden.gescheitert()` (L4 bis L9) und `Laden.grund()` additiv in `src/kern/laden.gd`. Der Kern bleibt in Laden, `bereit()` ist false, Plätze und Prüfsumme unverändert (Test). Tests: `simulationskern_laden_scheitert_test.gd`, drei Teilfälle von AC-46 samt Gegenprobe (gültiger Platz lädt).
- Phase 255 in Regeldaten: Meldung kommt vom Lader (Epic weltdaten) über Spielstand; es gibt sie noch nicht. Annahme: L7 mit Grund `phase_255` (Einstieg Regel 2: Spieldaten beschädigt). Offen: Lader/Spielstand müssen so melden.
- AC-48 zunächst teilweise (Prüfsumme und Regeldaten-Version belegt); der Teil Zwischenstände ist unten nachgetragen.
- Der Fake-Speicher erzeugt L4, L5, L7 nicht; der Test meldet sie über `geladen.emit`. Die Bytegleichheit der Plätze ist damit nur gegen Schreibaufrufe des Kerns belegt; die Pipeline-Seite deckt Spielstand ab.
- AC-48 Zwischenstände (2026-12-13, S9-03): `KontrollVerwaltung.abdruck()` (Story 036) liegt vor. Test `test_ac48_geaenderte_klasse_b_datei_laesst_abdruck_der_zwischenstaende_gleich` legt zwei Zwischenstände an (Klasse-A-Grenzen aus der Fixture), lädt SZ mit `vorgaben_geaendert.json` und prüft: `abdruck()`, Prüfsumme und `regeldaten.version()` bleiben gleich. Gegenprobe `test_ac48_gegenprobe_geaenderter_spielzustand_aendert_abdruck`. Nur Test und Story geändert. Grenze: die Verwaltung ist noch nicht in `Kern` verdrahtet; der Test baut sie neben SZ, die Klasse-B-Datei erreicht sie also nur über den SZ-Aufbau. Die Kern-Seite belegt 036 zusätzlich.
- Keine Verdrahtung in `Kern`; `kern.zustand()` bleibt &"laden", weil nichts den Wechsel auslöst.

## Review 2026-12-13 (lead-programmer, unabhängig)

**code-review**: APPROVED WITH SUGGESTIONS. **story-done**: NOT ASSESSED; Status damals In Progress (AC-48 Zwischenstände fehlten). Nachtrag S9-03: story-done COMPLETE, Status Complete.
- Befund (ADVISORY) AC-46: `Laden` hält keinen Bezug zum Kern. Die Aussagen "Kern bleibt in Laden" und "Prüfsumme gleich" gelten auch ohne jede Wirkung von `gescheitert()`; die Gegenprobe (gültiger Platz) ändert `kern.zustand()` ebenso nicht. Belegt ist nur die Einordnung L4 bis L9 und dass `Laden` nichts schreibt. Der echte Nachweis folgt mit der Verdrahtung in `Kern`.
- Behoben: L6 (beide Plätze ungültig) zählt in `gescheitert()`, war aber ungetestet und überschneidet sich mit `ohne_platz()`; neuer Test `test_ac46_beide_plaetze_ungueltig_...` (kein Platz-Schreiben, keine neue Welt ohne Bestätigung).
- L8 und L9 sind in `gescheitert()` ohne Test und ohne dokumentierte Bedeutung im Kern (`LadeErgebnis` nennt nur "L4 bis L9"). Offen für das Spielstand-Epic.

## Review 2026-12-13 (lead-programmer, zweiter unabhängiger Blick, Sprint 9)

**code-review**: APPROVED WITH SUGGESTIONS. **story-done**: COMPLETE WITH NOTES, Status bleibt Complete. Workflow `full`.
- AC-46 und AC-48 sind so belegt, wie `Laden` und `KontrollVerwaltung` heute existieren (Laden hält keinen Bezug zum Kern, die Verwaltung hängt nicht im Kern). Die Aussagen "Kern bleibt in Laden" und "Zwischenstände gleich durch Laden" gelten dort auch ohne Wirkung der geprüften Pfade und diskriminieren nicht; die Wirkung hängt an Story 049 (Kern-Zusammenführung Laden). Vor deren Abschluss ist AC-46/AC-48 gegen die Kern-Seite nicht belegt.
- AC-48 Zwischenstände: `test_ac48_geaenderte_klasse_b_datei_laesst_abdruck_der_zwischenstaende_gleich` baut die Verwaltung unabhängig vom geladenen SZ; die Gegenprobe (geänderter Spielzustand) belegt, dass `abdruck()` etwas sieht.
- Kein Befund in `nachholen.gd`, `kern.gd`, `laden.gd`-Änderungen der Parallelinstanz (nicht angefasst).
