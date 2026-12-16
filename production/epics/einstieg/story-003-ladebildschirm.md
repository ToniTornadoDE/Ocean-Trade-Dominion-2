# Story 003: Ladebildschirm bis zum Ladeergebnis

> **Epic**: Einstieg
> **Status**: Ready
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-16 (angelegt durch producer, S21-A1, `/create-stories einstieg`; holt host/026 AC-5 nach)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 1; Visual/Audio Requirements; AC-1)
**Requirement**: `TR-einstieg-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Beim Öffnen zeigt der Einstieg den Ladebildschirm, bis der Spielstand ein Ergebnis aus Regel 2 meldet: Petrol-Grund mit dem Schriftzug „Linienwerk“, ohne Bewegung und ohne Bedienelement. host/026 AC-5 (Retained Screenshot des Spielstarts) entfiel, weil der Start nichts Sichtbares änderte und `Host.starten` keinen Produktionsaufrufer hatte; nach Story 001 ist er nachholbar.

**ADR Governing Implementation**: ADR-0007 §1 (Darstellungszustand, Lesen über `LesesichtPort`); ADR-0003 §2 (`process_priority`, Darstellung nach der Kern-Scheibe)
**ADR Decision Summary**: Die Darstellung hält nur Darstellungszustand und liest je Bild höchstens einen Snapshot. Der Ladebildschirm liest nichts aus dem Kern; er wartet nur auf das Ladeergebnis, das der Host weiterreicht.
**ADR Version**: 2026-12-11 (ADR-0007, Last Verified); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: `Control` und Theme; Web-Export mit Renderer Compatibility. Screenshot im Chromium-Lauf über das Playwright-Plugin.

---

## Acceptance Criteria

- [ ] **AC-1 Statisch (GDD AC-1).** Meldet ein Fake-Spielstand sein Ergebnis erst nach 2 s, steht beim Start der Ladebildschirm mit „Linienwerk“ ohne Bedienelement, und Screenshots nach 0,5 s und 1,5 s sind pixelgleich.
- [ ] **AC-2 Ende.** Sobald `geladen` kommt, endet der Ladebildschirm im selben oder nächsten Bild; der Platzhalter-Bildschirm aus Story 004 übernimmt. Hinweisbänder dürfen darüber stehen (EO Regel 21), der Ladebildschirm selbst hat keine.
- [ ] **AC-3 Beleg im Web-Build (host/026 AC-5).** Der Web-Export startet in Chromium über die Hauptszene; ein Retained Screenshot `einstieg-ladebildschirm.png` in `production/qa/evidence/` zeigt den Ladebildschirm, und die Konsole meldet keinen Startfehler.

---

## Implementation Notes

- Szene unter `src/anzeige/einstieg/`; der Host hängt sie als Kind an, die Darstellung läuft mit höherer `process_priority` als der Host.
- Farben und Schrift aus dem Theme bzw. den Darstellungsdaten, keine fest verdrahteten Werte (Coding Standards).
- Eine Ladezeit-Vorgabe gibt es nicht (O12 im GDD); die Story misst keine.

---

## Out of Scope

- Verteilung auf die Bildschirme (Story 004)
- Ladezeit-Budget (O12, offen)

---

## Files

- `src/anzeige/einstieg/ladebildschirm.tscn`, `src/anzeige/einstieg/ladebildschirm.gd` (neu)
- `src/host/host.gd` (Einhängen der Einstieg-Szene)
- `production/qa/evidence/einstieg-ladebildschirm.png`, `production/qa/evidence/einstieg-003-evidence.md` (neu)

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- Retained screenshots `production/qa/evidence/einstieg-ladebildschirm.png` (Chromium) und die beiden pixelgleichen Aufnahmen aus AC-1

**Status**: [ ] Not yet created

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-001-hauptszene-startet-fachsysteme.md`
- Unlocks: Story 004
