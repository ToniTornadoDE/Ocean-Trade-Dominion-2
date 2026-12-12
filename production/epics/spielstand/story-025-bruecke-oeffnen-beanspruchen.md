# Story 025: Brücken-Skript — Datenbank öffnen, Beanspruchen und Wächter

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-001`, `TR-spielstand-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§2, §4, §17, §18)
**ADR Decision Summary**: Die Datenbank `linienwerk_spielstand` hat drei Stores. Das Beanspruchen ist die einzige Transaktion über alle drei Stores: es liest den Generationseintrag, erhöht um 1, schreibt Eintrag und beide Wächterkopien und liest und löscht die Marke `ersetzen_offen`.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Brücken-Skript in JavaScript; Weg und Ladeform aus Story 023 und 024.

**Control Manifest Rules (Foundation)**:
- Required: Eigene IndexedDB `linienwerk_spielstand` mit den Stores `klein`, `journal`, `plaetze`; alle Werte sind ArrayBuffer.
- Required: Das Beanspruchen ist die einzige Transaktion über mehrere Stores; Vergleich und `put` stehen im `onsuccess` der Leseanfrage, ohne Rundweg nach GDScript.
- Required: Plattformcode liegt nur in `idb_adapter.gd` und `idb_bruecke.js`.

---

## Acceptance Criteria

*Quelle: ADR-0002 §2, §4, §17, §18 (Implementation Guidelines); die Verhaltensprüfung gegen den Adapter folgt in Story 029 (GDD AC-38).*

- [ ] Die Brücke öffnet die Datenbank mit den drei Stores und meldet bei fehlender oder scheiternder Datenbank `keine_datenbank` an GDScript.
- [ ] Das Beanspruchen läuft in einer Transaktion über alle drei Stores, erhöht die Generation um 1, schreibt beide Wächterkopien, liest und löscht die Marke `ersetzen_offen` und schreibt sie bei `ersetzen_marke` mit der neuen Generation.
- [ ] Jede Lese-Schreib-Transaktion wird mit `durability: 'strict'` geöffnet, wo die Option existiert.
- [ ] Die Brücke enthält nur Übersetzung: keine Platzwahl, keine Migration, keine Prüfsumme.

---

## Implementation Notes

- Generationen werden als BigInt aus 8 Byte gelesen (`DataView.getBigInt64`); nie als Number.
- Eine Browser-Prüfung läuft im Testbau über Story 029; hier genügt ein Smoke-Lauf in Chromium über das Playwright-Plugin.

---

## Out of Scope

- Story 026: Schreiben, Lesen, Löschen.
- Story 027: GDScript-Adapter.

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
- Integration: Chromium-Lauf über das Playwright-Plugin im Preset `testbau`, Protokoll in `production/qa/evidence/spielstand-bruecke-oeffnen.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-024-pruefbruecke-schluessel-res.md`
- Unlocks: Story 026, 027
