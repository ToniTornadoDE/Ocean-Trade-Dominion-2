# Epic: Fracht und Nachfrage

> **Layer**: Core
> **GDD**: design/gdd/fracht-und-nachfrage.md
> **Architecture Module**: `src/systeme/fracht/` (Core-Fachsystem Fracht)
> **Status**: Ready
> **Stories**: 33 stories (033 In Review, 2026-12-24; siehe Abschnitt „Stories“; story-032 Complete 2026-12-20 für die KI-Reederei)

## Overview

Dieses Epic baut unter `src/systeme/fracht/` das Fachsystem, das die Ladungen erzeugt, die das Netz bewegt. Es hält den Zustandsabschnitt `fracht` mit den Gewichten Aufkommen und Anziehung je Hafen, den wartenden und fahrenden Ladungen sowie den Zählern und Zufallsindizes je Hafen. Über die Ereignisse `fracht_entsteht` (Phase 10) und `nachfrage_wandel` (Phase 5) entstehen Ladungen nach dem Schwerkraftmodell, und die Nachfrage wandert deterministisch; Zufall kommt nur aus `zufall_wert` mit festem Index, gerechnet wird ganzzahlig mit `rund_div`. Den Weg über Linien wählt das System selbst über einen Wegplan je Besitzer, der als abgeleiteter Cache außerhalb des Zustands liegt und im Ladeablauf als Schritt 8 neu gerechnet wird. Schiffe und Reisen holt und gibt Ladung synchron über `ladung_holen`, `ladung_abgeben` und `ladung_zurueck`; Ablieferungen meldet das System synchron an Wirtschaft und Abrechnung. Es besitzt keine Kommandoart und meldet sich über den Modulvertrag `Fachsystem` beim Kern an (ADR-0005). TR-fracht-011 (Panel ≤ 100 ms nach dem Tipp auf Hafen oder Linie) ist in ein späteres Presentation-Epic ausgelagert, weil sie die Antwortzeit der Oberfläche bis zum ersten Frame misst und nur durch ADR-0007 §5 und die Sonde aus ADR-0008 §7 gedeckt ist; die Lesesicht, aus der das Panel liest, bleibt mit TR-fracht-009 in diesem Epic.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge | Keine Tag-Listen, Eingriffs-IDs nur in Kommando und Log (Entscheidung 5); Ganzzahl-Pflicht und Fließkomma-Verbot im Kern. Deckt TR-fracht-001 und -004. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. | HIGH |
| ADR-0002: Spielstand und Speicher-Port | Zustandsabschnitt je System im Format `LWSS`; Ladefolge nach §9 mit dem Neubau des Fracht-Wegplans als Schritt 8, nach der Übernahme durch den Kern und vor der Kai-Zuweisung von Engpass. Deckt TR-fracht-006 und -012. Accepted mit Klausel „WebKit-Rollback-Test“. | HIGH |
| ADR-0005: Fachsystem-Modulvertrag | `@abstract`-Basisklasse `Fachsystem`, Registrierung über `modul_registrieren`, Zustandsabschnitt, Ereignisarten mit Phase, Zufall über `zufall_wert`, Lesesichten, synchrone Fachaufrufe, Scheibengrenze `c_max_us`; §12 lässt das Ereignisbudget je System bewusst offen. Gilt für alle Core-Epics und deckt TR-fracht-001 bis -010. | HIGH |
| ADR-0008: Test- und Messinfrastruktur | gdUnit4 headless, Fakes, Fließkomma-Scan, Test-Seams wie `wegplan_rechnungen`, Golden-Run und Sonden. Deckt TR-fracht-004, -006 und -012 und liefert das Messwerkzeug für TR-fracht-010. | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-fracht-001 | Ladung ist Bewegungsobjekt (Kennung = `quelle` Ursprungshafen + Zähler; Felder `herkunft`, `ziel`, `menge`, `besitzer`, `hafen`, `warten_seit`, `lade_hafen`, ohne Tag-Liste); Häfen sind Stammobjekte der Welt (Besitzer 0) (FN:30). Beim Teilen bekommt der fahrende Teil nur eine neue Kennung (FN:37, FN:222). | ADR-0005 §2; ADR-0001 Entscheidung 5 ✅ (Modulvertrag; nur der Tag-Teil ist überholt, ADR-0005 §10) |
| TR-fracht-002 | Ereignisse `fracht_entsteht` (Phase 10, genau eins je Hafen mit `aufkommen` > 0) und `nachfrage_wandel` (Phase 5, 00:00 Weltzeit, je Spieltag einzeln nachgeholt) (FN:31, FN:34, FN:212). | ADR-0005 ✅ |
| TR-fracht-003 | Zufall nur über `zufall_wert(welt_seed, quelle_hafen, art, index)` mit Index 3n/3n+1/3n+2; Index steigt auch ohne Ladung; Start über Art `fracht_start` Index 0 (FN:31, FN:69). Stub muss reihenfolgeunabhängig sein (FN:375). | ADR-0005 ✅ |
| TR-fracht-004 | Ganzzahl-Determinismus: `rund_div` überall, `ab_div` nur an drei benannten Stellen, `zufall_bereich(w,n) = (w·n) >> 32`, kein Fließkomma, alle Listen nach Kennung/Schlüssel geordnet (FN:40, FN:69). | ADR-0001 Constraints; ADR-0008 §4; ADR-0005 §2 ✅ |
| TR-fracht-005 | Zustand `fracht` Version 1: Gewichte, Faktoren, wartende und fahrende Ladungen, Zähler und Index je Hafen, Menge bedienter Linien, TEU-Zähler (gesamt je Besitzer, heute je Besitzer und Zielhafen) (FN:41). | ADR-0005 §2 ✅ (Modulvertrag) |
| TR-fracht-006 | Wegplan je Besitzer ist abgeleiteter Cache außerhalb des Zustands; wird nach Laden vor dem ersten Ereignis neu gerechnet und sonst nur, wenn sich die Menge aktiver und bedienter Linien ändert (genau einmal je Kommando) (FN:36, FN:41, FN:241, FN:267). Im Ladeablauf ist das Schritt 8, nach der Übernahme durch den Kern und vor der Kai-Zuweisung von Engpass (SP:49; ADR-0002 Abschnitt 9). Test-Seam `wegplan_rechnungen` (FN:376). | ADR-0008; ADR-0005; ADR-0002 ✅ |
| TR-fracht-007 | Synchrone API für Schiffe: `ladung_holen(hafen,linie,richtung,frei)`, `ladung_abgeben`, `ladung_zurueck`, `linie_bedient(linie,bedient)`; Posten = Kennung, Menge, Ausstiegshafen, ohne Tag-Liste; holt vorher `lade_regeln(besitzer,hafen)` bei Engpass (FN:37-43, FN:61-63, FN:257). | ADR-0005 ✅ |
| TR-fracht-008 | Meldet `fracht_abgeliefert(besitzer, herkunft, ziel, menge)` ohne Tags synchron an Wirtschaft (FN:38, FN:62, FN:258). Nimmt `nachfrage_faktor(hafen, faktor_pm, dauer_s)` von Ereignisse (klein) an; Ende beim Lesen geprüft, kein Ereignis (FN:64, FN:158). | ADR-0005 ✅ |
| TR-fracht-009 | Lesesicht Regel 14: wartende TEU je Hafen (Welt/je Besitzer/je Ziel), erste Linie des Wegplans je (Besitzer, Hafen, Ziel), wartende TEU je Linie/Richtung, Weg ja/nein, abgelieferte TEU (FN:42). | ADR-0005 §3, §2 ✅ (Modulvertrag) |
| TR-fracht-010 | Ereignisbudget: `fracht_ereignisse_tag` ≤ 12·86400/`T_min_s`+1 (Start ≈ 130/Tag, max. 577); Anteil am gemeinsamen Budget 7800/Tag (Fracht, KI, Abrechnung, Ereignisse) (FN:173-183, FN:279). Messung offen (FN:637). | ADR-0005 §12; ADR-0008 §7 ⚠️ teilweise: Das Ereignisbudget je System ist bewusst offen, nur das Messwerkzeug ist festgelegt; die 7 800 je Tag sind nicht aufgeteilt. |
| TR-fracht-012 | Fork der Prognose/Nachweis muss `fracht` vollständig mitführen (FN:264); Speichern/Laden in frischer Instanz liefert identischen Verlauf (AC-45 FN:543); fehlender/unbekannter Abschnitt nach Spielstand Regel 12 (AC-47 FN:545). | ADR-0002; ADR-0008 ✅ |

