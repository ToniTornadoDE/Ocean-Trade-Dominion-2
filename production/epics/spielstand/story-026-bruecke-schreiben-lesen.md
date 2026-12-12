# Story 026: Brücken-Skript — Schreiben, Lesen, Löschen und Bestätigung

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-006`, `TR-spielstand-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§3, §4)
**ADR Decision Summary**: Jede Transaktion auf `plaetze` oder `journal` liest zuerst die Wächterkopie ihres Stores; ist der Wert höher als die eigene Generation, bricht sie mit `abort()` ab, ohne zu schreiben. Ein Schreiben gilt erst bei `oncomplete` als bestätigt.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Weg der Puffer aus Story 023.

**Control Manifest Rules (Foundation)**:
- Required: Wächterlesen und Schreiben liegen in derselben Transaktion im `onsuccess` der Leseanfrage; außer dem Beanspruchen umfasst jede Transaktion genau einen Store.
- Required: `onerror` und `onabort` melden gescheitert; Quota-Fehler melden `speicher_voll`.
- Forbidden: Nie einen Rundweg nach GDScript zwischen Wächterlesen und Schreiben.

---

## Acceptance Criteria

*Quelle: ADR-0002 §3, §4 (Implementation Guidelines); Verhaltensprüfung in Story 029 (GDD AC-38 mit AC-16, AC-37).*

- [ ] `schreiben` liest zuerst die Wächterkopie desselben Stores und schreibt nur, wenn die Generation nicht höher ist; sonst `abort()` und das Ergebnis `woanders_geoeffnet`.
- [ ] Das Ergebnis `ok` kommt nur aus `oncomplete`; `onerror` und `onabort` ergeben `gescheitert`, ein Quota-Fehler `speicher_voll`.
- [ ] `loeschen_bis` und `lesen_alle` arbeiten je auf einem Store; das Lesen und Löschen des Journals überspringt die Text-Schlüssel `waechter` und `ersetzen_offen`.
- [ ] Jede Callback-Funktion hat genau einen Parameter `args: Array`; die Brücke vergleicht Generationen nur mit `getBigInt64`.

---

## Implementation Notes

- Die Auftrags-ID geht als kleine Zahl (unter 2^31) hin und zurück; alle anderen Werte als Byte-Puffer.
- Zusätzliche Test-Haken für „nie antworten“ und „abbrechen“ (für AC-21 und AC-37 gegen die echte Datenbank) liegen im Testbau (Story 029, 036), nicht im Spielerbuild; sie kommen hinter den Schalter `testbau`.

---

## Out of Scope

- Story 025: Öffnen und Beanspruchen.
- Story 027: Adapter in GDScript.

---

## Files

- `src/spielstand/adapter/idb_bruecke.js`
- `tests/web/bruecke_smoke.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: Chromium-Lauf über das Playwright-Plugin im Preset `testbau`, Protokoll in `production/qa/evidence/spielstand-bruecke-schreiben.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-025-bruecke-oeffnen-beanspruchen.md`
- Unlocks: Story 027, 029
