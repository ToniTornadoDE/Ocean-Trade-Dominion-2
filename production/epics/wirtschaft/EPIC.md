# Epic: Wirtschaft und Abrechnung

> **Layer**: Core
> **GDD**: design/gdd/wirtschaft-und-abrechnung.md
> **Architecture Module**: `src/systeme/wirtschaft/` (Core-Fachsystem Wirtschaft)
> **Status**: Ready
> **Stories**: 31 stories (siehe Abschnitt „Stories“)

## Overview

Dieses Epic baut unter `src/systeme/wirtschaft/` das Fachsystem, das das Geld jeder Reederei führt. Es hält den Zustandsabschnitt `wirtschaft` mit je einem Konto pro Besitzer als Stammobjekt (reservierte `quelle` = besitzer · 2^23 + (2^23 − 1)), Kasse, Schuld, laufender Periode, Kaufmarken und einem Hauptbuch aus höchstens einer Zeile je Periode und Art. Geld ist int64 mit `skala_geld` 100 und sättigt bei ±(2^63 − 1). Das Ereignis `stichtag` (Phase 50, 06:00 und 18:00 Weltzeit) bucht in fester Schrittfolge Betrieb, Saldo, Zinsen, Tilgung, Hauptbuch und neue Periode und läuft in Live, Nachholen, Fork und Kontrollverlauf gleich. Das System besitzt die Kommandoarten `kredit_aufnehmen` und `kredit_tilgen`, bietet Investitionen und Netzstile `kauf_pruefen` und `kauf_buchen` an, liefert `erloes_je_teu` als reine Funktion und nimmt `fracht_abgeliefert` synchron von Fracht und Nachfrage an. Es stellt die Lesesicht je Konto bereit und meldet sich über den Modulvertrag `Fachsystem` beim Kern an (ADR-0005). TR-wirtschaft-010 (Tippantwort ≤ 100 ms) ist in ein späteres Presentation-Epic ausgelagert, weil sie allein die Reaktion der Schaltflächen im Kontor beschreibt und nur durch ADR-0007 §5 und die Sonde aus ADR-0008 §7 gedeckt ist.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge | Eingriffs-IDs nur in Kommando und Log (Entscheidung 5); Nachholen in Zeitscheiben mit gleichem Verhalten in allen Läufen (Entscheidung 3). Deckt TR-wirtschaft-001 und trägt TR-wirtschaft-004 teilweise. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. | HIGH |
| ADR-0002: Spielstand und Speicher-Port | Zustandsabschnitt je System im Format `LWSS` mit int64 ohne Bitverlust; beim Laden wird nichts neu gerechnet. Deckt TR-wirtschaft-002 und -007. Accepted mit Klausel „WebKit-Rollback-Test“. | HIGH |
| ADR-0005: Fachsystem-Modulvertrag | `@abstract`-Basisklasse `Fachsystem`, Registrierung über `modul_registrieren`, Zustandsabschnitt, Ereignisarten mit Phase, Kommandoprüfung und -anwendung, Lesesichten, synchrone Fachaufrufe, reservierte `quelle` des Kontos (§6), Scheibengrenze `c_max_us`. Gilt für alle Core-Epics und deckt TR-wirtschaft-001, -003, -005, -006 und -008. | HIGH |
| ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand | Inhalt des Ereignisstroms einschließlich `stichtag` je Konto (§3). Deckt TR-wirtschaft-009. | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-wirtschaft-001 | Konto je Besitzer ≥ 1 als Stammobjekt mit `quelle` = besitzer · 2^23 + (2^23 − 1), der reservierten letzten Laufnummer (16 777 215 für Besitzer 1, 25 165 823 für Besitzer 2); kein Zähler vergibt sie, das Konto verschiebt keine andere `quelle` (WA:37; Kern Regel 16; ADR-0005 Abschnitt 6). Hauptbuch-Zeile als Bewegungsobjekt ohne Tag-Liste und ohne `tags_gekappt`; höchstens eine Zeile je Periode und Art, sechs Arten (WA:37, WA:65). | ADR-0005 §6; ADR-0001 Entscheidung 5 ✅ |
| TR-wirtschaft-002 | Geld int64 mit `skala_geld` 100; Sättigung bei ±(2^63−1) mit Fehlerzähler; Lade-Wertebereiche garantieren überlauffreie Formeln (größtes Produkt ≈ 4·10^18) (WA:110-112, WA:215). | ADR-0002 ✅ |
| TR-wirtschaft-003 | Ereignis `stichtag` Phase 50, je Konto genau eins, 06:00/18:00 Weltzeit, Reihenfolge nach `quelle`; feste Schrittfolge Betrieb–Saldo–Zinsen–Tilgung–Hauptbuch–Neue Periode (WA:54-60, WA:278). | ADR-0005 ✅ |
| TR-wirtschaft-004 | Stichtag läuft identisch in Live, Nachholen, Fork, Kontrollverlauf; nach 101 Tagen 202 Stichtage je Konto nachzuholen (WA:61, WA:279). Kein Budget dafür (WA:812). | ADR-0001 Entscheidung 3; ADR-0005 §5 ⚠️ teilweise: Das gleiche Verhalten in allen Läufen ist getragen, für das Nachholen über 48 h (101 Tage) gibt es kein Budget. |
| TR-wirtschaft-005 | Synchrone API: `kauf_pruefen(besitzer, betrag)` (reine Prüfung) und `kauf_buchen(besitzer, betrag, art, klasse)` ohne Tags (Wirkung); `erloes_je_teu(herkunft, ziel)` reine Funktion ohne Fehlerzähler (WA:45, WA:49). Den gezahlten Kaufpreis für den Nachweis liefert das Kommando, nicht das Hauptbuch (WA:17). | ADR-0005 ✅ |
| TR-wirtschaft-006 | Kommandos `kredit_aufnehmen`, `kredit_tilgen` mit Ablehnungsgründen in Reihenfolge; Käufe sind keine Wirtschafts-Kommandos (WA:71-76). | ADR-0005 §4 ✅ |
| TR-wirtschaft-007 | Zustand `wirtschaft` Version 1: je Konto `kasse`, `schuld`, laufende Periode, Kaufmarken, Hauptbuch der letzten `perioden_max` Perioden, Summe seit Spielbeginn, Index nächster Stichtag; alles in Prüfsumme; beim Laden nichts neu gerechnet (WA:66, WA:308). Größe: bis `perioden_max`·6 Zeilen + 6 Summen je Konto (WA:267, WA:361). | ADR-0002 ✅ |
| TR-wirtschaft-008 | Betriebskosten lesen Flotte je Klasse aus der Lesesicht Schiffe am Stichtag; Kaufmarken müssen dazu passen, sonst `sekunden_c` = 0 + Fehlerzähler (WA:55, WA:195, WA:306). | ADR-0005 ✅ |
| TR-wirtschaft-009 | Lesesicht je Konto (Kasse, Schuld, Rahmen, Dispo, laufende Periode, aufgelaufene Betriebskosten, nächster Stichtag, Hauptbuch, Summen, Kaufbarkeit je Klasse) für UI, Prognose, Nachweis (WA:67). Stichtage erscheinen im Ereignisstrom (WA:100, WA:338). | ADR-0007 §3 ✅ |

