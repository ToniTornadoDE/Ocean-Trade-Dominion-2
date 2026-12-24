# Epic: Investitionen und Netzstile

> **Layer**: Feature
> **GDD**: design/gdd/investitionen-und-netzstile.md
> **Architecture Module**: `src/systeme/investitionen/` (Feature-Fachsystem Investitionen)
> **Status**: Ready
> **Stories**: 18 angelegt: story-018 In Review (2026-12-24, neuer Einstieg); story-001 Complete (Modulhülle, technical-director 2026-12-15); story-002 bis story-017 Complete (2026-12-20) (`/create-stories investitionen`, 2026-12-20, Manifest 2026-12-19). AC-36 und AC-37 (UI) bleiben beim Presentation-Epic der Entscheidungs-Oberfläche.
> **Control Manifest**: Version 2026-12-12
> **Governing ADRs**: ADR-0001, ADR-0002, ADR-0004, ADR-0005, ADR-0008
> **Engine Risk**: HIGH (alle governing ADRs HIGH; Godot 4.7.2, Knowledge Risk HIGH laut `docs/engine-reference/godot/VERSION.md`)
> **Requirements covered by Accepted ADRs**: 13 / 13

## Overview

Dieses Epic baut unter `src/systeme/investitionen/` das Fachsystem, das Gewinn in Netz verwandelt. Es besitzt die vier Kaufkommandos `schiff_kaufen`, `linie_kaufen`, `kai_kaufen` und `region_erschliessen` und hält im Zustandsabschnitt `investitionen` die Erschließung der Regionen je Besitzer. Jedes Kommando prüft in fester Reihenfolge Nutzdaten, Zielsystem und Kasse (`kauf_pruefen` von Wirtschaft); die Wirkung bucht den Preis und führt die Teilwirkung des Zielsystems atomar im selben Schritt aus, damit Geld und Netz nie auseinanderlaufen. Spielende Person und KI-Reederei kaufen über dieselben Kommandos; `linie_kaufen` und `kai_kaufen` tragen eine eigene Eingriffs-ID und damit einen eigenen Nachweis. Einen Netzstil wählt niemand: Die Lesesicht zeigt Regionen, Preise, Deckung durch die Kasse und ein Stilmaß, das Test-Messung und später die Chronik lesen. Das Investieren-Sheet baut das Presentation-Epic der Entscheidungs-Oberfläche.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge | Ereigniswarteschlange, Ganzzahl-Pflicht, Kommando-Log mit Eingriffs-IDs, Fork und Kontrollverläufe im Kern. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. Deckt TR-investitionen-006. | HIGH |
| ADR-0002: Spielstand und Speicher-Port | Zustandsabschnitte im Format `LWSS`, Verwaltungsdaten außerhalb der Prüfsumme, Migration und Ladefolge. Accepted mit Klausel „WebKit-Rollback-Test“. Deckt TR-investitionen-014. | HIGH |
| ADR-0004: Regeldaten, Weltdaten und Datenformat | Regeldaten Klasse A und Stellschrauben Klasse B, Ladeprüfung mit Kreuzprüfungen, eigener Zahlenparser statt JSON-Zahlen. Deckt TR-investitionen-013. | HIGH (JSON-Verhalten; MEDIUM für den Rest) |
| ADR-0005: Fachsystem-Modulvertrag | `@abstract`-Basisklasse `Fachsystem`, Registrierung, Zustandsabschnitt, Kommandoprüfung und -anwendung, Lesesichten, synchrone Fachaufrufe, Besitzer und `quelle`. Deckt TR-investitionen-001, -002, -003, -004, -005, -006, -008, -009, -010, -011, -012 und -014. | HIGH |
| ADR-0008: Test- und Messinfrastruktur | gdUnit4 headless, Fakes, Fließkomma-Scan, Test-Seams, Golden-Run und Sonden. Deckt TR-investitionen-012. | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-investitionen-001 | Vier Kaufkommandos (`schiff_kaufen`, `linie_kaufen`, `kai_kaufen`, `region_erschliessen`) über die gemeinsame Kommandoschnittstelle, gleich für Spieler und KI (Z.33, Tabelle Z.73–79). | ADR-0005 §4 (Z.124–125) ✅ |
| TR-investitionen-002 | Prüfreihenfolge Nutzdaten → Zielsystem → `kauf_pruefen`, erster Grund gilt; Ausnahme `kai_kaufen` (`hafen_unbekannt` zuerst); bei `linie_kaufen` und `kai_kaufen` steht `preis_abweichend` zwischen den Gründen des Zielsystems und denen von `kauf_pruefen`; über `kommando_pruefen` einzeln aufrufbar (Z.34, Z.76–77). Der Kern muss die Prüfung an das besitzende System delegieren, das Teilprüfungen anderer Systeme verkettet. | ADR-0005 ✅ |
| TR-investitionen-003 | Wirkung wiederholt die ganze Prüfung; Buchung (`kauf_buchen`) und Teilwirkung des Zielsystems atomar im selben Schritt; Scheitern: Spieler im Hauptverlauf E+1, KI ohne E; im Kontrollverlauf Ablehnung schon in der Prüfung ohne E (Z.35, Z.250, AC-33 Z.538). | ADR-0005 ✅ |
| TR-investitionen-004 | KI-Kommandos sind direkt nach der Prüfung angenommen, wirken aber erst am Ende der Sekunde; höchstens ein Kaufkommando je KI-Besitzer und Sekunde (Z.33, AC-10 Z.468; Kern Z.58). Der Kern braucht eine Kommando-Warteschlange je Sekunde mit Anwendung nach den Ereignissen. | ADR-0005 ✅ |
| TR-investitionen-005 | Die Prüfung merkt die `quelle` neuer Stammobjekte vor und schreibt sie in die Nutzdaten (Spieler Bereich 0, KI Bereich 1) (Z.36, AC-11 Z.469; Kern Z.64). | ADR-0005 ✅ |
| TR-investitionen-006 | Eingriffs-IDs: `linie_kaufen`, `kai_kaufen`, `linie_aufloesen` ja (Kontingent `investitionen_nachweis_max`), `schiff_kaufen`, `region_erschliessen` ID 0. Die ID steht nur in Kommando, Log und Nachweis-Eintrag; Kaufzeile und neue Linie speichern sie nicht (Z.42–43, AC-14 Z.475; ADR-0001 Entscheidung 5). | ADR-0005 §4 (Z.120, Z.124–125); ADR-0001 E5 ✅ |
| TR-investitionen-007 | Tag-Listen und eingriff_anlegen in der Kaufzeile (entfallen seit dff2672; IDs stehen nach TR-investitionen-006 nur in Kommando, Log und Nachweis-Eintrag) | entfallen (Registry `status: deprecated`) |
| TR-investitionen-008 | `kauf_vorpruefen(besitzer, kommando)` als eigene Vorprüfung (erschlossen) außerhalb der Kommandoprüfung, damit geloggte Käufe im Kontrollverlauf laufen, auch wenn dort eine Erschließung fehlt (Z.49). | ADR-0005 §7 (`kauf_vorpruefen` als Abfrage der Investitionen-Lesesicht) ✅ |
| TR-investitionen-009 | Zustand `investitionen` v1 (sortierte Regionslisten je Besitzer), in der Prüfsumme (Z.68). | ADR-0005 §2 ✅ |
| TR-investitionen-010 | Startzustand je Besitzer ohne Kommando-Log in Bereich 1 und in fester Reihenfolge (Linie, dann Schiff, dann Zuteilung), nach `identitaet` (Z.59; Kern Z.83). | ADR-0005 ✅ |
| TR-investitionen-011 | Lesesicht je Besitzer: Regionen, `erschlossen(hafen)`, Preise, Deckung durch die Kasse, Stilmaß (Stilmaß nicht in der Prüfsumme) (Z.64, Z.69). | ADR-0005 §3 ✅ |
| TR-investitionen-012 | Determinismus: 0 Zufall, 0 Ereignisse; live, in einem Stück nachgeholt und nach Speichern/Laden bitgleiche P, Log und `investitionen` (AC-34 Z.539). Spielerkäufe nur in Live, Knöpfe sonst gesperrt (Z.236, AC-36 Z.547). | ADR-0005 §4, §7 (Z.174, Z.183); ADR-0008 §4 ✅ |
| TR-investitionen-013 | Preise und Grenzen in Regeldaten Klasse A, `kaufpreis` aus den Weltdaten; Ladeprüfung inkl. Kreuzprüfungen, Smoke-Check bricht den Bau ab (Z.110, AC-35 Z.543). | ADR-0004 ✅ |
| TR-investitionen-014 | `linie_kaufen` und `kai_kaufen` tragen den Kaufpreis in den Nutzdaten. Prüfung und wiederholte Prüfung in der Wirkung vergleichen ihn mit `kaufpreis_von(linie)` bzw. `kaufpreis_von(kai, hafen, zahl)`; bei Abweichung lautet die Ablehnung `preis_abweichend`. So bucht ein Kommando aus dem Journal nach einem Regeldatenwechsel nie einen anderen Preis, als der Nachweis aus dem Kommando abgelegt hat (Z.76–77; AC-27 Z.517 und Z.522; UI Requirements Z.365; Nachweis Z.55). `schiff_kaufen` und `region_erschliessen` brauchen den Preis nicht in den Nutzdaten. | ADR-0005 §4 (Z.133); ADR-0002 §9 Schritt 11 ✅ |

