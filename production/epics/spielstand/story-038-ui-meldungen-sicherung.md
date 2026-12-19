# Story 038: Meldungen zur Sicherung — Screenshots je Meldung

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: UI
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-006`, `TR-spielstand-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§3, §17); die Darstellung folgt ADR-0007
**ADR Decision Summary**: Der Spielstand stellt seinen Status über eine Lesesicht bereit; „Nicht gesichert“, „Speicher voll“ und „Speichern nicht möglich“ erscheinen als Hinweisband oben (Speichern nicht möglich zuerst als Sheet), „Sichern hängt“ als Sperre über der Karte.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Test-Schalter lösen die Meldungen aus; Chromium über das Playwright-Plugin.

**Control Manifest Rules (Foundation)**:
- Required: Meldungen, die dem Spielstand gehören, laufen über dessen Lesesicht, nie über den Kern-Status.
- Required: Anzeigetexte groß, der Status im Fließtext klein (Entscheidung des Nutzers 2026-12-08, GDD AC-40).

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story (AC-40 Teil 1; AC-35 und AC-34 Anzeige):*

- [x] **AC-40** (Teil) Je Meldung „Nicht gesichert“, „Speicher voll“, „Speichern nicht möglich“ und „Sichern hängt“ liegt ein Screenshot in `production/qa/evidence/`, und Ort und Aktion entsprechen der Tabelle Meldungen in den UI Requirements.
- [x] **AC-35** (Anzeige) Bei einem Quota-Fehler zeigt das Hinweisband „Speicher voll“ statt „Nicht gesichert“, und ein Tipp darauf öffnet das Menü Spielstand mit dem Export.
- [x] **AC-34** (Anzeige) Ohne Datenbank nennt der Kopf des Menüs den Grund „In diesem Fenster wird nichts gesichert.“ ohne Stand-Zeile; „Exportieren“, „Importieren“ und „Neue Welt“ sind gesperrt, ein Tipp öffnet nichts, es entsteht kein Download, der Link „Spielstand importieren“ ist gesperrt.

---

## Implementation Notes

- Sheet und Band zeichnet das Presentation-Epic; ohne dessen Stand zeichnet das Testgerüst ein Platzhalter-Band, der Beleg gilt dann für die Lesesicht und wird später mit dem echten Band wiederholt.
- Prüfen gegen UX-Spec `design/ux/spielstand.md` (SP-1, SP-13).

---

## Out of Scope

- Story 039: Meldungen zu Import und Sperre.
- Menü Spielstand (UX SP-2 bis SP-17), siehe Abschlussbericht.

---

## Files

- `src/spielstand/spielstand_lesesicht.gd` (Bänder, Sperre, Grund, gesperrte Einträge; `spielstand` und `kern_status` sind Pflichtparameter)
- `src/anzeige/spielstand_meldungen_werte.gd`, `assets/data/darstellung/spielstand_meldungen.json`, `assets/data/darstellung/hinweisband.json` (drei Bandtexte)
- `tests/unit/spielstand/spielstand_lesesicht_meldungen_test.gd`, `tests/unit/spielstand/spielstand_meldungen_werte_test.gd`, `tests/integration/spielstand/spielstand_meldungen_sicherung_datei_test.gd`
- `tests/web/spielstand_meldungen_sicherung_test.gd` und `.tscn`, Route in `tests/web/testgeruest_web.gd`, `export_presets.cfg` (Testbau-Filter)
- `production/qa/evidence/spielstand-meldung-*.png`

## Notizen zum Review (Story 038)

- **Evidence**: Die Szene treibt einen echten `Spielstand` gegen den `FakeAdapter`, auch im Web-Build. Das ist ein Beleg für die Lesesicht, kein IndexedDB-Beleg. Sheet, Band, Sperre und Menü sind Platzhalter (Presentation-Epic).
- **Widerspruch GDD/UX**: Die Reihenfolge der Sperr-Aktionen steht in der GDD-Tabelle Meldungen als „Neu laden; Exportieren“, in der UX-Spec `spielstand.md` als „Exportieren“ und „Neu laden“. Umgesetzt ist die GDD-Reihenfolge (Neu laden, Exportieren). `design/` bleibt unverändert; Klärung beim `ux-designer`.
- **Offen für den writer (SP-OQ-2)**, Texte bleiben vorläufig: das Band „Speicher voll · Exportieren“ (UX-Wireframe), die Grund-Zeile zu „Nicht gesichert“ ohne Uhrzeit, der Satz der Sperre „Sichern hängt“ und der Text des Sheets „Speichern nicht möglich“.
- **Offen für UX/GDD**: Unter der Sperre über der Karte steht kein Band (Umsetzung nach UX: Menü nicht erreichbar). Das GDD sagt dazu nichts.
- **Export-Pfad**: `Spielstand` hat keinen eigenen Export-Pfad; der Export gehört `SpielstandExport` und dem Menü (Presentation-Epic). Der Test zählt deshalb, dass die Lesesicht ohne Speicher keinen Schreibvorgang am `FakeAdapter` auslöst. Der Download selbst ist erst mit dem Menü prüfbar.
- **Neue Welt scheitert** (GDD „Speichern nicht möglich“, zweiter Auslöser) ist nicht an die Lesesicht angeschlossen: `Spielstand` kennt nur `_laden_gescheitert` für jedes Ladescheitern. Gehört zu Einstieg und Host.
- **Anschluss `KernStatus`**: Wer die Lesesicht im echten Spiel mit `KernStatus` versorgt, ist offen.

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: je ein gespeicherter Screenshot je Meldung in `production/qa/evidence/`.

**Status**: [ ] Screenshots stehen aus (Chromium-Läufe durch den Koordinator). Logik und Szene headless geprüft.

---

## Dependencies

- Depends on: `production/epics/spielstand/story-022-zustaende-ohne-speicher-gesperrt.md`, `production/epics/spielstand/story-037-ui-band-probe-im-browser.md`
- Unlocks: Story 039

Abschluss (Koordinator, 2026-12-19): Chromium-Lauf aller fünf Meldungen mit Bildern (`production/qa/evidence/spielstand-meldungen-sicherung.md`). Unabhängiges Review CHANGES REQUESTED; behoben: Lesesicht mit Pflichtparametern statt Rückfall auf „gesichert“, Grund je gesperrtem Eintrag, Reihenfolge der Einträge als Liste, Sperr-Aktionen nach GDD. Offen und in den Notizen vermerkt: Texte vorläufig (writer, SP-OQ-2), Widerspruch GDD/UX zur Reihenfolge der Sperr-Aktionen, Anschluss von `KernStatus`, Neue-Welt-Fall, Zeichnen im Presentation-Epic. iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Status Complete.
