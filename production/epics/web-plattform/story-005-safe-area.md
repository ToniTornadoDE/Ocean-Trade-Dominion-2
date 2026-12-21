# Story 005: Safe Area in der `PlattformLage`

> **Epic**: Web-Plattform
> **Status**: In Review
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag: Skript-Teil, Adapter, Tests, Chromium-Lauf; dazu der Gerätelauf durch den Nutzer)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (umgesetzt test-first, Commit e06d27e0; Belege `production/qa/evidence/web-plattform-005-evidence.md`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Safe Area, `leiste_gesamt`, `daumen_oben`); `design/gdd/karte-und-netzdarstellung.md` (`massstab_ue`, Platzwahl)
**Requirement**: `TR-oberflaeche-007`, `TR-karte-009` (Plattform-Teil; abgenommen in den Epics Oberfläche bzw. Karte)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Lage trägt die Felder `safe_o`, `safe_u`, `safe_l` und `safe_r` schon (Story 001), der Adapter `WebPlattform` liefert für sie bisher die neutralen Desktop-Werte 0. Diese Story liest die echten Werte aus `env(safe-area-inset-*)` und meldet jede Änderung über `lage_geaendert`. Die Shell setzt `viewport-fit=cover` schon (Story 002); ohne das blieben die Werte 0. Was Karte und Oberfläche aus den Werten machen, gehört deren Epics.

**ADR Governing Implementation**: ADR-0009 §4 (Safe Area), §2 (Weg der Werte, Umrechnung); ADR-0003 (Host als einziger Ort für `JavaScriptBridge`); ADR-0008 §3
**ADR Decision Summary**: Ein unsichtbares Messelement mit `padding: env(safe-area-inset-top) env(safe-area-inset-right) env(safe-area-inset-bottom) env(safe-area-inset-left)`; das Skript liest `getComputedStyle` bei `resize`, `orientationchange` und `visualViewport.resize`. `WebPlattform` rechnet CSS-px mit `godot = css × sichtbare_breite_godot / fenster_breite_css` um. Jede Änderung löst `lage_geaendert` aus. `DisplayServer.get_display_safe_area()` ist nur Kandidat für den Gerätelauf; bis dahin ist CSS der Weg.
**ADR Version**: 2026-12-14 (ADR-0009); 2026-12-14 (ADR-0003); 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `JavaScriptBridge` gibt es nur im Web-Export. Ob `DisplayServer.get_display_safe_area()` im Web echte Werte liefert, ist nicht geprüft (ADR-0009 P2). Die Umrechnung ist bei `canvas_resize_policy=2` am Gerät nicht bestätigt (P2).

**Control Manifest Rules (Foundation)**:
- Required: Jeder `JavaScriptBridge.create_callback` wird in einem Feld gehalten, und jede Callback-Funktion hat genau einen Parameter vom Typ `Array` (ADR-0002 §3, ADR-0003 §6).
- Required: Plattformzugriff (`JavaScriptBridge`) nur im Host.
- Required: Fakes sind konkrete Unterklassen der Port-Basisklassen und selbst getestet (ADR-0008 §3).

---

## Acceptance Criteria

- [x] **AC-1 Messen im Skript.** `otdPlattform` in `web/shell.html` legt ein unsichtbares Messelement mit dem `padding` aus `env(safe-area-inset-*)` an und meldet die vier Werte in CSS-Pixeln an den gehaltenen Callback: einmal beim Start und danach bei `resize`, `orientationchange` und `visualViewport.resize`, aber nur bei geändertem Wert. Es gibt kein Abfragen je Bild.
- [x] **AC-2 Lage im Adapter.** `WebPlattform` rechnet die vier Werte mit `godot_aus_css` in Godot-Einheiten um, setzt negative Werte auf 0, baut eine neue `PlattformLage` mit `safe_o`, `safe_u`, `safe_l` und `safe_r` und sendet `lage_geaendert` genau einmal je geänderter Meldung, bei gleichem Wert nicht. Die übrigen Felder der Lage bleiben unverändert. Headless geprüft mit `FakePlattformBruecke`.
- [ ] **AC-3 Browser und Gerät.** Im Chromium-Lauf (Playwright-Plugin, 390×844) kommt die Meldung beim Start an und liefert vier Werte ≥ 0 (in Chromium am Desktop 0). Am iPhone (Safari-Tab und Home-Screen-App, über HTTPS) zeigt eine Anzeige der vier Werte `safe_o` und `safe_u` über 0 im Hochformat, und nach dem Drehen ändern sich die Werte (P2, P3). Diesen Lauf macht der Nutzer; ist er nicht gemessen, steht das in der Evidence als „nicht gemessen“ und gilt nicht als erfüllt.

