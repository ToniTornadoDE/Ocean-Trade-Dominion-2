# Epic: Einstieg

> **Layer**: Presentation
> **GDD**: design/gdd/einstieg.md
> **Architecture Module**: `src/anzeige/einstieg/` (Ablaufsteuerung beim Start, `docs/architecture/architecture.md` Tabelle der Module); dazu der Produktionsaufrufer des Spielstarts in `src/host/host.gd` (ADR-0003 §2)
> **Status**: Ready
> **Stories**: 11 angelegt (story-001 bis story-010: 10 Complete; story-011 In Progress; Stand 2026-12-22); weitere über `/create-stories einstieg`, sobald die Epics Karte und Netzdarstellung, Entscheidungs-Oberfläche sowie Zeitraffer, Rückkehr, Logbuch Stories haben
> **Control Manifest**: Version 2026-12-16
> **Governing ADRs**: ADR-0002, ADR-0003, ADR-0005, ADR-0007, ADR-0008, ADR-0009, ADR-0010, ADR-0012, ADR-0013 (Accepted; ADR-0009, -0010, -0012, -0013 seit 2026-12-19)
> **Engine Risk**: HIGH (ADR-0003 und ADR-0007 Knowledge Risk HIGH; Godot 4.7.2 laut `docs/engine-reference/godot/VERSION.md`)
> **Requirements**: TR-einstieg-001 bis TR-einstieg-010 (`docs/architecture/tr-registry.yaml`, beim Anlegen der Stories frisch lesen)
> **Angelegt**: 2026-12-16 durch producer (Aufgabe S21-A1, Vorschlag `production/sprints/sprint-020-vorschlag-epic-einstieg.md`; Befunde B2, B23, B32 und B10/B29)

## Overview

Das Epic baut die Ablaufsteuerung beim Start aus dem GDD Einstieg: Sie liest das Ladeergebnis des Spielstands (L1 bis L10, Einstieg Regel 2) und den Kontext Safari-Tab oder Home-Screen-App und zeigt danach genau einen Bildschirm, nämlich Installationsanleitung, Gründungsblatt, Meldung des Spielstands oder Karte. Nach der Gründung führt der Einstieg in zwei Teilen bis zum ersten bearbeiteten Brennpunkt. Er sendet keine Kommandos und liest nur Lesesichten (ADR-0005 §7, ADR-0007 §2); sein Fortschritt liegt im eigenen Abschnitt `einstieg` außerhalb der Prüfsumme des Simulationszustands (ADR-0002 §15).

Technisch ist der Einstieg auch die Stelle, an der das ausgelieferte Spiel den echten Spielstart auslöst. Heute setzt kein Produktionscode `Host.Eingaben.systeme_starten`, und die Hauptszene `src/host/host.tscn` ruft `Host.starten` nicht (Befunde B2 und B23 aus Sprint 19; host/026 AC-5 entfiel deshalb). Die ersten Stories schließen diese Lücke, bevor ein Bildschirm entsteht. Danach folgen Ladebildschirm, Verteilung, Ohne-Speicher-Weg und die Verdrahtung des Brennpunkte-Adapters im Host (B10, B29), die Teil 2 braucht.

**Layer.** Das GDD nennt in seiner Kurzreferenz `Polish`; die Architektur ordnet den Einstieg der Presentation-Schicht zu. Das Epic folgt der Architektur.

