# Story 024: Gesten-Sperre im Safari-Tab und Akku der Heckwelle

> **Epic**: Karte und Netzdarstellung
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories karte`)

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 14; Edge Case „zweiter Finger“; KN OQ-5; AC-35, AC-36)
**Requirement**: `TR-karte-005`, `TR-karte-003` (Akku der Heckwelle)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Sperren von Browser-Zoom, Doppeltipp-Zoom, Pull-to-Refresh und Zurück-Wischen baut das Web-Plattform-Epic (ADR-0009 §3, §5; 4 Stories Complete). Diese Story belegt mit der echten Karte, dass die Seite nicht zoomt und nicht neu lädt und die Karte dabei nichts meldet, und misst den Akku mit und ohne Heckwelle (Advisory).

**ADR Governing Implementation**: ADR-0009: Web-Plattform-Bündel (§3 Zoom und Browsergesten sperren, §5 Systemgeste Zurück)
**ADR Decision Summary**: CSS `touch-action: none; overscroll-behavior: none` auf `html`, `body` und `#canvas`; das Plattform-Skript ruft `preventDefault()` für `gesturestart`, `gesturechange`, `dblclick` und `touchmove` mit mehr als einem Finger. `user-scalable=no` gilt nicht als Schutz.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Web-Export mit eigener HTML-Shell; Verhalten nur am Gerät belegbar (ADR-0009 Offene Punkte, Plattform-Spike).

**Control Manifest Rules (this layer)**:
- Forbidden: `JavaScriptBridge` in der Karte; Sperren gehören der HTML-Shell und `WebPlattform`.

---

## Acceptance Criteria

- [ ] **AC-35** **GIVEN** den Safari-Tab, **WHEN** gepincht, doppelt getippt, oben nach unten gezogen und vom linken Rand gewischt wird, **THEN** ändert sich der Seitenzoom nicht, die Seite lädt nicht neu, und die Karte meldet nichts.
- [ ] **AC-36** (Advisory) **GIVEN** 30 min Leerlauf mit und ohne Heckwelle, **WHEN** der Akkuverbrauch gemessen wird, **THEN** stehen beide Werte im Beleg `kn-akku.md`; über das 1,5-fache entscheidet der Nutzer über `welle_fps`.

---

## Implementation Notes

- AC-35 am Gerät durch den Nutzer; vorab im Chromium-Web-Build mit Touch-Emulation über das Playwright-Plugin (Seitenzoom per `visualViewport.scale`, kein `beforeunload`, Signal-Spion der Karte leer).
- AC-36 ist Advisory; der Wert von `welle_fps` ändert sich nur auf Entscheidung des Nutzers.

---

## Out of Scope

- Web-Plattform-Epic: die Sperren selbst

---

## Files

- `production/qa/evidence/kn-gesten-sperre-[datum].md`, `production/qa/evidence/kn-akku.md` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: dokumentierter Gerätelauf in `production/qa/evidence/kn-gesten-sperre-[datum].md`; `kn-akku.md` (Advisory).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-007-gesten-erster-finger.md`, `production/epics/karte/story-009-bildrate-und-render-on-demand.md`
- Unlocks: None
