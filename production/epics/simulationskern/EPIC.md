# Epic: Simulationskern

> **Layer**: Foundation
> **GDD**: design/gdd/simulationskern.md
> **Architecture Module**: `src/kern/` (Simulationskern) und `src/gemeinsam/wertbaum/` (gemeinsamer Wertbaum-Kodierer)
> **Status**: Ready
> **Stories**: Not yet created — run `/create-stories simulationskern`

## Overview

Dieses Epic baut den Simulationskern unter `src/kern/`. Er ist headless, ganzzahlig und deterministisch, hält den gesamten Spielzustand und führt die Spielzeit über eine injizierte Uhr. Er arbeitet die Ereigniswarteschlange in fester Reihenfolge ab und nimmt jede Zustandsänderung als Kommando über den einzigen `KommandoPort` in ein zeitgestempeltes Log auf. Den anderen Systemen stellt er Snapshot, Ereignisstrom, Fork, Eingriffs-IDs mit Besitzer-Zuordnung und das Nachholen in Zeitscheiben bereit; Fachsysteme melden sich über den Modulvertrag `Fachsystem` mit `modul_registrieren` an (ADR-0005). Zum Epic gehört auch der gemeinsame Wertbaum-Kodierer unter `src/gemeinsam/wertbaum/`, dessen kanonische Kodierung Prüfsumme, Abdruck und Spielstand gemeinsam nutzen. Der Kern definiert die Ports `SpeicherPort`, `UhrPort` und `ScheibenPort`; der Spielstand und der Host füllen sie in eigenen Epics. Das System steht in `system_overrides` auf **full**, deshalb gelten hier alle acht GDD-Abschnitte und Integrationstests als Pflicht.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge | Reines GDScript ohne Knoten hinter injizierten Ports, ein einziger Kommando-Port, feste Rechenrangfolge je Bildbudget, tiefe Zustandskopie für den Fork. Accepted (2026-12-11) mit Revisionsklausel „Messung an Prüfpunkt A“ (D5-Rechenzeit, Dauerlast, Prognose-Laufzeit). | HIGH |
| ADR-0002: Spielstand und Speicher-Port | Der Kern definiert `SpeicherPort`, der Spielstand implementiert ihn; Journal vor Wirkung, zwei Plätze, eigene IndexedDB. Deckt TR-kern-003 und TR-kern-011. | HIGH |
| ADR-0003: Host, Hauptschleife und Web-Plattform | Der Host injiziert Uhr und Scheibenbudget und erzeugt den Welt-Seed (`Crypto.generate_random_bytes`). Deckt TR-kern-015. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. | HIGH |
| ADR-0004: Regeldaten, Weltdaten und Datenformat | Kontingente und Stellschrauben stehen als Klasse-B-Werte in den Regeldaten. Deckt TR-kern-007. | HIGH |
| ADR-0005: Fachsystem-Modulvertrag | `@abstract`-Basisklasse `Fachsystem`, Registrierung über `modul_registrieren`, Ereignisarten mit Phase, Besitzer und `quelle`, Scheibengrenze `c_max_us`. | HIGH |
| ADR-0006: Prognose- und Nachweis-Pipeline | Ergebnis je Eingriff aus Kontrollverläufen über den Fork. Deckt TR-kern-006. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. | HIGH |
| ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand | Inhalt des Ereignisstroms einschließlich der KI-Kommandos. Deckt TR-kern-009. | HIGH |
| ADR-0008: Test- und Messinfrastruktur | gdUnit4 headless, Fakes für Uhr, Scheibenbudget, Sichtbarkeit und Speicher, Test-Seams, Golden-Run, Sonden für Scheibenzeit und Heap. | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-kern-001 | Kern headless, ganzzahlig, deterministisch (Regeln 1–5, Konzept-Bedingungen 1 und 5) | ADR-0001 Entscheidung 1 ✅ |
| TR-kern-002 | Ereigniswarteschlange nach Zeit, Phase, Quelle und Nummer; PRNG je Ziehung (Regeln 6–10) | ADR-0001 Entscheidung 1; ADR-0005 §5 ✅ |
| TR-kern-003 | Kommando-Log, Journal vor Wirkung, wirkungsfreies `kommando_pruefen` (Regeln 11–14, Konzept-Bedingung 4) | ADR-0001 Entscheidung 2; ADR-0002 ✅ |
| TR-kern-004 | Eingriffs-IDs 1 bis 2^32−1, nur in Kommando, Log und Nachweis-Eintrag (Regel 15) | ADR-0001 Entscheidung 5 ✅ |
| TR-kern-005 | Besitzer und `quelle` je Stammobjekt (Regel 16) | ADR-0001 Entscheidung 1; ADR-0005 §6 ✅ |
| TR-kern-006 | Ergebnis je Eingriff allein aus Kontrollverläufen (Regeln 17–19) | ADR-0001 Entscheidung 3; ADR-0006 ✅ |
| TR-kern-007 | Kontingente `eingriffe_nachweis_max` + `investitionen_nachweis_max` ≤ 5 (Regel 18) | ADR-0001 Entscheidung 6; ADR-0004 §6 ✅ |
| TR-kern-008 | Nachholen in Zeitscheiben (Regeln 20–22) | ADR-0001 Entscheidung 3 ✅ |
| TR-kern-009 | Snapshot und Ereignisstrom mit `t_lauf` als Rechengrenze (Regeln 23–24); im Strom stehen die Ereignisse des Hauptverlaufs und die KI-Kommandos `linie_kaufen` und `region_erschliessen`, keine anderen Kommandos und nichts aus Forks (Regel 24, Nachzug 2026-12-11) | ADR-0001 Entscheidungen 1, 2; ADR-0007 §3 ✅ |
| TR-kern-010 | Fork mit Ersatz-Seed und Rangfolge der Rechenarbeit (Regel 25) | ADR-0001 Entscheidungen 3, 4 ✅ |
| TR-kern-011 | Speichern über eigene IndexedDB mit zwei Plätzen und Journal (Regel 26) | ADR-0001 Entscheidung 1; ADR-0002 ✅ |
| TR-kern-012 | Zustände Laden, Nachholen, Live, Pausiert; eine Gründung läuft im Zustand Laden und lehnt Spielerkommandos ab, nach bestätigtem Anlegen beider Plätze über Nachholen mit 0 Scheiben nach Live, ohne Speicher sofort nach Live, nach gescheitertem Anlegen bis zum Neuladen in Laden (States and Transitions, Nachzug 2026-12-11) | ADR-0001 Entscheidungen 3 und 7 ✅ |
| TR-kern-013 | Keine Scheibe über `scheiben_budget_us` + `c_max_us` | ADR-0001 Entscheidung 3; ADR-0005 §11 ✅ |
| TR-kern-014 | Begrenzte Versuche nach Abbruch eines Kontrollverlaufs (Z.398, Z.422) | ADR-0001 Entscheidung 3 ✅ |
| TR-kern-015 | Den Welt-Seed einer neuen Welt erzeugt der Host, in Tests kommt er aus der Fixture; der Kern nutzt keinen freien Zufall (Regel 26, Nachzug 2026-12-11; Einstieg Regel 4) | ADR-0001 Entscheidung 7; ADR-0003 §2 ✅ |

