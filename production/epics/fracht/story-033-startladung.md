# Story 033: `startladung`: Ladung an Bord bei der Gründung

> **Epic**: Fracht und Nachfrage
> **Status**: Blocked — BLOCKED: Nachtrag zu ADR-0005 §8 steht aus; ADR-Vorschlag A (Vorlauf der Gründung und Startladung) ist vom Nutzer noch nicht freigegeben
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (angelegt; Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 16; AC-77)
**Requirement**: `TR-fracht-???` (neuer Eintrag nötig, Vorschlag im Bericht von Paket A)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Startschiff legt beladen ab. Fracht erzeugt dafür im Startzustand eine fahrende Ladung und gibt den Posten zurück.

**ADR Governing Implementation**: ADR-0005: §8 Zugriffsmatrix (mit Nachtrag aus ADR-Vorschlag A)
**ADR Decision Summary**: Neue Zeile Investitionen → Fracht: `startladung`, nur im Startzustand, ohne Kommando-Log.
**ADR Version**: nach Annahme des Nachtrags eintragen

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

**Control Manifest Rules (this layer)**:
- Required: Fachaufrufe nur entlang der Matrix in ADR-0005 §8.
- Forbidden: Kein Zufall und kein Ereignis in `startladung`.
- Guardrail: Keine Wirkung auf den Deckel.

---

## Acceptance Criteria

*From GDD, scoped to this story:*

- [ ] **AC-77 (a)** `startladung(1, 1, 2, 120)` im Startzustand von `FN-Welt12` ergibt genau eine fahrende Ladung mit `herkunft` und `lade_hafen` 1, `ziel` 2, `besitzer` 1 und `warten_seit` gleich der Gründungssekunde.
- [ ] **AC-77 (b)** Die wartenden TEU aller Häfen bleiben 0, das Zufallsprotokoll zählt 0 Aufrufe, und die geplanten `fracht_entsteht` sind dieselben wie ohne den Ruf.
- [ ] **AC-77 (c)** Abgabe des Postens an Hafen 2 ergibt genau einmal `fracht_abgeliefert(1, 1, 2, 120)`. Mit `menge` 0 entsteht keine Ladung. E bleibt 0.

---

## Implementation Notes

- Neue Methode in `FrachtApi`; die Kennung kommt aus dem Zähler des Heimathafens.
- Fracht legt ihren leeren Abschnitt in der Systemordnung vor Investitionen an; die Startladung wird also nicht gelöscht.

---

## Out of Scope

- Aufruf aus dem Startzustand: `production/epics/investitionen/story-018-startladung-und-vorlauf.md`
- Aufnahme an Bord: `production/epics/schiffe/story-037-startschiff-legt-beladen-ab.md`

---

## Files

- `src/systeme/fracht/api/fracht_api.gd`
- `src/systeme/fracht/fracht.gd`
- `tests/unit/fracht/fracht_startladung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: automatisierter Test unter `tests/unit/fracht/`, muss grün sein

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: Freigabe von ADR-Vorschlag A
- Unlocks: `production/epics/investitionen/story-018-startladung-und-vorlauf.md`, `production/epics/schiffe/story-037-startschiff-legt-beladen-ab.md`
