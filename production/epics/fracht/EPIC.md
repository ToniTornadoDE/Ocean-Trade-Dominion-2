# Epic: Fracht und Nachfrage

> **Layer**: Core
> **GDD**: design/gdd/fracht-und-nachfrage.md
> **Architecture Module**: `src/systeme/fracht/` (Core-Fachsystem Fracht)
> **Status**: Ready
> **Stories**: Not yet created — run `/create-stories fracht`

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

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/fracht-und-nachfrage.md verified, except those of the outsourced TR-fracht-011, which the Presentation epic verifies
- Logic and Integration stories have passing tests in the test root (`tests/unit/fracht/`, `tests/integration/fracht/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
