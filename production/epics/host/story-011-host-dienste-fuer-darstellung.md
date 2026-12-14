# Story 011: Host-Dienste für die Darstellung

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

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

- [x] `bildkosten_anmelden(us)` summiert Kosten für das nächste Bild; das Budget des Bildes sinkt entsprechend, nie unter `budget_min_us`; im Folgebild sind sie zurückgesetzt.
- [x] `zeichnen_angekuendigt(true)` im Bild N schaltet das Budget in Bild N+1 auf `render_us`; ohne Anmeldung gilt `render_leer_us`.
- [x] `ist_sichtbar()` spiegelt den Sichtbarkeitszustand des Hosts und liefert vor der ersten Meldung `true`.
- [x] Alle drei Methoden haben Doc-Kommentare und sind im Unit-Test ohne Szenenbaum prüfbar.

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

## Completion Notes

**Completed**: 2026-12-14 · **Criteria**: 4/4 · **Reviewed by**: self, no gate (code-review und story-done Kernphasen vom Dev-Agent ausgeführt)
- AC-1: `host_dienste_test.gd::test_bildkosten_senken_das_budget_des_naechsten_bildes_und_sind_danach_zurueck`, `::test_bildkosten_sinken_nie_unter_budget_min`
- AC-2: `::test_zeichnen_angekuendigt_gilt_fuer_ein_bild_ohne_anmeldung_gilt_leer`
- AC-3: `::test_ist_sichtbar_ist_vor_der_ersten_meldung_true`, `::test_ist_sichtbar_folgt_der_meldung`
- AC-4: Doc-Kommentare an allen drei Methoden; Tests bauen `Host.new()` ohne Szenenbaum.
- Vorbestand: `bildkosten_anmelden` und `zeichnen_angekuendigt` waren in `host.gd` und `host_scheiben.gd` schon da (Story 006/008); neu sind `ist_sichtbar()` und `sichtbarkeit_melden(sichtbar)` sowie der Host-Test.
- Eigene Entscheidungen: (1) `sichtbarkeit_melden(bool)` als Schreibzugang für Story 013, Zustand liegt im Host (`_sichtbar`), nicht in `HostScheiben`. (2) "Abgelehnt" für negative Kosten = ignoriert ohne Fehler (wie schon in `HostScheiben`); kein Assert, weil ein Assert im Web-Build die Schleife stoppt.
- Offen: Wann die Darstellung die Dienste ruft: Epic Karte. Sichtbarkeits-Erkennung: Story 013.

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/host/host_dienste_test.gd` — must exist and pass.

**Status**: [x] `tests/unit/host/host_dienste_test.gd` besteht (7 Tests)

---

## Dependencies

- Depends on: `production/epics/host/story-006-host-scheiben-messen-und-budget.md`, `production/epics/host/story-008-host-knoten-hauptschleife.md`
- Unlocks: `production/epics/host/story-012-leerlaufmodus.md`
