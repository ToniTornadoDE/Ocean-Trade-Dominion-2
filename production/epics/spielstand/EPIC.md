# Epic: Spielstand

> **Layer**: Foundation
> **GDD**: design/gdd/spielstand.md
> **Architecture Module**: `src/spielstand/` (Spielstand)
> **Status**: Ready
> **Stories**: 55 Stories (49 Complete, 5 In Review, 1 Blocked), siehe Tabelle „Stories“ unten (Stand 2026-12-24)

## Overview

Dieses Epic baut unter `src/spielstand/` die Speicherschicht. Sie implementiert den `SpeicherPort` des Kerns und legt die Zustandsabschnitte, Seed, Kommando-Log und Verwaltungsdaten verlustfrei und versioniert ab: im Web-Build in einer eigenen IndexedDB mit den Stores `klein`, `journal` und `plaetze` über `JavaScriptBridge`, headless und in Tests in einem Fake-Speicher mit derselben Schnittstelle. Zum Umfang gehören das kanonische Binärformat `LWSS` auf Basis des gemeinsamen Wertbaum-Kodierers, zwei Plätze im Wechsel mit Append-Journal und Generations-Wächter, die Ladepipeline in fester Reihenfolge mit Migration je Abschnitt, die Datenprüfsumme sowie Export `LWEX` und Import. Wann der Host einen Sicherungsanstoß gibt und dass Fristen nur sichtbare Zeit zählen, regelt ADR-0003; der Abbruch- und Rollback-Test in WebKit steht als Klausel im Status von ADR-0002.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0002: Spielstand und Speicher-Port | Eigene IndexedDB über `JavaScriptBridge` mit den Stores `klein`, `journal` und `plaetze`, zwei Plätze im Wechsel, Append-Journal, Generations-Wächter in derselben Transaktion, Binärformat `LWSS`, Export `LWEX`, Fake-Speicher headless. Accepted (2026-12-11) mit Klausel „WebKit-Rollback-Test“ als Risikoannahme; scheitert der Abbruchtest am iPhone, wird die ADR erneut geöffnet. | HIGH |
| ADR-0003: Host, Hauptschleife und Web-Plattform | Sicherungsanstoß beim Verstecken, Fristen wie `platz_frist_ms` zählen nur sichtbare Zeit. Deckt TR-spielstand-005 und TR-spielstand-006. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. | HIGH |
| ADR-0008: Test- und Messinfrastruktur | Fake-Speicher mit gleicher Schnittstelle headless und in Tests, `log_voll` für Golden-Run und CI. Deckt TR-spielstand-001 und TR-spielstand-011. | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-spielstand-001 | Eigene IndexedDB-Datenbank (getrennt von Godots `/userfs`) mit drei Stores `klein`, `journal`, `plaetze`; Zugriff über `JavaScriptBridge`; Fake-Speicher mit gleicher Schnittstelle headless/Tests (SP:28, SP:271-272, AC-38 SP:459). Speicherweg als ADR offen (SP:485). | ADR-0002; ADR-0008 ✅ (der Zusatz „Speicherweg als ADR offen“ im Registry-Text ist überholt, ADR-0002 entscheidet ihn) |
| TR-spielstand-002 | Kanonisches Binärformat: Kopf `LWSS` + 11 int64-LE-Felder (92 Byte; Sicherungszeit nach Spielzeit, Entscheidung des Nutzers 2026-12-09), Abschnitte nach UTF-8-Byte-Schlüssel; Wertbaum aus 5 Typen (int64, Text, Bytes, Liste, Tabelle), Tabellen nur Int- oder nur Text-Schlüssel, sortiert; Fließkomma/gemischte Schlüssel → Kodieren scheitert (SP:33-34, AC-01..04 SP:390-393). | ADR-0002 §1, §7 ✅ |
| TR-spielstand-003 | Bytegleicher Block für gleichen Zustand und gleiche Kopffelder (einschließlich der Sicherungszeit aus der Geräteuhr, Regel 4) auf jedem Gerät; die Kodierung von Wertbaum und Abschnitten hängt nicht von Gerät oder Uhr ab; kein Bitverlust über 2^53 (SP:33-34, AC-02 SP:391, AC-38 SP:459). | ADR-0002 ✅ |
| TR-spielstand-004 | Reservierte Eigenabschnitte `log`, `verwaltung` (mit `prognose`), `messung`, `einstieg`, `logbuch`; Build scheitert, wenn ein System einen davon anmeldet; diese außer `log`-Inhalt nicht in der Simulations-Prüfsumme, aber in der Datenprüfsumme (SP:35, AC-05 SP:394, AC-13 SP:413). | ADR-0002 ✅ |
| TR-spielstand-005 | Sicherungspunkte: Nachholen alle `nachhol_sicherung_s` + Ende; Live bei sichtbarem Tab nach `platz_takt_s` (120) oder `journal_platz_max` (8); Zusatzversuch beim Verstecken; nur am Ereignisrand, kein offener Journal-Eintrag, höchstens eine Platztransaktion (SP:39-43, SP:113). | ADR-0002; ADR-0003 ✅ |
| TR-spielstand-006 | Bestätigt nur bei `oncomplete`; Frist `platz_frist_ms` 5000 nur sichtbare Zeit → „nicht gesichert“, Transaktion bleibt offen, keine zweite (SP:29, SP:45, SP:173-181). | ADR-0003; ADR-0002 ✅ |
| TR-spielstand-007 | Generations-Wächter: jede Transaktion liest zuerst Wächterkopie/Generationseintrag im eigenen Store; höher → Abbruch ohne Schreiben, Zustand Gesperrt „woanders geöffnet“; Beanspruchen ist die einzige Mehr-Store-Transaktion (SP:28-29, AC-44 SP:454). | ADR-0002 ✅ |
| TR-spielstand-008 | Ladepipeline in fester Reihenfolge (ADR-0002 Abschnitt 9): (1) Lader der Weltdaten prüft Regeldaten Klasse A und B gemeinsam, bei ungültiger Klasse A Ende ohne Schreiben, auch ohne Generation → (2) Generation beanspruchen → (3) beide Plätze lesen und prüfen, Wahl → (4) Formatmigration → (5) Abschnitte auf Kopie prüfen/migrieren → (6) Journal lesen und anhängen, noch ohne Wirkung → (7) Kern übernimmt → (8) Fracht-Wegplan neu → (9) Engpass-Kaizuweisung bei gestiegenem `start_kais` → (10) Invarianten-Prüfung über Systemgrenzen → (11) Nachholen; erst jetzt wirken die Journal-Einträge. Ein Abschnitt scheitert → alles scheitert (SP:49, SP:57, SP:58, AC-45 SP:455). | ADR-0002 ✅ |
| TR-spielstand-009 | Migration je Abschnitt Schritt für Schritt; neuere Version oder unbekannter Schlüssel → „Bitte aktualisieren“; fehlender Systemabschnitt nur mit ausdrücklicher Migration; Formatversion getrennt von Schema-Version und zuerst migriert (SP:51-57, SP:239-240, AC-23/25 SP:426, SP:437). | ADR-0002 ✅ |
| TR-spielstand-010 | Datenprüfsumme über ganzen Block (Prüfsummenfeld als Null, Längenwort vorangestellt), gleiche Rechnung wie Kern-`pruefsumme`, aber eigener Wert; deckt auch halb geschriebene Plätze (SP:143-156, SP:227). | ADR-0002 ✅ |
| TR-spielstand-011 | Log im Spielerbetrieb ab `log_beginn` gekürzt, `log_voll` für Golden-Run/CI; Log nicht in Simulations-Prüfsumme (SP:62, SP:128-141). | ADR-0002; ADR-0008 ✅ |
| TR-spielstand-012 | Export `LWEX` aus gespeicherten Bytes (nicht laufendem Kern, ohne Regeldaten, ohne Warten auf offene Transaktion), als Datei `otd-JJJJ-MM-TT.otd` und Base64-Text; Rohexport ohne gültigen Platz (SP:66, AC-27 SP:439-443). | ADR-0002 ✅ |
| TR-spielstand-013 | Import: prüfen, auf Kopie laden, Vergleich, Ersetzen mit neuer Generation, zwei bestätigte Plätze, eine Journal-Transaktion, Neuladen (SP:67-68, AC-31 SP:447). Scheitert das Ersetzen nach dem ersten Platz oder in der Journal-Transaktion, lädt das Spiel neu und meldet danach als Sheet über der Karte, dass Einträge fehlen; diese Information muss das Neuladen überstehen (SP:253-254, AC-32 SP:448, AC-40; SP-OQ-11). | ADR-0002 §13, §18 ✅ |
| TR-spielstand-014 | Tab/App-Erkennung über `display-mode: standalone`, `persist()` bis true in der App, Band „Probe im Browser“ im Tab; `navigator.storage.estimate` für Speicherbedarf (SP:72, SP:198-208, SP:274). | ADR-0002 ✅ |
| TR-spielstand-015 | Kodieren eines Platzes läuft im Hauptthread am Ereignisrand; Dauer Messgröße; über `c_max_us` des Kerns → Kodieren in Scheiben (SP:313, SP:476, AC-42 SP:466). Eingriff wartet nur auf Journal (Mittel 2,44 ms) (SP:314). | ADR-0002 ✅ |

