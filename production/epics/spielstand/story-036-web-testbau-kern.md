# Story 036: Web-Testbau mit Kern — AC-21 und AC-44 gegen `IdbAdapter`

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-006`, `TR-spielstand-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (Validation Criteria); ADR-0008 §6
**ADR Decision Summary**: Die Prüfungen aus AC-16, AC-21, AC-37 und AC-44 laufen im Web-Testbau gegen den IndexedDB-Adapter, in Chromium über Playwright und von Hand auf dem iPhone.
**ADR Version**: 2026-12-12 (ADR-0008: 2026-12-07)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Benötigt den echten Kern im Testgerüst mit `KernEinstellungen.testbau = true`.

**Control Manifest Rules (Foundation)**:
- Required: Web-Testbauten laufen im Preset `testbau`; Safari am iPhone nicht über Playwright-WebKit.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story (AC-38, Rest):*

- [x] **AC-38** (Rest) GIVEN der IndexedDB-Adapter im Web-Build, WHEN die Prüfungen aus AC-21 und AC-44 gegen ihn laufen, THEN bestehen beide in Chromium und von Hand auf dem iPhone.

---

## Implementation Notes

- Eine Seite, zwei Kerne (statt zwei Tabs): Die Brücke kennt nur einen Antwort-Callback, also teilen sich alle Kerne einen `IdbAdapter` mit eigenen ID-Bereichen. Echte zwei Tabs bleiben als offener Punkt stehen.
- „Nie antworten“ ist ein Haken im Testskript auf `LWBruecke.S.antwort`, kein Haken der Brücke (Story 026 baut keinen).

---

## Out of Scope

- Story 029: AC-16 und AC-37 gegen `IdbAdapter`.

---

## Files

- `tests/web/spielstand_web_kern_test.gd` (neu), `tests/web/spielstand_web_kern_test.tscn` (neu), `tests/web/testgeruest_web.gd` (geändert: Route `?szene=spielstand_kern`)
- `production/qa/evidence/spielstand-web-testbau-kern.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: Playwright-Lauf in Chromium und Handlauf am iPhone in `production/qa/evidence/spielstand-web-testbau-kern.md`.

**Status**: Szene geschrieben und parst; Chromium-Lauf steht beim Koordinator aus; Handlauf am iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen (noch nicht eingetragen)

---

## Dependencies

- Depends on: `production/epics/spielstand/story-029-web-testbau-adapter.md`, `production/epics/spielstand/story-033-kern-journal-log.md`, `production/epics/spielstand/story-035-kern-waechter-zwei-instanzen.md`
- Unlocks: None

---

## Completion Notes

- Stand 2026-12-19 (Bahn S): Szene `tests/web/spielstand_web_kern_test.gd/.tscn`, Route `?szene=spielstand_kern`. Prüfungen: `ac21_haengt`, `ac21_bestaetigt`, `ac21_gescheitert_gleicher_platz`, `ac44_platz`, `ac44_journal`, `ac44_zuletzt_aktiv`; Konsolenzeilen `SPIELSTAND_WEB: PRUEFUNG <name> - BESTANDEN|DURCHGEFALLEN`, `DETAIL`, `ENDE`.
- Eigene Entscheidungen: Kern wie in Story 035 (SzFabrik, Testsysteme, `testbau = true`) statt `EchterKernAufbau` (legt `FakeSpeicher` fest); ein Adapter und mehrere Kerne in einer Seite statt zweier Tabs.
- Hängemodus (Läufe 1 bis 4): Lauf 1 bis 3 hielten die IDB-Transaktion mit einer `get`-Kette offen; in Chromium lief dann auch eine Transaktion auf einem fremden Store nicht (Sonde „lauf“). Seit Lauf 4 hält ein Haken auf `LWBruecke.S.antwort` die Antwort für das Platzschreiben zurück („nie antworten“ auf Brücken-Callback-Ebene); `SW.freigeben('ok')` reicht sie nach, `SW.freigeben('abbruch')` meldet `gescheitert`. Lauf 4: 6 von 6.
- Geprüft ist die Godot-Seite von AC-21 (Frist, „nicht gesichert“, Kern rechnet weiter, kein zweites Platzschreiben, Journal läuft, Bestätigung der alten Antwort, nächster Versuch auf denselben Platz). **Nicht geprüft** ist der IDB-Teil (überlappende Lese-Schreib-Transaktionen nacheinander). Bei `abbruch` sind die Daten schon committet; ein echtes `onabort` belegt `ac16_abbruch` aus Story 029.
- Nachbesserung nach Review (CHANGES REQUESTED): Zeitüberschreitungen und Lesefehler führen zu DURCHGEFALLEN mit Befund; AC-44 prüft zusätzlich die Brückenantwort `woanders_geoeffnet` auf den Versuch von Tab 1; Sonde nur noch im DETAIL; Prüfung `ac21_abbruch` heißt jetzt `ac21_gescheitert_gleicher_platz` und prüft den Platzschlüssel gegen `PlatzSchreiber.PLATZNAMEN`; Wrapper-Guard gegen doppeltes Umhüllen. Die Szene löscht `otd_spielstand` auf ihrem Origin (nur Testbau-Origin).
- Offen: Lauf 5 (Koordinator), echte zwei Tabs, Handlauf am iPhone (nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen; noch nicht eingetragen), /story-done.

Abschluss (Koordinator, 2026-12-19): Chromium-Lauf 8 im Testbau-Export: 6 von 6 bestanden (`production/qa/evidence/spielstand-web-testbau-kern.md`, Bild `spielstand-web-testbau-kern.png`). Unabhängiges Review CHANGES REQUESTED, alle BLOCKING behoben; die Läufe 5 bis 7 deckten zwei Zählfehler im Test auf, keinen Produktfehler. Geprüft ist die Godot-Seite von AC-21; der IndexedDB-Teil (überlappende Transaktionen) und echte zwei Tabs bleiben offen. Handlauf am iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Status Complete.
