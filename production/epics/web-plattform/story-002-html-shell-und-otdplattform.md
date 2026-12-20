# Story 002: Eigene HTML-Shell `web/shell.html` mit Gerüst `otdPlattform` in allen Web-Presets

> **Epic**: Web-Plattform
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag, mit Export und Browser-Lauf)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (Umsetzung AC-1 bis AC-3 durch Dev-Bahn H; AC-4 Browser-Lauf durch den Koordinator)

## Context

**GDD**: kein eigenes GDD; abnehmend `design/gdd/reederei-identitaet.md` (Namensfeld über ein HTML-Feld, OQ-1)
**Requirement**: Untraced — die Shell hat keine eigene TR-ID; sie ist Voraussetzung für TR-identitaet-005 und TR-identitaet-009 (siehe EPIC.md)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Web-Presets nutzen heute die Standard-Shell von Godot (`html/custom_html_shell=""` in allen drei Presets von `export_presets.cfg`). Diese Story ersetzt sie durch eine eigene Shell. Sie bringt das Viewport-Meta mit `viewport-fit=cover` mit und ein Inline-Skript `otdPlattform`, das vor dem Start der Engine läuft. Die Story legt nur das Gerüst an: Schutz gegen doppeltes Laden und einen Weg für Callbacks. Die Browser-Teile für die Texteingabe und die Tastaturhöhe folgen in Story 003, der Schriftfaktor in Story 004. ADR-0010 (Offline-Start) nutzt dieselbe Shell später, baut sie aber nicht.

**ADR Governing Implementation**: ADR-0009 §1; ADR-0003 §1 (Export-Presets Spieler, Messbau, Testbau)
**ADR Decision Summary**: Alle Web-Presets nutzen `html/custom_html_shell` mit `web/shell.html`, einer Kopie der Standard-Shell von 4.7.2 mit eigenem Viewport-Meta und dem Inline-Skript `otdPlattform` (IIFE, schützt sich gegen doppeltes Laden). Die Platzhalter der Standard-Shell bleiben erhalten, vor allem `$GODOT_HEAD_INCLUDE` und `$GODOT_CONFIG`. Beim Wechsel der Engine-Version wird die Shell gegen die neue Standard-Shell abgeglichen.
**ADR Version**: 2026-12-14 (ADR-0009); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Die Export-Optionen `html/custom_html_shell`, `html/head_include` und `html/experimental_virtual_keyboard` sind im Editor-Binary 4.7.2 geprüft (ADR-0009 Engine Compatibility). Die Standard-Shell `godot.html` liegt in `web_nothreads_release.zip` der installierten Exportvorlagen unter `.godot-sdk/`. Das Verhalten im Browser ist nicht geprüft; ob `viewport-fit=cover` auf dem iPhone Werte über 0 für `env(safe-area-inset-*)` liefert, prüft P2 und gehört nicht hierher.

**Control Manifest Rules (Foundation)**:
- Required: Export-Preset mit `variant/thread_support=false`, `variant/extensions_support=false`, Renderer Compatibility (ADR-0003 §1).
- Required: Auslieferung nur über HTTPS, auch für jeden Test am iPhone (ADR-0003 §1).
- Required: Browser-, UI- und E2E-Prüfungen laufen über das Plugin `playwright@claude-plugins-official` (ADR-0008 §9).

---

## Acceptance Criteria

- [x] **AC-1 Shell.** `web/shell.html` ist eine Kopie der Standard-Shell `godot.html` aus den Exportvorlagen 4.7.2 (`web_nothreads_release.zip`). Abweichungen gibt es nur an zwei Stellen. Das Viewport-Meta lautet genau `<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no, viewport-fit=cover">`. Dazu kommt das Inline-Skript `otdPlattform`. Alle Platzhalter der Standard-Shell bleiben erhalten, ausdrücklich `$GODOT_HEAD_INCLUDE` und `$GODOT_CONFIG`. Ein Kommentar am Kopf nennt die Quellversion 4.7.2 und den Pflichtabgleich bei jeder Engine-Aktualisierung.
- [x] **AC-2 Gerüst `otdPlattform`.** Das Inline-Skript ist eine IIFE und kehrt sofort zurück, wenn `window.otdPlattform` schon besteht. Es legt `window.otdPlattform` einmal an und läuft vor dem Start der Engine. Es bietet einen Weg, einen Callback aus GDScript anzumelden, über den spätere Teile Rohwerte in CSS-Pixeln melden. Es enthält noch keinen Browser-Teil aus §3 bis §12. Das Skript bleibt unter 10 KB.
- [x] **AC-3 Presets.** Alle drei Web-Presets in `export_presets.cfg` (Spieler, Messbau, Testbau) tragen `html/custom_html_shell="res://web/shell.html"`. `html/experimental_virtual_keyboard=false` bleibt in allen dreien unverändert. Ein Integrationstest liest `export_presets.cfg` und `web/shell.html` und prüft Pfad, Tastatur-Option, Viewport-Meta, beide Platzhalter und den Schutz gegen doppeltes Laden.
- [x] **AC-4 Browser-Lauf.** Der Web-Build (Testbau-Preset) startet im Chromium (Playwright-Plugin, 390×844) mit der neuen Shell wie vorher. Im Browser gilt: Das Viewport-Meta enthält `viewport-fit=cover`, `window.otdPlattform` ist genau einmal angelegt, und die Konsole zeigt keinen neuen Fehler gegenüber dem Lauf mit der Standard-Shell. Screenshot und Konsolenauszug liegen in `production/qa/evidence/`.

