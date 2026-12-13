# Story 025: Brücken-Skript — Datenbank öffnen, Beanspruchen und Wächter

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-001`, `TR-spielstand-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§2, §4, §17, §18)
**ADR Decision Summary**: Die Datenbank `linienwerk_spielstand` hat drei Stores. Das Beanspruchen ist die einzige Transaktion über alle drei Stores: es liest den Generationseintrag, erhöht um 1, schreibt Eintrag und beide Wächterkopien und liest und löscht die Marke `ersetzen_offen`.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Brücken-Skript in JavaScript; Weg und Ladeform aus Story 023 und 024.

**Control Manifest Rules (Foundation)**:
- Required: Eigene IndexedDB `linienwerk_spielstand` mit den Stores `klein`, `journal`, `plaetze`; alle Werte sind ArrayBuffer.
- Required: Das Beanspruchen ist die einzige Transaktion über mehrere Stores; Vergleich und `put` stehen im `onsuccess` der Leseanfrage, ohne Rundweg nach GDScript.
- Required: Plattformcode liegt nur in `idb_adapter.gd` und `idb_bruecke.js`.

---

## Acceptance Criteria

*Quelle: ADR-0002 §2, §4, §17, §18 (Implementation Guidelines); die Verhaltensprüfung gegen den Adapter folgt in Story 029 (GDD AC-38).*

- [x] Die Brücke öffnet die Datenbank mit den drei Stores und meldet bei fehlender oder scheiternder Datenbank `keine_datenbank` an GDScript.
- [x] Das Beanspruchen läuft in einer Transaktion über alle drei Stores, erhöht die Generation um 1, schreibt beide Wächterkopien, liest und löscht die Marke `ersetzen_offen` und schreibt sie bei `ersetzen_marke` mit der neuen Generation.
- [x] Jede Lese-Schreib-Transaktion wird mit `durability: 'strict'` geöffnet, wo die Option existiert.
- [x] Die Brücke enthält nur Übersetzung: keine Platzwahl, keine Migration, keine Prüfsumme.

---

## Implementation Notes

- Generationen werden als BigInt aus 8 Byte gelesen (`DataView.getBigInt64`); nie als Number.
- Eine Browser-Prüfung läuft im Testbau über Story 029; hier genügt ein Smoke-Lauf in Chromium über das Playwright-Plugin.

---

## Out of Scope

- Story 026: Schreiben, Lesen, Löschen.
- Story 027: GDScript-Adapter.

---

## Files

- `src/spielstand/adapter/idb_bruecke.js`
- `tests/web/bruecke_smoke.gd`
- `tests/web/bruecke_smoke.tscn` (Szene zum Smoke-Skript)
- `tests/web/testgeruest_web.gd` (Weiche `?szene=bruecke`, additiv)
- `tests/unit/spielstand/spielstand_bruecke_smoke_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: Chromium-Lauf über das Playwright-Plugin im Preset `testbau`, Protokoll in `production/qa/evidence/spielstand-bruecke-oeffnen.md`.

**Status**: [x] Chromium-Lauf bestanden (`production/qa/evidence/spielstand-bruecke-oeffnen.md`)

---

## Dependencies

- Depends on: `production/epics/spielstand/story-024-pruefbruecke-schluessel-res.md`
- Unlocks: Story 026, 027

---

## Completion Notes

**Stand 2026-12-13: In Progress.** AC-1 bis AC-3 sind nur im Browser belegbar; der Chromium-Lauf steht aus.

**Umgesetzt**
- `idb_bruecke.js`: `window.LWBruecke` mit `antwortAn(cb)`, `oeffnen(id)`, `schliessen()`, `beanspruchen(id, ersetzenMarke)`. Antwort an den Callback als ein Array `[auftragId, ergebnis, datenBase64]`; Ergebnisse `ok`, `keine_datenbank`, `gescheitert`, `speicher_voll`.
- Beanspruchen: eine Transaktion `klein`+`journal`+`plaetze`, `durability: "strict"` mit Rückfall; Lesen von Generation und Marke, danach Schreiben im `onsuccess`; Antwort erst bei `oncomplete`. Generation nur über `getBigInt64`/`setBigInt64`.
- Smoke-Szene `?szene=bruecke`; Logik headless in `spielstand_bruecke_smoke_test.gd` (Antwortbytes, Zustandsvergleich, Durability-Bewertung, Weiche, Textprüfung des Skripts: BigInt, strict, keine Prüfsumme/Migration/Platzwahl).
- Suite `bash tools/ci/run-tests.sh`: Exit 0. Testbau-Export enthält Skript, Pfad und Szene (geprüft im `.pck`).

**Eigene Entscheidungen**
- Antwortweg: Callback mit einem Array (ADR §3), Daten als Base64 (Brief, Belege Brücke A und B).
- Das Beanspruchen prüft keinen Wächter und meldet kein `woanders_geoeffnet` (gehört zu Story 026).
- Ein beschädigter Generationseintrag oder eine beschädigte Marke (nicht 8 Byte) und Generation >= 2^63-1 brechen ab: `gescheitert`, nichts geschrieben.
- `speicher_voll` bei `QuotaExceededError`.
- `onblocked` beim Öffnen ist kein Fehler.
- Szene und Weiche gehören nicht zu den Files der Story; ergänzt wie in Story 023/024.

**Offen**
- Chromium-Lauf über Playwright und Protokoll `production/qa/evidence/spielstand-bruecke-oeffnen.md`.
- ADR-0002 §5 sagt ArrayBuffer für JS nach GDScript, der Brief sagt Base64; Entscheidung für Story 027/V5.

### Abschluss 2026-12-13: COMPLETE

- Chromium-Lauf (Playwright, Testbau-Export, `?szene=bruecke`): Alle sechs Prüfungen sind bestanden, siehe `production/qa/evidence/spielstand-bruecke-oeffnen.md`.
  - AC 1: `keine_datenbank` bei werfendem `open` und bei VersionError; drei Stores vorhanden.
  - AC 2: fünf Fälle beim Beanspruchen. 2^53+1 wird genau erhöht. 2^63−1 und ein beschädigter Eintrag scheitern, ohne zu schreiben.
  - AC 3: 8 Transaktionen, der Browser meldet `durability=strict`.
- AC 4 ist durch einen Unit-Test der Codezeilen belegt, nur schwach (siehe oben).
- Abweichung von ADR-0002 §5: Die Antwortdaten laufen als Base64, nicht als ArrayBuffer. Das folgt dem Entscheid aus Story 023. Der ADR-Nachtrag (V5) ist offen.
- Reviewed by: Eigenprüfung der umsetzenden Instanz und des Koordinators. Kein Engine-Helfer gestartet, weil skill-gates auf skip steht.