Abdeckung: 15 von 15 Anforderungen sind durch Accepted-ADRs gedeckt (Quelle: `docs/architecture/requirements-traceability.md`, Stand 2026-12-11).

## Untraced Requirements

Keine.

## Offene Punkte vor Stories

- **Integrationstests sind Pflicht:** Weil das System auf Stufe full steht, braucht jede Story, die Kern und Spielstand oder Kern und Host zusammenführt, Integrationstests unter `tests/integration/simulationskern/`. Das Verzeichnis ist heute leer (Gate-Check 2026-12-12, Bedenken 6).
- **Grenzwerte der Revisionsklausel fehlen:** Für die Klausel „Messung an Prüfpunkt A“ von ADR-0001 (und ADR-0006) stehen in `production/estimates/pruefpunkt-a-messliste.md` noch keine festen Grenzwerte. Ohne sie lässt sich nicht entscheiden, ob eine Messung die ADR erneut öffnet (Gate-Check 2026-12-12, Bedenken 4).

Erledigte Klarstellung: Den Platz und `zuletzt_aktiv` schreibt nur der Kern über `SpeicherPort`, auch beim Verstecken; der Host stößt das über `Kern.sichtbarkeit_setzen(false)` an und ruft `SpeicherPort` nicht selbst auf (Commit 3395718b, ADR-0001 Key Interfaces, ADR-0003 §6, Control Manifest). Damit ist Bedenken 2 des Gate-Checks vom 2026-12-12 geschlossen.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/simulationskern.md verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/simulationskern/`, `tests/integration/simulationskern/`)
- Integrationstests unter `tests/integration/simulationskern/` liegen vor und laufen grün, weil das System auf Stufe full steht
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