Abdeckung: 10 von 11 Anforderungen dieses Epics sind durch Accepted-ADRs voll gedeckt, eine ist teilweise gedeckt (Quelle: `docs/architecture/requirements-traceability.md`, Stand 2026-12-11). Ausgelagert in ein späteres Presentation-Epic: TR-fracht-011.

## Untraced Requirements

- **TR-fracht-010** (Ereignisbudget, teilweise gedeckt): ADR-0005 §12 und ADR-0008 §7 legen nur das Messwerkzeug fest, nicht den Anteil der Fracht am gemeinsamen Budget von 7 800 Ereignissen je Tag. Hinweis: Nach `docs/architecture/architecture.md` (Open Questions, Zeile „Ereignisbudget je System“) misst die betroffene Story den Anteil über ihre Abnahmekriterien; eine eigene ADR ist nicht vorgesehen. Bei `workflow: standard` ist das für eine Core-Anforderung ein Hinweis, keine Sperre.

## Offene Punkte vor Stories

- **K1, Kommandoart in Journal und Log:** Betrifft dieses System nicht, weil Fracht und Nachfrage keine eigene Kommandoart besitzt (`docs/architecture/architecture.md`, Kommando-Sender). Der Befund ist im Epic Liniennetz geführt.
- Das GDD hat keine offene Frage mit einer Frist vor Epics oder vor Stories. Die Messung des Fracht-Anteils am Ereignisbudget (GDD Open Questions, Frist „vor der Produktion“) hängt mit TR-fracht-010 zusammen und gehört in die Abnahmekriterien der Story, die das Ereignis `fracht_entsteht` baut.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Ladung, Kennung und Zustandsobjekt | Logic | Ready | ADR-0005 |
| 002 | Modulgerüst `Fracht`, `FrachtApi` und Fehlerzähler | Integration | Ready | ADR-0005 |
| 003 | Abschnitt `fracht` Version 1 schreiben und lesen | Integration | Ready | ADR-0005, ADR-0002 |
| 004 | Regeldaten laden und prüfen | Logic | Ready | ADR-0005 |
| 005 | Testgerüst: Fixtures, `ZW-Stub` und Doubles | Config/Data | Ready | ADR-0008 |
| 006 | Formel `ziel` | Logic | Ready | ADR-0001, ADR-0005 |
| 007 | Formel `menge` und Deckel | Logic | Ready | ADR-0001 |
| 008 | Formel `abstand_s` | Logic | Ready | ADR-0001 |
| 009 | Formel `anziehung` und Welle | Logic | Ready | ADR-0001, ADR-0005 |
| 010 | `nachfrage_faktor` | Logic | Ready | ADR-0005 |
| 011 | Ereignis `nachfrage_wandel`: Wachstum und Tageszähler | Logic | Ready | ADR-0005 |
| 012 | Ereignis `fracht_entsteht` | Logic | Ready | ADR-0005, ADR-0001 |
| 013 | Einplanung je Hafen und Messung des Ereignisbudgets (TR-fracht-010, teilweise gedeckt) | Integration | Ready | ADR-0005, ADR-0008 |
| 014 | Wegplan rechnen | Logic | Ready | ADR-0005, ADR-0001 |
| 015 | Bediente Linien und Neurechnen des Wegplans genau einmal | Logic | Complete | ADR-0005, ADR-0008 |
| 016 | Besitz-Rückfall bei Linienänderung | Logic | Complete | ADR-0005 |
| 017 | Wegplan nach Laden und Fork neu bauen | Integration | Complete | ADR-0002, ADR-0005 |
| 018 | `ladung_holen`: Kandidaten und Ordnung | Logic | Complete | ADR-0005 |
| 019 | `ladung_holen`: `lade_regeln` und Teilen | Integration | Complete | ADR-0005 |
| 020 | `ladung_abgeben` und Ablieferung | Logic | Complete | ADR-0005 |
| 021 | `ladung_zurueck` und `warten_seit` | Logic | Complete | ADR-0005 |
| 022 | Lesesicht: wartende Mengen und Ablieferungen | Logic | Complete | ADR-0005 |
| 023 | Lesesicht: Wegplan, Linien und Wegprüfung | Logic | Complete | ADR-0005 |
| 024 | Statische Prüfung: Ganzzahl, `ab_div` und Ordnung | Logic | Complete | ADR-0008, ADR-0001 |
| 025 | Determinismus und Nachholen | Integration | Ready | ADR-0001, ADR-0008 |
| 026 | Speichern, Laden und Fork | Integration | Complete | ADR-0002, ADR-0001 |
| 027 | Integration mit Schiffe: Laden, Teilen und Rückgabe | Integration | Complete | ADR-0005, ADR-0008 |
| 028 | Integration: Umladen, Konkurrenz und Audio-Stille | Integration | Complete | ADR-0005, ADR-0008 |
| 029 | Integration: Wegplan mit Liniennetz und Schiffe | Integration | Complete | ADR-0005 |
| 030 | Fracht meldet Fehlaufrufe über `Kern.fehler_melden` | Logic | Ready | ADR-0005 |
| 031 | Fracht ohne fremde Klassen, tiefe Kopie in der Lesesicht, Zählung E | Logic | Complete | ADR-0005 |
| 032 | Lesesicht: Welt-Ladung je Hafen und Ziel (für die KI) | Logic | Complete | ADR-0005 |
| 033 | `startladung`: Ladung an Bord bei der Gründung | Logic | In Review | ADR-0005 |

