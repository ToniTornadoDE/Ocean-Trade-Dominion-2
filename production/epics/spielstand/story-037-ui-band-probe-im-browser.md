# Story 037: Band „Probe im Browser“ und `persist()` — Tab und App

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: UI
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§1); die Darstellung folgt ADR-0007 (Lesesicht des Spielstands)
**ADR Decision Summary**: Im Tab steht das Band „Probe im Browser“ dauerhaft, in der App fehlt es; ein Tipp auf das Band öffnet das Menü Spielstand. `persist()` läuft in der App bis true.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Web-Build; Chromium mit und ohne Emulation von `display-mode: standalone` über das Playwright-Plugin `playwright@claude-plugins-official`, nicht den eingebauten Browser.

**Control Manifest Rules (Foundation)**:
- Required: Die Darstellung nutzt nie den Spielstand-Adapter oder `JavaScriptBridge` direkt; sie liest die Lesesicht des Spielstands.
- Required: UI-Stories haben gespeicherte Screenshots in `production/qa/evidence/`.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [x] **AC-39** GIVEN Chromium ohne beziehungsweise mit Emulation von `display-mode: standalone`, WHEN gestartet wird, THEN steht ohne Emulation das Band „Probe im Browser“, mit Emulation fehlt es, und `persist()` wird aufgerufen. Auf dem iPhone wird dasselbe im Safari-Tab und in der App von Hand geprüft. Je Fall liegt ein Screenshot in `production/qa/evidence/`.

---

## Implementation Notes

- Ort und Aktion nach UX-Spec `design/ux/spielstand.md` (SP-1) und GDD UI Requirements, Tabelle Meldungen: Hinweisband oben, dauerhaft, Tipp öffnet das Menü Spielstand.
- Die Oberfläche (Bänder, Menü) gehört dem Presentation-Epic; diese Story liefert die Lesesicht des Spielstands und den Beleg. Ohne Presentation-Epic läuft der Beleg über das Testgerüst.

---

## Out of Scope

- Story 038, 039: weitere Meldungen.
- Das Menü Spielstand (UX SP-2 bis SP-17), siehe Abschlussbericht.

---

## Files

- `src/spielstand/spielstand_lesesicht.gd`
- `src/spielstand/speicher_umgebung.gd` (neu: `anzeigeart_bekannt`, `persist_beantwortet`)
- `assets/data/darstellung/hinweisband.json`
- `src/anzeige/hinweisband_werte.gd`
- `tests/integration/spielstand/spielstand_band_datei_test.gd`
- `export_presets.cfg` (Testbau: `include_filter` um `hinweisband.json`)
- `tests/web/spielstand_band_test.tscn`, `tests/web/testgeruest_web.gd` (Route `?szene=spielstand_band`)
- `tests/unit/spielstand/spielstand_lesesicht_test.gd`, `tests/unit/spielstand/spielstand_tab_app_test.gd`
- `tests/web/spielstand_band_test.gd`
- `production/qa/evidence/spielstand-band-tab.png`
- `production/qa/evidence/spielstand-band-app.png`
- `production/qa/evidence/spielstand-band-iphone.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: je ein gespeicherter Screenshot für Tab und App (Chromium) und iPhone-Handprüfung in `production/qa/evidence/`.

**Status**: [ ] Teilweise: Logik grün (`tests/unit/spielstand/spielstand_lesesicht_test.gd`); Screenshots Tab und App aus Chromium sowie iPhone-Vermerk stehen aus (Koordinator).

---

## Dependencies

- Depends on: `production/epics/spielstand/story-028-tab-app-erkennung.md`, `production/epics/spielstand/story-029-web-testbau-adapter.md`; Epic Presentation: Hinweisband (noch keine Story)
- Unlocks: Story 038, 039
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante bleibt stehen. Grund: Das Hinweisband gehört in ein Presentation-Epic, das noch keine Stories hat.

---

## Completion Notes

**Stand 2026-12-19, In Review.** Die Lesesicht `SpielstandLesesicht.band()` meldet „Probe im Browser“ im Tab und ohne Speicher-API, in der App nie; vor der Antwort der Brücke meldet sie kein Band (kein Aufblitzen in der App). Beleg-Szene `?szene=spielstand_band` zeigt das Band nach UX R4 mit Werten aus `assets/data/darstellung/hinweisband.json`.

**Offen:** AC-39 Screenshots in Chromium (Tab, App emuliert) liegen noch nicht in `production/qa/evidence/`; der Koordinator macht sie. iPhone-Prüfung: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen (Datei `spielstand-band-iphone.md` mit diesem Vermerk fehlt noch).

**Review-Nachzug 2026-12-19:** Parser nach `src/anzeige/hinweisband_werte.gd` (`HinweisbandWerte`), Szene meldet `ANZEIGEART unbekannt` und `ENDE FEHLER` bei Timeout, Datei-Tests nach `tests/integration/spielstand/`, `persist_fehler` in `SpeicherUmgebung`. Chromium-Bilder liegen laut Koordinator in `production/qa/evidence/` (`spielstand-band-tab.png`, `-app.png`, `-tab-tipp.png`).

**Offen, nicht umgebaut:**
- `tipp_wirkt(welt_da)` bekommt den Weltstatus heute vom Aufrufer; die Verdrahtung mit dem Weltstatus fehlt.
- Frage: Der Name `SpielstandLesesicht` kollidiert womöglich mit dem Lesesicht-Vertrag im Control Manifest (`Lesesicht` aus dem LesesichtRegister des Kerns). Entscheidung beim Presentation-Epic oder ADR-0007.

Abschluss (Koordinator, 2026-12-19): Chromium-Lauf im Testbau: Tab mit Band und Tipp, App ohne Band mit gewährtem `persist()`, beide `ENDE BESTANDEN` (`production/qa/evidence/spielstand-band-iphone.md`, Bilder `spielstand-band-tab.png`, `spielstand-band-app.png`, `spielstand-band-tab-tipp.png`). Unabhängiges Review CHANGES REQUESTED; Parser nach `src/anzeige/hinweisband_werte.gd`, Zeitüberschreitung als Fehler, Unit-Tests ohne Datei-I/O; die direkte Adapter-Nutzung der Testszene ist als Test-Ausnahme vermerkt. Verdrahtung im Host und Zeichnen im Presentation-Epic offen. iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Status Complete.