---

## Implementation Notes

- Meldung über den Weg aus Story 003: Das Skript meldet `[art, wert, feld]` als JSON-Text, `WebBruecke.meldung_lesen` parst ihn, `WebPlattform._auf_meldung` verteilt nach `art`. Eine neue `art` (etwa `&"safe"`) mit einem Wert aus vier Zahlen genügt.
- Umrechnung: `WebPlattform.godot_aus_css` gibt es schon (Story 003); die sichtbare Breite kommt aus der Canvas-Breite.
- Die Gerätewerte von `DisplayServer.get_display_safe_area()` nur in der Anzeige des Gerätelaufs mitschreiben, nicht im Adapter verwenden (Wechsel erst per Nachtrag zu ADR-0009).

---

## Out of Scope

- Karte und Oberfläche rechnen mit den Werten (`massstab_ue`, `leiste_gesamt`, `daumen_oben`): deren Epics.
- Story 009: Querformat.

---

## Files

- `web/shell.html` (Messelement und Meldung in `otdPlattform`)
- `src/host/web_plattform.gd` (Meldung `safe`, Lage)
- `tests/integration/web_plattform/plattform_web_safe_area_test.gd` (neu, mit Fake der Brücke)
- `tests/integration/web_plattform/plattform_shell_presets_test.gd` (Prüfung des Skript-Teils)
- `production/qa/evidence/web-plattform-005-evidence.md` (Chromium-Lauf, Gerätelauf)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/web_plattform/plattform_web_safe_area_test.gd` — muss existieren und grün sein
- Browser-Lauf (Chromium, Playwright-Plugin) und Gerätelauf iPhone: `production/qa/evidence/web-plattform-005-evidence.md`

**Status**: [x] Tests grün (`plattform_web_safe_area_test.gd`); Chromium-Lauf in der Evidence; Gerätelauf nicht gemessen

---

## Dependencies

- Depends on: `production/epics/web-plattform/story-002-html-shell-und-otdplattform.md`, `production/epics/web-plattform/story-003-webplattform-texteingabe-und-tastaturhoehe.md`
- Unlocks: Web-Belege der Oberfläche und der Karte, die `safe_o` und `safe_u` brauchen

---

## Completion Notes (2026-12-21)

- Meldung `safe` mit `{"o","r","u","l"}` in CSS-Pixeln; `WebPlattform._safe_melden` rechnet mit `godot_aus_css` um, ungültige Werte ergeben 0.
- Das Messelement bleibt im DOM (einmal angelegt), damit `getComputedStyle` bei jedem Ereignis billig ist.
- Offen bzw. Abweichung: AC-3: Chromium-Teil erfüllt (Startmeldung, keine Meldung ohne Änderung); Gerätelauf iPhone (P2, P3) nicht gemessen, darum offen.
- Tests: `tests/unit/web_plattform` 62 und `tests/integration/web_plattform` 78 Fälle grün bis auf `plattform_host_dienst_test.gd::test_scan_keine_datei_unter_anzeige_nennt_javascriptbridge`; der Scan findet das Wort `JavaScriptBridge` in Kommentaren von `src/anzeige/oberflaeche/oberflaeche.gd` und `oberflaeche_masse.gd` (EO-Session, nicht Teil dieser Story).
