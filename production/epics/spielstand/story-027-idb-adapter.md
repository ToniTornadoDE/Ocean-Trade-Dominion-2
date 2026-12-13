# Story 027: `IdbAdapter` — GDScript-Übersetzung zur Brücke

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-001`, `TR-spielstand-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§1, §3, §5)
**ADR Decision Summary**: `IdbAdapter` übersetzt die Aufrufe von `SpeicherAdapter` in Aufrufe an das Brücken-Skript und die Antworten zurück. Er hält die Callbacks aus `JavaScriptBridge.create_callback` als Mitgliedsvariablen; er enthält keine Logik außer Übersetzung.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `JavaScriptBridge.create_callback`, `js_buffer_to_packed_byte_array`; der Weg für Puffer folgt dem Ergebnis aus Story 023.

**Control Manifest Rules (Foundation)**:
- Required: Jeder `create_callback` wird als Mitgliedsvariable gehalten, jede Callback-Funktion hat genau einen Parameter `args: Array`.
- Required: Der Host wählt den Adapter über `OS.has_feature("web")`; `IdbAdapter` enthält nur Übersetzung.
- Forbidden: Kein anderes Modul ruft `JavaScriptBridge` für den Spielstand.

---

## Acceptance Criteria

*Quelle: ADR-0002 §1, §3, §5 (Implementation Guidelines); die Verhaltensprüfung im Browser folgt in Story 029.*

- [ ] `IdbAdapter` implementiert alle Funktionen von `SpeicherAdapter`; Signale wie bei `FakeAdapter` (`fertig` mit Auftrags-ID, Ergebnis, Daten).
- [ ] Alle Callbacks liegen in Mitgliedsvariablen und haben genau einen `Array`-Parameter; ein Test prüft das über die Quelle.
- [ ] int64-Werte gehen nur als Puffer (oder Base64 nach Story 023) über die Brücke; ein Test mit 2^62+1 kommt bitgleich zurück.

---

## Implementation Notes

- Die Wahl des Adapters ist Aufgabe des Hosts (Epic host); diese Story liefert nur die Klasse.
- Die Bytes zwischen GDScript und JS laufen über die Funktion, die beide Wege kapselt.
- `oeffnen` (ADR-0002 Key Interfaces, Nachtrag 2026-12-13, V8): `@abstract func oeffnen(auftrag_id: int) -> void`; Ergebnis über `fertig(auftrag_id, ergebnis, daten)` mit leerem `daten`, Werte `&"ok"` oder `&"gescheitert"`. Die Brückenantwort `keine_datenbank` wird auf `&"gescheitert"` abgebildet; danach scheitert jeder Auftrag ohne Transaktion. Diese Story stellt auch `FakeAdapter.oeffnen()` (heute synchron, Rückgabe `bool`) und die Tests unter `tests/`, die es nutzen, auf die neue Signatur um; der Fake meldet `fertig` im selben Aufruf.
- Base64 gilt in beiden Richtungen der Brücke (ADR-0002 §5, Nachtrag 2026-12-13); ein leerer Antworttext gilt ohne Dekodieren als leerer `PackedByteArray`.

---

## Out of Scope

- Story 029: Prüfungen aus AC-38.
- Story 028: Tab/App-Erkennung.

---

## Files

- `src/spielstand/adapter/idb_adapter.gd`
- `tests/web/idb_adapter_smoke.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: Chromium-Lauf über das Playwright-Plugin im Preset `testbau`, Protokoll in `production/qa/evidence/spielstand-idb-adapter.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-026-bruecke-schreiben-lesen.md`, `production/epics/spielstand/story-004-fake-adapter-kern.md`
- Unlocks: Story 028, 029
