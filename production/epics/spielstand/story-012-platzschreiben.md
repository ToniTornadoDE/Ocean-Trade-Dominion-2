# Story 012: Platzschreiben — Bestätigung, eine Transaktion, „nicht gesichert“

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-005`, `TR-spielstand-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§3, §6); ADR-0003 (Frist nur sichtbare Zeit)
**ADR Decision Summary**: Ein Schreiben gilt erst bei `oncomplete` als bestätigt; höchstens eine Platztransaktion ist offen, auch nach Ablauf von `platz_frist_ms`. Nach Fristablauf gilt „nicht gesichert“, die Transaktion bleibt offen, eine zweite beginnt nicht.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Asynchron über das Signal `fertig` des Adapters; Auftrags-IDs sind Zähler unter 2^31.

**Control Manifest Rules (Foundation)**:
- Required: Ein Schreiben gilt erst bei `oncomplete` als bestätigt.
- Required: Höchstens eine Platztransaktion ist offen; ein Platz wird nur am Ereignisrand und nur ohne offenen Journal-Eintrag geschrieben.
- Forbidden: Nie ein Schreiben vor `oncomplete` als bestätigt behandeln.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [ ] **AC-16** GIVEN `FS` meldet `oncomplete`, `onerror` beziehungsweise `onabort`, WHEN ein Platz geschrieben wird, THEN lautet der Status bestätigt, gescheitert beziehungsweise gescheitert; vor `oncomplete` wechselt er nie auf gesichert, und das Protokoll zeigt eine Transaktion je Platz; außer dem Beanspruchen umfasst jede Transaktion genau einen Store.
- [ ] **AC-19** GIVEN ein offener Journal-Eintrag beziehungsweise ein laufendes Platzschreiben innerhalb der Frist, WHEN `platz_faellig` sonst wahr wäre, THEN beginnt kein Schreiben; am ersten Ereignisrand nach dem Ende des Hindernisses beginnt es, und das Protokoll zeigt nie zwei gleichzeitig offene Platztransaktionen.

---

## Implementation Notes

- Das Schreiben eines Platzes nutzt die Formeln aus Story 011 und den Kodierer aus Story 006 und 007; scheitert das Kodieren, gilt das Platzschreiben als gescheitert und „nicht gesichert“ ist gesetzt (Story 007).
- Ergebniswert `speicher_voll` des Adapters wird hier durchgereicht; die Anzeige folgt in Story 038.
- Die Prüfung, ob zwei Plätze bestätigt sind, bevor Journal-Einträge entfallen (Regel 9), liegt in Story 013.

---

## Out of Scope

- Story 013: Journal anhängen und kürzen.
- Story 021: Gründung (zwei Plätze nacheinander).
- Story 032: Verstecken-Versuch und Nachholen mit dem Kern.

---

## Files

- `src/spielstand/spielstand.gd`
- `src/spielstand/platz_schreiber.gd`
- `tests/integration/spielstand/spielstand_platzschreiben_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_platzschreiben_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-005-fake-adapter-fehlerinjektion.md`, `production/epics/spielstand/story-007-wertbaum-einbindung.md`, `production/epics/spielstand/story-011-sicherungsformeln.md`; `production/epics/simulationskern/story-005-ports-uhr-scheibe-speicher.md` (`SpeicherPort`, `PlatzKopf`)
- Unlocks: Story 013, 020, 022, 032
