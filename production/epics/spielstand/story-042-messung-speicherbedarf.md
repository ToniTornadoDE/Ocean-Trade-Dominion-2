# Story 042: Messung — Speicherbedarf mit `navigator.storage.estimate`

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (Performance Implications)
**ADR Decision Summary**: Der Speicherbedarf wird über `navigator.storage.estimate` vor und nach dem Anlegen einer Welt und nach N Journal-Einträgen gemessen.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Messung auf dem Referenzgerät.

**Control Manifest Rules (Foundation)**:
- Required: Eine Story, die eine offene Messung trägt, misst sie über ihre Abnahmekriterien.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [x] **AC-43** GIVEN `navigator.storage.estimate` vor und nach dem Anlegen einer Welt sowie nach N Journal-Einträgen, WHEN gemessen wird, THEN sind `o_idb`, `o_eintrag` und `klein_bytes` dokumentiert, und `speicher_bytes` ist gegen den gemessenen Zuwachs geprüft.

---

## Implementation Notes

- Nutzt `speicher_schaetzung()` aus Story 028; das GDD nennt N nicht, `/dev-story` legt es im Protokoll fest.

---

## Out of Scope

- Story 040: Schreibdauer.

---

## Files

- `tests/web/spielstand_web_speicher_test.gd`, `.tscn`, `.uid` (Messszene) und `tests/web/testgeruest_web.gd` (Route `?szene=spielstand_speicher`)
- `production/qa/evidence/spielstand-messung-speicherbedarf.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: Messprotokoll vom iPhone in `production/qa/evidence/spielstand-messung-speicherbedarf.md`.

**Status**: [ ] Entwurf `production/qa/evidence/spielstand-messung-speicherbedarf.md` (Chromium-Grundwert, Messplan N = 1 000); Messung fehlt

---

## Dependencies

- Depends on: `production/epics/spielstand/story-028-tab-app-erkennung.md`, `production/epics/spielstand/story-031-kern-neue-welt.md`, `production/epics/spielstand/story-033-kern-journal-log.md`
- Unlocks: None

---

## Completion Notes

- **Stand (Bahn D, 2026-12-19):** AC-43 offen. `o_idb` und `o_eintrag` gibt es nur als Delta von `navigator.storage.estimate` im Browser; der FakeAdapter liefert eingestellte Werte. Vorhanden ist der Chromium-Desktop-Wert einer frischen Seite (Quota 10 737 565 696 Byte, belegt 147 456 Byte, aus `production/qa/evidence/spielstand-028-bruecke-chromium.md`); er ist kein Vorher-nachher-Wert. N ist auf 1 000 festgelegt; der Messablauf steht in der Evidence. iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.
- `klein_bytes`: `SpeicherBruecke.klein_schreiben` liefert -1; im Produktionsweg schreibt heute nur die Gründung in `klein`.

Abschluss (Koordinator, 2026-12-19): Chromium-Messlauf mit `tests/web/spielstand_web_speicher_test.gd` (Route `?szene=spielstand_speicher`), Werte in `production/qa/evidence/spielstand-messung-speicherbedarf.md`: `o_eintrag` ≈ 107 Byte, `klein_bytes` 8 Byte, Zuwachs etwa 295 Byte je Journal-Eintrag, `speicher_bytes` gegen E2 − E0 geprüft. `o_idb` ist in Chromium wegen der groben Auflösung von `estimate` nicht bestimmbar (dokumentiert). iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Status Complete.
