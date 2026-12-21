# Epic: Test-Messung

> **Layer**: Feature
> **GDD**: design/gdd/test-messung.md
> **Architecture Module**: `src/systeme/messung/` (Feature-Fachsystem Test-Messung)
> **Status**: Ready
> **Stories**: 14 stories (12 Ready, 2 Blocked) — siehe Abschnitt Stories
> **Control Manifest**: Version 2026-12-12
> **Governing ADRs**: ADR-0002, ADR-0003, ADR-0004, ADR-0005, ADR-0007, ADR-0008
> **Engine Risk**: HIGH (alle governing ADRs HIGH; Godot 4.7.2, Knowledge Risk HIGH laut `docs/engine-reference/godot/VERSION.md`)
> **Requirements covered by Accepted ADRs**: 8 / 11

## Overview

Dieses Epic baut unter `src/systeme/messung/` die Messschicht für den Echtzeit-Test. Sie läuft nur auf der Host-Seite und schreibt unsichtbar in den reservierten Abschnitt `messung` jedes Platzes, außerhalb der Prüfsumme des Simulationszustands und mit höchstens 14 072 B. Je Besuch hält ein Besuchssatz Wanduhr in UTC, Zeitzonen-Offset, Build-Kennung, Stilmaß und erschlossene Regionen fest; je Eingriff übernimmt sie Prognose-Stufe und Ergebnis-Stufe aus dem Nachweis, sobald dessen Fenster bereit ist. Sie schreibt nie in Simulationszustand, Log oder Journal und sendet kein Kommando. Das Spiel zeigt aus der Messung nichts an; nur „Messung teilen“ gibt die Rohdaten als kompaktes JSON `LWME` aus. Damit sind die Abbruchkriterien 2 (Prognose-Richtung) und 4 (Rückkehr an mindestens 10 von 14 Tagen) ohne Server messbar.

