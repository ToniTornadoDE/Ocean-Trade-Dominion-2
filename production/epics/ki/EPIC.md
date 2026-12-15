# Epic: KI-Reederei

> **Layer**: Feature
> **GDD**: design/gdd/ki-reederei.md
> **Architecture Module**: `src/systeme/ki/` (Feature-Fachsystem KI-Reederei)
> **Status**: Ready
> **Stories**: 1 angelegt (story-001, Modulhülle, technical-director 2026-12-15): story-001 Complete (2026-12-15); Rest über `/create-stories ki`
> **Control Manifest**: Version 2026-12-12
> **Governing ADRs**: ADR-0001, ADR-0002, ADR-0004, ADR-0005, ADR-0007, ADR-0008
> **Engine Risk**: HIGH (alle governing ADRs HIGH; Godot 4.7.2, Knowledge Risk HIGH laut `docs/engine-reference/godot/VERSION.md`)
> **Requirements covered by Accepted ADRs**: 11 / 11

## Overview

Dieses Epic baut unter `src/systeme/ki/` die KI-Reederei, im MVP Besitzer 2 mit eigenem Konto, eigenen Linien, Schiffen, Kais und Grundsätzen, Heimat um Santos. Sie entscheidet nur in ihrem eigenen Ereignis `ki_zug` (jede volle Stunde, Phase 60) und gibt je Zug höchstens ein Kommando mit Eingriffs-ID 0 über dieselbe Kommando-API wie die spielende Seite; Preise, Grenzen und Ablehnungsgründe gelten unverändert. Ihr Verhalten hängt nur von Weltzustand und Regeldaten ab, ohne Zufall und nur in Ganzzahl, nie von Anwesenheit oder Besuchen. Deshalb rechnet sie beim Nachholen, in jedem Prognose-Fork und in jedem Kontrollverlauf dasselbe. Der Zustandsabschnitt `ki` hält nur `grundsatz_seit` je Besitzer. Ihre Linienkäufe und Erschließungen erscheinen im Ereignisstrom für das Logbuch; die gedämpfte Darstellung auf der Karte baut das Presentation-Epic der Karte. Das Zugbudget `ki_zug_us` ist ein Planwert und wird mit der Sonde aus ADR-0008 gemessen.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge | Ereigniswarteschlange, Ganzzahl-Pflicht, Kommando-Log mit Eingriffs-IDs, Fork und Kontrollverläufe im Kern. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. Deckt TR-ki-005. | HIGH |
| ADR-0002: Spielstand und Speicher-Port | Zustandsabschnitte im Format `LWSS`, Verwaltungsdaten außerhalb der Prüfsumme, Migration und Ladefolge. Accepted mit Klausel „WebKit-Rollback-Test“. Deckt TR-ki-007. | HIGH |
| ADR-0004: Regeldaten, Weltdaten und Datenformat | Regeldaten Klasse A und Stellschrauben Klasse B, Ladeprüfung mit Kreuzprüfungen, eigener Zahlenparser statt JSON-Zahlen. Deckt TR-ki-010. | HIGH (JSON-Verhalten; MEDIUM für den Rest) |
| ADR-0005: Fachsystem-Modulvertrag | `@abstract`-Basisklasse `Fachsystem`, Registrierung, Zustandsabschnitt, Kommandoprüfung und -anwendung, Lesesichten, synchrone Fachaufrufe, Besitzer und `quelle`. Deckt TR-ki-001, -002, -003, -004, -005, -006, -008 und -009. | HIGH |
| ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand | Lesesichten als einziger Leseweg der Darstellung, Inhalt des Ereignisstroms, Antwortbudgets. Deckt TR-ki-011. | HIGH |
| ADR-0008: Test- und Messinfrastruktur | gdUnit4 headless, Fakes, Fließkomma-Scan, Test-Seams, Golden-Run und Sonden. Deckt TR-ki-008 und -009. | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-ki-001 | Besitzer 2 im MVP, Besitzer 2–4 in Stufe 1; Konto und Startzustand bei der Weltanlage (Z.31–32). | ADR-0005 §6 (Z.164, Z.166) ✅ |
| TR-ki-002 | Eigenes Ereignis `ki_zug` mit Ereignisart-ID 30 und Phase 60 (nach Stichtag 50, vor Kommandos 255), Quelle = `quelle` des KI-Kontos (für Besitzer 2: 2 · 2^23 + (2^23 − 1) = 25 165 823), Takt `ki_takt_s` 3 600 s, erster Zug auf der nächsten vollen Stunde (Z.36, Formel Z.105–119, Z.444). OQ 1 ist durch ADR-0005 beantwortet (Z.552). | ADR-0005 ✅ |
| TR-ki-003 | Der Zug läuft in Nachholen, Live, jedem Fork und jedem Kontrollverlauf; in Forks und Kontrollverläufen werden KI-Kommandos neu berechnet, nicht aus dem Log gelesen (Z.36, Z.69, Z.330; Kern Z.68). | ADR-0005 ✅ |
| TR-ki-004 | Höchstens ein Kommando je Zug mit Eingriffs-ID 0, ohne Tag-Liste; je Zug ≤ 8 `kommando_pruefen` und ≤ 4 `kauf_vorpruefen` (Z.37–38, AC-41 Z.528, AC-44 Z.535). | ADR-0005 ✅ |
| TR-ki-005 | Kein Zufall, nur Ganzzahl; gleicher Zustand → gleiches Kommando, auch im Prognose-Fork (Z.66–69, AC-30 Z.514, AC-34 Z.518). | ADR-0005 §7 (Z.176); ADR-0001 Constraints Z.82 ✅ |
| TR-ki-006 | KI-Kommandos werden ohne Journal direkt nach der Prüfung angenommen, stehen im Log vor Spielerkommandos derselben Sekunde und wirken am Sekundenende mit erneuter Prüfung ohne Fehlerzähler (Z.70; Kern Z.56, Z.58). | ADR-0005 ✅ |
| TR-ki-007 | Zustand `ki` v1 nur `grundsatz_seit` je Besitzer, in der Prüfsumme; fehlender Schlüssel → Migration auf Startzustand, nie nachträgliche KI (Z.71, Z.309, AC-43 Z.530). | ADR-0002 §8 (fehlender Abschnitt mit vorgesehener Migration) ✅ |
| TR-ki-008 | Pro Zug Lesezugriff auf Lesesichten von Liniennetz, Schiffe, Fracht (Welt-Ladung je Hafenpaar), Engpass, Wirtschaft, Investitionen und `identitaet_lesen()` (nur `heimatregion` von Besitzer 1); nie Brennpunkte, Prognose, Nachweis, Ereignis-Lesesicht oder Anwesenheit (Z.62, Z.86–96, AC-42 Z.529). | ADR-0008, ADR-0005 ✅ |
| TR-ki-009 | Budget `ki_zug_us`: Planwert ≤ 380 µs (p99) auf dem Referenzgerät, Summe 72 960 µs für 8 Tage Nachholen (9 ‰); ein p99 zwischen 380 µs und `c_max_us` ist im Messbau eine Warnung, ein Zug über `c_max_us` lässt den Messbau durchfallen und ist ein Befund für `technical-director`. Die KI teilt ihren Zug nicht und verteilt ihre Arbeit über `ki_takt_s` (Z.269, Z.279–284, AC-45 Z.536, Z.560; ADR-0005). | ADR-0008, ADR-0005 ✅ |
| TR-ki-010 | Regeldaten Klasse A (alle Verhaltenswerte), nur `ki_zug_us` und `ki_name` Klasse B; Ladeprüfung Heimathafen/Ersatzhafen (Z.101, Z.306–308, Z.414, AC-6 Z.463). Eigener Abschnitt Tuning Knobs fehlt, Werte stehen in den Formulas. | ADR-0004 ✅ |
| TR-ki-011 | `linie_kaufen` und `region_erschliessen` der KI erscheinen im Ereignisstrom für das Logbuch (Z.364, AC-48 Z.542). | ADR-0007 §3 (Inhalt des Ereignisstroms und Belegung der 6 Werte entschieden 2026-12-11) ✅ |

Abdeckung: 11 von 11 aktiven Anforderungen dieses Epics sind durch Accepted-ADRs gedeckt (Quelle: `docs/architecture/requirements-traceability.md`, Stand 2026-12-11; Anforderungstexte aus `docs/architecture/tr-registry.yaml`).

## Untraced Requirements

Keine.

## Offene Punkte vor Stories

- Das GDD hat keine offene Frage mit einer Frist vor Epics oder vor Stories.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/ki-reederei.md verified; criteria that only concern the display are verified together with the Presentation epic that owns the screen (`/create-stories` assigns them)
- Logic and Integration stories have passing tests in `tests/unit/ki/` and `tests/integration/ki/`
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
