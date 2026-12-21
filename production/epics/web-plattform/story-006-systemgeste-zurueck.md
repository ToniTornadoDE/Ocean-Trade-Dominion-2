# Story 006: Systemgeste Zurück über den Verlaufs-Wächter

> **Epic**: Web-Plattform
> **Status**: In Review
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag: Skript-Teil, Adapter, Tests, Chromium-Lauf; dazu der Gerätelauf durch den Nutzer)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (umgesetzt test-first, Commit e06d27e0; Belege `production/qa/evidence/web-plattform-006-evidence.md`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Systemgeste Zurück: Ebene 2 wie „‹ Zurück“, Ebene 1 wie Schließen, in Ruhe nichts); `design/gdd/karte-und-netzdarstellung.md` (Zurück-Wischen gesperrt)
**Requirement**: `TR-oberflaeche-008`; Zurück-Teil von `TR-karte-005` (Plattform-Teil; die Wirkung je Ebene nimmt das Epic Oberfläche ab)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`PlattformPort` trägt das Signal `zurueck_geste` und `FestePlattform.zurueck_einspeisen` schon (Story 001). Aber weder `WebPlattform` noch `WebBruecke` senden es, und in `src/` und `web/` gibt es weder `pushState` noch `popstate`. Diese Story baut den Wächter im Skript und leitet die Geste an den Port weiter. Daran hängen die Web-Belege der EO-Stories (u. a. EO AC-30, AC-47).

**ADR Governing Implementation**: ADR-0009 §5 (Systemgeste Zurück), §1 (Inline-Skript, greift vor dem Start der Engine); ADR-0003; ADR-0008 §3
**ADR Decision Summary**: Nach dem ersten Tipp des Nutzers legt das Skript mit `history.pushState` einen Wächter-Eintrag an. Bei `popstate` legt es sofort einen neuen Wächter an und meldet `zurueck_geste`. Der Wächter entsteht erst nach einer Nutzeraktion, weil Browser Einträge ohne Nutzeraktion beim Zurückgehen überspringen dürfen (P4). In der Home-Screen-App von iOS gibt es keine Zurück-Geste; dort bleibt der Wächter wirkungslos. Die Seite lädt nie neu: kein `location`-Wechsel, kein `reload`.
**ADR Version**: 2026-12-14 (ADR-0009); 2026-12-14 (ADR-0003); 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Ob der Wächter das Zurück-Wischen im Safari-Tab zuverlässig fängt und ob Safari dabei eine Vorschau der vorigen Seite zeigt, ist nicht geprüft (ADR-0009 P4, Risiko „Zurück-Wischen“).

**Control Manifest Rules (Foundation)**:
- Required: Jeder `JavaScriptBridge.create_callback` wird in einem Feld gehalten, und jede Callback-Funktion hat genau einen Parameter vom Typ `Array` (ADR-0002 §3, ADR-0003 §6).
- Required: Plattformzugriff (`JavaScriptBridge`) nur im Host.
- Required: Fakes sind konkrete Unterklassen der Port-Basisklassen und selbst getestet (ADR-0008 §3).

---

## Acceptance Criteria

- [x] **AC-1 Wächter im Skript.** `otdPlattform` legt beim ersten `pointerdown` oder `keydown` des Nutzers genau einen Wächter-Eintrag mit `history.pushState` an, vorher keinen. Bei jedem `popstate` legt es sofort einen neuen Wächter an und meldet die Geste an den gehaltenen Callback; ist noch kein Wächter angelegt, meldet es nichts. Das Skript ruft nie `location.assign`, `location.replace`, `location.reload` oder `history.back`.
- [x] **AC-2 Signal im Adapter.** `WebPlattform` sendet je gemeldeter Geste genau ein `zurueck_geste`. Die `DesktopPlattform` sendet es nie. Headless geprüft mit `FakePlattformBruecke`; der vorhandene Test von `FestePlattform.zurueck_einspeisen` bleibt grün.
- [x] **AC-3 Browser.** Im Chromium-Lauf (Playwright-Plugin) gilt nach einem Tipp aufs Canvas: Zurück im Browser (`page.goBack()` bzw. Alt+Links) sendet genau ein `zurueck_geste` (Konsolenauszug), die URL bleibt gleich, die Seite lädt nicht neu (gleicher Zähler im Spiel vor und nach), und ein zweites Zurück sendet wieder genau eines. Vor dem ersten Tipp bleibt Zurück ohne Signal.
- [ ] **AC-4 Gerät.** Am iPhone im Safari-Tab fängt der Wächter das Zurück-Wischen vom linken Rand in 10 von 10 Versuchen, ohne die Seite zu verlassen (P4); in der Home-Screen-App gibt es keine Geste und keinen Fehler. Diesen Lauf macht der Nutzer; ist er nicht gemessen, steht das in der Evidence als „nicht gemessen“ und gilt nicht als erfüllt.