Abdeckung: 15 von 15 Anforderungen sind durch Accepted-ADRs gedeckt (Quelle: `docs/architecture/requirements-traceability.md`, Stand 2026-12-11).

## Untraced Requirements

Keine.

## Stories

Alle Stories ab 004 warten auf das Ergebnis „bestanden“ von Story 003 (WebKit-Rollback-Test, Gate dieses Epics). Der Abbruchtest läuft in drei Schritten (001 bis 003), weil Aufbau, Fall A und Fall B zusammen die 4 Stunden überschreiten würden.

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Spike-Aufbau: Rollback-Szene im Testbau und Versuchsprotokoll | Integration | Ready | ADR-0002 |
| 002 | Spike: WebKit-Rollback-Test, Fall A (ausdrücklicher Abbruch) | Integration | Ready | ADR-0002 |
| 003 | Spike: WebKit-Rollback-Test, Fall B und Auswertung (Gate) | Integration | Ready | ADR-0002 |
| 004 | SpeicherAdapter-Schnittstelle und FakeAdapter (Stores, Wächter, Marke, Protokoll) | Logic | Ready | ADR-0002 |
| 005 | FakeAdapter: Einreihung und Fehlerinjektion | Logic | Ready | ADR-0002 |
| 006 | Binärformat LWSS: Kopf, Abschnittsrahmen und Fixture `ST` | Logic | Ready | ADR-0002 |
| 007 | Wertbaum-Einbindung: int64 bitgleich und Kodierfehler | Logic | Ready | ADR-0002 |
| 008 | Datenprüfsumme über den ganzen Block | Logic | Ready | ADR-0002 |
| 009 | Reservierte Abschnitte und `EigenabschnittQuelle` | Logic | Ready | ADR-0002 |
| 010 | Ladepipeline Schritte 1 bis 3 | Integration | Ready | ADR-0002 |
| 011 | Sicherungsformeln: `platz_faellig`, Uhr, Frist, Platzwechsel | Logic | Ready | ADR-0003 |
| 012 | Platzschreiben: Bestätigung, eine Transaktion, „nicht gesichert“ | Integration | Ready | ADR-0002 |
| 013 | Journal: anhängen, `log_beginn`, Kürzen (Kommandoart als Name, K1) | Integration | Ready | ADR-0002 |
| 014 | Ladepipeline Schritt 5: Abschnittsmigration | Integration | Ready | ADR-0002 |
| 015 | Ladepipeline Schritt 4: Formatmigration | Integration | Ready | ADR-0002 |
| 016 | Export `LWEX` aus gespeicherten Bytes | Integration | Ready | ADR-0002 |
| 017 | Export-Text (Base64) und Dateiname | Logic | Ready | ADR-0002 |
| 018 | Import: Prüfen und Vergleich | Integration | Ready | ADR-0002 |
| 019 | Ersetzen: Ablauf mit neuer Generation | Integration | Ready | ADR-0002 |
| 020 | Ersetzen scheitert: Marke `ersetzen_offen` | Integration | Ready | ADR-0002 |
| 021 | Gründung: `welt_anlegen` auf dem Spielstand | Integration | Ready | ADR-0002 |
| 022 | Zustände Ohne Speicher, Gesperrt, Speicher voll | Integration | Ready | ADR-0002 |
| 023 | Prüftest Brücke A: Puffer-Übergabe und int64-Rundweg | Integration | Ready | ADR-0002 |
| 024 | Prüftest Brücke B: Schlüssel, `getBigInt64`, `res://`, Base64 | Integration | Ready | ADR-0002 |
| 025 | Brücken-Skript: Öffnen, Beanspruchen, Wächter | Integration | Ready | ADR-0002 |
| 026 | Brücken-Skript: Schreiben, Lesen, Löschen, Bestätigung | Integration | Ready | ADR-0002 |
| 027 | `IdbAdapter`: GDScript-Übersetzung | Integration | Ready | ADR-0002 |
| 028 | Tab/App-Erkennung, `persist()`, `storage.estimate` | Logic | Complete | ADR-0002 |
| 029 | Web-Testbau gegen `IdbAdapter` (AC-38, Teil ohne Kern) | Integration | Complete | ADR-0002 |
| 030 | Mit dem Kern: Laden bis zur Übernahme | Integration | Ready | ADR-0002 |
| 031 | Mit dem Kern: neue Welt | Integration | Ready | ADR-0002 |
| 032 | Mit dem Kern: Sicherungspunkte | Integration | Ready | ADR-0003 |
| 033 | Mit dem Kern: Journal vor Wirkung, Log, Wiedergabe | Integration | Ready | ADR-0002 |
| 034 | Mit dem Kern: Ersetzen nach Import | Integration | Ready | ADR-0002 |
| 035 | Mit dem Kern: Wächter bei zwei Instanzen | Integration | Ready | ADR-0002 |
| 036 | Web-Testbau mit Kern: AC-21 und AC-44 gegen `IdbAdapter` | Integration | Complete | ADR-0002 |
| 037 | Band „Probe im Browser“ und `persist()` | UI | Complete | ADR-0002 |
| 038 | Meldungen zur Sicherung (Screenshots) | UI | Complete | ADR-0002 |
| 039 | Meldungen zu Import und Sperre (Screenshots) | UI | Complete | ADR-0002 |
| 040 | Messung: Platzschreiben und Kodierdauer | Integration | Complete | ADR-0002 |
| 041 | Kodieren in Scheiben (bedingt) | Logic | Complete | ADR-0002 |
| 042 | Messung: Speicherbedarf | Integration | Complete | ADR-0002 |
| 043 | Messung: Export und Import auf dem iPhone | Integration | Complete | ADR-0002 |
| 048 | Kern wählt das Kodieren in Scheiben | Integration | Complete | ADR-0002 |
| 049 | `SpeicherPort` mit Zwischenstand-Datensätzen und Versuchsmarke | Integration | Complete | ADR-0015, ADR-0002 |
| 050 | Import-Weg im Produkt, Marke `import_geladen` und Neuladen nach dem Ersetzen | Integration | In Review | ADR-0002 §19 |
| 051 | Journal beim Laden lesen und bestätigte Kommandos wiedergeben | Integration | In Review | ADR-0002 §9 |
| 052 | Zwischenstand-Datensatz liegt im Speicher, bevor ein Platz ihn nennt | Integration | In Review | ADR-0015, ADR-0002 §10 |
| 053 | Platzsicherung in Live und Kürzen des Journals | Integration | In Review | ADR-0002 §10, ADR-0001 |
| 054 | Gründungszeit im Platzkopf | Integration | In Review | ADR-0002 §7, §9 |
| 055 | [Gründungszeit und Neustart mit Vorlauf](story-055-gruendungszeit-mit-vorlauf.md) | Integration | Blocked | ADR-0002 §7 |

