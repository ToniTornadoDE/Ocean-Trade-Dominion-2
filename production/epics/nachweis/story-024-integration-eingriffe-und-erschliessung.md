# Story 024: Integration: Einträge nur für Eingriffe, Erschließung ohne Nachweis

> **Epic**: Nachweis
> **Status**: Blocked (AC-1 und AC-2 teilweise; fehlende Kommandoarten, siehe Completion Notes)
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (Teilumsetzung, Blocker vermerkt)

## Context

**GDD**: `design/gdd/nachweis.md` (Regeln 1 und 16; AC-49, AC-57)
**Requirement**: `TR-nachweis-001` (Eintrag bei Annahme jedes Spielerkommandos mit ID ≠ 0; KI-Kommandos und ID 0 nie)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Logic-Tests von Story 006 laufen mit dem `Kern-Double`. Diese Story prüft dieselbe Regel mit echtem Kern, echter Wirtschaft, Liniennetz, Schiffen und Investitionen auf NW-1 (Aufbau wie `EchterKernAufbau`): Nur Spielerkommandos mit Eingriffs-ID ≠ 0 bekommen einen Eintrag, `region_erschliessen` und `schiff_kaufen` (ID 0) und KI-Kommandos nie.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Entscheidung 3, Reihenfolge der Port-Aufrufe; Kommando-Log mit Eingriffs-IDs); ADR-0005: Fachsystem-Modulvertrag (§4 `Wirkung`, §7); ADR-0006: Prognose- und Nachweis-Pipeline (§3)
**ADR Decision Summary**: Der Kern meldet jedes angenommene Spielerkommando nach seiner Wirkung über `kommando_angenommen`; KI-Kommandos und verworfene Kommandos lösen keine Meldung aus. Eingriffs-IDs vergibt der Kern.
**ADR Version**: 2026-12-13 (ADR-0001); 2026-12-11 (ADR-0005); 2026-12-11 (ADR-0006)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless mit echtem Kern und Fake-Scheibe (ADR-0008).

**Control Manifest Rules (Feature)**:
- Required: Nachweis implementiert `NachweisPort`; die Meldung `kommando_angenommen` ist ein Port-Aufruf (ADR-0006 §3).
- Forbidden: Der Nachweis sendet nie Kommandos und prüft keine.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-49, AC-57), auf diese Story zugeschnitten:*

- [ ] **AC-1 Nur Eingriffe (GDD AC-49).** GIVEN NW-1 mit echtem Kern, Wirtschaft, Liniennetz, Schiffen und Investitionen, WHEN der Spieler `schiff_kaufen`, `region_erschliessen`, `kai_kaufen` und `takt_setzen` gibt und die KI `schiffszahl_setzen`, THEN entstehen genau zwei Nachweis-Einträge, für `kai_kaufen` und `takt_setzen`.
- [ ] **AC-2 Erschließung (GDD AC-57).** GIVEN `region_erschliessen(R)` mit ID 0 und danach `linie_kaufen` mit Häfen in R im selben Fenster, WHEN das Fenster fertig wird, THEN hat `region_erschliessen` keinen Eintrag und keinen Kontrollverlauf, `linie_kaufen` hat einen eigenen Nachweis, und es gibt keinen Rest, weil k = 1 ist.

---

## Implementation Notes

- Testaufbau: `tests/support/simulationskern/echter_kern_aufbau.gd` mit dem echten `Nachweis` statt `TestNachweis`.
- Damit AC-2 ein fertiges Fenster hat, braucht der Test einen Kontrollverlauf bis zum Halt; Budget über die Fake-Scheibe.

---

## Out of Scope

- Story 025: Messwerte mit echter Wirtschaft.

---

## Files

- `tests/integration/nachweis/nachweis_eingriffe_echt_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_eingriffe_echt_test.gd` — must exist and pass

**Status**: [~] Teilweise: `tests/integration/nachweis/nachweis_eingriffe_echt_test.gd` existiert und ist grün (4 Fälle)

---

## Dependencies

- Depends on: `production/epics/nachweis/story-006-eintrag-und-kontrollauftraege.md`, `production/epics/nachweis/story-015-fertigstellen-rest-und-zusammen.md`, `production/epics/investitionen/story-007-region-erschliessen.md`, `production/epics/investitionen/story-008-linie-kaufen.md`, `production/epics/investitionen/story-009-kai-kaufen.md`, `production/epics/investitionen/story-011-kommandoregistrierung-und-eingriffs-ids.md`
- Unlocks: None

---

## Completion Notes

**Blocker**: `region_erschliessen`, `kai_kaufen` und `linie_kaufen` sind noch keine Kommandoart eines Systems (Investitionen besitzt nur `schiff_kaufen`; Stories investitionen/007, 008, 009, 011). Der Kern lehnt sie mit `kommandoart_unbekannt` ab. AC-1 (mit `kai_kaufen`) und AC-2 sind daher nicht erfüllbar. Die Story nennt diese Abhängigkeiten nicht. Nachgebaute Arten wurden bewusst nicht verwendet.

**Belegt (echter Kern, echter Nachweis)**: `schiff_kaufen` ohne Eingriffs-ID hat keinen Eintrag und keinen Auftrag; `takt_setzen` mit ID hat genau einen Eintrag und einen Auftrag; ein KI-`schiffszahl_setzen` hat keinen Eintrag. Ein Test belegt die Lücke der drei fehlenden Arten und wird rot, sobald eine ankommt.

**Hinweis**: Der Test setzt `NUTZ_EINGRIFF` selbst; welche Art eine ID anfordert, legt der Sender fest (kein Produktionscode dafür in src/host oder src/anzeige).