---

## Implementation Notes

- Inline in `otdPlattform`, damit der Wächter auch während des Ladens von `index.wasm` greift (ADR-0009 §1). Die Meldung geht über den Weg aus Story 003 (`[art, wert, feld]` als JSON-Text); vor dem Anmelden des Callbacks gemeldete Gesten verwirft das Skript (vor dem Start gibt es keine Ebene, die reagieren könnte).
- Den Zustand von `history.state` als Marke nutzen (etwa `{otd: 'waechter'}`), damit das Skript nur einen Wächter je Tipp-Folge anlegt.
- Die Wirkung je Ebene (Ebene 2 wie „‹ Zurück“, Ebene 1 wie Schließen, in Ruhe nichts) baut die Oberfläche; hier nur das Signal.

---

## Out of Scope

- Gesten-Sperre für Zoom und Pull-to-Refresh (ADR-0009 §3): noch ohne Story.
- Auswertung der Geste in der Oberfläche: Epic Oberfläche.

---

## Files

- `web/shell.html` (Wächter in `otdPlattform`)
- `src/host/web_plattform.gd` (Meldung `zurueck`, Signal)
- `tests/integration/web_plattform/plattform_web_zurueck_test.gd` (neu, mit Fake der Brücke)
- `tests/unit/web_plattform/plattform_desktop_test.gd` (Desktop sendet `zurueck_geste` nie)
- `tests/integration/web_plattform/plattform_shell_presets_test.gd` (Prüfung des Skript-Teils: `pushState`, `popstate`, kein `reload`)
- `production/qa/evidence/web-plattform-006-evidence.md` (Chromium-Lauf, Gerätelauf)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/web_plattform/plattform_web_zurueck_test.gd` — muss existieren und grün sein
- Browser-Lauf (Chromium, Playwright-Plugin) und Gerätelauf iPhone: `production/qa/evidence/web-plattform-006-evidence.md`

**Status**: [x] Tests grün (`plattform_web_zurueck_test.gd`); Chromium-Lauf in der Evidence; Gerätelauf nicht gemessen

---

## Dependencies

- Depends on: `production/epics/web-plattform/story-002-html-shell-und-otdplattform.md`, `production/epics/web-plattform/story-003-webplattform-texteingabe-und-tastaturhoehe.md`
- Unlocks: Web-Belege der EO-Stories zur Zurück-Geste (EO AC-30, AC-47)

---

## Completion Notes (2026-12-21)

- Wächter mit `history.state` `{otd: "waechter"}`, angelegt beim ersten `pointerdown` oder `keydown` (Capture-Phase), danach werden beide Listener entfernt.
- Meldung `zurueck` ohne Feldbezug; vor dem Anmelden des Rückrufs verwirft `melden` sie.
- Offen bzw. Abweichung: AC-4: Gerätelauf iPhone (P4) nicht gemessen, darum offen. In AC-3 ist Alt+Links im headless Chromium ohne Wirkung; belegt mit `page.goBack()`.
- Tests: `tests/unit/web_plattform` 62 und `tests/integration/web_plattform` 78 Fälle grün bis auf `plattform_host_dienst_test.gd::test_scan_keine_datei_unter_anzeige_nennt_javascriptbridge`; der Scan findet das Wort `JavaScriptBridge` in Kommentaren von `src/anzeige/oberflaeche/oberflaeche.gd` und `oberflaeche_masse.gd` (EO-Session, nicht Teil dieser Story).