**Schicht.** Die Quick reference des GDD nennt `Polish`, der Systems-Index die Kategorie Meta. Dieses Epic folgt der System Layer Map in `docs/architecture/architecture.md`, die Test-Messung in die Feature-Schicht legt.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0002: Spielstand und Speicher-Port | Zustandsabschnitte im Format `LWSS`, Verwaltungsdaten außerhalb der Prüfsumme, Migration und Ladefolge. Accepted mit Klausel „WebKit-Rollback-Test“. Deckt TR-messung-003, -004 und -011; trägt nur teilweise zu TR-messung-007 bei. | HIGH |
| ADR-0003: Host, Hauptschleife und Web-Plattform | Hauptschleife, Uhr, Scheibenbudget und Web-Verhalten; Host-Eingänge wie Wanduhr und Build-Kennung. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. Deckt TR-messung-002; trägt nur teilweise zu TR-messung-009 bei. | HIGH |
| ADR-0004: Regeldaten, Weltdaten und Datenformat | Regeldaten Klasse A und Stellschrauben Klasse B, Ladeprüfung mit Kreuzprüfungen, eigener Zahlenparser statt JSON-Zahlen. Deckt TR-messung-005; trägt nur teilweise zu TR-messung-007 bei. | HIGH (JSON-Verhalten; MEDIUM für den Rest) |
| ADR-0005: Fachsystem-Modulvertrag | `@abstract`-Basisklasse `Fachsystem`, Registrierung, Zustandsabschnitt, Kommandoprüfung und -anwendung, Lesesichten, synchrone Fachaufrufe, Besitzer und `quelle`. Deckt TR-messung-001, -003 und -004. | HIGH |
| ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand | Lesesichten als einziger Leseweg der Darstellung, Inhalt des Ereignisstroms, Antwortbudgets. Deckt TR-messung-001, -006 und -010. | HIGH |
| ADR-0008: Test- und Messinfrastruktur | gdUnit4 headless, Fakes, Fließkomma-Scan, Test-Seams, Golden-Run und Sonden. Deckt TR-messung-001 und -010; trägt nur teilweise zu TR-messung-008 und -009 bei. | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-messung-001 | Die Messung läuft nur auf der Host-Seite. Sie schreibt nie in Simulationszustand, Log oder Journal und vergibt keine Kommandos. Ein Architektur-Scan findet 0 Aufrufe von `KommandoPort` oder von Kern-Schreibern; Aufrufe von `LesesichtPort.log_lesen` sind erlaubt und zählen als Lesen (ADR-0007 Abschnitt 4). | ADR-0005, ADR-0008, ADR-0007 ✅ |
| TR-messung-002 | Host-Eingänge: Wanduhr UTC, Zeitzonen-Offset (Web: `Date.getTimezoneOffset`, Vorzeichen umgekehrt, fehlt er, gilt 0) und Build-Kennung. Der Kern sieht keine Wanduhr. | ADR-0003 ✅ |
| TR-messung-003 | Ein Besuchssatz entsteht bei einem von drei Auslösern (Öffnen, Live nach neuer Welt, Import ohne Öffnen). Er wird vor dem Sicherungspunkt am Ende des Nachholens angehängt, nicht erst beim Verstecken. | ADR-0005 §7 (Schreibweg, Zeitpunkt); ADR-0002 §15 (`EigenabschnittQuelle`, 2026-12-11) ✅ |
| TR-messung-004 | Der Abschnitt `messung` (v1) hat höchstens 14 072 B binär. Er liegt außerhalb der Prüfsumme des Simulationszustands und in der Datenprüfsumme, reist mit `LWEX` und wird bei neuer Welt übernommen (L206). | ADR-0005 §7 (Schreibweg); ADR-0002 §15 und §16 Schritt 4 (`EigenabschnittQuelle`; nach der Gründung `laden(wert)` mit dem Wert aus `neue_welt_wert()` vor `welt_angelegt`, Commit 24e22d57, I4 im Re-Review 2026-12-11 bestätigt). Altmessdaten aus L4 bis L6 bleiben die bekannte Lücke K2 ✅ |
| TR-messung-005 | Die Schalter (`messung_aktiv`, `*_max`, `test_tage`) sind Klasse-B-Daten außerhalb der Regeldaten-Version. Ein Umschalten ändert weder Version noch Zwischenstände. | ADR-0004 §1 L86–87 ✅ |
| TR-messung-006 | Lesezugriffe: die Nachweis-Lesesicht bei Bereit, die Prognose-Ablage („vollständig“ je Eingriffs-ID), Investitionen (`hub_pm`, Regionen) und Käufe nach `t_i` für Status 3 über `LesesichtPort.log_lesen(ab_index, max_n)`, die Kopien der Log-Einträge mit Spielzeit liefert (ADR-0007 Abschnitt 4). | ADR-0007 ✅ |
| TR-messung-007 | „Messung teilen“ erzeugt kompaktes JSON `LWME` v1 (≤ 37 612 B beim Start), mit „Als Text kopieren“ (Zwischenablage) und „Datei teilen“ (`.json`). Große Ganzzahlen dürfen dabei nicht als Float verloren gehen (Spike 1 L32). | ADR-0002 §13 (`download_buffer` aus Tipp); ADR-0004 §2 — Datei-Download-Muster vorhanden; Zwischenablage, Teilen-API und int64-sichere `LWME`-Kodierung nicht entschieden. ⚠️ teilweise, kein Accepted-ADR deckt sie ganz |
| TR-messung-008 | Budget auf dem Referenzgerät: Teilen ≤ 100 ms, Übernahme eines Fensters mit 3 Eingriffen ≤ 1 ms (Maximum aus 20 Läufen). | ADR-0008 §7/§8 (Sonden, Messung in der Story) — Messwerkzeug vorhanden; Budget 100 ms/1 ms in keiner ADR, Teilen im Hauptthread ohne Scheibenplanung. ⚠️ teilweise, kein Accepted-ADR deckt sie ganz |
| TR-messung-009 | Der Export-Build muss eine Versionskennung (≤ 32 B) setzen, die das Spiel zur Laufzeit lesen kann. | ADR-0003 L273 → ADR-0008 L138 — Build-Kennung als Host-Eingang benannt; wie der Export sie setzt, regelt keine ADR, „Build und Auslieferung“ nennt sie nicht. ⚠️ teilweise, kein Accepted-ADR deckt sie ganz |
| TR-messung-010 | Das Spiel zeigt aus der Messung nichts an: keinen Tageszähler, keine Quote, kein Prozent, keine Serie. Ein Schlüssel-Scan der Texttabelle prüft das. | ADR-0007 §4; ADR-0008 §4 Scans ✅ |
| TR-messung-011 | Versionierung: Ist die Version von `messung` höher als die des Builds, heißt es „Bitte aktualisieren“. Ist sie kleiner, laufen die Migrationen der Messung. | ADR-0002 §8 (zu neue Abschnittsversion) ✅ |

Abdeckung: 8 von 11 aktiven Anforderungen dieses Epics sind durch Accepted-ADRs gedeckt, 3 sind nur teilweise gedeckt (Quelle: `docs/architecture/requirements-traceability.md`, Stand 2026-12-11; Anforderungstexte aus `docs/architecture/tr-registry.yaml`).

## Untraced Requirements

