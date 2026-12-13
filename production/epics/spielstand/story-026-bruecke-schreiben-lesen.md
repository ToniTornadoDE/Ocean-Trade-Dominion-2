# Story 026: Brücken-Skript — Schreiben, Lesen, Löschen und Bestätigung

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-006`, `TR-spielstand-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§3, §4)
**ADR Decision Summary**: Jede Transaktion auf `plaetze` oder `journal` liest zuerst die Wächterkopie ihres Stores; ist der Wert höher als die eigene Generation, bricht sie mit `abort()` ab, ohne zu schreiben. Ein Schreiben gilt erst bei `oncomplete` als bestätigt.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Weg der Puffer aus Story 023.

**Control Manifest Rules (Foundation)**:
- Required: Wächterlesen und Schreiben liegen in derselben Transaktion im `onsuccess` der Leseanfrage; außer dem Beanspruchen umfasst jede Transaktion genau einen Store.
- Required: `onerror` und `onabort` melden gescheitert; Quota-Fehler melden `speicher_voll`.
- Forbidden: Nie einen Rundweg nach GDScript zwischen Wächterlesen und Schreiben.

---

## Acceptance Criteria

*Quelle: ADR-0002 §3, §4 (Implementation Guidelines); Verhaltensprüfung in Story 029 (GDD AC-38 mit AC-16, AC-37).*

- [x] `schreiben` liest zuerst die Wächterkopie desselben Stores und schreibt nur, wenn die Generation nicht höher ist; sonst `abort()` und das Ergebnis `woanders_geoeffnet`.
- [x] Das Ergebnis `ok` kommt nur aus `oncomplete`; `onerror` und `onabort` ergeben `gescheitert`, ein Quota-Fehler `speicher_voll`.
- [x] `loeschen_bis` und `lesen_alle` arbeiten je auf einem Store; `loeschen_bis` lässt die Text-Schlüssel `waechter` und `ersetzen_offen` stehen, `lesen_alle` liefert sie als Art-0-Sätze und der Spielstand überspringt sie. *(Angepasst im Review 2026-12-13: Der Wortlaut „das Lesen … überspringt“ widersprach ADR-0002, Nachtrag V5, Key Interfaces zu `lesen_alle`: „das Überspringen (§2, §18) leistet der Spielstand“. Es gilt die ADR; Code und Belege waren schon so.)*
- [x] Jede Callback-Funktion hat genau einen Parameter `args: Array`; die Brücke vergleicht Generationen nur mit `getBigInt64`.

---

## Implementation Notes

- Die Auftrags-ID geht als kleine Zahl (unter 2^31) hin und zurück; alle anderen Werte als Byte-Puffer.
- Zusätzliche Test-Haken für „nie antworten“ und „abbrechen“ (für AC-21 und AC-37 gegen die echte Datenbank) liegen im Testbau (Story 029, 036), nicht im Spielerbuild; sie kommen hinter den Schalter `testbau`.

---

## Out of Scope

- Story 025: Öffnen und Beanspruchen.
- Story 027: Adapter in GDScript.

---

## Files

- `src/spielstand/adapter/idb_bruecke.js`
- `tests/web/bruecke_smoke.gd`
- `tests/unit/spielstand/spielstand_bruecke_smoke_test.gd`
- `production/qa/evidence/spielstand-bruecke-schreiben.md`
- `production/qa/evidence/story-026-bruecke-schreiben-lesen/01-chromium.png`, `konsole-chromium.txt`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: Chromium-Lauf über das Playwright-Plugin im Preset `testbau`, Protokoll in `production/qa/evidence/spielstand-bruecke-schreiben.md`.

**Status**: [x] Chromium-Lauf bestanden (`production/qa/evidence/spielstand-bruecke-schreiben.md`)

---

## Dependencies

- Depends on: `production/epics/spielstand/story-025-bruecke-oeffnen-beanspruchen.md`
- Unlocks: Story 027, 029

---

## Completion Notes

**Completed**: 2026-12-13
**Criteria**: 4/4 (Chromium-Smoke `?szene=bruecke`, 11 Prüfungen BESTANDEN; 14 neue Unit-Tests)
**Suite**: `tools/ci/run-tests.sh` Exit 0, 726/726.
**Eigene Entscheidungen**:
- Generation geht als Base64 von 8 Byte über die Brücke (ADR §5), auch für `schreiben` und `loeschen_bis`.
- Ein beschädigter Wächter (kein 8-Byte-ArrayBuffer) bricht mit `gescheitert` ab (Fake liest ihn als 0).
- `loeschen_bis` verlangt eine 16-Byte-Grenze, sonst `gescheitert`; Bereich beginnt beim leeren ArrayBuffer, damit Text-Schlüssel bleiben.
- `onerror` wird in `onabort` nach dem Rollback gemeldet; jeder Auftrag genau eine Antwort.
- `lesen_alle` liefert `waechter` und `ersetzen_offen` als Art-0-Sätze (ADR Key Interfaces V5); das AC-Wort „überspringt“ ist so gelesen, dass sie keine Einträge sind.
**ADVISORY (offen)**: `TextDecoder` ist nicht fatal (ungültiges UTF-8 im Text-Schlüssel wird ersetzt); `schreiben` schützt die Text-Schlüssel `waechter`/`generation` nicht vor Überschreiben, das bleibt Aufgabe des Adapters (Story 027). Quota nur simuliert.
**Review 2026-12-13 (unabhängig)**: Urteil APPROVED WITH SUGGESTIONS; Suite Exit 0. ADVISORY (offen): (1) `tests/web/bruecke_smoke.gd` `_faelle`/`_auf_antwort` zählt Antworten nicht (letzte gewinnt); „genau eine Antwort je Auftrag“ ist im Code durch `einmal` gesichert, aber nicht belegt; beim nächsten Chromium-Lauf einen Zähler ergänzen. (2) `lesen_alle` meldet einen binären Schlüssel anderer Länge als 16 Byte (auch in `journal`) als Art-0-Satz statt zu scheitern; der Adapter schreibt solche Schlüssel nicht.
**Test-Haken** für „nie antworten“/„abbrechen“ (Story 029, 036) nicht gebaut; die Störungen liegen im Testskript der Smoke-Szene, die Brücke bleibt frei davon.