**Noch nicht zerlegt.** Teil 1 (GDD AC-5 bis AC-8), Wiederholen (AC-13), Umzug (AC-14), Unterbrechungen (AC-15, AC-16, AC-20), Querformat (AC-21), Textgröße (AC-25), Querschnitt-Belege (AC-6, AC-23) und der Teil-2-Ablauf nach dem Start (AC-11, AC-17 bis AC-19) brauchen die Karte (Rufe „Einstieg“, „Welt“, Rechtecke), die Entscheidungs-Oberfläche (Zustände Ruhe und Folge, „Hervorheben“, `EingabeSperre`, TR-einstieg-008) und Zeitraffer, Rückkehr, Logbuch (Lauf). Diese Epics haben noch keine Stories.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0002: Spielstand und Speicher-Port | `LadeErgebnis.code` L1 bis L10 über `geladen`; §15 `EigenabschnittQuelle` für `einstieg`; §17 L10 nach zweitem gescheitertem Beanspruchen, danach kein Schreiben bis zum Neuladen. | HIGH |
| ADR-0003: Host, Hauptschleife und Web-Plattform | Der Host ist Wurzel der Hauptszene und einziger Ort für `OS`, `Time`, `JavaScriptBridge`; meldet vor `laden_starten` die Eigenabschnitt-Quellen und den Nachweis an; Gründung über `gruendung_bestaetigen`. | HIGH |
| ADR-0005: Fachsystem-Modulvertrag | Einstieg ist Nicht-Sender (§7); Schreibweg in den eigenen Abschnitt; Register-Adapter lesen über das `LesesichtRegister` (§3, §8). Offene Frage 2 (Leseweg der Klasse-B-Werte des Nachweises zum Einstieg) ist durch ADR-0013 entschieden. | HIGH |
| ADR-0013: Schließzeiten des Nachweises für die Darstellung | Der Lader baut `NachweisSchliesszeiten` aus den Stellschrauben des Nachweises, der Host übergibt es beim Aufbau an den Einstieg; der Einstieg rechnet die Wartezeit daraus (`halten_ms` + `max_zwei_fenster_ms`, 0 bei reduzierter Bewegung). | LOW |
| ADR-0007: Darstellung, Lesesichten und Ereignisstrom | Darstellung liest je Bild einen Snapshot über `LesesichtPort`; Einstieg hält nie `KommandoPort`; zentrale `EingabeSperre` (§7). | HIGH |
| ADR-0008: Test- und Messinfrastruktur | gdUnit4 headless, Fakes, Architektur-Scan, Golden-Run für Determinismus. | HIGH |
| ADR-0009: Web-Plattform-Bündel | §6 iOS- und App-Erkennung, §11 Schriftskalierung bis 200 %. | HIGH |
| ADR-0010: Offline-Start, Service Worker, PWA | Manifest mit `display: standalone`, kein Install-Knopf. | HIGH |
| ADR-0012: Build und Auslieferung | §2 Header für das Manifest (mittelbar TR-einstieg-004). | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-einstieg-001 | Ladebildschirm statisch bis zum Ladeergebnis, ohne Bewegung und Bedienelement; Ladezeit-Vorgabe fehlt (O12) | ADR-0002 (Constraints), ADR-0007 ✅ (Ladezeit-Vorgabe offen) |
| TR-einstieg-002 | Verteilung auf genau einen Bildschirm nach L1 bis L10 und Tab oder App | ADR-0002 ✅ |
| TR-einstieg-003 | Host erkennt Tab gegen App und iOS gegen andere | ADR-0009 ✅ |
| TR-einstieg-004 | Anleitung ohne Install-Knopf, Manifest `display: standalone`, Umzug nur über Export und Import | ADR-0010, ADR-0012 ✅ |
| TR-einstieg-005 | Speichern nicht möglich (L10): Sheet, Gründungsblatt, Welt nur im Arbeitsspeicher, Zustand Ohne Speicher | ADR-0002 §9 Schritt 2, §17 ✅ |
| TR-einstieg-006 | Abschnitt `einstieg` außerhalb der Simulationsprüfsumme, in der Datenprüfsumme; fehlt er, gilt false, false | ADR-0002 §15, ADR-0005 §7 ✅ |
| TR-einstieg-007 | Einstieg sendet keine Kommandos; Lauf mit und ohne Einstieg gleich | ADR-0005 §7, ADR-0007 §2 ✅ |
| TR-einstieg-008 | Zentrale Eingabe-Sperre während eines Schritts | ADR-0007 §7 ✅ |
| TR-einstieg-009 | Startbedingung Teil 2; Wartezeit aus `schliessen_halten_ms`, `schliessen_max_ms` des Nachweises | ADR-0013 ✅ (seit 2026-12-19) |
| TR-einstieg-010 | Text skaliert mit der Systemschrift bis 200 % | ADR-0009 ✅ |

**Untraced Requirements**: keine. TR-einstieg-009 ist seit der Annahme von ADR-0013 am 2026-12-19 abgedeckt. TR-einstieg-003, -004, -010 sind seit der Annahme von ADR-0009, -0010, -0012 am 2026-12-19 abgedeckt.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Hauptszene startet die Fachsysteme | Integration | Complete | ADR-0003 |
| 002 | Eigener Abschnitt `einstieg` und Ladebeginn im Produktionsstart | Integration | Complete | ADR-0002 |
| 003 | Ladebildschirm bis zum Ladeergebnis | UI | Complete | ADR-0007 |
| 004 | Verteilung L1 bis L10 nach Tab oder App | Logic | Complete | ADR-0002 |
| 005 | Speichern nicht möglich (L10) und Zustand Ohne Speicher | Integration | Complete | ADR-0002 |
| 006 | Brennpunkte-Adapter im Host verdrahten | Integration | Complete | ADR-0005 |
| 007 | Einstieg sendet keine Kommandos | Logic | Complete | ADR-0007 |
| 008 | Installationsanleitung im Tab | UI | Complete | ADR-0009 |
| 009 | Startbedingung von Teil 2 | Logic | Complete | ADR-0013, ADR-0007 |
| 010 | Übernahme nach der Gründung | Integration | Complete | ADR-0002 |
| 011 | Meldungen nach dem Laden | UI | In Progress | ADR-0002, ADR-0009 |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/einstieg.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
- Befunde B2, B23 und B32 (Sprint 19 und 20) sowie B10 und B29 geschlossen
