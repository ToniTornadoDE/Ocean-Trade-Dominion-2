# Story 011: Host-Dienste für die Darstellung

> **Epic**: Host
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/simulationskern.md` (Scheibenbudget) und ADR-0007 §5 (Bildkosten)
**Requirement**: Rahmen für TR-karte-003, TR-karte-010 und TR-prognose-008 nach der Entscheidung vom 2026-12-12 (die TRs gehören in die Epics Karte und Prognose; der Host liefert Scheibenbudget, Bildkosten, `zeichnen_angekuendigt` und den Stillstand im versteckten Tab)

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Der Host stellt der Darstellung `bildkosten_anmelden(us)` (gilt für das nächste Bild), `zeichnen_angekuendigt(ja)` (nächstes Bild zeichnet: `render_us` statt `render_leer_us`) und `ist_sichtbar()` bereit.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine neue API; reine Host-Methoden.

**Control Manifest Rules (this layer)**:
- Required: Die Karte meldet im Bild N mit `Host.zeichnen_angekuendigt(true)`, wenn sie in Bild N+1 zeichnen wird.
- Required: `render_us` für Bilder mit Zeichnen, `render_leer_us` ohne.
- Forbidden: Die Darstellung nutzt nie Kern-Interna oder `JavaScriptBridge` direkt.

---

## Acceptance Criteria

- [ ] `bildkosten_anmelden(us)` summiert Kosten für das nächste Bild; das Budget des Bildes sinkt entsprechend, nie unter `budget_min_us`; im Folgebild sind sie zurückgesetzt.
- [ ] `zeichnen_angekuendigt(true)` im Bild N schaltet das Budget in Bild N+1 auf `render_us`; ohne Anmeldung gilt `render_leer_us`.
- [ ] `ist_sichtbar()` spiegelt den Sichtbarkeitszustand des Hosts und liefert vor der ersten Meldung `true`.
- [ ] Alle drei Methoden haben Doc-Kommentare und sind im Unit-Test ohne Szenenbaum prüfbar.

---

## Implementation Notes

- Die Methoden liegen in `host.gd` (Key Interfaces) und reichen an `HostScheiben` weiter; der Zustandsfluss ist: Darstellung meldet im Bild N, Host wertet im Bild N+1 aus.
- Negative Kosten werden abgelehnt (Fehler im Test prüfen); das ist eine Annahme, nicht in ADR-0003 genannt.

---

## Out of Scope

- Wann die Karte `zeichnen_angekuendigt` ruft (Epic Karte, ADR-0007)
- Sichtbarkeits-Erkennung selbst: Story 013

---

## Files

- `src/host/host.gd`
- `src/host/host_scheiben.gd`
- `tests/unit/host/host_dienste_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/host/host_dienste_test.gd` — must exist and pass.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/host/story-006-host-scheiben-messen-und-budget.md`, `production/epics/host/story-008-host-knoten-hauptschleife.md`
- Unlocks: `production/epics/host/story-012-leerlaufmodus.md`
