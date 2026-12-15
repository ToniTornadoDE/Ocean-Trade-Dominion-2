# Story 021: Umlauf über die ganze Linie

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 8 bis 12; AC-16, AC-23, AC-26)
**Requirement**: `TR-schiffe-002`, `TR-schiffe-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Schiff fährt die Hafenfolge seiner Linie bis zum letzten Hafen und über dieselben Häfen zurück. Diese Story prüft den Umlauf als Ganzes gegen die Zeitleiste des GDD. Sie fügt wenig neuen Code hinzu; ihr Gewicht liegt im Integrationstest, der Zuteilung, Ankunft, Liegezeit, Reservierung und Abfahrt über mehrere Etappen verbindet.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5 Phasen, §8 Fachaufrufe)
**ADR Decision Summary**: Innerhalb einer Sekunde wird zuerst ein Kai frei (Phase 20), dann legen Schiffe ab (30), dann kommen Schiffe an (40). Alle Fachaufrufe laufen synchron in der Richtung der Matrix.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Der Test nutzt das echte Liniennetz und die Doubles aus Story 006.

**Control Manifest Rules (this layer)**:
- Required: Aufrufprotokoll-Test gegen die Matrix in `SZ`
- Forbidden: Aufruf außerhalb der Matrix
- Guardrail: Determinismus: gleiche Eingabe, bitgleiches Ergebnis

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-23** GIVEN S1 mit K an Hafen 1, freie Kais, keine Ladung, `letzte_abfahrt` in beiden Richtungen −1, WHEN S1 in Sekunde T L zugeteilt wird, THEN gilt die Zeitleiste der Tabelle (Reservierung `hin` T + 1200, Ankunft Hafen 2 bei T + 16200, Abfahrt T + 17400, Ankunft Hafen 3 bei T + 47400, Reservierung `zurueck` T + 48600, Ankunft Hafen 2 bei T + 78600, Abfahrt T + 79800, Ankunft Hafen 1 bei T + 94800, Reservierung `hin` T + 96000 mit Ziel 2 und `t_ankunft` T + 111000). Zwischen den beiden Abfahrten aus Hafen 1 liegen 94800 s; von T bis T + 96000 laufen 5 `liegezeit_ende`, 5 `abfahrt` und 4 `ankunft`, und die Reisen tragen die Kennungen (`quelle`, 0) bis (`quelle`, 4).
- [x] **AC-26** GIVEN der Ablauf aus AC-23, WHEN die Schiffe reservieren und ablegen, THEN gibt es je 3 `abfahrt_reservieren` und `abfahrt_erfolgt`, keines davon an Hafen 2.
- [x] **AC-16** GIVEN H von Hafen 6, zugeteilt in T, WHEN es bei T + 6000 ankommt und seine Liegezeit bei T + 7200 endet, THEN reserviert es in Richtung `hin`, legt nach Hafen 2 ab und hat `t_ankunft` T + 17200. GIVEN K von Hafen 4, WHEN es bei T + 22500 an Hafen 3 ankommt und die Liegezeit bei T + 23700 endet, THEN reserviert es in Richtung `zurueck`, legt nach Hafen 2 ab und hat `t_ankunft` T + 53700.

---

## Implementation Notes

- Neue Produktionsdatei ist nur nötig, falls der Test Lücken im Umlauf findet; sonst besteht die Story aus dem Testfixture und dem Integrationstest.
- Die Zeiten der Tabelle in AC-23 folgen aus `reise_s` = Distanz · 150 für K und `liegezeit_s` = 1200 ohne Ladung; der Test liest sie aus der Fixture `W1`, nicht aus eingetippten Literalen.
- Der Test läuft ohne Ladung (`FN-Double` im Standardmodus liefert keine Posten).

---

## Out of Scope

- Story 028: Prüfung der Zustandspaare im Gesamtszenario
- Story 031: das Standardszenario `SR`

---

## Files

- `tests/integration/schiffe/schiffe_umlauf_test.gd`
- `tests/fixtures/schiffe/umlauf_zeitleiste.gd`
- `tests/fixtures/schiffe/umlauf_zeitleiste.gd.uid`, `tests/integration/schiffe/schiffe_umlauf_test.gd.uid`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_umlauf_test.gd` — must exist and pass

**Status**: [x] Created, passing

---

## Dependencies

- Depends on: `story-015-zuteilen-ueberfuehrung-und-wendehafen.md`, `story-019-liegezeit-ende-und-abfahrt-reservieren.md`, `story-020-abfahrt-ereignis-und-reise.md`; `production/epics/liniennetz/story-025-determinismus-live-nachholen-fork.md`, `production/epics/liniennetz/story-027-architektur-scan.md` (echtes System)
- Unlocks: `story-027-phasen-und-kommandosekunde.md`, `story-031-determinismus-standardszenario.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `liniennetz` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing. AC-23: `test_ac23_zeitleiste_und_zaehlung_ueber_den_umlauf` (Zeiten, 5 `liegezeit_ende`, 5 `abfahrt`, 4 `ankunft`, 94800 s), `test_ac23_reservierungen_in_richtung_und_zeit`, `test_ac23_reisekennungen_zaehlen_von_0_bis_4`. AC-26: `test_ac26_je_drei_reservierungen_und_erfolge_keines_am_zwischenhafen`. AC-16: `test_ac16_h_von_hafen_6_reserviert_hin_und_faehrt_nach_hafen_2`, `test_ac16_k_von_hafen_4_reserviert_zurueck_und_faehrt_nach_hafen_2`.
**Deviations**: Der Treiber im Test arbeitet geplante Ereignisse nach (Zeit, Phase 20/30/40) ab, ohne den Kern; Liniennetz ist der Fake (Abfahrt sofort = `letzte_abfahrt` -1), nicht das echte Liniennetz (dessen Takt-Rechnung ist Sache von Liniennetz). Keine Produktionsänderung nötig: der Umlauf fand keine Lücke. Die Mutation `SEKUNDEN_JE_SM` 151 machte den Test rot. Das doppelte `_reise_s` blieb unberührt.
**Test Evidence**: `tests/integration/schiffe/schiffe_umlauf_test.gd` (6 Tests); Gesamtsuite 3018 Tests, 0 Fehler, Exit 0.
**Reviewed by**: self, kein unabhängiger Engine-Helper (Skill nur als Phasen gelesen)

## Calls beyond the design
- none beyond the design
