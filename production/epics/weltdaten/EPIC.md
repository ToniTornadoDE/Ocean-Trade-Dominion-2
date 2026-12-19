# Epic: Weltdaten

> **Layer**: Foundation
> **GDD**: design/gdd/weltdaten.md
> **Architecture Module**: `src/welt/` (Regeldaten/Weltdaten)
> **Status**: Ready
> **Stories**: 26 Stories angelegt (22 Ready, 4 Blocked), siehe Abschnitt „Stories“

## Overview

Dieses Epic baut unter `src/welt/` den unveränderlichen Katalog der Spielwelt: Regionen, Häfen, Distanzen und Schiffsklassen. Das Modul trennt Regeldaten (Klasse A, Teil von Version und Abdruck) von Darstellungsdaten, liest die Dateien aus `assets/data/` als JSON mit Zahlen-Strings über einen eigenen Ganzzahl-Parser und rechnet je Regeldaten-Abschnitt einen SHA-256-Abdruck über die kanonische Kodierung. Es stellt unveränderliche Lese-Objekte, die Abfrage `hat_kennung` und die Ladeprüfung in fester Reihenfolge bereit. Dazu gehört das headless Bauwerkzeug unter `tools/weltdaten/`, das die geometrischen Prüfungen offline ausführt und nie auf dem Gerät läuft (ADR-0004).

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0004: Regeldaten, Weltdaten und Datenformat | JSON als Container mit Zahlen als Strings und eigenem Ganzzahl-Parser, SHA-256-Abdruck je Regeldaten-Abschnitt über eine kanonische, sortierte Kodierung, unveränderliche Leser mit `hat_kennung`, feste Prüfreihenfolge über Klasse A, B-Vorgaben und B-Datei, Bauwerkzeug in headless GDScript. Startbudget der Prüfung vorläufig ≤ 100 ms. | HIGH (JSON-Verhalten; MEDIUM für den Rest) |

