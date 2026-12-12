# Story 021: Rückfallregel für `low_processor_usage_mode`

> **Epic**: Host
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/simulationskern.md` (Z. 498, schlimmster Fall)
**Requirement**: Rückfallregel nach ADR-0003 §5; kein eigenes TR

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Zeigt die Messung, dass `_process` mit `low_processor_mode` im Web nicht im vollen Takt läuft, schaltet der Host `OS.low_processor_usage_mode` zur Laufzeit auf `false`, solange Arbeit offen ist, und danach wieder auf `true`. Er rechnet in dieser Zeit mit `render_us` statt `render_leer_us`.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `OS.low_processor_usage_mode` ist am 2026-11-23 headless geprüft; die Wirkung im Browser belegt Story 020.

**Control Manifest Rules (this layer)**:
- Required: Bei offener Arbeit schaltet der Host den Modus ab, danach wieder an; während dieser Zeit gilt `render_us`.
- Required: `low_processor_mode` bleibt dauerhaft Projekteinstellung; nur die Laufzeit schaltet um.
- Forbidden: Kein Zugriff auf `OS` außerhalb des Hosts.

---

## Acceptance Criteria

- [ ] Bedingte Umsetzung: Die Story wird nur gebaut, wenn der Bericht aus Story 020 „läuft nicht im vollen Takt“ sagt. Sagt er „läuft im vollen Takt“, schließt `/story-done` sie als „nicht nötig“ mit Verweis auf den Bericht.
- [ ] Bei offener Arbeit setzt der Host `OS.low_processor_usage_mode` auf `false`, bei Leerlauf wieder auf `true` (Fake-Betriebssystem, Aufruf-Protokoll).
- [ ] Während der Modus aus ist, nutzt `HostScheiben` `render_us` für jedes Bild.
- [ ] Der Zweig ist hinter einem Klasse-B-Schalter wählbar, damit die Messung beide Wege vergleichen kann.

---

## Implementation Notes

- Die Umschaltung gehört in die Leerlauf-Logik aus Story 012; dort bleibt eine Stelle, die den Modus setzt.
- Der Schalter-Name ist ein Vorschlag (`rueckfall_low_processor`); er ist ein neuer Klasse-B-Wert und beim Anlegen einzuordnen (ADR-0004 §1).

---

## Out of Scope

- Die Messung selbst: Story 020
- Änderung der ADR bei einem Befund (Nutzer entscheidet)

---

## Files

- `src/host/host_takt.gd`
- `assets/data/stellschrauben/vorgaben.json`
- `tests/unit/host/host_rueckfall_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/host/host_rueckfall_test.gd` — must exist and pass (entfällt bei „nicht nötig“).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/host/story-012-leerlaufmodus.md`, `production/epics/host/story-020-spike-process-takt-und-max-fps.md`
- Unlocks: None
