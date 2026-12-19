# Story 028: Tab/App-Erkennung, `persist()` und `storage.estimate`

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19 (Chromium-Lauf der Brücke, Abschluss); 2026-12-13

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

- [x] Beim Start prüft der Spielstand über den Adapter, ob das Spiel als Home-Screen-App läuft (`display-mode: standalone`); im Fake gibt ein Schalter den Wert vor (GDD Regel 18, AC-39).
- [x] In der App fragt der Spielstand bei jedem Start `persist()` an, bis die Antwort true ist; im Safari-Tab bleibt das Band „Probe im Browser“ dauerhaft (GDD Regel 18; Anzeige in Story 037).
- [x] Der Adapter stellt `navigator.storage.estimate` für den Speicherbedarf bereit (TR-spielstand-014); fehlt die Browser-Speicher-API, gilt das Spiel als Tab und das Band bleibt (GDD Dependencies, Zeile Host: Browser-Speicher-API).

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
- `src/spielstand/speicher_umgebung.gd` (neu, Ablauf beim Start; nicht in der ursprünglichen Liste)
- Angepasst: `tests/unit/spielstand/spielstand_fake_adapter_test.gd` (Funktionszahl 5 auf 8), `tests/unit/spielstand/spielstand_idb_adapter_test.gd` (Namensliste), `tests/unit/spielstand/spielstand_bruecke_smoke_test.gd` (Ausnahme für `const OK_OHNE_TX` in der Zeilenprüfung)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/spielstand/spielstand_tab_app_test.gd` — must exist and pass (gegen `FakeAdapter`; die Brückenseite deckt Story 037)

**Status**: [x] `tests/unit/spielstand/spielstand_tab_app_test.gd` besteht (10 Tests); Suite 980 Tests, 0 Fehler

---

## Dependencies

- Depends on: `production/epics/spielstand/story-027-idb-adapter.md`
- Unlocks: Story 037, 042

---

## Completion Notes

**Stand**: 2026-12-13, Suite `tools/ci/run-tests.sh` Exit 0 (980 Tests). Verdict story-done: COMPLETE WITH NOTES, Status bleibt In Progress (Regel des Briefs: Complete nur bei COMPLETE).
**Criteria**: 3/3 durch Tests belegt (headless, FakeAdapter)
- AC 1: `test_standalone_schalter_gibt_die_anzeigeart_vor`, `test_ohne_standalone_ist_es_ein_tab_und_das_band_bleibt`.
- AC 2: `test_in_der_app_wird_persist_angefragt_und_true_wird_gemerkt`, `test_in_der_app_bleibt_bei_persist_false_die_anfrage_fuer_den_naechsten_start`, `test_im_tab_wird_persist_nicht_angefragt_und_das_band_bleibt`.
- AC 3: `test_estimate_liefert_quota_und_belegt`, `test_fehlt_die_speicher_api_gilt_das_spiel_als_tab_und_das_band_bleibt`.
**Aus Review 027 übernommen**: Brücken-Antworten ohne Array oder mit weniger als 3 Feldern (oder ohne numerische ID) werden mit `push_error` verworfen (`IdbAdapter._auf_antwort`, reine Prüfung `IdbAdapter.antwort_aus_feldern`); Tests `test_antwort_mit_drei_feldern_wird_gelesen`, `test_antwort_mit_weniger_als_drei_feldern_wird_verworfen` (die Fehlerzeile selbst ist headless nicht prüfbar, weil `JavaScriptObject` fehlt).
**Nicht umgesetzt**: Wer im Wiederholungsweg (ADR-0002 §17) `schliessen` ruft, gehört nicht in 028 (Tab/App) und ist eine Entscheidung für story-029/030 (Lade-Pipeline). Empfehlung: Lade-Pipeline ruft es, dafür bekommt `SpeicherAdapter` ein synchrones `schliessen()`; die Brücke hat es schon.
**Eigene Entscheidungen**:
- Schnittstelle: drei neue abstrakte Aufträge `anzeigeart_abfragen`, `persist_anfragen`, `speicher_schaetzen` über das bestehende Signal `fertig`. Antwort: 1 Byte (1/0) beziehungsweise 16 Byte Quota und belegt, je 8 Byte BE (kein int64 über die Brücke).
- Ablauf in neuer Klasse `SpeicherUmgebung` (nutzt den `AuftragsZaehler` des Spielstands). `persist()` nur in der App; false in der App zeigt kein Band (GDD Edge Case), der nächste Start fragt neu.
- Fehlende Speicher-API gilt als Tab (Fake: Schalter `speicher_api_vorhanden`).
**Offen**: Die JS-Seite (`anzeigeart`, `persist`, `schaetzen` in `idb_bruecke.js`) ist nur per Quelltest/`node --check`-frei geprüft, nicht im Chromium gelaufen; das deckt Story 037 (AC-39) und Story 042 (AC-43). Kein unabhängiger lead-programmer-Review gelaufen, nur Selbstprüfung (Reviewed by: self).

**Unabhängiges Review (lead-programmer, 2026-12-13)**: APPROVED WITH SUGGESTIONS, story-done COMPLETE WITH NOTES, Status bleibt In Progress (JS nicht im Browser gelaufen). `node --check src/spielstand/adapter/idb_bruecke.js` bestanden. Behoben: `persist` und `schaetzen` meldeten nichts, wenn `navigator.storage.persist()`/`estimate()` synchron warfen oder `BigInt(...)` im `then` fehlschlug (Auftrag hing offen); jetzt try/catch mit `gescheitert` beziehungsweise `0`. Advisory: Eine verworfene kurze Antwort (`idb_adapter.gd` `_auf_antwort`) lässt den Auftrag offen, nur `push_error`; `SpeicherUmgebung` verwirft stumm, wenn `AuftragsZaehler.naechste()` negativ ist; ADR-0002 §2 (Brücken-Skript) nennt `anzeigeart`, `persist`, `schaetzen` noch nicht.

Abschluss (Koordinator, 2026-12-19): Die JS-Seite der Brücke (`anzeigeart`, `persist`, `schaetzen`) lief im Web-Export in Chromium: Tab ergibt 0, emuliertes Standalone 1, ohne Speicher-API 0; `schaetzen` liefert genau die Werte von `navigator.storage.estimate()`; Konsole ohne Fehler (`production/qa/evidence/spielstand-028-bruecke-chromium.md`). Echter Home-Screen-Start und Safari am iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Status Complete.