ADR-0002 und ADR-0005 decken einzelne Anforderungen mit (siehe Spalte „ADR Coverage“), sind für dieses Epic aber nicht steuernd.

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-weltdaten-001 | Weltdaten zerfallen in Regeldaten (Klasse A des Kerns, Teil von Version und Abdruck) und Darstellungsdaten (nicht in Prüfsumme, nicht in Regeldaten-Version). Zwei getrennte Datenpfade (WD:27, WD:52). | ADR-0004 ✅ |
| TR-weltdaten-002 | Weltdaten sind zur Laufzeit unveränderlich; Leser liefert Kopien/Readonly-Werte, Änderung einer Rückgabe ändert den Katalog nicht (WD:28, AC-19 WD:389). Architektur-Scan: Fachsysteme schreiben nie hinein (WD:408). | ADR-0004; ADR-0005 ✅ |
| TR-weltdaten-003 | Stabile ganzzahlige Kennungen ab 1 für Region, Hafen, Schiffsklasse; nie wiederverwendet; Bauwerkzeug führt Liste aller je vergebenen Kennungen (WD:33, AC-12 WD:377). Abfrage `hat_kennung(art, id)` für alle Fachsysteme (WD:33, WD:113). | ADR-0004 ✅ |
| TR-weltdaten-004 | Geordnete Durchläufe: Listen aufsteigend nach Kennung, Distanzen nach (`hafen_a`,`hafen_b`); Lader sortiert, Dateireihenfolge bedeutungslos; ungeordnete Container im Kern verboten (WD:34, AC-13 WD:383). | ADR-0004; ADR-0005 ✅ |
| TR-weltdaten-005 | Alle Regeldaten-Zahlen sind Ganzzahlen mit fester Einheit/`skala`; 65.0 gilt als 65, 65.5 ungültig, nie runden oder klemmen. Jeder Zahlenwert steht als JSON-String und wird von einem eigenen Ganzzahl-Parser ohne Fließkomma gelesen; `65.5` ergibt `nicht_ganzzahlig` (WD:38, WD:246, WD:417, AC-14/15). | ADR-0004 ✅ |
| TR-weltdaten-006 | Lade-Prüfung in fester Reihenfolge mit Fehlerarten `abdruck` … `distanz_tabelle`; ein Verstoß → kein Regeldaten-Objekt, Spiel startet nicht, beide Spielstandplätze bytegleich, Export bleibt erreichbar (WD:51, WD:244, AC-22 WD:397). | ADR-0002; ADR-0004 ✅ |
| TR-weltdaten-007 | Jeder Abschnitt der Regeldaten trägt einen eigenen Abdruck: SHA-256 über die kanonische Kodierung des Abschnitts nach Normalisierung, als 64 Hex-Zeichen in Kleinbuchstaben. Der Build speichert je `regeldaten_version` die Abdrücke aller Abschnitte und bricht bei Inhaltsänderung ohne Versionssprung ab; der Lader rechnet und prüft sie mit demselben Code (WD:52, WD:59, AC-11, AC-21; ADR-0004 Abschnitt 3). | ADR-0004 ✅ |
| TR-weltdaten-008 | Bauwerkzeug (offline) prüft Toleranzband, Dreiecksregel, Land-Kollision, Knick, Hafenabstand, Referenzraum 390 × 844 dp; diese Prüfungen laufen nie auf dem Gerät. Das Bauwerkzeug ist headless GDScript unter `tools/weltdaten/`, der Testpfad ist `tests/unit/weltdaten_bau/` (WD:47, WD:230-240, WD:262, WD:362, WD:416). | ADR-0004 ✅ |
| TR-weltdaten-009 | Fehlerhafte Darstellungsdaten blockieren die Simulation nicht: Leser liefert leere Bogenliste (= Gerade), Paar in `darstellungsfehler`, Protokolleintrag; Prüfsumme unverändert (WD:247, AC-27 WD:403). Fehlender Text → „Hafen 3“, nie roher Schlüssel (WD:248). | ADR-0004 ✅ |
| TR-weltdaten-010 | Namen nur als `name_key` (`[a-z][a-z0-9_.]*`); Texte gehören nicht zu Regeldaten/Abdruck; neue Sprachfassung braucht keine neue Version (WD:39, WD:248). | ADR-0004 ✅ |
| TR-weltdaten-011 | Laufzeit der Regeldaten-Prüfung zählt zur Startzeit (WD:319); ADR-0004 Abschnitt 8 setzt das Budget vorläufig auf ≤ 100 ms. MVP-Umfang 6/12/66/2 (WD:29, AC-28 WD:404), Wachstum auf 25 Häfen/300 Distanzen vorgesehen (WD:262). | ADR-0004 ✅ |
| TR-weltdaten-012 | Entfernte Kennung im Zustand eines Fachsystems → dieses System meldet „Migration gescheitert“ (kein Teil-Laden); entfernte Kennung in geloggtem Kommando → Kommando verworfen, Eingriff „nicht ermittelt (Regeländerung)“, E unverändert (WD:252-253, AC-25/29 WD:400-401). | ADR-0004; ADR-0002 ✅ |

Abdeckung: 12 von 12 Anforderungen sind durch Accepted-ADRs gedeckt (Quelle: `docs/architecture/requirements-traceability.md`, Stand 2026-12-11).

## Untraced Requirements

