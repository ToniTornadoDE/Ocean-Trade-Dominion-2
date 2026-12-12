# Story 028: Tab/App-Erkennung, `persist()` und `storage.estimate`

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§1, Regel 18 des GDD)
**ADR Decision Summary**: Die Anzeigeart wird über `display-mode: standalone` erkannt; in der App läuft `persist()` bis es true liefert; im Tab zeigt das Band „Probe im Browser“. `navigator.storage.estimate` liefert den Speicherbedarf.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zugriff nur über das Brücken-Skript und den Adapter; Antworten kommen als einfache Werte, nie als int64 über die Brücke.

**Control Manifest Rules (Foundation)**:
- Required: Plattformzugriff (`JavaScriptBridge`) nur im Host und im Spielstand-Adapter.
- Forbidden: Kein anderes Modul ruft `JavaScriptBridge` für den Spielstand.

---

## Acceptance Criteria

*Quelle: GDD Regel 18 und TR-spielstand-014; die sichtbaren Fälle prüft Story 037 (AC-39), den Speicherbedarf Story 042 (AC-43).*

- [ ] Beim Start prüft der Spielstand über den Adapter, ob das Spiel als Home-Screen-App läuft (`display-mode: standalone`); im Fake gibt ein Schalter den Wert vor (GDD Regel 18, AC-39).
- [ ] In der App fragt der Spielstand bei jedem Start `persist()` an, bis die Antwort true ist; im Safari-Tab bleibt das Band „Probe im Browser“ dauerhaft (GDD Regel 18; Anzeige in Story 037).
- [ ] Der Adapter stellt `navigator.storage.estimate` für den Speicherbedarf bereit (TR-spielstand-014); fehlt die Browser-Speicher-API, gilt das Spiel als Tab und das Band bleibt (GDD Dependencies, Zeile Host: Browser-Speicher-API).

---

## Implementation Notes

- Quelle der Regel ist GDD Detailed Design, Regel 18; diese Story fügt keine Regel hinzu.

---

## Out of Scope

- Story 037: Band „Probe im Browser“.
- Story 042: Messung des Zuwachses.

---

## Files

- `src/spielstand/adapter/speicher_adapter.gd`
- `src/spielstand/adapter/idb_adapter.gd`
- `src/spielstand/adapter/fake_adapter.gd`
- `src/spielstand/adapter/idb_bruecke.js`
- `tests/unit/spielstand/spielstand_tab_app_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/spielstand/spielstand_tab_app_test.gd` — must exist and pass (gegen `FakeAdapter`; die Brückenseite deckt Story 037)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-027-idb-adapter.md`
- Unlocks: Story 037, 042
