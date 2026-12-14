# Epic: Ereignisse (klein)

> **Layer**: Feature
> **GDD**: design/gdd/ereignisse.md
> **Architecture Module**: `src/systeme/ereignisse/` (Feature-Fachsystem Ereignisse)
> **Status**: Ready
> **Stories**: 16 stories (16 Ready), erstellt 2026-12-14 — siehe Tabelle „Stories“
> **Control Manifest**: Version 2026-12-12
> **Governing ADRs**: ADR-0001, ADR-0004, ADR-0005, ADR-0006, ADR-0007, ADR-0008
> **Engine Risk**: HIGH (alle governing ADRs HIGH; Godot 4.7.2, Knowledge Risk HIGH laut `docs/engine-reference/godot/VERSION.md`)
> **Requirements covered by Accepted ADRs**: 11 / 12

## Overview

Dieses Epic baut unter `src/systeme/ereignisse/` das Fachsystem, das etwa einmal am Spieltag einen benannten Anlass an einem Hafen plant, etwa eine Hafenmesse, eine Ernte oder einen Hafenstreik. Das Stammobjekt „Weltplan“ zieht jedes Ereignis 49 Stunden vor Beginn aus dem Welt-Seed; ab dann stehen Hafen, Anlass, Stärke und Dauer im Zustandsabschnitt `ereignisse`. Zu Beginn setzt das System über `nachfrage_faktor` bei Fracht und Nachfrage für 1 bis 3,5 Tage einen Schub oder eine Flaute, am Ende hebt es ihn auf. Ob, wo, wann und wie stark ein Ereignis eintritt, hängt nur von Seed, Zeit und Regeldaten ab, nie vom Netz einer Reederei. Deshalb sehen Prognose-Forks und Kontrollverläufe des Nachweises dieselben Ereignisse. Die drei Ereignisarten gehen in den Ereignisstrom für Zeitraffer und Logbuch; die Ankündigung als Winkel auf der Karte baut das Presentation-Epic der Karte.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge | Ereigniswarteschlange, Ganzzahl-Pflicht, Kommando-Log mit Eingriffs-IDs, Fork und Kontrollverläufe im Kern. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. Deckt TR-ereignisse-004 und -008. | HIGH |
| ADR-0004: Regeldaten, Weltdaten und Datenformat | Regeldaten Klasse A und Stellschrauben Klasse B, Ladeprüfung mit Kreuzprüfungen, eigener Zahlenparser statt JSON-Zahlen. Deckt TR-ereignisse-005. | HIGH (JSON-Verhalten; MEDIUM für den Rest) |
| ADR-0005: Fachsystem-Modulvertrag | `@abstract`-Basisklasse `Fachsystem`, Registrierung, Zustandsabschnitt, Kommandoprüfung und -anwendung, Lesesichten, synchrone Fachaufrufe, Besitzer und `quelle`. Deckt TR-ereignisse-001, -002, -003, -006, -007, -008 und -011; trägt nur teilweise zu TR-ereignisse-010 bei. | HIGH |
| ADR-0006: Prognose- und Nachweis-Pipeline (Kontrollverläufe) | Forks der Prognose, Kontrollverläufe des Nachweises, Aufträge, Verdrängung und Ablagen in den Verwaltungsdaten. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. Deckt TR-ereignisse-004. | HIGH |
| ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand | Lesesichten als einziger Leseweg der Darstellung, Inhalt des Ereignisstroms, Antwortbudgets. Deckt TR-ereignisse-009. | HIGH |
| ADR-0008: Test- und Messinfrastruktur | gdUnit4 headless, Fakes, Fließkomma-Scan, Test-Seams, Golden-Run und Sonden. Deckt TR-ereignisse-011 und -012. | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-ereignisse-001 | Ein Stammobjekt „Weltplan“ (Besitzer 0, Bereich 1) nach den Häfen; seine `quelle` ist Quelle aller Ereignisse und Ziehungen des Systems (Z.25). | ADR-0005 ✅ |
| TR-ereignisse-002 | Drei Ereignisarten `ereignis_planen` (Phase 3), `ereignis_beginn`, `ereignis_ende` (Phase 4), Phasen aus der Regeldatei; Ereignisse tragen keine Tag-Liste (Z.26, AC-9 Z.359). | ADR-0005 ✅ |
| TR-ereignisse-003 | Fünf Ziehungen je Planung über `zufall_wert`/`zufall_bereich` mit Index `8·k + i`, streng steigend je Quelle und Ereignisart; Ziehungen laufen auch ohne freien Hafen (Z.27, Formel Z.70–84). | ADR-0005 ✅ |
| TR-ereignisse-004 | Unabhängig von Spieler- und KI-Kommandos: Kontrollverläufe (Welt-Seed) sehen dieselben Ereignisse; einzige Ausnahme ist eine Verschiebung durch `ereignisse_je_sekunde_max` (Z.34, Z.208, Z.215, AC-25 Z.409). | ADR-0001 Entscheidung 1 (Überlauf nach t + 1); ADR-0006 Guidelines ✅ |
| TR-ereignisse-005 | `vorlauf_s` (176 400, Klasse A) > `horizont_s` (172 800, Klasse B) als Querprüfung von Klasse A gegen Klasse B (INV-2): Verletzt `vorlauf_s` sie schon gegen die Vorgabe von `horizont_s`, sind die Regeldaten ungültig und das Spiel startet nicht; verletzt erst die aktive Klasse-B-Datei sie, wird diese ganz abgelehnt, die Vorgaben gelten, ein Protokolleintrag entsteht und das Spiel startet. Ein Prognose-Fork zieht nur Ereignisse jenseits seines Horizonts (Z.30, Z.186, Z.188–195, AC-26 Z.410; ADR-0004 Abschnitte 5 und 6). | ADR-0004 ✅ |
| TR-ereignisse-006 | Beginn ruft `nachfrage_faktor(hafen, faktor_pm, dauer_s)` bei Fracht und Nachfrage; Ablehnung → sofort Beendet, eigener Fehlerzähler +1 (Z.31, Z.210). | ADR-0005 ✅ |
| TR-ereignisse-007 | Zustand `ereignisse` v1 (Weltplan-`quelle`, k, nächste Planung, Ereignisliste, eigener Fehlerzähler F), in der Prüfsumme; Aufräumen nur in `ereignis_planen` (Z.32, Z.36, AC-28 Z.412). | ADR-0005 §2, §13 (Z.269) ✅ |
| TR-ereignisse-008 | Lesesicht (Angekündigt, Aktiv, Beendet bis `nachlauf_s`) auch im Fork; die KI liest sie nicht (Z.37). | ADR-0005 §7 (Z.192); ADR-0001 E4 ✅ |
| TR-ereignisse-009 | Alle drei Ereignisarten im Ereignisstrom für Zeitraffer und Logbuch (Z.38, Z.247). | ADR-0007 §3 (Inhalt des Ereignisstroms: `ereignis_*`) ✅ |
| TR-ereignisse-010 | Kosten etwa 3 Kern-Ereignisse und 15 Ziehungen je Spieltag, vernachlässigbar gegen 26 000 Ereignisse je Tag (Z.197). | ADR-0005 §12 — Kosten plausibel klein, aber Ereignisbudget je System bewusst ungemessen und unverteilt. ⚠️ teilweise, kein Accepted-ADR deckt sie ganz |
| TR-ereignisse-011 | Test-Seams im Kern: `ereignisse_setzen(...)`, Lesezugriff auf k, F und den Terminkalender, Schalter „`ereignis_planen` aus“ nur im Test-Fork, einstellbare Höchstzahl je Sekunde (Z.321, AC-26, AC-30). | ADR-0008, ADR-0005 ✅ |
| TR-ereignisse-012 | Nachholen in einem Aufruf ergibt dieselbe P, denselben Abschnitt und denselben Ereignisstrom wie Sekunde-für-Sekunde-Rechnen; Laden in frische Instanz identisch (AC-18 Z.368, AC-27 Z.411, AC-28 Z.412). | ADR-0008 ✅ |

