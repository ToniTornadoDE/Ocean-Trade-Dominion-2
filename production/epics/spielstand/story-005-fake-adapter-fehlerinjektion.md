# Story 005: FakeAdapter — Einreihung und Fehlerinjektion

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-001`, `TR-spielstand-006` (Bestätigung nur bei `oncomplete`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§14); ADR-0008
**ADR Decision Summary**: `FakeAdapter` bildet die Einreihung nach W3C §2.7.2 nach und kann jedes Schreiben verzögern, scheitern lassen, nie beantworten, abbrechen oder halb schreiben; er kann auch eine fehlende Datenbank nachbilden.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Kein Plattformcode; reine GDScript-Logik.

**Control Manifest Rules (Foundation)**:
- Required: `FakeAdapter` bildet Einreihung, Fehlerfälle, fehlende Datenbank und die Marke `ersetzen_offen` nach.
- Required: Tests sind deterministisch; Verzögerungen laufen über die Fake-Uhr `U`, nicht über Echtzeit.

---

## Acceptance Criteria

*Quelle: ADR-0002 §14; GDD Acceptance Criteria, Fixture `FS` („kann verzögern, scheitern lassen, schweigen und abbrechen und führt ein Protokoll“) und AC-21 („Lese-Schreib-Transaktionen mit überlappendem Umfang nacheinander“), AC-34 („`FS` ohne Datenbank“), AC-37 („abbricht beziehungsweise nur halb schreibt“).*

- [ ] Lese-Schreib-Transaktionen mit überlappendem Umfang starten nacheinander, nicht gleichzeitig; eine unbeantwortete Transaktion hält alle folgenden desselben Umfangs zurück.
- [ ] Je Schreibauftrag lässt sich einstellen: Verzögerung, `onerror`, `onabort`, Schweigen, Halbschreiben (nur ein Teil der Bytes landet im Store), Quota-Fehler (`speicher_voll`).
- [ ] Ein `FakeAdapter` ohne Datenbank scheitert schon beim Öffnen; ein Beanspruchen liefert dann einen Fehler und das Protokoll zeigt 0 Schreibvorgänge.
- [ ] Meldet ein Auftrag Abbruch, bleibt der Store bytegleich zum Stand davor.

---

## Implementation Notes

- Das Halbschreiben ist ein Testmittel für AC-37 und die Datenprüfsumme (Story 008, 010); es bildet nicht nach, wie WebKit sich wirklich verhält (das klärt Story 003).
- Die Einstellung je Auftrag läuft über eine kleine Konfigurationsstruktur, keine Singleton-Variable.

---

## Out of Scope

- Story 004: Stores, Wächter, Marke, Protokoll.
- Spielstand-Logik, die diese Fehler auswertet (Story 010, 012, 022).

---

## Files

- `src/spielstand/adapter/fake_adapter.gd`
- `tests/unit/spielstand/spielstand_fake_adapter_fehler_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/spielstand/spielstand_fake_adapter_fehler_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-004-fake-adapter-kern.md`
- Unlocks: Story 010, 012, 019, 020, 022
