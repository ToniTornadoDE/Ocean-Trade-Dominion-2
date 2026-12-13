# Story 027: `IdbAdapter` — GDScript-Übersetzung zur Brücke

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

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

- [x] `IdbAdapter` implementiert alle Funktionen von `SpeicherAdapter`; Signale wie bei `FakeAdapter` (`fertig` mit Auftrags-ID, Ergebnis, Daten).
- [x] Alle Callbacks liegen in Mitgliedsvariablen und haben genau einen `Array`-Parameter; ein Test prüft das über die Quelle.
- [x] int64-Werte gehen nur als Puffer (oder Base64 nach Story 023) über die Brücke; ein Test mit 2^62+1 kommt bitgleich zurück.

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

- `src/spielstand/adapter/idb_adapter.gd` (neu)
- `src/spielstand/adapter/speicher_adapter.gd` (`@abstract func oeffnen(auftrag_id: int) -> void`)
- `src/spielstand/adapter/fake_adapter.gd` (`oeffnen` asynchron über `fertig`)
- `tests/web/idb_adapter_smoke.gd`, `tests/web/idb_adapter_smoke.tscn` (neu)
- `tests/web/testgeruest_web.gd` (Weiche `?szene=idb_adapter`)
- `tests/web/bruecke_smoke.gd` (Antwortzähler, Prüfung `antworten`)
- `tests/unit/spielstand/spielstand_idb_adapter_test.gd` (neu)
- `tests/unit/spielstand/spielstand_fake_adapter_fehler_test.gd`, `spielstand_fake_adapter_test.gd`, `spielstand_bruecke_smoke_test.gd` (an `oeffnen` und den Zähler angepasst)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: Chromium-Lauf über das Playwright-Plugin im Preset `testbau`, Protokoll in `production/qa/evidence/spielstand-idb-adapter.md`.

**Status**: [x] Created: `production/qa/evidence/spielstand-idb-adapter.md` (Chromium BESTANDEN)

---

## Dependencies

- Depends on: `production/epics/spielstand/story-026-bruecke-schreiben-lesen.md`, `production/epics/spielstand/story-004-fake-adapter-kern.md`
- Unlocks: Story 028, 029

---

## Completion Notes

**Completed**: 2026-12-13
**Criteria**: 3/3 passing
- AC 1: `test_adapter_implementiert_alle_funktionen_des_speicher_adapters`, `test_ohne_bruecke_scheitern_oeffnen_und_auftraege_im_selben_aufruf`. Dazu im Chromium-Lauf die Prüfungen oeffnen, beanspruchen, ergebnisse, wiederoeffnen und keine_datenbank.
- AC 2: `test_jeder_callback_liegt_in_einer_mitgliedsvariable_mit_einem_array_parameter` (Quelltest).
- AC 3: `test_base64_rundweg_mit_2_hoch_62_plus_1_ist_bitgleich` (headless) und Chromium-Prüfung `int64` (IndexedDB-Rundweg bytegleich).
**Test Evidence**: `production/qa/evidence/spielstand-idb-adapter.md`, Screenshots unter `production/qa/evidence/story-027-idb-adapter/`.
**Eigene Entscheidungen**:
- Der Adapter lädt das Brücken-Skript beim ersten `oeffnen`. Ohne Brücke (headless) scheitert jeder Auftrag noch im selben Aufruf. `_init` bleibt frei von Seiteneffekten.
- Unbekannte Ergebnistexte der Brücke werden wie `keine_datenbank` zu `&"gescheitert"`.
- Es darf nur ein IdbAdapter je Seite leben, weil die Brücke genau einen Callback kennt (im Doc-Kommentar vermerkt).
- Der Adapter enthält keine Abfrage `OS.has_feature`, die Wahl trifft der Host.
**Abweichungen**: Der Brief nennt drei Tests mit dem alten `oeffnen() -> bool`. Tatsächlich nutzte ein Test (`test_ohne_datenbank_scheitert_das_oeffnen`) es mit zwei Aufrufen. Ein zweiter Test (`test_schnittstelle_hat_signal_fertig_und_die_vier_funktionen`) zählte die Funktionen der Schnittstelle und heißt jetzt `..._fuenf_funktionen`.

### Review 2026-12-13 (unabhängig, lead-programmer)

Urteil APPROVED, story-done COMPLETE; Status bleibt Complete. Keine blockierenden Befunde. Offene Hinweise für Folgestories:

- Eine Brücken-Antwort ohne Array oder mit weniger als drei Feldern wird nicht verworfen; ohne Array bleibt der Auftrag ohne `fertig`, ein Array mit fehlender ID meldet ID 0. Empfehlung: kurze Arrays mit `push_error` verwerfen und testen (spielstand/story-028 oder 029).
- Weder `SpeicherAdapter` noch `IdbAdapter` haben `schliessen`; wer im Wiederholungsweg nach ADR-0002 §17 schließt, ist vor spielstand/story-029 zu klären. Ein zweites `oeffnen` ohne Schließen überschreibt die Verbindung in der Brücke.
- Das Wiederöffnen ist nur im Chromium-Smoke belegt, nicht im Unit-Test.
- Ein zweiter `IdbAdapter` auf derselben Seite ersetzt den Callback des ersten; das steht nur im Doc-Kommentar.