Abdeckung: 11 von 12 aktiven Anforderungen dieses Epics sind durch Accepted-ADRs gedeckt, 1 ist nur teilweise gedeckt (Quelle: `docs/architecture/requirements-traceability.md`, Stand 2026-12-11; Anforderungstexte aus `docs/architecture/tr-registry.yaml`).

## Untraced Requirements

- **TR-ereignisse-010** (Ereigniskosten je Spieltag, teilweise gedeckt): ADR-0005 §12 hält die Kosten für plausibel klein, verteilt das gemeinsame Ereignisbudget aber nicht auf die Systeme und misst es nicht. Wie bei TR-fracht-010 misst die betroffene Story den Anteil über ihre Abnahmekriterien mit der Sonde aus ADR-0008 §7; eine eigene ADR ist nicht vorgesehen. Bei `workflow: standard` ist das für eine Feature-Anforderung ein Hinweis, keine Sperre.

## Offene Punkte vor Stories

- Das GDD hat keine offene Frage mit einer Frist vor Epics oder vor Stories.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | [Regeldaten `ereignisse` laden und prüfen](story-001-regeldaten-laden-und-pruefen.md) | Logic | Ready | ADR-0004 |
| 002 | [Modulhülle, Ereignisarten und Anmeldung](story-002-modulhuelle-api-und-anmeldung.md) | Logic | Ready | ADR-0005 |
| 003 | [Testgerüst: `EV-R0`, `FN-Double`, Test-Seams](story-003-testgeruest-fixtures-und-doubles.md) | Config/Data | Ready | ADR-0008, ADR-0005 |
| 004 | [Formeln `ereignis_index` und `hafen_wahl`](story-004-formeln-index-und-hafenwahl.md) | Logic | Ready | ADR-0005, ADR-0001 |
| 005 | [Formeln `anlass_wahl`, `faktor_dauer`, `abstand_plan`](story-005-formeln-anlass-faktor-abstand.md) | Logic | Ready | ADR-0005, ADR-0004 |
| 006 | [Zustandsabschnitt `ereignisse` v1](story-006-zustandsabschnitt-schreiben-lesen.md) | Logic | Ready | ADR-0005 |
| 007 | [Weltplan, erste Planung und `ereignis_planen`](story-007-weltplan-und-planen.md) | Logic | Ready | ADR-0005, ADR-0001 |
| 008 | [`ereignis_beginn`, `ereignis_ende` und Aufräumen](story-008-beginn-ende-und-aufraeumen.md) | Logic | Complete | ADR-0005 |
| 009 | [Lesesicht und Ereignisstrom](story-009-lesesicht-und-ereignisstrom.md) | Logic | Complete | ADR-0005, ADR-0007 |
| 010 | [Verteilung, Höchstzahl je Sekunde, Grenze von k](story-010-verteilung-hoechstzahl-und-k-grenze.md) | Logic | Complete | ADR-0001, ADR-0005 |
| 011 | [Kosten je Spieltag: Anzahl und Sonde](story-011-kosten-je-spieltag.md) | Logic | Complete | ADR-0005, ADR-0008 |
| 012 | [Testvektor und statische Prüfung](story-012-testvektor-und-statische-pruefung.md) | Logic | Complete | ADR-0001, ADR-0008 |
| 013 | [Integration: echte Fracht und geänderte Daten](story-013-integration-fracht-und-datenwechsel.md) | Integration | Complete | ADR-0005, ADR-0004 |
| 014 | [Integration: Unabhängigkeit und Determinismus](story-014-integration-unabhaengigkeit-und-determinismus.md) | Integration | Complete | ADR-0001, ADR-0008 |
| 015 | [Integration: Nachholen und Spielstand laden](story-015-integration-nachholen-und-laden.md) | Integration | Complete | ADR-0008, ADR-0005 |
| 016 | [Integration: Kontrollverlauf und Prognose-Fork](story-016-integration-nachweis-und-prognose.md) | Integration | Complete | ADR-0006, ADR-0001 |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/ereignisse.md verified; criteria that only concern the display are verified together with the Presentation epic that owns the screen (`/create-stories` assigns them)
- Logic and Integration stories have passing tests in `tests/unit/ereignisse/` and `tests/integration/ereignisse/`
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
