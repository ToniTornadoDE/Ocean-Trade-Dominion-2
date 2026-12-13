# Story 026: Auflösung einer Linie (`linie_aufgeloest`)

> **Epic**: Schiffe und Reisen
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 16, 19; AC-31)
**Requirement**: `TR-schiffe-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bei `linie_aufgeloest` sind Schiffe auf Reede oder in der Kai-Warteschlange sofort unzugeteilt (aus der Warteschlange mit `kai_verlassen`); ihre Abfahrten verfallen ohne Storno. Schiffe am Kai, in Überführung oder in Fahrt werden `ausscheidend`. Eine Reise oder Überführung endet am Ende ihres Abschnitts. Die Ladung der sofort unzugeteilten Schiffe geht im selben Schritt an Fracht zurück, und `linie_bedient(linie, nein)` folgt im selben Schritt.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Meldungen als direkte Aufrufe)
**ADR Decision Summary**: `linie_aufgeloest` ist ein direkter synchroner Aufruf von Liniennetz an Schiffe; Fracht erfährt die Folge im selben Schritt über `linie_bedient`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs.

**Control Manifest Rules (this layer)**:
- Required: Meldung über `SchiffeApi`; Rückgabe der Ladung und `linie_bedient` im selben Schritt
- Forbidden: `abfahrt_storniert` bei Auflösung
- Guardrail: E bleibt unverändert

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [ ] **AC-31** GIVEN L mit S1 Wartet auf Abfahrt mit 20 TEU an Hafen 1, S2 Wartet auf Kai, S3 Am Kai, S4 Fährt zu Hafen 2, WHEN `linie_aufgeloest` eintrifft, THEN sind S1 und S2 sofort unzugeteilt, `abfahrt_storniert` wird nicht gerufen, die 20 TEU gehen an Hafen 1 zurück, und das alte Abfahrtsereignis tut nichts.
- [ ] **AC-31 (Folge)** GIVEN dieselbe Lage, THEN sind S3 und S4 `ausscheidend`, S4 ist nach Ankunft an Hafen 2 unzugeteilt, es gibt kein weiteres `abfahrt_reservieren`, und E bleibt unverändert; `FN-Double` protokolliert genau ein `linie_bedient(L, nein)`, im selben Schritt wie die Rückgabe der 20 TEU.
- [ ] GIVEN S2 in der Kai-Warteschlange, WHEN die Linie aufgelöst wird, THEN kommt `kai_verlassen` genau einmal für S2, und der Zähler `wartezeit_kai_s` ist fortgeschrieben.

---

## Implementation Notes

- Die Auflösung der Linie wirkt als Aufruf in Phase 255 (Kommando `linie_aufloesen` des Liniennetzes); Schiffe reagiert im selben Schritt.
- Das alte Abfahrtsereignis bleibt im Terminkalender und tut nichts, weil die `planungsnummer` nicht mehr passt oder das Schiff unzugeteilt ist (Story 020).

---

## Out of Scope

- Story 022: Senken durch `schiffszahl_setzen`
- Story 024: Ende des Ausscheidens
- Epic `liniennetz`: das Kommando `linie_aufloesen` selbst

---

## Files

- `src/systeme/schiffe/schiffe_linie_aufgeloest.gd`
- `src/systeme/schiffe/schiffe_system.gd` (Erweiterung)
- `tests/integration/schiffe/schiffe_linie_aufgeloest_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_linie_aufgeloest_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-022-senken-anwenden-und-linie-bedient.md`, `story-023-ausscheiden-und-zurueckholen.md`, `story-024-ausscheiden-am-ende.md`; `production/epics/liniennetz/story-018-linie-aufloesen-wirkung.md` (`linie_aufgeloest`)
- Unlocks: `story-028-zustandsuebergaenge-gesamt.md`, `story-031-determinismus-standardszenario.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `liniennetz` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.
