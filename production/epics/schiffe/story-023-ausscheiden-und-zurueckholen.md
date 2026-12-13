# Story 023: `ausscheidend` markieren und zurückholen

> **Epic**: Schiffe und Reisen
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 4, 6; Edge Cases „Zuteilung“; AC-18 Teil 2, AC-19, AC-20)
**Requirement**: `TR-schiffe-002`, `TR-schiffe-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Schiffe am Kai, in Überführung oder in Fahrt werden beim Senken `ausscheidend`; sie behalten ihren Zustand und sind nach dem Ende der Liegezeit oder am Ende des Abschnitts unzugeteilt (Story 024). Ausscheidende Schiffe zählen nicht in `schiffe_zugeteilt`. Bei einem späteren Erhöhen holt das System sie zuerst zurück: `ausscheidend` wird gelöscht, Reise, Liegezeit und geplante Ereignisse bleiben, und das Schiff macht normal weiter.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4, §8)
**ADR Decision Summary**: Kommandos gelten in Log-Reihenfolge und wirken in Phase 255; mehrere Kommandos in derselben Sekunde ändern den Zustand nacheinander.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs.

**Control Manifest Rules (this layer)**:
- Required: Kommandos in Log-Reihenfolge; `linie_bedient` im selben Schritt wie die Änderung von `schiffe_zugeteilt`
- Forbidden: Änderung von `planungsnummer` beim bloßen Zurückholen
- Guardrail: E bleibt bei zulässigen Kommandos unverändert

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [ ] **AC-18 (Teil 2)** GIVEN das Aufgebot aus AC-17 und `soll` 0, WHEN das Kommando wirkt, THEN behalten S1, S2, S3, S7 ihren Zustand und sind `ausscheidend`, `schiffe_zugeteilt` ist 0, L bleibt aktiv, der Takt bleibt, `lage` ist `ohne_schiffe`, und `FN-Double` protokolliert genau ein `linie_bedient(L, nein)`.
- [ ] **AC-19** GIVEN ein ausscheidendes Schiff in Fahrt mit `t_ankunft` T + 30000 und ein ausscheidendes Schiff Am Kai, WHEN `soll` bei T + 100 so erhöht wird, dass beide zurückkommen, THEN ist `ausscheidend` gelöscht, `t_ankunft`, Liegezeitende, `planungsnummer` und geplante Ereignisse bleiben unverändert, und beide fahren danach normal weiter.
- [ ] **AC-20** GIVEN L mit S1 Fährt und S2 K an Hafen 1 Wartet auf Abfahrt bis T + 20600, `letzte_gefahren` `hin` T − 1000, WHEN in Sekunde T zuerst `soll` 0 und dann `soll` 2 angenommen werden, THEN ist S2 nach dem ersten Kommando unzugeteilt und S1 `ausscheidend`; nach dem zweiten ist S1 nicht mehr `ausscheidend`, S2 ist wieder zugeteilt und Am Kai, seine Liegezeit endet bei T + 1200, es reserviert T + 20600, bei T + 20600 entstehen genau eine Reise und ein `abfahrt_erfolgt`, `t_ankunft` ist T + 35600, und E bleibt unverändert. Das erste Kommando führt zu genau einem `linie_bedient(L, nein)`, das zweite zu genau einem `linie_bedient(L, ja)`.

---

## Implementation Notes

- Zurückgeholte Schiffe zählen wieder in `schiffe_zugeteilt`; steigt der Wert von 0 auf mindestens 1, ruft das System `linie_bedient(linie, ja)` im selben Schritt (Regel 4).
- Ein ausscheidendes Schiff in Überführung endet am Ziel der Überführung und wird dort ohne Kai unzugeteilt (Story 024).
- `lage` (`ohne_schiffe`) rechnet Liniennetz aus `schiffe_zugeteilt`; diese Story prüft nur den Wert der Lesesicht.

---

## Out of Scope

- Story 022: sofort unzugeteilte Schiffe
- Story 024: Ende des Ausscheidens
- Epic `liniennetz`: `lage` und der Takt

---

## Files

- `src/systeme/schiffe/schiffe_zuteilung.gd` (Erweiterung aus Story 015 und 022)
- `tests/integration/schiffe/schiffe_ausscheiden_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_ausscheiden_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-013-auswahl-beim-senken.md`, `story-015-zuteilen-ueberfuehrung-und-wendehafen.md`, `story-022-senken-anwenden-und-linie-bedient.md`; `production/epics/liniennetz/story-020-lage-stillstand-und-grund.md`, `production/epics/liniennetz/story-011-abfahrt-reservieren-zeit.md` (`lage`, `abfahrt_reservieren`)
- Unlocks: `story-024-ausscheiden-am-ende.md`, `story-027-phasen-und-kommandosekunde.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `liniennetz` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.