## Offene Punkte vor Stories

- **R3, dritter Web-Preset für den Testbuild — erledigt (Commit e1cea49f):** Preset mit Feature-Tag `testbau`, Hauptszene eine Testgerüst-Szene unter `tests/web/` (ADR-0003 §1, ADR-0008 §6). Es trägt Spielstand AC-38 und den Abbruchtest am iPhone.
- **WebKit-Rollback-Test zuerst:** Der Abbruchtest am iPhone aus der Klausel „WebKit-Rollback-Test“ von ADR-0002 kommt als frühe Spike-Story vor die übrige Spielstand-Arbeit. Scheitert er, wird ADR-0002 erneut geöffnet, und die übrigen Stories dieses Epics müssen warten (Gate-Check 2026-12-12, Empfehlung 3).
- **Weitere Prüfungen aus ADR-0002:** Übergabe eines `PackedByteArray` von GDScript an JavaScript, binäre IndexedDB-Schlüssel und `DataView.getBigInt64` in Safari, Base64-Auffüllung von `Marshalls.raw_to_base64` und das Laden des Brücken-Skripts aus `res://` im Export sind noch am Build zu prüfen.

Erledigte Klarstellung: Den Platz und `zuletzt_aktiv` schreibt nur der Kern über `SpeicherPort`, auch beim Verstecken; der Host stößt das über `Kern.sichtbarkeit_setzen(false)` an (Commit 3395718b). Der Spielstand nimmt diese Aufrufe über den `SpeicherPort` entgegen und braucht keinen eigenen Weg vom Host.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/spielstand.md verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/spielstand/`, `tests/integration/spielstand/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
