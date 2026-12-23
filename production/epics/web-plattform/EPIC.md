# Epic: Web-Plattform

> **Layer**: Foundation (Host, mit Verträgen zur Presentation; ADR-0009 Engine Compatibility)
> **GDD**: kein eigenes GDD. Abnehmende GDDs: `design/gdd/reederei-identitaet.md` (Namensfeld, AC-17, OQ-1), `design/gdd/entscheidungs-oberflaeche.md` (EO Regel 13, AC-18, Regel 25), `design/gdd/einstieg.md` (Schrift bis 200 %)
> **Architecture Module**: `src/host/` (Port `PlattformPort`, Wertobjekt `PlattformLage`, Adapter `WebPlattform`, Desktop-Variante) und `web/shell.html` (eigene HTML-Shell mit dem Inline-Skript `otdPlattform`)
> **Status**: Ready
> **Stories**: 11 angelegt (Stand 2026-12-23: 5 Complete, 5 In Review mit offenem Gerätelauf, 1 In Progress); Tabelle unter „Stories“
> **Control Manifest**: Version 2026-12-19
> **Governing ADRs**: ADR-0009, ADR-0003, ADR-0007, ADR-0008, ADR-0010
> **Engine Risk**: HIGH (ADR-0009: Web-Export und Browser-Verhalten nach dem Wissensstand des Modells; Godot 4.7.2 laut `docs/engine-reference/godot/VERSION.md`)
> **Requirements**: kein eigenes System in `docs/architecture/tr-registry.yaml`; das Epic liefert den Plattform-Teil für TR-identitaet-005, TR-identitaet-009, TR-oberflaeche-009 und TR-einstieg-010 (siehe „GDD Requirements“)
> **Angelegt**: 2026-12-20 durch technical-director (Entscheidung des Nutzers am 2026-12-20, Option A für identitaet/014: eigenes Epic Web-Plattform statt Bau im Epic Reederei-Identität)

## Overview

Dieses Epic baut den Plattform-Teil aus ADR-0009, den das Namensfeld des Gründungsblatts (identitaet/014) und später „Import als Text“ brauchen. Der Host bekommt den abstrakten Port `PlattformPort` und das unveränderliche Wertobjekt `PlattformLage`; die Darstellung erreicht beides nur über den Host-Dienst `Host.plattform()` und ruft nie `JavaScriptBridge` (ADR-0009 §2, ADR-0007). Im Web-Build implementiert der Adapter `WebPlattform` den Port über eine eigene HTML-Shell `web/shell.html` mit dem Inline-Skript `otdPlattform` (§1). Für Tests und Editor gibt es die Fake-Klasse `FestePlattform`, auf Nicht-Web-Plattformen eine Desktop-Variante mit neutralen Werten.

Den fachlichen Kern des Epics bilden die Texteingabe und die Tastaturhöhe (§9): `texteingabe_oeffnen` legt ein echtes HTML-Feld über das Canvas, `texteingabe_geaendert` meldet jede Änderung als Text, `texteingabe_setzen` schreibt den gefilterten Namen zurück, `texteingabe_beendet(grund)` meldet Return im `<input>` (`&"bestaetigt"`) oder den Fokusverlust des Felds (`&"verlassen"`), ohne das Feld zu entfernen (Nachtrag zu ADR-0009 vom 2026-12-20), und `texteingabe_schliessen` entfernt das Feld und gibt den Fokus an das Canvas zurück. `PlattformLage.tastatur_hoehe` kommt aus `visualViewport`. `html/experimental_virtual_keyboard=false` bleibt. Der Spike aus identitaet/013 (Complete, `prototypes/texteingabe-web-2026-12/ergebnisse/p6-ergebnis.md`) bestätigt das HTML-Feld als Hauptweg; der Gerätelauf am iPhone ist nicht gemessen, sondern vom Nutzer am 2026-12-15 als erfolgreich angenommen. Dazu kommt der Rohwert der Schriftskalierung (§11), den die ADR ausdrücklich dem Adapter zuweist.

Seit 2026-12-21 gehören auch Safe Area (§4, Story 005), Systemgeste Zurück (§5, Story 006), reduzierte Bewegung (§7, Story 007), Geräte-Speicher (§8, Story 008) und Querformat (§12, Story 009) zum Epic; daran hängen die Web-Belege mehrerer EO-Stories. Nicht in diesem Epic: Gesten-Sperre (§3), iOS- und App-Erkennung über den Port (§6) sowie AccessKit und Live-Ansage (§10). Der Port nennt diese Methoden und Felder zwar schon, weil die Schnittstelle aus „Key Interfaces“ verbindlich ist, aber die Adapter liefern für sie vorerst die neutralen Desktop-Werte. Für diese drei Abschnitte gibt es noch keine Story. Das Feld „Textgröße“ der Oberfläche (EO Regel 25) und die Anwendung des Faktors im Theme gehören der Darstellung, nicht diesem Epic.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0009: Web-Plattform-Bündel | Ein Host-Adapter `WebPlattform` hinter `PlattformPort` liest Browser-Werte über eine eigene HTML-Shell und `JavaScriptBridge` und bietet sie als unveränderliche `PlattformLage` an; Texteingabe über ein HTML-Feld des Plattform-Skripts, Ende der Eingabe über das Signal `texteingabe_beendet` (Nachtrag 2026-12-20); Schriftfaktor als Rohwert 1000 bis 2000 ‰. | HIGH |
| ADR-0003: Host, Hauptschleife und Web-Plattform | Der Host ist der einzige Ort für `OS` und `JavaScriptBridge`; er besitzt die Export-Presets und bietet der Darstellung Dienste an. | HIGH |
| ADR-0007: Darstellung, Lesesichten und Ereignisstrom | Die Darstellung liest Host-Dienste und nutzt nie `JavaScriptBridge` direkt. | HIGH |
| ADR-0008: Test- und Messinfrastruktur | gdUnit4 headless; Fakes als konkrete Unterklassen der Ports in `tests/support/fakes/`, jeder Fake selbst getestet; Browser-Prüfungen über das Playwright-Plugin. | HIGH |
| ADR-0010: Offline-Start, Service Worker und PWA-Manifest | Godots PWA-Option mit Cache-first; Update nur nach Bestätigung und bestätigter Sicherung oder beim nächsten Kaltstart. | HIGH |

