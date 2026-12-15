# Story 026: Integration: Ablieferung durch Fracht, Schiffe und Liniennetz bucht Erlös

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Core Rule 5; Interactions with Other Systems; AC-43)
**Requirement**: `TR-wirtschaft-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story ersetzt den `FA-Double` durch die echten Systeme Fracht und Nachfrage, Schiffe und Reisen sowie Liniennetz und Takt (Fixture `WP` mit `W1`): Ein Küstenfrachter von Besitzer 1 fährt auf der Linie [1, 2, 3], und an Hafen 1 liegen 120 TEU nach Hafen 3. Wirtschaft bucht den Erlös bei der Ablieferung in die laufende Periode, nicht in die Kasse.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Matrix: Fracht → Wirtschaft)
**ADR Decision Summary**: Fachsysteme rufen sich innerhalb eines Ereignisses synchron und direkt auf, nur in den Richtungen der Matrix; die Meldung der Ablieferung ist ein Aufruf, kein Ereignis.
**ADR Version**: ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine neuen APIs.

**Control Manifest Rules (this layer)**:
- Required: Aufruf nur über `WirtschaftApi`
- Forbidden: Kein Fachsystem nennt eine konkrete Klasse eines anderen
- Guardrail: Aufrufprotokoll-Test prüft die Matrix

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [x] **AC-43** GIVEN Fixture `WP` mit `W1` und den echten Systemen Fracht und Nachfrage, Schiffe und Reisen sowie Liniennetz und Takt, ein K von Besitzer 1 auf L = [1, 2, 3] und 120 TEU an Hafen 1 nach 3, WHEN K an Hafen 3 abliefert, THEN erhält die Periode `erloes` 120 · 17 000 = 2 040 000 mit 120 TEU, und `kasse` bleibt bis zum Stichtag gleich.

---

## Implementation Notes

- Der Test nutzt die Fixture `WP` des Epics `fracht` (Häfen, Distanzen, Linien; nicht den Zeitanker) und die Zeit `T_W` aus Story 007.
- Die Ablieferung löst `ladung_abgeben` aus (`production/epics/fracht/story-020-ladung-abgeben-und-ablieferung.md`); die Fahrt trägt Schiffe (`production/epics/schiffe/story-020-abfahrt-ereignis-und-reise.md`, `production/epics/schiffe/story-016-ankunft-und-kai-anfrage.md`).
- Wirtschaft ruft nie zurück; die Story prüft, dass E bei der Ablieferung 0 bleibt.

---

## Out of Scope

- Story 009: Buchung mit Doubles
- Epic `engpass`: Kai-Wartezeit und Engpass-Folgen (kosten keine eigene Art, nur entgangene Erlöse)

---

## Files

- `tests/integration/wirtschaft/wirtschaft_fracht_erloes_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/wirtschaft/wirtschaft_fracht_erloes_test.gd` OR playtest doc

**Status**: [x] Created: `tests/integration/wirtschaft/wirtschaft_fracht_erloes_test.gd` (3 Tests, grün)

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-009-erloes-buchen.md`, `production/epics/fracht/story-020-ladung-abgeben-und-ablieferung.md`, `production/epics/fracht/story-029-integration-wegplan-mit-liniennetz-und-schiffe.md`, `production/epics/schiffe/story-020-abfahrt-ereignis-und-reise.md`, `production/epics/liniennetz/story-007-linie-anlegen-wirkung.md`
- Unlocks: None

---

## Completion Notes

- **AC-43** belegt durch `test_ac43_ablieferung_bucht_erloes_in_die_periode_und_nicht_in_die_kasse` (Erlös 2 040 000, 120 TEU, Kasse gleich, Ablieferung vor dem Stichtag) und `test_ac43_erst_der_stichtag_schreibt_den_erloes_in_die_kasse`. `test_wirtschaft_ruft_nie_zurueck_und_fehler_bleiben_null` belegt, dass E bei der Ablieferung 0 bleibt und Fracht nur `fracht_abgeliefert` aufruft.
- Aufbau: `FrachtSchiffeAufbau.bauen_wp` (echte Fracht, Schiffe, Engpass, Netz `WP`) plus echte Wirtschaft (`WA0`, `W1`) über `WirtschaftSzenario.wirtschaft_bauen`, an Fracht über eine aufzeichnende Hülle um `WirtschaftApi`.
- Der Lauf nutzt `laufen` (nur Schiffe-Ereignisse), nicht `laufen_mit_fracht`: Mit den Ereignissen von Fracht entsteht Nachfrage, deren weitere Ablieferungen den Erlös der Periode verfälschen würden. Die Ablieferung fällt auf Sekunde 1794342920; die Periode beginnt deshalb bei `T_W + 11 · 21 600`, damit der nächste Stichtag (1794355200) danach liegt. Die Story nennt `T_W` aus Story 007, nicht den Zeitanker `T` des Fracht-Aufbaus; beide Zeitachsen sind unabhängig, nur die Periode zählt.
- Kein Produktivcode geändert. Offen: nichts am iPhone, keine Widersprüche zu ADR-0005.
