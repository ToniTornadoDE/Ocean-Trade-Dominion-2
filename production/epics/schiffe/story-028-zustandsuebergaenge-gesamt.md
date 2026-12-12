# Story 028: Zustandsübergänge im Gesamtszenario

> **Epic**: Schiffe und Reisen
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (States and Transitions; AC-35, AC-36)
**Requirement**: `TR-schiffe-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Zustandsmaschine hat sechs Zustände und 19 benannte Übergänge. Diese Story prüft jeden Übergang einzeln gegen die Tabelle des GDD (AC-35) und prüft im Standardszenario `SR`, dass jeder beobachtete Wechsel eines der erlaubten Paare ist und die Zahl der Schiffe Am Kai je Hafen der Kaibelegung im `EG-Double` gleicht (AC-36). Sie fügt in der Regel keinen Produktionscode hinzu.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§9 Invarianten-Prüfung)
**ADR Decision Summary**: Invarianten über Systemgrenzen lesen nur Lesesichten; in Testbauten laufen sie nach jedem Ereignis und Kommando. Die Prüfung „Engpass `belegt` gleich Zahl der Schiffe Am Kai“ gehört zu den benannten Invarianten.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Der Test hängt sich an die Zustandsänderungen über das Aufrufprotokoll der Seams (`SchiffeSeams`), nicht über Signale.

**Control Manifest Rules (this layer)**:
- Required: Seams nur im Testbau, in der Seam-Klasse `SchiffeSeams`
- Forbidden: Seam-Methoden außerhalb der Seam-Klasse in `src/`
- Guardrail: Ein Seam ohne Test, der ihn nutzt, wird entfernt

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [ ] **AC-35** GIVEN ein Schiff im Ausgangszustand je Zeile der Tabelle (19 Übergänge: Zuteilung mit Überführung, Am Kai, Wartet auf Kai; Ankunft mit freiem oder belegtem Kai; Ankunft `ausscheidend`; Kai-Zuweisung; Regel 6 und 16; Liegezeitende am Zwischen- und Wendehafen; `t_abfahrt` erreicht), WHEN der Auslöser eintritt, THEN erreicht es den Zielzustand, und `kai_freigeben` und `kai_anfragen` passen zur Kai-Spalte des GDD.
- [ ] **AC-36** GIVEN das Szenario `SR`, WHEN nach jedem Ereignis und Kommando jedes Schiff gelesen wird, THEN ist jeder Zustandswechsel eines der Paare aus AC-35, und die Zahl der Schiffe Am Kai je Hafen gleicht der Kaibelegung im `EG-Double`.

---

## Implementation Notes

- Der Test ordnet jede Zeile der Tabelle einer Fixture-Funktion zu und prüft sie parametrisiert; ein fehlender Übergang fällt mit dem Namen der Zeile durch.
- Die Seam-Klasse `SchiffeSeams` setzt einen Zustand und protokolliert Wechsel; außerhalb des Testbaus liefert sie sofort ohne Wirkung zurück (ADR-0008 §6). Neue Seams brauchen eine Zeile in der Seam-Tabelle des ADR oder des Systems.
- Der Teil von AC-36 mit `SR` setzt Story 031 voraus; bis dahin läuft er mit dem Szenario aus Story 021.

---

## Out of Scope

- Story 031: Gesamtszenario `SR` und Determinismus

---

## Files

- `src/systeme/schiffe/schiffe_seams.gd`
- `tests/integration/schiffe/schiffe_zustandsuebergaenge_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_zustandsuebergaenge_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-024-ausscheiden-am-ende.md`, `story-026-linie-aufgeloest.md`, `story-027-phasen-und-kommandosekunde.md`, `story-030-lesesicht.md`
- Unlocks: `story-031-determinismus-standardszenario.md`