---

## Implementation Notes

- Inline statt eigener Datei (ADR-0009 §1): Gesten-Sperre und Zurück-Wächter sollen später greifen, bevor die Engine startet. Ein Skript im `.pck` liefe erst nach dem Start, eine eigene Datei neben dem Export fehlte offline (ADR-0010).
- Nur `html/head_include` ist verworfen (§1): Damit lässt sich das Viewport-Meta der Standard-Shell nicht ersetzen.
- Den Service Worker registriert `index.js` selbst nach dem Start der Engine (ADR-0010), nicht die Shell. Diese Story fügt dafür nichts hinzu.
- Muster für Callbacks aus GDScript: `JavaScriptBridge.create_callback`, in einem Feld gehalten, mit genau einem Parameter vom Typ `Array` (Manifest, Foundation). Der GDScript-Teil dazu entsteht erst in Story 003; hier reicht die Anmeldestelle im Skript.

---

## Out of Scope

- Story 003: Texteingabe und `visualViewport` im Skript sowie der Adapter `WebPlattform`.
- Story 004: Messelement für den Schriftfaktor.
- ADR-0010: Manifest-Link, `apple-touch-icon` und Service Worker (laufen über `$GODOT_HEAD_INCLUDE` und `$GODOT_CONFIG`; ADR-0010 hat noch kein eigenes Epic).
- ADR-0009 §3 bis §8, §10, §12: noch ohne Story.

---

## Files

- `web/shell.html` (neu)
- `export_presets.cfg` (`html/custom_html_shell` in drei Presets)
- `tests/integration/web_plattform/plattform_shell_presets_test.gd` (neu)
- `production/qa/evidence/web-plattform-002-evidence.md` mit Screenshot und Konsolenauszug (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/web_plattform/plattform_shell_presets_test.gd` — muss existieren und grün sein
- Browser-Lauf: Screenshot und Konsolenauszug in `production/qa/evidence/web-plattform-002-evidence.md`

**Status**: [x] Integrationstest grün (10 Fälle); [x] Browser-Lauf AC-4 im Chromium durch den Koordinator (siehe Evidenz-Datei)

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/web-plattform/story-003-webplattform-texteingabe-und-tastaturhoehe.md`, `production/epics/web-plattform/story-004-schriftfaktor.md`

---

## Completion Notes

- Umgesetzt: `web/shell.html` (Kopie von `godot.html` 4.7.2, diff nur Kopfkommentar, Viewport-Meta, Inline-Skript), `export_presets.cfg` (3 Presets), `tests/integration/web_plattform/plattform_shell_presets_test.gd` (10 Fälle, grün).
- Skript `otdPlattform` steht nach `$GODOT_HEAD_INCLUDE` im Kopf, vor `$GODOT_URL` und `engine.startGame`. API: `rueckrufSetzen(funktion)`, `melden(art, werte)` (ruft den Rückruf mit einem Array `[art, werte]`).
- Export Testbau mit der neuen Shell läuft durch; `index.html` enthält das Skript genau einmal.
- AC-4: Die Dev-Bahn hatte kein Playwright-Plugin; den Browser-Lauf hat der Koordinator am 2026-12-20 im Chromium ausgeführt (Evidenz: `production/qa/evidence/web-plattform-002-evidence.md`, Screenshot `web-plattform-002-chromium.png`, Konsolenauszug `web-plattform-002-konsole.txt`). Kein neuer Konsolenfehler gegenüber der Standard-Shell.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED nur wegen widersprüchlicher Angaben zu AC-4 in Evidenz und Story; bereinigt, Konsolenauszug abgelegt. Code ohne Befund (Diff gegen die Standard-Shell 4.7.2: nur Kopfkommentar, Viewport-Meta, Skript). Integrationstest 10/10 grün.
