# Story 013: Journal — Einträge anhängen, `log_beginn` und Kürzen

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-011`, `TR-spielstand-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§2, §6, §11); daneben ADR-0008 (`log_voll`)
**ADR Decision Summary**: Journal-Einträge werden angehängt, bevor ein Spielerkommando wirkt. Ein Eintrag trägt Log-Index, Generation, Länge, Datenprüfsumme und das Kommando als Wertbaum. Einträge entfallen erst, wenn beide Plätze sie enthalten und beide bestätigt sind. Im Spielerbetrieb wird das Log ab `log_beginn` gekürzt, `log_voll` behält es ganz.
**ADR Version**: 2026-12-12 (ADR-0008: 2026-12-07)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Kein Plattformcode; Schlüssel sind 8 Byte Big Endian.

**Control Manifest Rules (Foundation)**:
- Required: Journal-Einträge werden angehängt, bevor ein Spielerkommando wirkt, und entfallen erst, wenn beide Plätze sie bestätigt enthalten.
- Required: **Befund K1 (entschieden 2026-12-12):** Journal und Kommando-Log kodieren die Kommandoart als Namen (Text, etwa `takt_setzen`), nie als Nummer; die Nummer gilt nur im Ereignisstrom.
- Required: `journal_eintraege_max` (Vorschlag, vorläufig 1024): nur Zähler und Protokoll, nie ablehnen.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [ ] **AC-09** GIVEN Zwischenstände mit Start 40 und 95, ein Auftrag mit Start 95 und `log_ende` 130, WHEN `log_beginn` rechnet, THEN ist das Ergebnis 40, und `log` hat 90 Einträge; ohne Zwischenstand und Auftrag ist das Ergebnis 130 und `log` leer; mit `log_voll` ist das Ergebnis 0; die Prüfsumme des Simulationszustands ist in allen drei Fällen gleich.
- [ ] **AC-20** GIVEN ein bestätigtes Schreiben des ersten Platzes und ein offenes Schreiben des zweiten, WHEN das zweite scheitert, THEN stehen alle Einträge noch im Journal; erst nach zwei Bestätigungen fehlen die Einträge bis zum Log-Ende.
- [ ] Ein Journal-Eintrag trägt die Kommandoart als Namen; ein Test baut einen Eintrag und ein Log mit der Art `takt_setzen` und prüft, dass im Wertbaum der Text steht und keine Nummer (Quelle: Befund K1, ADR-0002 §3).

---

## Implementation Notes

- AC-09 prüft die Gleichheit der Simulations-Prüfsumme über den Stub-Zustand; die echte Kern-`pruefsumme` bleibt im Kern-Test (Story 033).
- Stub-Kommandos mit Namen als Kommandoart liegen in `tests/fixtures/spielstand/`.
- Das Gating der Journal-Einträge (Ablehnung, wenn Spielstand nicht schreibt) prüft der Kern (Story 033).

---

## Out of Scope

- Story 033: Kommando-Ablehnung, Wiedergabe und Log-Prüfsumme gegen den echten Kern (AC-26, AC-21).
- Story 019: Journal beim Ersetzen.

---

## Files

- `src/spielstand/journal.gd`
- `tests/fixtures/spielstand/journal_fixture.gd`
- `tests/integration/spielstand/spielstand_journal_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_journal_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-004-fake-adapter-kern.md`, `production/epics/spielstand/story-012-platzschreiben.md`
- Unlocks: Story 016, 019, 033