Hinweise zu den Stories:

- **TR-fracht-010 ist nur teilweise durch ADRs gedeckt.** ADR-0005 §12 lässt das Ereignisbudget je System offen, ADR-0008 §7 liefert nur das Messwerkzeug. Die Messung des Fracht-Anteils am gemeinsamen Budget von 7 800 Ereignissen je Tag steht in den Abnahmekriterien von Story 013 (AC-55, AC-56); eine eigene ADR ist nicht vorgesehen.
- **TR-fracht-011 hat keine Story.** Das Epic lagert sie in ein späteres Presentation-Epic aus. Ebenfalls ohne Story in diesem Epic bleiben die Visual- und UI-Kriterien AC-57 bis AC-68 des GDD (Karte, Hafen-Panel, Linien-Panel); sie brauchen ein Presentation-Epic und dort eigene TR-Einträge.
- Fracht baut auf den Epics `simulationskern` und `liniennetz` auf; die Stories 018, 019, 027 bis 029 hängen zusätzlich an `schiffe`, `engpass` und `wirtschaft`.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/fracht-und-nachfrage.md verified, except the presentation criteria AC-57 to AC-68 (Visual/Feel, UI and the outsourced TR-fracht-011), which the Presentation epic verifies
- Logic and Integration stories have passing tests in the test root (`tests/unit/fracht/`, `tests/integration/fracht/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
