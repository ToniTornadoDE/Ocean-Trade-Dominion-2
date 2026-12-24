# Story 055: Gründungszeit und Neustart mit Vorlauf

> **Epic**: Spielstand
> **Status**: In Review
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (ADR-Nachträge vom Nutzer freigegeben, Ready; angelegt; Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

## Context

**GDD**: `design/gdd/spielstand.md` (Regel 4, Edge Case; AC-46); `design/gdd/test-messung.md` (Regel 3; AC-27)
**Requirement**: `TR-spielstand-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Plätze der neuen Welt tragen die Gründungssekunde. Schließt der Tab, bevor Live gesichert ist, muss der nächste Start dasselbe Ergebnis liefern.

**ADR Governing Implementation**: ADR-0002: §7 Gründungszeit (Nachtrag 2026-12-24), §15, §16
**ADR Decision Summary**: Die Gründungszeit im Kopf ist `t_g`; der Besuchssatz trägt weiter die Wanduhr der Bestätigung.
**ADR Version**: 2026-12-24

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

**Control Manifest Rules (this layer)**:
- Required: Die Gründungszeit steht nur im Kopf und zählt nicht zur Prüfsumme.
- Forbidden: Keine neue Formatversion.
- Guardrail: Weiterhin genau zwei Plätze bei der Gründung.

---

## Acceptance Criteria

*From GDD, scoped to this story:*

- [ ] **AC-46 (a)** Gründung bei Uhr U mit `vorlauf_s` 9 750: Beide Plätze tragen Spielzeit und Gründungszeit U − 9 750.
- [ ] **AC-46 (b)** Schließen ohne weitere Sicherung und Neustart bei U + 7 200: Die Prüfsumme bei U + 7 200 ist gleich der eines Laufs ohne Unterbrechung, die Gründungszeit bleibt U − 9 750.
- [ ] **AC-46 (c)** Ohne Schließen schreibt der Kern am Ende des Vorlaufs genau einen Platz mit der Spielzeit U.
- [ ] **Test-Messung AC-27** Nach der Gründung steht genau ein Besuchssatz; `start_utc_s` und `wand_utc_s` sind U.

---

## Implementation Notes

- Wahrscheinlich reiner Nachweis: Der Kern liefert die Werte aus `production/epics/simulationskern/story-079-vorlauf-der-gruendung.md`. Zeigt der Test einen Fehler, wird er hier behoben.
- Zu (c): `Kern._nachholen_ende_sichern` schreibt am Ende des Nachholens schon heute; im Vorlauf muss dieser Weg greifen.
- Zu (c): Vor dem Schreiben dieses Platzes muss das Logbuch seine Besuchsgrenzen setzen können (`design/gdd/zeitraffer-rueckkehr-logbuch.md`, Regel 18a; ADR-0002 §15, Nachtrag 2026-12-24). Der Abschluss des Vorlaufs muss also vor dem Bauen des Platzes gemeldet werden.
- Der Vergleich in (b) braucht den geplanten ersten Zug der KI nach dem Laden aus dem Zustand, nicht neu gerechnet.

---

## Out of Scope

- Setzen und Prüfen der Besuchsgrenzen im Logbuch: `production/epics/einstieg/story-028-vorlauf-der-gruendung.md`
- Verhalten der Oberfläche beim Neustart im Vorlauf (Epic Einstieg)

---

## Files

- `tests/integration/spielstand/spielstand_vorlauf_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: automatisierter Test unter `tests/integration/spielstand/`, muss grün sein

**Status**: [x] `tests/integration/spielstand/spielstand_vorlauf_test.gd`, grün

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-079-vorlauf-der-gruendung.md`, `production/epics/ki/story-019-erster-zug-nach-dem-vorlauf.md`
- Unlocks: `production/epics/einstieg/story-028-vorlauf-der-gruendung.md`
