# Story 007: Systemwert der reduzierten Bewegung

> **Epic**: Web-Plattform
> **Status**: In Review
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (einige Stunden: Skript-Teil, Adapter, Tests, Chromium-Lauf; dazu der Gerätelauf durch den Nutzer)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (umgesetzt test-first, Commit e06d27e0; Belege `production/qa/evidence/web-plattform-007-evidence.md`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regeln 8 und 24, Feld „Bewegung reduzieren“, Vorgabe „System“); `design/gdd/karte-und-netzdarstellung.md`; `design/gdd/zeitraffer-rueckkehr-logbuch.md` (ZR OQ-5)
**Requirement**: `TR-zeitraffer-011`, Systemteil von `TR-karte-011` (Plattform-Teil: nur `reduzierte_bewegung_system`; den wirksamen Wert bildet die Darstellung)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Lage trägt `reduzierte_bewegung_system` schon (Story 001), `WebPlattform` liefert bisher `false`. Diese Story liest `prefers-reduced-motion` und meldet Änderungen live. Den wirksamen Wert aus Feld (System / An / Aus) und Systemwert bildet die Darstellung nach EO Regel 24 und ADR-0007 Abschnitt 8.

**ADR Governing Implementation**: ADR-0009 §7 (reduzierte Bewegung), §2; ADR-0007 Abschnitt 8 (wirksamer Wert, nur Abnehmer); ADR-0008 §3
**ADR Decision Summary**: Das Skript liest `matchMedia('(prefers-reduced-motion: reduce)')` und meldet Änderungen live über den `change`-Listener. `DisplayServer.accessibility_should_reduce_animation()` ist nur Kandidat für den Gerätelauf. Karte und Zeitraffer lesen nur den wirksamen Wert, den die Darstellung bildet.
**ADR Version**: 2026-12-14 (ADR-0009); 2026-12-11 (ADR-0007); 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `DisplayServer.accessibility_should_reduce_animation()` (4.5+) existiert im installierten Editor; was es im Web liefert, ist nicht geprüft (ADR-0009 P5). Ob iOS-Safari Änderungen live meldet, ebenfalls nicht (P5).

**Control Manifest Rules (Foundation)**:
- Required: Jeder `JavaScriptBridge.create_callback` wird in einem Feld gehalten, und jede Callback-Funktion hat genau einen Parameter vom Typ `Array` (ADR-0002 §3, ADR-0003 §6).
- Required: Plattformzugriff (`JavaScriptBridge`) nur im Host.
- Required: Fakes sind konkrete Unterklassen der Port-Basisklassen und selbst getestet (ADR-0008 §3).

---

## Acceptance Criteria

- [x] **AC-1 Skript und Adapter.** `otdPlattform` meldet den Wert von `matchMedia('(prefers-reduced-motion: reduce)').matches` beim Start und bei jedem `change` an den gehaltenen Callback. `WebPlattform` übernimmt ihn in `reduzierte_bewegung_system` und sendet `lage_geaendert` genau einmal je geändertem Wert, bei gleichem Wert nicht; die übrigen Felder bleiben unverändert. Fehlt `matchMedia`, bleibt der Wert `false`. Headless geprüft mit `FakePlattformBruecke`.
- [x] **AC-2 Browser.** Im Chromium-Lauf (Playwright-Plugin) mit `emulateMedia({reducedMotion: 'reduce'})` vor dem Start ist der Wert `true`; ein Umschalten auf `'no-preference'` während des Laufs sendet genau ein `lage_geaendert` mit `false` (Konsolenauszug).
- [ ] **AC-3 Gerät.** Am iPhone schaltet „Bewegung reduzieren“ in den Einstellungen bei laufendem Spiel den angezeigten Wert ohne Neuladen um (P5); die Anzeige schreibt zum Vergleich `DisplayServer.accessibility_should_reduce_animation()` mit. Diesen Lauf macht der Nutzer; ist er nicht gemessen, steht das in der Evidence als „nicht gemessen“ und gilt nicht als erfüllt.

---

## Implementation Notes

- Meldung über den Weg aus Story 003; neue `art`, etwa `&"bewegung"`, mit einem bool.
- Den Godot-Kandidaten nicht im Adapter verwenden; ein Wechsel braucht einen Nachtrag zu ADR-0009.

---

## Out of Scope

- Feld „Bewegung reduzieren“, wirksamer Wert, Heckwelle und Übergänge: Epics Oberfläche, Karte, Zeitraffer.
- Story 008: Speichern der Feldwahl im Geräte-Speicher.

---

## Files

- `web/shell.html` (`matchMedia` in `otdPlattform`)
- `src/host/web_plattform.gd` (Meldung `bewegung`, Lage)
- `tests/integration/web_plattform/plattform_web_bewegung_test.gd` (neu, mit Fake der Brücke)
- `production/qa/evidence/web-plattform-007-evidence.md` (Chromium-Lauf, Gerätelauf)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/web_plattform/plattform_web_bewegung_test.gd` — muss existieren und grün sein
- Browser-Lauf (Chromium, Playwright-Plugin) und Gerätelauf iPhone: `production/qa/evidence/web-plattform-007-evidence.md`

**Status**: [x] Tests grün (`plattform_web_bewegung_test.gd`); Chromium-Lauf in der Evidence; Gerätelauf nicht gemessen

---

## Dependencies

- Depends on: `production/epics/web-plattform/story-002-html-shell-und-otdplattform.md`, `production/epics/web-plattform/story-003-webplattform-texteingabe-und-tastaturhoehe.md`
- Unlocks: Web-Belege der EO-Stories zu „Bewegung reduzieren“ (EO Regel 24)

---

## Completion Notes (2026-12-21)

- Meldung `bewegung` (bool) beim Anmelden des Rückrufs und bei jedem `change`; ein Wert ohne bool wird verworfen.
- Offen bzw. Abweichung: AC-3: Gerätelauf iPhone (P5) nicht gemessen, darum offen.
- Tests: `tests/unit/web_plattform` 62 und `tests/integration/web_plattform` 78 Fälle grün bis auf `plattform_host_dienst_test.gd::test_scan_keine_datei_unter_anzeige_nennt_javascriptbridge`; der Scan findet das Wort `JavaScriptBridge` in Kommentaren von `src/anzeige/oberflaeche/oberflaeche.gd` und `oberflaeche_masse.gd` (EO-Session, nicht Teil dieser Story).