Abdeckung: 8 von 9 Anforderungen dieses Epics sind durch Accepted-ADRs voll gedeckt, eine ist teilweise gedeckt (Quelle: `docs/architecture/requirements-traceability.md`, Stand 2026-12-11). Ausgelagert in ein späteres Presentation-Epic: TR-wirtschaft-010.

## Untraced Requirements

- **TR-wirtschaft-004** (Nachholen der Stichtage, teilweise gedeckt): ADR-0001 Entscheidung 3 und ADR-0005 §5 tragen das gleiche Verhalten in allen Läufen, aber keine ADR setzt ein Zeitbudget für 202 nachgeholte Stichtage je Konto. Hinweis: Nach `docs/architecture/architecture.md` (Open Questions, Zeile „Startbudget der Regeldaten-Prüfung …, Budget nachgeholter Stichtage“) misst die Story der Wirtschaft dieses Budget über ihre Abnahmekriterien; eine eigene ADR ist nicht vorgesehen. Bei `workflow: standard` ist das für eine Core-Anforderung ein Hinweis, keine Sperre.

## Offene Punkte vor Stories

- **K1, Kommandoart in Journal und Log — erledigt (2026-12-12):** Journal und Kommando-Log kodieren die Kommandoart als Namen, nie als Nummer (ADR-0002, ADR-0005 Abschnitt 4, Control Manifest).
- **Name und Zeichen der Währung** (GDD Open Questions, Frist „vor `/ux-design`“): Die Frist ist verstrichen, und die Frage ist weiter offen (UX-Spec `design/ux/kontor.md`, KO-OQ-4). Sie betrifft nur die Anzeige und sperrt die Stories dieses Epics nicht. Der Gate-Check vom 2026-12-12 (Bedenken 8) empfiehlt, solche UX-Fristen auf „vor den Presentation-Epics“ zu legen.
- **Budget nachgeholter Stichtage:** Die Messung zu TR-wirtschaft-004 (GDD Open Questions, Frist „vor Prüfpunkt A“) gehört in die Abnahmekriterien der Story, die das Ereignis `stichtag` baut.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Regeldaten Wirtschaft laden und prüfen | Logic | Ready | ADR-0004, ADR-0002 |
| 002 | Sättigende Geldrechnung und Fehlerzähler-Senke | Logic | Ready | ADR-0002, ADR-0005 |
| 003 | Formeln Erlös je TEU, nächster Stichtag und Periodennummer | Logic | Ready | ADR-0005, ADR-0001 |
| 004 | Formel Betriebskosten der Periode | Logic | Ready | ADR-0005 |
| 005 | Formeln Zinsen, Tilgung und Kreditrahmen | Logic | Ready | ADR-0001, ADR-0005 |
| 006 | Datenmodell Konto, Periode, Kaufmarke und Hauptbuch | Logic | Ready | ADR-0005, ADR-0001 |
| 007 | Doubles, Fixtures und Test-Seams für Wirtschaft | Logic | Ready | ADR-0008, ADR-0005 |
| 008 | Modulhülle `Wirtschaft`, `WirtschaftApi` und Startzustand | Integration | Ready | ADR-0005 |
| 009 | Erlös buchen: `fracht_abgeliefert` | Logic | Complete | ADR-0005 |
| 010 | `kauf_pruefen` und `kauf_buchen` | Logic | Ready | ADR-0005 |
| 011 | Kommando `kredit_aufnehmen` | Logic | Ready | ADR-0005 |
| 012 | Kommando `kredit_tilgen` | Logic | Ready | ADR-0005 |
| 013 | Prüfketten wirkungsfrei, Kommando-Log und Journal mit Namen | Integration | Ready | ADR-0005, ADR-0002 |
| 014 | Stichtag, Schritte 1 bis 4: Betrieb, Saldo, Zinsen, Tilgung | Logic | Complete | ADR-0005 |
| 015 | Stichtag, Schritte 5 und 6: Hauptbuch, Falten und neue Periode | Logic | Complete | ADR-0002, ADR-0005 |
| 016 | Abgleich der Buchführung und Invarianten | Logic | Complete | ADR-0005, ADR-0002 |
| 017 | Ereignis `stichtag`: Planung je Konto, Reihenfolge und Messung nachgeholter Stichtage | Integration | Complete | ADR-0005, ADR-0001, ADR-0008 |
| 018 | Stichtagssekunde, Dispo-Übergänge und Verlauf ohne Schiffe | Logic | Complete | ADR-0005 |
| 019 | Abschnitt `wirtschaft` Version 1 schreiben, lesen und kopieren | Integration | Complete | ADR-0005, ADR-0002 |
| 020 | Live gegen Nachholen und Determinismus | Logic | Complete | ADR-0001, ADR-0005 |
| 021 | Nachholen über 101 Tage: 202 Stichtage je Konto | Integration | Complete | ADR-0001 |
| 022 | Fork und Kontrollverlauf | Logic | Complete | ADR-0001, ADR-0005 |
| 023 | Neue Regeldaten-Version beim Laden | Integration | Complete | ADR-0002, ADR-0004 |
| 024 | Lesesicht je Konto | Logic | Complete | ADR-0005, ADR-0007 |
| 025 | Statischer Scan: kein Fließkomma, Division nur über `rund_div` und `ab_div` | Logic | Complete | ADR-0001, ADR-0005 |
| 026 | Integration: Ablieferung durch Fracht, Schiffe und Liniennetz bucht Erlös | Integration | Complete | ADR-0005 |
| 027 | Integration: Betriebskosten und Kauf mit echtem Schiffe und Reisen | Integration | Complete | ADR-0005 |
| 028 | Geldrechnung meldet Sättigung über `Kern.fehler_melden` | Logic | Ready | ADR-0005 |
| 029 | Messung nachgeholter Stichtage am Gerät (TR-wirtschaft-004), abgespalten aus 017 | Integration | Complete | ADR-0008, ADR-0001 |
| 030 | Lesesicht `wert_kumuliert` und `wert_gueltig` mit Testvektor für den anteiligen Betrieb (Prognose OQ-7, entsperrt Prognose/020) | Logic | Complete | ADR-0005, ADR-0006 |
| 031 | [Lesesicht Rahmen, Schuld und Zustand je Besitzer](story-031-lesesicht-rahmen-schuld-zustand-je-besitzer.md) (Befund ki/005, Voraussetzung ki/009) | Logic | Complete | ADR-0005 |

Hinweise zu den Stories:

- Alle Stories sind S (bis 4 h). Der Messlauf auf dem Zielgerät in Story 017 zählt als Handzeit.
- Die Messung zu TR-wirtschaft-004 (Budget nachgeholter Stichtage) steht als Abnahmekriterium in Story 017; Story 021 prüft das Verhalten über 101 Tage.
- Nicht in diesem Epic: TR-wirtschaft-010 (ausgelagert) und die UI-Kriterien AC-48 bis AC-56 des GDD; sie prüft ein Presentation-Epic.
- Die Stories 014, 016, 026 und 027 hängen an Stories des Epics `schiffe`, 026 zusätzlich an `fracht` und `liniennetz`.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/wirtschaft-und-abrechnung.md verified, except the UI criteria AC-48 to AC-56 (including the outsourced TR-wirtschaft-010), which the Presentation epic verifies, and the web build part of AC-41, which the core golden run verifies
- Logic and Integration stories have passing tests in the test root (`tests/unit/wirtschaft/`, `tests/integration/wirtschaft/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
