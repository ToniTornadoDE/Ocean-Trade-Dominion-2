# Story 025: Snapshot und `t_lauf` als Rechengrenze

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 23 und 24)
**Requirement**: `TR-kern-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Snapshot ist nur lesbar und gilt für einen Zeitpunkt zwischen zwei Ereignissen. Solange ein Abnehmer angemeldet ist, beginnt der Kern keine neue Scheibe, wenn seine Spielzeit `t_lauf` erreicht hat; die Spielzeit liegt damit höchstens eine Scheibe über `t_lauf`. Abmelden hebt die Grenze auf. Prüfsumme und Zusammenfassungen ändern sich dadurch nicht.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§3); ADR-0001 Entscheidung 1
**ADR Decision Summary**: `LesesichtPort.snapshot()` liefert eine unveränderliche Sicht mit tiefen Kopien; der Abnehmer meldet `t_lauf` über `EreignisstromPort.t_lauf_melden`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Snapshots enthalten nur Werte oder tiefe Kopien (`duplicate(true)`, bei `Resource` `duplicate_deep()`); Packed-Array-Elementschreiben ohne Setter (4.7) darf keine Zustandsänderung verlieren, daher kein Packed-Array-Aliasing zwischen Snapshot und Zustand.

**Control Manifest Rules (this layer)**:
- Required: Ein Snapshot ist nur lesbar; Lesesichten enthalten nur Werte oder tiefe Kopien
- Required: Scheiben enden nur zwischen Ereignissen, daher bleibt die Prüfsumme gleich
- Forbidden: Zustand ändern über den Snapshot

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-33** GIVEN ein Snapshot am Ende einer Scheibe, WHEN ein Test ihn zu verändern versucht, THEN bleibt die Prüfsumme gleich.
- [ ] **AC-80** (Teil „Zusammenfassungen gleich“ umgeschnitten, siehe Umschnitt 2026-12-14; geprüft wird hier nur die Prüfsumme) (Integration, Regel 24) GIVEN `SZ` mit angemeldetem Abnehmer, der `t_lauf` je Bild meldet, WHEN der Lauf läuft, THEN beginnt keine Scheibe bei Spielzeit ≥ `t_lauf`, und die Spielzeit liegt in jedem Bild höchstens eine Scheibe über `t_lauf`; WHEN sich der Abnehmer abmeldet, THEN rechnet der Kern ohne Grenze bis zur Zielzeit. Prüfsumme und Zusammenfassungen gleichen dem Lauf ohne Abnehmer (AC-31).

---

- [ ] **AC-B1** (Übertrag aus simulationskern/055 AC-B3, Koordinator 2026-12-14) Test: Holt der Kern in Live auf, schreibt die Nachholen-Sicherung (`_sicherung_pruefen`) am Ereignisrand einen Platz. Hinweis aus Teil B: Mit gebundenem Haken und Frist 30000 ms schrieb `bild()` keinen Platz; Vermutung: `ereignis_melden` wird nicht gerufen. Muster: `simulationskern_nachholen_sicherung_test.gd`.
- [ ] **AC-B2** (Übertrag aus simulationskern/055 AC-B4 Punkt 2 und Rest AC-B9, Koordinator 2026-12-14) Prüfsummentest am echten Kern: Ein zur Laufzeit verworfenes Journal-Kommando ergibt im Hauptverlauf, nach Sichern und Laden und im Replay mit `log_voll` dieselbe Prüfsumme.
- [ ] **AC-B3** (Übertrag aus simulationskern/055, Teil C, Koordinator 2026-12-14) Die Produktions-Brücke zum Speicher-Port entsteht in `src/spielstand/` und baut die Platz-Abschnitte über `PlatzVersionen.platz_bauen`; Test, dass der erste Platz einer neuen Welt den Abschnitt `kern` mit `KernAbschnitt.VERSION` trägt.

## Implementation Notes

- Der Test verändert Snapshot-Container gezielt (Array anhängen, Wert überschreiben) und vergleicht die Prüfsumme vorher und nachher.
- `t_lauf` wirkt nur in Nachholen und nur mit Abnehmer.

### Umschnitt 2026-12-14 (Sprint 16, Vorbedingung V3) — Entscheidung TD 2026-12-14
Wie AC-31 in Story 024: Der Teil von AC-80 „Zusammenfassungen gleichen dem Lauf ohne Abnehmer“ geht an das künftige Epic „Zeitraffer, Rückkehr, Logbuch“ (GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`), weil die Logbuch-Zusammenfassungen dort entstehen und es dafür im Backlog weder Epic noch Story gibt (Stand 2026-12-14). Die erste Story dieses Epics, die Zusammenfassungen aus dem Ereignisstrom bildet, übernimmt ihn als AC-B2 (AC-B1 dort ist schon der Rest von AC-31): GIVEN `SZ` mit angemeldetem Abnehmer, der `t_lauf` je Bild meldet, WHEN der Lauf mit `t_lauf`-Grenze und ohne Abnehmer läuft, THEN sind die Logbuch-Zusammenfassungen gleich. Diese Story prüft für AC-80 die `t_lauf`-Grenze, das Abmelden und die Prüfsummengleichheit mit dem Lauf ohne Abnehmer; damit kann sie ohne den Logbuch-Teil schließen. Status bleibt Ready. Kein Pfeiler und kein MVP-Umfang berührt, nur der Ort des Nachweises wechselt.

---

## Out of Scope

- Story 024: Puffer und Überspringen
- Darstellungs-Epic: Lesesichten der Fachsysteme

---

## Files

- `src/kern/snapshot.gd`
- `tests/integration/simulationskern/simulationskern_snapshot_t_lauf_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_snapshot_t_lauf_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-024-ereignisstrom-puffer-und-ueberspringen.md`
- Unlocks: None
