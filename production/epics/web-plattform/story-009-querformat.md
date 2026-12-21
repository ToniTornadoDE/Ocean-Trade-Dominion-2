# Story 009: `querformat` in der `PlattformLage`

> **Epic**: Web-Plattform
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (einige Stunden: Adapter, Desktop-Variante, Unit-Test, Chromium-Lauf)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Querformat: Vollbild-Hinweis über allem, keine Eingabe, Simulation läuft weiter)
**Requirement**: `TR-oberflaeche-011` (Plattform-Teil: nur der Wert `querformat`; Hinweis und Eingabe-Sperre nimmt das Epic Oberfläche ab)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Lage trägt `querformat` schon (Story 001), die Adapter liefern bisher `false`. Der Wert kommt laut ADR ohne JavaScript aus dem sichtbaren Rechteck des Viewports. Darum ist das eine reine Regel mit Unit-Test plus der Anschluss an `size_changed`.

**ADR Governing Implementation**: ADR-0009 §12 (Querformat), §2; ADR-0008 §3
**ADR Decision Summary**: `querformat = sichtbare_breite > sichtbare_hoehe` aus `get_viewport().get_visible_rect()` in GDScript, neu bei `size_changed`. Kein JavaScript; der Adapter übernimmt den Wert nur in die Lage. Die Oberfläche legt den Vollbild-Hinweis über alles und sperrt die Eingabe. Das Manifest setzt `orientation: portrait` (ADR-0010); iOS beachtet das nicht, der Hinweis ist deshalb Pflicht.
**ADR Version**: 2026-12-14 (ADR-0009); 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `Viewport.size_changed` und `get_visible_rect()` sind Vor-Stichtag-APIs. Ob `size_changed` im Web beim Drehen und beim Ein- und Ausfahren der Safari-Leiste kommt, prüft der Gerätelauf von Story 005 mit (P3).

**Control Manifest Rules (Foundation)**:
- Required: Plattformzugriff nur im Host; die Darstellung liest `querformat` nur über `Host.plattform()`.
- Required: Fakes sind konkrete Unterklassen der Port-Basisklassen und selbst getestet (ADR-0008 §3).

---

## Acceptance Criteria

- [ ] **AC-1 Regel.** Eine reine statische Funktion (etwa `PlattformLage.ist_querformat(groesse: Vector2) -> bool`) liefert `true` genau dann, wenn die Breite größer als die Höhe ist. Unit-Test mit Grenzwerten: 390×844 → `false`, 844×390 → `true`, 500×500 → `false`, 0×0 → `false`.
- [ ] **AC-2 Lage in beiden Adaptern.** `WebPlattform` und die `DesktopPlattform` setzen `querformat` beim Anlegen aus dem sichtbaren Rechteck und bei jedem `size_changed` des Viewports neu; ändert sich der Wert, senden sie genau ein `lage_geaendert`, sonst keins. Die übrigen Felder bleiben unverändert. Headless geprüft mit einer injizierten Größenquelle.
- [ ] **AC-3 Browser.** Im Chromium-Lauf (Playwright-Plugin) ist `querformat` bei 390×844 `false`; nach `setViewportSize` auf 844×390 kommt genau ein `lage_geaendert` mit `true`, und zurück auf 390×844 eines mit `false` (Konsolenauszug, Screenshot beider Größen).

---

## Implementation Notes

- Die Größenquelle injizierbar halten (wie `breite_quelle` in `WebPlattform`), damit der Test ohne Viewport läuft.
- `size_changed` verbindet der Host, der den Viewport kennt; der Adapter bekommt nur die neue Größe.
- Kein Gerätelauf in dieser Story: Die Werte kommen aus Godot selbst, und P3 deckt Story 005 ab.

---

## Out of Scope

- Vollbild-Hinweis und zentrale Eingabe-Sperre: Epic Oberfläche.
- `orientation: portrait` im Manifest: ADR-0010.

---

## Files

- `src/host/plattform_lage.gd` (Regel `ist_querformat`)
- `src/host/web_plattform.gd`, `src/host/desktop_plattform.gd` (Wert in der Lage)
- `src/host/host.gd` (Anschluss an `size_changed`)
- `tests/unit/web_plattform/plattform_querformat_test.gd` (neu)
- `production/qa/evidence/web-plattform-009-evidence.md` (Chromium-Lauf)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Unit: `tests/unit/web_plattform/plattform_querformat_test.gd` — muss existieren und grün sein
- Browser-Lauf (Chromium, Playwright-Plugin): `production/qa/evidence/web-plattform-009-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/web-plattform/story-001-plattform-port-lage-und-host-dienst.md`, `production/epics/web-plattform/story-003-webplattform-texteingabe-und-tastaturhoehe.md`
- Unlocks: Web-Belege der EO-Stories zum Querformat-Hinweis
