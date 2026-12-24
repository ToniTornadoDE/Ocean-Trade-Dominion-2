# Epic: Einstieg

> **Layer**: Presentation
> **GDD**: design/gdd/einstieg.md
> **Architecture Module**: `src/anzeige/einstieg/` (Ablaufsteuerung beim Start, `docs/architecture/architecture.md` Tabelle der Module); dazu der Produktionsaufrufer des Spielstarts in `src/host/host.gd` (ADR-0003 §2)
> **Status**: In Progress
> **Stories**: 36 angelegt (001 bis 018 und 020 Complete; 019, 021 und 022 In Progress; 023, 024, 025 und 027 In Review; 026 Ready, 028 bis 036 Blocked, nur durch andere Stories; Stand 2026-12-24)
> **Control Manifest**: Version 2026-12-16
> **Governing ADRs**: ADR-0002, ADR-0003, ADR-0005, ADR-0007, ADR-0008, ADR-0009, ADR-0010, ADR-0012, ADR-0013 (Accepted; ADR-0009, -0010, -0012, -0013 seit 2026-12-19)
> **Engine Risk**: HIGH (ADR-0003 und ADR-0007 Knowledge Risk HIGH; Godot 4.7.2 laut `docs/engine-reference/godot/VERSION.md`)
> **Requirements**: TR-einstieg-001 bis TR-einstieg-015 (`docs/architecture/tr-registry.yaml`, beim Anlegen der Stories frisch lesen)
> **Angelegt**: 2026-12-16 durch producer (Aufgabe S21-A1, Vorschlag `production/sprints/sprint-020-vorschlag-epic-einstieg.md`; Befunde B2, B23, B32 und B10/B29)

## Overview

Das Epic baut die Ablaufsteuerung beim Start aus dem GDD Einstieg: Sie liest das Ladeergebnis des Spielstands (L1 bis L10, Einstieg Regel 2) und den Kontext Safari-Tab oder Home-Screen-App und zeigt danach genau einen Bildschirm, nämlich Installationsanleitung, Gründungsblatt, Meldung des Spielstands oder Karte. Nach der Gründung führt der Einstieg in zwei Teilen bis zum ersten bearbeiteten Brennpunkt. Er sendet keine Kommandos und liest nur Lesesichten (ADR-0005 §7, ADR-0007 §2); sein Fortschritt liegt im eigenen Abschnitt `einstieg` außerhalb der Prüfsumme des Simulationszustands (ADR-0002 §15).

Technisch ist der Einstieg auch die Stelle, an der das ausgelieferte Spiel den echten Spielstart auslöst. Heute setzt kein Produktionscode `Host.Eingaben.systeme_starten`, und die Hauptszene `src/host/host.tscn` ruft `Host.starten` nicht (Befunde B2 und B23 aus Sprint 19; host/026 AC-5 entfiel deshalb). Die ersten Stories schließen diese Lücke, bevor ein Bildschirm entsteht. Danach folgen Ladebildschirm, Verteilung, Ohne-Speicher-Weg und die Verdrahtung des Brennpunkte-Adapters im Host (B10, B29), die Teil 2 braucht.

**Layer.** Das GDD nennt in seiner Kurzreferenz `Polish`; die Architektur ordnet den Einstieg der Presentation-Schicht zu. Das Epic folgt der Architektur.

**Geführter Teil.** Die Stories 001 bis 011 decken den Start bis zur Gründung und die Meldungen ab, nicht die Führung selbst. Nach der Gründung sieht ein neuer Spieler deshalb nur die Karte (Beleg: `production/qa/evidence/einstieg-teil1-ist-stand.md`). Die Stories 012 bis 021 (angelegt 2026-12-22) liefern Teil 1, Teil 2 und Wiederholen.

**Neuer Einstieg (2026-12-24, Entscheidung des Nutzers).** Baureihenfolge: 023, 024, 027, 025, 026, 034, 035, 028, 029, 030, 031, 033, 032, 036. Die Stories ersetzen die Schritte 1 bis 5 von Teil 1 durch die Eröffnung mit der ersten Fahrt und ergänzen die Ziele. 023, 024, 025 und 027 sind sofort baubar, 026 nach 025. Das erste Ziel ist „Dichterer Takt“, das zweite Schiff geht in die Fernlinie ein (GDD Regel 15; OQ-10 entschieden). 028 bis 033 hängen am Vorlauf der Gründung (simulationskern/079, investitionen/018, fracht/033, schiffe/037, ki/019, spielstand/055; die ADR-Nachträge sind seit 2026-12-24 eingetragen) und an karte/034. 034 und 035 hängen nur an 025, 026 und karte/037 und können vorher ausgeliefert werden. Die abgeschlossenen Stories 012 und 014 bis 017 sowie 020 bleiben Complete; ihr Verhalten gilt, bis 029 bis 033 es ablösen. Wo die Tabelle zwei Stories nennt, gilt die spätere für den neuen Wortlaut des Kriteriums.

