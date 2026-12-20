# Story 016: Ablage im Spielstand sichern und laden

> **Epic**: Prognose
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/prognose.md` (Regeln 13 und 15; AC-38); `design/gdd/simulationskern.md` (Regel 26)
**Requirement**: `TR-prognose-010`, `TR-prognose-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Ablage liegt in den Verwaltungsdaten unter dem Schlüssel `prognose` mit eigener Version, außerhalb der Prüfsumme. Der Spielstand kennt den Eintrag schon (`AbschnittMigration.SCHLUESSEL_PROGNOSE`, `LadePipeline` mit `EigenabschnittQuelle`), aber es fehlt die Quelle der Prognose. Nach dem Laden gibt es weder Lauf noch Abschluss; vorher laufende Abschlüsse sind als unvollständig vermerkt.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§2, Implementation Guidelines, Alternative 3); ADR-0002: Spielstand und Speicher-Port (§15, `EigenabschnittQuelle`)
**ADR Decision Summary**: Prognose-Forks werden nie gespeichert; nach dem Laden gibt es nur die Ablage. Eigene Abschnitte außerhalb der Prüfsumme laufen über `EigenabschnittQuelle` mit eigener Version.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-16 (ADR-0002)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless mit Fake-Speicher; im Web IndexedDB über die Brücke (nicht Teil dieses Tests).

**Control Manifest Rules (Feature)**:
- Required: Ergebnisse in die Ablage `prognose` (Verwaltungsdaten), nicht in die Prüfsumme.
- Forbidden: Prognose-Forks werden nie gespeichert; Abschlüsse werden nicht gespeichert und nach dem Laden fortgesetzt.

---

## Acceptance Criteria

- [x] **AC-1 Rundlauf (GDD AC-38).** Eine Ablage mit 3 Einträgen, darunter ein laufender Abschluss bei r = 3, liegt nach Sichern und Laden unter dem Schlüssel `prognose` mit eigener Version in den Verwaltungsdaten. Die Prüfsumme P ist mit und ohne Ablage gleich.
- [x] **AC-2 Nach dem Laden.** Nach dem Laden gibt es weder Lauf noch Abschluss, und der Eintrag mit r = 3 ist als unvollständig vermerkt. Die Ablage gibt die Prognose über eine `EigenabschnittQuelle` an den Spielstand; ein fehlender Eintrag ergibt eine leere Ablage.

---

## Implementation Notes

- Vorbild für die Quelle: `einstieg`, `logbuch`, `messung` (`EigenabschnittQuelle`, `leer()`, Migration je Version).
- Abschlüsse, die beim Sichern laufen, stehen in der Ablage schon mit ihren erreichten Messpunkten; beim Laden setzt die Prognose „vollständig“ nicht neu, sondern vermerkt „unvollständig“.

---

## Out of Scope

- Story 017: keine stehende Strichelung nach dem Laden (GDD AC-48, zweiter Teil)
- Nachweis-Epic: Lesen der Ablage beim Fertigstellen

---

## Files

- `src/systeme/prognose/prognose_ablage_quelle.gd` (neu)
- `src/systeme/prognose/prognose_ablage_quelle.gd` (neu, gebaut), `src/host/host.gd`, `src/host/host_laden.gd`, `tests/unit/prognose/prognose_ablage_quelle_test.gd` (neu)
- `src/spielstand/speicher_bruecke.gd` (Verwaltungsquelle beim Bauen des Platzes), `src/systeme/prognose/prognose_ablage.gd` (`entfernen`, INT64_MIN), `tests/integration/prognose/prognose_ablage_host_test.gd` (neu)
- `src/host/` (Anmeldung der Quelle an der `LadePipeline`, falls dort verdrahtet)
- `tests/integration/prognose/prognose_ablage_spielstand_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/prognose/prognose_ablage_spielstand_test.gd` — must exist and pass

**Status**: [x] prognose_ablage_spielstand_test.gd (7 Fälle) und tests/unit/prognose/prognose_ablage_quelle_test.gd (9 Fälle) grün

---

## Dependencies

- Depends on: `production/epics/prognose/story-015-ablage-inhalt-ueberlauf.md`
- Unlocks: `production/epics/prognose/story-017-stehende-strichelung.md`
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (kein Schreibweg für verwaltung.prognose, INT64_MIN, halber Eintrag, P nicht geprüft); behoben: SpeicherBruecke.verwaltung_quelle_setzen und Verdrahtung im Host. Offen: Prognose.einstellungen_setzen wird im Host noch nicht gerufen; einstieg/logbuch/messung gehen weiter nicht über den Schreibweg (bestehender Mangel). Volle Suite vor dem Commit: 4150 Fälle, 1 Failure (Architektur-Scan: floor in prognose_ablage_quelle.gd), vom Koordinator behoben; Scan und Ablage-Tests danach grün.