## GDD Requirements

Die Registry führt kein System `plattform`. Das Epic deckt deshalb keine eigenen TR-IDs ab, sondern liefert den Plattform-Teil für die Anforderungen anderer Systeme. Deren Abnahme liegt in den Epics dieser Systeme.

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-identitaet-005 | Texteingabe im Godot-Web-Build auf iPhone und Android: Tastatur, Umlaute und `’`; HTML-Feld über `JavaScriptBridge`; Spike vor dem Bau (Spike identitaet/013 Complete) | ADR-0009 ✅ |
| TR-identitaet-009 | Bei offener Tastatur rückt das Blatt darüber; dafür braucht es die Tastaturhöhe bzw. das Visual Viewport vom Host | ADR-0009 ✅ |
| TR-oberflaeche-009 | Keine Bildschirmtastatur außer bei „Import als Text“ und im Namensfeld des Gründungsblatts | ADR-0009 ✅ |
| TR-einstieg-010 | Der Text skaliert mit der Systemschrift bis 200 % (hier nur der Rohwert `schrift_faktor_pm` und `schrift_system_lesbar`) | ADR-0009 ✅ |

**Untraced Requirements**: Der Port selbst (`PlattformPort`, `PlattformLage`, `FestePlattform`, Desktop-Variante) und die HTML-Shell haben keine eigene TR-ID; sie folgen direkt aus ADR-0009 §1 und §2. Keine TR-ID wurde erfunden.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | `PlattformPort`, `PlattformLage`, Desktop-Variante, `FestePlattform` und `Host.plattform()` | Integration | Complete | ADR-0009, ADR-0003, ADR-0008 |
| 002 | Eigene HTML-Shell `web/shell.html` mit Gerüst `otdPlattform` in allen Web-Presets | Integration | Complete | ADR-0009, ADR-0003 |
| 003 | `WebPlattform` mit Texteingabe und Tastaturhöhe | Integration | Complete | ADR-0009, ADR-0003, ADR-0008 |
| 004 | Schriftfaktor `schrift_faktor_pm` und `schrift_system_lesbar` | Logic | Complete | ADR-0009 |
| 005 | [Safe Area in der `PlattformLage`](story-005-safe-area.md) | Integration | In Review | ADR-0009, ADR-0003, ADR-0008 |
| 006 | [Systemgeste Zurück über den Verlaufs-Wächter](story-006-systemgeste-zurueck.md) | Integration | In Review | ADR-0009, ADR-0003, ADR-0008 |
| 007 | [Systemwert der reduzierten Bewegung](story-007-reduzierte-bewegung.md) | Integration | In Review | ADR-0009, ADR-0007, ADR-0008 |
| 008 | [Geräte-Speicher `otd.geraet.v1`](story-008-geraete-speicher.md) | Integration | In Review | ADR-0009, ADR-0002, ADR-0008 |
| 009 | [`querformat` in der `PlattformLage`](story-009-querformat.md) | Logic | Complete | ADR-0009, ADR-0008 |
| 010 | [Tippflächen für Datei sichern, Datei wählen und Text kopieren](story-010-tippflaechen-datei-und-zwischenablage.md) | Integration | In Review | ADR-0009, ADR-0003, ADR-0008 |
| 011 | [Offline-Start mit Service Worker und sicherem Update](story-011-offline-start-service-worker.md) | Integration | In Progress | ADR-0010, ADR-0012, ADR-0002, ADR-0009 |

QL-STORY-READY und PR-EPIC übersprungen (Lean-Modus).

## Definition of Done

- Jede Story umgesetzt, geprüft und mit `/story-done` geschlossen.
- Logic- und Integration-Stories haben grüne Tests unter `tests/unit/web_plattform/` bzw. `tests/integration/web_plattform/`; `FestePlattform` hat einen eigenen Test.
- Der Web-Build startet mit `web/shell.html`; ein Browser-Lauf (Playwright-Plugin) und die Screenshots liegen in `production/qa/evidence/`.
- Kein Darstellungsknoten ruft `JavaScriptBridge`; die Darstellung erreicht die Plattform nur über `Host.plattform()`.
- Story identitaet/014 kann gegen `FestePlattform` und `WebPlattform` gebaut werden.