- **TR-messung-007** („Messung teilen“, `LWME`, teilweise gedeckt): ADR-0002 §13 und ADR-0004 §2 liefern das Muster für den Datei-Download. Zwischenablage, Teilen-API und eine int64-sichere Kodierung von `LWME` entscheidet keine ADR.
- **TR-messung-008** (Budget Teilen ≤ 100 ms, Übernahme ≤ 1 ms, teilweise gedeckt): ADR-0008 §7 und §8 liefern Sonden und Messwerkzeug; das Budget selbst steht in keiner ADR, und Teilen läuft im Hauptthread ohne Scheibenplanung.
- **TR-messung-009** (Versionskennung im Export-Build, teilweise gedeckt): ADR-0003 und ADR-0008 nennen die Build-Kennung als Host-Eingang; wie der Export sie setzt, regelt keine ADR. `docs/architecture/architecture.md` sieht für „Build und Auslieferung“ eine spätere ADR vor, nennt die Kennung dort aber nicht.

Bei `workflow: standard` sind das für Feature-Anforderungen Hinweise, keine Sperre. Die betroffenen Stories werden ohne governing ADR für diesen Teil geschrieben; vor ihnen kann `/architecture-decision` die Lücke schließen.

## Offene Punkte vor Stories

- Das GDD hat keine offene Frage mit einer Frist vor Epics oder vor Stories. Der Rest-Blocker B1 aus dem Re-Review vom 2026-11-17 ist laut Status-Zeile behoben.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | [Abschnitt `messung` v1 und `MessungQuelle`](story-001-abschnitt-messung-v1-und-quelle.md) | Logic | Complete | ADR-0002, ADR-0005 |
| 002 | [Klasse-B-Schalter und Zustand Aus](story-002-klasse-b-schalter-und-aus-zustand.md) | Logic | Complete | ADR-0004 |
| 003 | [Besuchssatz und Teststart](story-003-besuchssatz-und-teststart.md) | Logic | Complete | ADR-0003, ADR-0005, ADR-0002 |
| 004 | [Build-Liste und Listengrenzen](story-004-build-liste-und-listengrenzen.md) | Logic | Complete | ADR-0002, ADR-0004 |
| 005 | [Eingriffssätze bei Bereit](story-005-eingriffssaetze-bei-bereit.md) | Logic | Complete | ADR-0007, ADR-0005 |
| 006 | [Status 3 bei Kauf im Fenster](story-006-status-3-kauf-im-fenster.md) | Logic | Complete | ADR-0007, ADR-0005 |
| 007 | [Besuchsauslöser im Host und Sicherung](story-007-besuchsausloeser-und-sicherung.md) | Integration | In Progress | ADR-0005, ADR-0002, ADR-0003 |
| 008 | [Neue Welt, Import, Absturz und alter Stand](story-008-welt-import-absturz-alter-stand.md) | Integration | In Progress | ADR-0002, ADR-0005, ADR-0007 |
| 009 | [Rückwirkungsfreiheit und Architektur-Scan](story-009-rueckwirkungsfreiheit.md) | Integration | Complete | ADR-0005, ADR-0008, ADR-0007 |
| 010 | [`LWME`-Text bauen](story-010-lwme-text-bauen.md) | Logic | Complete | ADR-0004, ADR-0002 |
| 011 | [Menüpunkt und Sheet „Messung teilen“](story-011-menue-und-sheet-messung-teilen.md) | UI | Blocked (TR-messung-007: Zwischenablage und Teilen-API ohne ADR) | ADR-0007, ADR-0008, ADR-0002 |
| 012 | [Auswertungswerkzeug: Testtag und Rückkehr-Tage](story-012-auswertung-rueckkehr-tage.md) | Logic | Complete | ADR-0008, ADR-0004 |
| 013 | [Auswertungswerkzeug: Trefferquote und Runden je Build](story-013-auswertung-trefferquote-und-runden.md) | Logic | Complete | ADR-0008, ADR-0004 |
| 014 | [Budget auf dem Referenzgerät](story-014-budget-auf-dem-referenzgeraet.md) | Integration | Blocked (TR-messung-008: Budget ohne ADR) | ADR-0008 |

TR-messung-009 (Versionskennung im Export) ist schon mit `production/epics/host/story-003-build-kennung-im-export.md` umgesetzt (Complete); TR-messung-002 liefert `production/epics/host/story-005-host-eingaenge-zeitzone-build-kennung.md`. Testpfade folgen dem Modul-Kürzel: `tests/unit/messung/` und `tests/integration/messung/` (das GDD nennt `test-messung/`).

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/test-messung.md verified; criteria that only concern the display are verified together with the Presentation epic that owns the screen (`/create-stories` assigns them)
- Logic and Integration stories have passing tests in `tests/unit/messung/` and `tests/integration/messung/`
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
