# Story 019: Erster Zug der KI erst nach dem Vorlauf

> **Epic**: KI-Reederei
> **Status**: Blocked — BLOCKED: Nachtrag zu ADR-0005 §1 steht aus; ADR-Vorschlag A (Vorlauf der Gründung und Startladung) ist vom Nutzer noch nicht freigegeben
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (angelegt; Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

## Context

**GDD**: `design/gdd/ki-reederei.md` (Regeln 2 und 3; Formel `ki_erster_zug`; AC-4, AC-50)
**Requirement**: `TR-ki-002` (Wortlaut zum ersten Zug überholt)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ohne diese Story kauft die KI ihre erste Region noch vor dem ersten Blick des Spielers (am echten Kern gemessen: 2 h 20 min vor Live).

**ADR Governing Implementation**: ADR-0005: §1 Startzustand (mit Nachtrag aus ADR-Vorschlag A)
**ADR Decision Summary**: Die KI liest `vorlauf_s` im Hook und plant ihren ersten Zug auf die erste volle Stunde nach `t_g + vorlauf_s`.
**ADR Version**: nach Annahme des Nachtrags eintragen

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

**Control Manifest Rules (this layer)**:
- Required: Ereignisse nur über den Ereignisplan des Systems.
- Forbidden: Die KI liest keine anderen Gründungsdaten.
- Guardrail: Weiterhin 24 Züge je Tag.

---

## Acceptance Criteria

*From GDD, scoped to this story:*

- [ ] **AC-50 (a)** Mit `KI0` und `vorlauf_s` 9 750 liegt der erste `ki_zug` bei +10 800, mit 10 800 bei +14 400, der nächste je 3600 s später.
- [ ] **AC-50 (b)** Bis zum Ende des Vorlaufs steht kein Kommando der KI im Log.
- [ ] **AC-1** gilt mit `vorlauf_s` 0 unverändert.

---

## Implementation Notes

- Stellen: `KiReederei.startzustand_anlegen` und `KiTakt.erster_zug`.
- Der Startladungs-Teil von AC-4 (Posten über 120 TEU nach Hafen 6) wird in `production/epics/investitionen/story-018-startladung-und-vorlauf.md` mit AC-38 geprüft.

---

## Out of Scope

- Startladung der KI: `production/epics/investitionen/story-018-startladung-und-vorlauf.md`

---

## Files

- `src/systeme/ki/ki_reederei.gd`
- `src/systeme/ki/ki_takt.gd`
- `tests/unit/ki/ki_erster_zug_vorlauf_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: automatisierter Test unter `tests/unit/ki/`, muss grün sein

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-079-vorlauf-der-gruendung.md` (Feld `vorlauf_s`); Freigabe von ADR-Vorschlag A
- Unlocks: `production/epics/investitionen/story-018-startladung-und-vorlauf.md`
