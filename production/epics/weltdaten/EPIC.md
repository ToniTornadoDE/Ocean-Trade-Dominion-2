# Epic: Weltdaten

> **Layer**: Foundation
> **GDD**: design/gdd/weltdaten.md
> **Architecture Module**: `src/welt/` (Regeldaten/Weltdaten)
> **Status**: Ready
> **Stories**: Not yet created — run `/create-stories weltdaten`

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

## Offene Punkte vor Stories

- Das Startbudget der Regeldaten-Prüfung (≤ 100 ms, TR-weltdaten-011) ist vorläufig und noch nicht gemessen; die Messung ist laut ADR-0004 keine Bedingung der Freigabe, gehört aber in die Story, die die Ladeprüfung baut.
- ADR-0004 verlangt drei Prüfungen am Build: `JSON.parse` liefert Strings unverändert als `String`, `HashingContext` liefert im Web, in Chromium und headless denselben Abdruck, und die Dateien unter `assets/data/` landen ohne Import-Umwandlung im Export.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/weltdaten.md verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/weltdaten/`, `tests/unit/weltdaten_bau/`, `tests/integration/weltdaten/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
