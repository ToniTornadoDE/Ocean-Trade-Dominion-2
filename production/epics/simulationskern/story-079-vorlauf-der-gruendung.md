# Story 079: Vorlauf der Gründung vor Live

> **Epic**: Simulationskern
> **Status**: Blocked — BLOCKED: Nachtrag zu ADR-0001 Entscheidung 7 steht aus; ADR-Vorschlag A (Vorlauf der Gründung und Startladung) ist vom Nutzer noch nicht freigegeben
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (angelegt; Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

## Context

**GDD**: `design/gdd/simulationskern.md` (States and Transitions, Absatz Gründung; AC-86)
**Requirement**: `TR-kern-012` (Wortlaut „mit 0 Scheiben“ überholt); Nachtrag im Bericht von Paket A vorgeschlagen
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der neue Einstieg zeigt die echte erste Fahrt. Dafür entsteht die Welt um `vorlauf_s` vor der Bestätigung, und der Kern rechnet diese Zeit, bevor er Live meldet.

**ADR Governing Implementation**: ADR-0001: Entscheidung 7 (mit Nachtrag aus ADR-Vorschlag A)
**ADR Decision Summary**: Der Kern baut den Startzustand bei `t_g` = Uhr − `vorlauf_s`, wartet auf die Plätze, holt bis `t_g + vorlauf_s` nach und geht dann nach Live.
**ADR Version**: nach Annahme des Nachtrags eintragen

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

**Control Manifest Rules (this layer)**:
- Required: Der Uhrwert kommt nur aus dem `UhrPort`; die Spielzeit läuft nie rückwärts.
- Forbidden: Der Kern leitet `vorlauf_s` nicht selbst ab und kennt keine Startlinie.
- Guardrail: Der Vorlauf läuft in Scheiben wie jedes Nachholen.

---

## Acceptance Criteria

*From GDD, scoped to this story:*

- [ ] **AC-86 (a)** Gründung bei Uhr U mit `vorlauf_s` 9 750, Schreiben der Plätze dauert 40 s: Beim ersten Live ist die Spielzeit U und die Gründungssekunde U − 9 750; vorher ist jedes Spielerkommando abgelehnt; E ist 0.
- [ ] **AC-86 (b)** Die Zahl der gemeldeten Öffnen ist dieselbe wie bei `vorlauf_s` 0.
- [ ] **AC-86 (c)** Mit `vorlauf_s` 0 ist die Gründungssekunde U, und es gibt 0 Scheiben. Mit U = 5 000 und `vorlauf_s` 9 750 gilt der Vorlauf 0.

---

## Implementation Notes

- `Gruendung` bekommt das Feld `vorlauf_s` mit Startwert 0. Bestehende Tests bleiben damit gültig.
- `GruendungAblauf._alte_welt_verwerfen` setzt die Spielzeit, `_beenden` startet das Nachholen heute mit der Spielzeit als Ziel. Beide Stellen brauchen den Vorlauf.
- `Kern._gruendung_verwerfen(start_s)` setzt auch `_t_platz_ok_s`. Das ist eine Wanduhr-Zeit und darf nicht um den Vorlauf zurückfallen; sonst sichert Live zu früh.
- Setzt der Kern den Vorlauf auf 0 (Uhr ungültig oder zu klein), schreibt er den wirksamen Wert vor den Hooks in die `Gruendung` zurück. Sonst rechnet die KI mit einem anderen Vorlauf als der Kern.
- Ohne Speicher (`nicht_verfuegbar`) gilt derselbe Weg.

---

## Out of Scope

- Ableitung von `vorlauf_s` und Füllen durch den Host: `production/epics/investitionen/story-018-startladung-und-vorlauf.md`
- Kein Lauf und keine Rückkehr-Ansicht nach der Gründung: `production/epics/einstieg/story-028-vorlauf-der-gruendung.md` (AC-3)
- Gründungszeit im Platz und Neustart im Vorlauf: `production/epics/spielstand/story-055-gruendungszeit-mit-vorlauf.md`

---

## Files

- `src/kern/gruendung.gd`
- `src/kern/gruendung_ablauf.gd`
- `src/kern/kern.gd`
- `tests/integration/simulationskern/simulationskern_vorlauf_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: automatisierter Test unter `tests/integration/simulationskern/`, muss grün sein

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: Freigabe von ADR-Vorschlag A
- Unlocks: `production/epics/investitionen/story-018-startladung-und-vorlauf.md`, `production/epics/ki/story-019-erster-zug-nach-dem-vorlauf.md`, `production/epics/spielstand/story-055-gruendungszeit-mit-vorlauf.md`
