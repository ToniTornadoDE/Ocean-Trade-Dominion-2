# Story 031: Host bindet den FehlerPort des Nachweises

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: XS (bis 1 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt als Folgearbeit aus Story 030, Review lean)

## Context

**GDD**: `design/gdd/nachweis.md` (Formulas: Fehlaufrufe zählen beim FehlerPort; Edge Cases)
**Requirement**: `TR-nachweis-011` (Determinismus; Fehlaufrufe laufen nur über den FehlerPort des Hauptverlaufs)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Nachweis meldet Fehlaufrufe (fehlende Schwellen, fehlende Stellschrauben, Auftrag ohne Wert, Sättigungen in den Formeln) an einen [FehlerPort]. Der Host bindet ihn bisher nicht: Der Nachweis zählt in einen eigenen Port, den niemand liest, und warnt beim ersten Fertigstellen „kein FehlerPort gebunden“. Diese Story bindet den Port des Hauptverlaufs (`Kern.fehler_port()`) in `Host._nachweis_zieltabellen_binden`.

`Prognose.bk_min_setzen` bindet der Produktionsstart bereits in `HostStart._prognose_verdrahten` (prognose/020, Test `prognose_messwert_fork_test`); die Angabe „nicht gebunden“ im Bericht zu Story 030 war falsch.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (Fehler nur über den FehlerPort); ADR-0003-Nachtrag V1 (E steht in der Prüfsumme)
**ADR Decision Summary**: Fehlaufrufe eines Systems gehen an den FehlerPort des Hauptverlaufs; Host-eigene Fehler nie.
**ADR Version**: 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: —

**Control Manifest Rules (Global)**:
- Forbidden: Fehler außer über den FehlerPort.

---

## Acceptance Criteria

- [x] **AC-1 Port gebunden.** GIVEN der echte Host-Start mit angemeldetem Nachweis, THEN ist der FehlerPort des Nachweises der Port des Kerns (`Kern.fehler_port()`).
- [x] **AC-2 Fehlaufruf zählt beim Kern.** GIVEN dieser Start, WHEN der Nachweis einen Fehlaufruf meldet, THEN steigt `Kern.fehler_wert()`.

---

## Implementation Notes

- `src/host/host.gd`: `echt.fehler_setzen(e.kern.fehler_port())` in `_nachweis_zieltabellen_binden`.

---

## Out of Scope

- Bindung von `Prognose.bk_min_setzen` (besteht seit prognose/020).

---

## Files

- `src/host/host.gd`
- `tests/integration/host/host_nachweis_fertig_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/host/host_nachweis_fertig_test.gd` — must exist and pass

**Status**: [x] Zwei Fälle ergänzt, Datei grün (6 Fälle)

---

## Dependencies

- Depends on: `production/epics/nachweis/story-030-host-bindet-fertig-und-ablage-quelle.md`
- Unlocks: None

---

## Completion Notes

**Dateien**: `src/host/host.gd` (`_nachweis_zieltabellen_binden` ruft `fehler_setzen(e.kern.fehler_port())`), `tests/integration/host/host_nachweis_fertig_test.gd` (neu: `test_fehlerport_des_nachweises_ist_der_des_kerns`, `test_fehlaufruf_des_nachweises_zaehlt_beim_kern`).

**ACs**: Beide Fälle ohne die Bindung rot gesehen (AC-1: eigener Port statt Kern-Port; AC-2: `fehler_wert` des Kerns unverändert), mit der Bindung grün. Die Warnung „kein FehlerPort gebunden“ erscheint im Lauf der Datei nicht mehr.

**Hinweis**: Fehlaufrufe des Nachweises erhöhen jetzt E des Hauptverlaufs und damit die Prüfsumme (ADR-0003-Nachtrag V1). Das entspricht dem Vertrag in `nachweis.gd` („FehlerPort des Hauptverlaufs“).
