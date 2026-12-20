# Story 004: Schriftfaktor `schrift_faktor_pm` und `schrift_system_lesbar`

> **Epic**: Web-Plattform
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (wenige Stunden)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt durch technical-director nach dem Format von `/create-stories`)

## Context

**GDD**: `design/gdd/einstieg.md` (Schrift bis 200 %); `design/gdd/entscheidungs-oberflaeche.md` (EO Regel 25, Feld „Textgröße“)
**Requirement**: `TR-einstieg-010` (nur der Rohwert vom Host; abgenommen im Epic Einstieg bzw. in der Oberfläche)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

ADR-0009 §11 weist dem Adapter nur den Rohwert zu. Das Skript misst mit einem Element mit `font: -apple-system-body` die iOS-Textgröße, der Adapter liefert `schrift_faktor_pm` geklammert auf 1000 bis 2000 ‰ und `schrift_system_lesbar`. Ob die Systemgröße lesbar ist, ist eine feste Aussage je Plattform aus dem Gerätelauf P8, keine Laufzeiterkennung. P8 ist nicht gelaufen. Darum ist `schrift_system_lesbar` überall falsch und der Faktor überall 1000. Die Story ist trotzdem baubar, weil die ADR genau dieses Verhalten bis zum Nachtrag festlegt.

**ADR Governing Implementation**: ADR-0009 §11, §2 (Feld `schrift_faktor_pm`, `schrift_system_lesbar`)
**ADR Decision Summary**: `schrift_faktor_pm = clamp(round(groesse_px / 17 × 1000), 1000, 2000)`; 17 px ist die iOS-Grundgröße „Body“. `schrift_system_lesbar = true` nur auf iOS, nur wenn `CSS.supports('font', '-apple-system-body')` gilt, und erst nachdem P8 den Messweg bestätigt hat (Nachtrag). Ist der Wert falsch, liefert der Adapter `schrift_faktor_pm = 1000`. Abrunden auf eine Stufe, die Grenze 200 % und das Feld „Textgröße“ gehören der Darstellung, nicht dem Adapter.
**ADR Version**: 2026-12-14 (ADR-0009)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Ob sich die berechnete Größe von `-apple-system-body` in Safari mit der iOS-Textgröße ändert, ist nicht geprüft (ADR-0009 P8). Kein Godot-API mit Wissensrisiko; die Formel ist reine Ganzzahl-Logik.

**Control Manifest Rules (Foundation)**:
- Required: Plattformzugriff (`JavaScriptBridge`) nur im Host (Global Rules).
- Required: Jeder `JavaScriptBridge.create_callback` wird in einem Feld gehalten und hat genau einen Parameter vom Typ `Array`.

---

## Acceptance Criteria

- [ ] **AC-1 Formel.** Eine reine Funktion rechnet aus der gemessenen Größe in CSS-Pixeln `schrift_faktor_pm = clamp(round(groesse_px / 17 × 1000), 1000, 2000)`. Der Unit-Test belegt die Grenzen: 17 px ergibt 1000, 34 px ergibt 2000, 8 px ergibt 1000, 40 px ergibt 2000, 20,4 px ergibt 1200. Nicht endliche oder nicht positive Messwerte ergeben 1000.
- [ ] **AC-2 Lesbarkeit.** Solange P8 nicht per Nachtrag bestätigt ist, liefert `WebPlattform` auf jeder Plattform `schrift_system_lesbar = false` und `schrift_faktor_pm = 1000`, unabhängig vom Messwert. Der Schalter für die Bestätigung von P8 ist eine benannte Konstante mit Verweis auf ADR-0009 §11 und P8. Ist er gesetzt, gilt `schrift_system_lesbar = true` nur auf iOS und nur bei `CSS.supports('font', '-apple-system-body')`, und nur dann liefert der Adapter den Wert der Formel. Die iOS-Erkennung nimmt der Adapter aus der bestehenden Quelle `HostIos.erkennen` (einstieg/008), weil `PlattformLage.ist_ios` bis zu einer Story für ADR-0009 §6 den neutralen Wert `false` trägt; im Test ist die Quelle injiziert. Ein Test belegt beide Zweige mit einem Fake der Brücke.
- [ ] **AC-3 Messung im Skript.** Das Skript `otdPlattform` in `web/shell.html` legt ein unsichtbares Messelement mit `font: -apple-system-body` an und meldet dessen berechnete Schriftgröße in CSS-Pixeln sowie das Ergebnis von `CSS.supports('font', '-apple-system-body')` über den Callback. Die Desktop-Variante und `FestePlattform` sind davon unberührt (1000 ‰, falsch, bzw. der vorgegebene Wert). Nachweis: Der Integrationstest `tests/integration/web_plattform/plattform_shell_presets_test.gd` (Story 002) prüft zusätzlich, dass `web/shell.html` das Messelement mit `-apple-system-body` und den Aufruf von `CSS.supports` enthält; der Browser-Lauf aus Story 003 hält die gemeldete Größe als Konsolenzeile fest.

---

## Implementation Notes

- Die Darstellung bildet den wirksamen Faktor aus Feld „Textgröße“, `schrift_system_lesbar` und `schrift_faktor_pm` (ADR-0009 §11, wie ADR-0007 Abschnitt 8). Das gehört nicht in den Adapter.
- Außerhalb von iOS ist der Faktor 1000 ‰ und `schrift_system_lesbar = false`; dort zeigt die Oberfläche das Feld „Textgröße“.
- Rundung: kaufmännisch auf ganze Promille, in Ganzzahl-Arithmetik oder mit `roundi`; der Test legt das Ergebnis an den Grenzwerten fest.

---

## Out of Scope

- Feld „Textgröße“ im Sheet „Darstellung“, Stufen 100 bis 200 % (`textgroesse_stufen`), Ablage unter `textgroesse` im Geräte-Speicher (§8) und Anwendung im Theme: Darstellung bzw. Oberfläche, noch ohne Story.
- Gerätelauf P8 und der Nachtrag zu ADR-0009, der `schrift_system_lesbar` auf iOS freigibt.

---

## Files

- `src/host/web_plattform.gd` (Schriftfaktor in der Lage)
- `web/shell.html` (Messelement in `otdPlattform`)
- `tests/unit/web_plattform/plattform_schriftfaktor_test.gd` (neu)
- `tests/integration/web_plattform/plattform_shell_presets_test.gd` (Textprüfung des Messelements)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/web_plattform/plattform_schriftfaktor_test.gd` — muss existieren und grün sein
- Textprüfung der Shell (AC-3): Erweiterung von `tests/integration/web_plattform/plattform_shell_presets_test.gd`; Konsolenzeile mit der gemessenen Größe in `production/qa/evidence/web-plattform-003-evidence.md` oder einer eigenen Evidence-Datei

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/web-plattform/story-002-html-shell-und-otdplattform.md`, `production/epics/web-plattform/story-003-webplattform-texteingabe-und-tastaturhoehe.md`
- Unlocks: None