| GDD-Kriterien | Story |
|---|---|
| AC-1 bis AC-4 | 001 bis 005, 008, 010, 011; AC-4 neu in 028 und 029 |
| AC-5, AC-7, AC-8 | 012, 014; neu 023, 029 |
| AC-6 | 013 (Teil 1), 019 (T2-2) |
| AC-9, AC-10 | 009 (Logik), 018 (im Spiel) |
| AC-11 | 019; Knopf „Ansehen“ 027 |
| AC-12 | 002 |
| AC-13 | 020; neu 033 |
| AC-14 | keine Story: Der Link „Spielstand importieren“ auf dem Gründungsblatt ist nur ein Platzhalter (identitaet/009 und /012 nehmen ihn aus). Der Besitzer ist zu klären. |
| AC-15, AC-16, AC-20 | 015; neu 030 |
| AC-17 | 012, neu 023 (Teil 1); 018 (T2-1) |
| AC-18, AC-19 | 018 |
| AC-21, AC-25 | 017; neu 030 (AC-21), 031 (AC-25) |
| AC-22 bis AC-24 | 021; neu 036 |
| AC-26 bis AC-29 | 022 |
| AC-30 | 028 |
| AC-31 | 023 |
| AC-32 | 031 |
| AC-33, AC-34 | 025 |
| AC-35 | 025, 034 |
| AC-36 | 026, 034 |
| AC-37 | 034 |
| AC-38 | 025, 032 |
| AC-39 | 029 (neue Welt), 033 (Rückblick) |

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
| TR-einstieg-011 | „Was ist neu“ einmal nach einem Update, Version im Geräte-Speicher | ADR-0009 §8, ADR-0012 §1 ✅ |
| TR-einstieg-012 | Host setzt den Vorlauf; die Eröffnung beginnt erst Live und nach dem Abgleiten des Blatts | ADR-0001 Entscheidung 7, ADR-0002 §15 ✅ (Nachträge 2026-12-24) |
| TR-einstieg-013 | Eröffnung E1 bis E4 mit gezeigter Zeit; Erlös und Menge aus Lesesichten | ADR-0007 §5 ✅ (Nachtrag 2026-12-24) |
| TR-einstieg-014 | Immer genau ein Ziel, aus Lesesichten abgeleitet, nichts gespeichert | ADR-0007 §2 ✅ |
| TR-einstieg-015 | Zielkarte und Zielzeile in Ruhe, sperren keine Eingabe | ADR-0007 §7 ✅ |

**Untraced Requirements**: Schrittfolge, Textkarte, Schritte von Teil 2 und Wiederholen (GDD Regeln 5, 7, 8, 10, 11, 13) sowie das Ziel ohne Speicher (Regel 17) haben keine TR-ID (Befund 2026-12-22). Vorlauf, Eröffnung, Ziele und Zielkarte stehen seit 2026-12-24 als TR-einstieg-012 bis -015 im Register. TR-einstieg-009 ist seit der Annahme von ADR-0013 am 2026-12-19 abgedeckt. TR-einstieg-003, -004, -010 sind seit der Annahme von ADR-0009, -0010, -0012 am 2026-12-19 abgedeckt.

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
| 011 | Meldungen nach dem Laden | UI | Complete | ADR-0002, ADR-0009 |
| 012 | Ablauf von Teil 1 | Logic | Complete | ADR-0007 |
| 013 | Textkarte der Führung | UI | Complete | ADR-0007, ADR-0009 |
| 014 | Teil 1 nach der Gründung im Spiel | Integration | Complete | ADR-0007, ADR-0003 |
| 015 | Teil 1 nach dem Laden und nach Unterbrechungen | Integration | Complete | ADR-0007 |
| 016 | Teil 1 ohne Speicher | Integration | Complete | ADR-0002, ADR-0007 |
| 017 | Bewegung, Querformat und Textgröße der Führung | UI | Complete | ADR-0009, ADR-0007 |
| 018 | Teil 2: Beginn und erster Schritt | Integration | Complete | ADR-0013, ADR-0007 |
| 019 | Teil 2: Prognose-Schritt und Ende | Integration | In Progress | ADR-0007 |
| 020 | Einstieg wiederholen | Integration | Complete | ADR-0007 |
| 021 | Gleichheit und Belege der Führung | Integration | In Progress | ADR-0008, ADR-0005 |
| 022 | Was ist neu und Version des Spiels | UI | In Progress | ADR-0009, ADR-0012, ADR-0007 |
| 023 | Ablauf der Eröffnung | Logic | In Review | ADR-0007 |
| 024 | Kopfzeile der Eröffnung | UI | In Review | ADR-0007, ADR-0009 |
| 025 | Zielauswahl und Fortschritt | Logic | In Review | ADR-0007 |
| 026 | Zielkarte und Zielzeile | UI | Ready | ADR-0007, ADR-0009 |
| 027 | „Ansehen“ in T2-1 | UI | In Review | ADR-0007 |
| 028 | Erste Fahrt und Besuchsgrenzen nach dem Vorlauf | Integration | Blocked | ADR-0001, ADR-0002 |
| 029 | Eröffnung im Spiel | Integration | Blocked | ADR-0007, ADR-0001 |
| 030 | Eröffnung: Laden und Unterbrechung | Integration | Blocked | ADR-0007, ADR-0002 |
| 031 | Eröffnung: reduzierte Bewegung und Textgröße | UI | Blocked | ADR-0009, ADR-0007 |
| 032 | Eröffnung und Ziel ohne Speicher | Integration | Blocked | ADR-0002, ADR-0007 |
| 033 | Rückblick über „Einstieg wiederholen“ | Integration | Blocked | ADR-0007 |
| 034 | Ziele im Spiel | Integration | Blocked | ADR-0007 |
| 035 | Vorschau im Ziel Fernlinie | Integration | Blocked | ADR-0007 |
| 036 | Gleichheit und Belege des neuen Einstiegs | Integration | Blocked | ADR-0008, ADR-0007 |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/einstieg.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
- Befunde B2, B23 und B32 (Sprint 19 und 20) sowie B10 und B29 geschlossen