Keine.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Ganzzahl-Parser und Zahlen-Grammatik | Logic | Ready | ADR-0004 |
| 002 | Fixture `M` (welt_mini) als konstante Daten | Config/Data | Ready | ADR-0004 |
| 003 | Abdruck mit Normalisierung und SHA-256 | Logic | Ready | ADR-0004 |
| 004 | Verifikation JSON-Strings und SHA-256 (headless) | Logic | Ready | ADR-0004 |
| 005 | Verifikation im Web-Export (Chromium, Exportfilter) | Integration | Ready | ADR-0004 |
| 006 | Schema der Regeldaten und Trennung von Darstellungsdaten | Logic | Ready | ADR-0004 |
| 007 | WeltLeser, Regeldaten-Objekt und `hat_kennung` | Logic | Ready | ADR-0004 |
| 008 | Lader Stufe 1 und Anfang Stufe 2 (Abdruck, leer, Felder, Zahlen) | Logic | Ready | ADR-0004 |
| 009 | Lader Stufe 2, Bereiche, Kennungen und Verweise | Logic | Ready | ADR-0004 |
| 010 | Lader Stufe 2, Tabellen und feste Prüfreihenfolge | Logic | Ready | ADR-0004 |
| 011 | Messung des Startbudgets der Regeldaten-Prüfung | Logic | Complete | ADR-0004 |
| 012 | Darstellung-Leser und nicht blockierender Fehlerpfad | Logic | Ready | ADR-0004 |
| 013 | HausfarbenLeser (schmale Teilsicht für den Kern) | Logic | Ready | ADR-0004 |
| 014 | Bauwerkzeug, Kartenlänge und Startwert einer Distanz | Logic | Ready | ADR-0004 |
| 015 | Bauwerkzeug, Toleranzband und Dreiecksregel | Logic | Ready | ADR-0004 |
| 016 | Bauwerkzeug, Umrissprüfung und Zerlegung in Strecken | Logic | Ready | ADR-0004 |
| 017 | Bauwerkzeug, Land-Kollision der Bögen | Logic | Ready | ADR-0004 |
| 018 | Bauwerkzeug, Bogenzahl, Knick und Überlauf-Warnung | Logic | Ready | ADR-0004 |
| 019 | Bauwerkzeug, Hafenabstand und Referenzraum | Logic | Ready | ADR-0004 |
| 020 | Bauwerkzeug, Namensschlüssel und Texttabelle | Logic | Ready | ADR-0004 |
| 021 | Bauwerkzeug, Abdrücke je Version und Kennungsliste | Logic | Ready | ADR-0004 |
| 022 | Bauwerkzeug, Hauptlauf und Aufrufoptionen | Integration | Ready | ADR-0004 |
| 023 | Integration, ungültige Regeldaten stoppen den Start | Integration | Blocked | ADR-0004, ADR-0002 |
| 024 | Integration, Regeldaten-Wechsel im Standardszenario | Integration | Blocked | ADR-0004 |
| 025 | Integration, entfernte Kennung in Zustand und Kommando | Integration | Blocked | ADR-0004, ADR-0002 |
| 026 | Integration, MVP-Datenbestand in der realen Datendatei | Integration | Complete | ADR-0004 |
| 028 | `WeltLeser.betriebskosten_tag(klasse)` in den echten Weltdaten | Logic | Complete | ADR-0004 |
| 029 | Regeldaten: Phasen der Fracht-Ereignisarten und Kostenprobe-Werte | Config/Data | Complete | ADR-0001 |
| 030 | Regeldaten-Abschnitte von Liniennetz, Schiffe, Engpass, Fracht, Wirtschaft und ihr Ladepfad | Config/Data | Complete | ADR-0004 |

Story 003 setzt den Wertbaum-Kodierer aus dem Epic simulationskern voraus. Die Stories 023 bis 025 warten auf Stories aus den Epics host, spielstand und simulationskern, Story 026 auf Karten- und Geld-Quelldaten.

## Offene Punkte vor Stories

- Das Startbudget der Regeldaten-Prüfung (≤ 100 ms, TR-weltdaten-011) ist vorläufig und noch nicht gemessen; die Messung ist laut ADR-0004 keine Bedingung der Freigabe, gehört aber in die Story, die die Ladeprüfung baut.
- ADR-0004 verlangt drei Prüfungen am Build: `JSON.parse` liefert Strings unverändert als `String`, `HashingContext` liefert im Web, in Chromium und headless denselben Abdruck, und die Dateien unter `assets/data/` landen ohne Import-Umwandlung im Export.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/weltdaten.md verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/weltdaten/`, `tests/unit/weltdaten_bau/`, `tests/integration/weltdaten/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