Abdeckung: 13 von 13 aktiven Anforderungen dieses Epics sind durch Accepted-ADRs gedeckt (Quelle: `docs/architecture/requirements-traceability.md`, Stand 2026-12-11; Anforderungstexte aus `docs/architecture/tr-registry.yaml`). Entfallen und nicht gezählt: TR-investitionen-007.

## Untraced Requirements

Keine.

## Offene Punkte vor Stories

- Das GDD hat keine offene Frage mit einer Frist vor Epics oder vor Stories.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/investitionen-und-netzstile.md verified; criteria that only concern the display are verified together with the Presentation epic that owns the screen (`/create-stories` assigns them)
- Logic and Integration stories have passing tests in `tests/unit/investitionen/` and `tests/integration/investitionen/`
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Modulhülle `Investitionen`, Abschnitt `investitionen` v1 und leerer Startzustand | Integration | Complete | ADR-0005 |
| 002 | Regeldaten-Abschnitt `investitionen` laden und prüfen | Logic | Complete | ADR-0004, ADR-0005 |
| 003 | Formeln `kaufpreis_von`, `region_preis` und Stilmaß `hub_pm` | Logic | Complete | ADR-0005, ADR-0001 |
| 004 | Ziel-Doubles, Aufrufprotokoll und Fixtures für Investitionen | Logic | Complete | ADR-0008, ADR-0005 |
| 005 | Kommando `schiff_kaufen` und der gemeinsame Kaufrahmen | Logic | Complete | ADR-0005 |
| 006 | Startzustand nach Regel 15: Heimatregion, Startlinie, Startschiff, Zuteilung | Integration | Complete | ADR-0005, ADR-0001 |
| 007 | Kommando `region_erschliessen` und Erschließung im Zustand | Logic | Complete | ADR-0005, ADR-0002 |
| 008 | Kommando `linie_kaufen` mit Kaufpreis in den Nutzdaten | Logic | Complete | ADR-0005, ADR-0001, ADR-0002 |
| 009 | Kommando `kai_kaufen` mit Zielzahl, Kaufpreis und ohne Rückbau | Logic | Complete | ADR-0005 |
| 010 | Lesesicht `investitionen` und Vorprüfung `kauf_vorpruefen` | Logic | Complete | ADR-0005 |
| 011 | Kommandoregistrierung, Eingriffs-IDs und Kontingent `investitionen_nachweis_max` | Integration | Complete | ADR-0001, ADR-0005, ADR-0006 |
| 012 | KI-Käufe am Sekundenende und Kaufzeitpunkt ohne Kaufenster | Logic | Complete | ADR-0005, ADR-0001 |
| 013 | Ablehnungsgründe aller Kaufkommandos mit echten Teilprüfungen und Dispo | Logic | Complete | ADR-0005 |
| 014 | Integration mit echtem Wirtschaft und Abrechnung und echtem Schiffe und Reisen | Integration | Complete | ADR-0005 |
| 015 | Integration mit echtem Liniennetz und Takt und echtem Engpass und Grundsätze | Integration | Complete | ADR-0005 |
| 016 | Kontrollverlauf ohne Kauf und abgelehnte Käufe im Kontrollverlauf | Integration | Complete | ADR-0001, ADR-0006, ADR-0005 |
| 017 | Determinismus: Live, Nachholen, Speichern und Laden; Stilmaß ohne Wirkung | Integration | Complete | ADR-0008, ADR-0002, ADR-0001 |
| 018 | Startladung im Startzustand und Ableitung von `vorlauf_s` | Integration | In Review | ADR-0005, ADR-0003 |

Zuordnung der GDD-Kriterien: AC-1, AC-2, AC-5 → 003; AC-3, AC-4, AC-35 → 002; AC-7, AC-9, AC-21 → 005; AC-22, AC-23 → 006; AC-13 (Regionsteil), AC-17, AC-19, AC-25 → 007; AC-8, AC-11 → 008; AC-20 → 009; AC-18, AC-26 → 010; AC-6, AC-14, AC-15, AC-16 (Kern-Teil) → 011; AC-10 (erster Teil), AC-12 → 012; AC-13 (Dispo-Teil), AC-27 → 013 (die Zeilen mit `preis_abweichend` zusätzlich in 008 und 009); AC-28, AC-30 → 014; AC-29, AC-31 → 015; AC-32, AC-33 → 016; AC-24, AC-34 → 017. Außerhalb dieses Epics: AC-10 zweiter Teil (KI-Reederei AC-39) und die Herkunft des KI-Heimathafens aus den KI-Regeldaten (KI-Reederei AC-4) im KI-Epic; AC-36, AC-37 und der Hinweistext aus AC-16 im noch nicht angelegten Presentation-Epic der Entscheidungs-Oberfläche.
