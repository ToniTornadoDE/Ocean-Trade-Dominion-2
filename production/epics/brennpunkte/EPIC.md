# Epic: Brennpunkte und Maßnahmen

> **Layer**: Feature
> **GDD**: design/gdd/brennpunkte-und-massnahmen.md
> **Architecture Module**: `src/systeme/brennpunkte/` (Feature-Fachsystem Brennpunkte)
> **Status**: Ready
> **Stories**: 18 stories (18 Ready, 0 Blocked) — siehe Abschnitt Stories
> **Control Manifest**: Version 2026-12-12
> **Governing ADRs**: ADR-0001, ADR-0004, ADR-0005, ADR-0007, ADR-0008
> **Engine Risk**: HIGH (alle governing ADRs HIGH; Godot 4.7.2, Knowledge Risk HIGH laut `docs/engine-reference/godot/VERSION.md`)
> **Requirements covered by Accepted ADRs**: 10 / 10

## Overview

Dieses Epic baut unter `src/systeme/brennpunkte/` das Fachsystem, an dem ins laufende Netz eingegriffen wird. Es liest bei jedem Blick aus den Lesesichten von Engpass, Fracht, Liniennetz und Schiffe bis zu drei Brennpunkte je Besitzer (Engpass, Frachtberg, Linie aus dem Takt, leere Linie) und bietet an jedem höchstens drei Maßnahmen an. Eine Maßnahme ist genau ein Spielerkommando `takt_setzen`, `schiffszahl_setzen` oder `grundsatz_setzen` mit absolutem Zielwert und eigener Eingriffs-ID; angeboten wird nur, was `kommando_pruefen` annimmt. Das System hat keinen eigenen Zustandsabschnitt und zieht keinen Zufall. „Bearbeitet“ liest es aus dem Log des laufenden Besuchs, angenommene Kommandos erhält es als Meldung. Gesendet wird von der Entscheidungs-Oberfläche; Kandidaten gehen an die Prognose. Liste und Sheet selbst baut das Presentation-Epic der Entscheidungs-Oberfläche.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge | Ereigniswarteschlange, Ganzzahl-Pflicht, Kommando-Log mit Eingriffs-IDs, Fork und Kontrollverläufe im Kern. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. Deckt TR-brennpunkte-005. | HIGH |
| ADR-0004: Regeldaten, Weltdaten und Datenformat | Regeldaten Klasse A und Stellschrauben Klasse B, Ladeprüfung mit Kreuzprüfungen, eigener Zahlenparser statt JSON-Zahlen. Deckt TR-brennpunkte-010. | HIGH (JSON-Verhalten; MEDIUM für den Rest) |
| ADR-0005: Fachsystem-Modulvertrag | `@abstract`-Basisklasse `Fachsystem`, Registrierung, Zustandsabschnitt, Kommandoprüfung und -anwendung, Lesesichten, synchrone Fachaufrufe, Besitzer und `quelle`. Deckt TR-brennpunkte-001, -002, -003, -004, -005, -006, -007 und -008. | HIGH |
| ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand | Lesesichten als einziger Leseweg der Darstellung, Inhalt des Ereignisstroms, Antwortbudgets. Deckt TR-brennpunkte-006 und -009. | HIGH |
| ADR-0008: Test- und Messinfrastruktur | gdUnit4 headless, Fakes, Fließkomma-Scan, Test-Seams, Golden-Run und Sonden. Deckt TR-brennpunkte-009. | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-brennpunkte-001 | Eine Maßnahme ist genau ein Spielerkommando `takt_setzen`, `schiffszahl_setzen` oder `grundsatz_setzen` mit eigener Eingriffs-ID ≠ 0; kein Bündel, keine eigene Markierung im Kern (Z.31). Brennpunkte erzeugt die Maßnahmen nur als fertige Kommandos (Kandidaten) und sendet nie; die Entscheidungs-Oberfläche sendet den bestätigten Kandidaten über `KommandoPort`, und der Kern vergibt die Eingriffs-ID bei der Annahmeprüfung in `kommando_senden` (Z.33, Z.96, Z.106; Kern Regeln 11, 15; ADR-0005 Abschnitt 7). | ADR-0005 §4 (Z.120–122), §7 (Z.175) ✅ |
| TR-brennpunkte-002 | Angeboten wird nur, was `kommando_pruefen` annimmt; der Aufruf ist wirkungsfrei (keine Vormerkung, kein Zähler, kein Log, kein Journal). Bis zu 3 Brennpunkte × 3 Maßnahmen = 9 Prüfaufrufe je Lesung (Z.33, Z.53; Kern Z.59). | ADR-0005 ✅ |
| TR-brennpunkte-003 | Die Brennpunktliste ist eine ungespeicherte Lesesicht je Besitzer, berechnet aus Lesesichten von Engpass, Liniennetz, Schiffe und Fracht; deterministisch (Ganzzahl, `rund_div`, Ordnung nach Kennung/`quelle`), höchstens `brennpunkt_max` (3) mit fester Sortierung (Z.38–48, Z.64, Z.67). | ADR-0005 §3 (Z.112), §7 (Z.193) ✅ |
| TR-brennpunkte-004 | „Bearbeitet“ wird aus dem Log des laufenden Besuchs gelesen, nicht gespeichert; der Kern liefert die angenommenen Spielerkommandos seit dem Öffnen und die Besuchsgrenze über die Log-Lesesicht (Z.65, Z.96; Kern Z.106). Auch `kai_kaufen`/`linie_kaufen` am Ort zählen. | ADR-0005 ✅ |
| TR-brennpunkte-005 | Hinweis „Ohne eigenen Nachweis“: Die Oberfläche braucht die Zahl der Maßnahmen im laufenden Fenster gegen `eingriffe_nachweis_max` (3); Investitionen mit ID zählen getrennt (Z.34, Z.259). | ADR-0005 §7 (Z.193, Log-Lesesicht); ADR-0001 E2 (Z.124) ✅ |
| TR-brennpunkte-006 | Bestätigen nur im Kernzustand Live; in Nachholen, Pausiert und während des Zeitraffers gesperrt mit Grund „Netz holt auf“. Zwischenzustand „Wird gesichert“ bis zur Journal-Bestätigung; zweites Kommando → `wartet_auf_sicherung`; Scheitern → `nicht_gesichert` ohne ID (Z.88, Z.252–254, AC-26 Z.611, AC-27 Z.612). | ADR-0005 §4 (Z.129); ADR-0007 §2, §7 (EingabeSperre) ✅ |
| TR-brennpunkte-007 | Kandidaten für die Prognose sind fertige Kommandos mit absolutem Zielwert (höchstens `massnahmen_je_brennpunkt` = 3, gesperrte nicht); beim Bestätigen prüft das besitzende System neu (`*_unveraendert` → Katalog neu lesen) (Z.53, Z.66, Z.251). | ADR-0005 §7 (Z.175), §4 ✅ |
| TR-brennpunkte-008 | Kein eigener Zustandsschlüssel, keine Zufallsziehung, keine Ereignisse → kein Spielstand-Abschnitt (Z.67, Z.291). | ADR-0005 §1 (Systemordnung), Risks Z.428, Neutral Z.419 ✅ |
| TR-brennpunkte-009 | Die Oberfläche übernimmt eine neue Liste nur beim Öffnen, beim Schließen eines Sheets und nach jeder angenommenen Maßnahme; die Lesesicht selbst ist immer aktuell (Z.233). Erstes Bild des Sheets ≤ 100 ms nach dem Tipp (AC Z.625). | ADR-0007 §5 (Antwortbudget 100 ms), ADR-0008 §7 (Sonde) ✅ |
| TR-brennpunkte-010 | Alle Stellschrauben sind Klasse B und stehen in der Klasse-B-Datei; eine Änderung erhöht die Regeldaten-Version nicht und verwirft keine Zwischenstände (Z.308; ADR-0004). Der Lader prüft `frachtberg_pm` ≤ 2000 und `brennpunkt_max` ≤ `engpass_max` gemeinsam mit Klasse A: Verletzt nur die aktive Klasse-B-Datei eine Bedingung, wird sie ganz abgelehnt, die Vorgaben gelten, ein Protokolleintrag entsteht und das Spiel startet; verletzen schon Vorgaben oder Klasse A sie, startet das Spiel nicht (Z.321; ADR-0004 Abschnitt 6). | ADR-0004 ✅ |

Abdeckung: 10 von 10 aktiven Anforderungen dieses Epics sind durch Accepted-ADRs gedeckt (Quelle: `docs/architecture/requirements-traceability.md`, Stand 2026-12-11; Anforderungstexte aus `docs/architecture/tr-registry.yaml`).

## Untraced Requirements

Keine.

## Offene Punkte vor Stories

- **UX-Form von Brennpunktliste und Brennpunkt-Sheet** (GDD Open Questions, Frist „Vor den Epics“, Zuständig `/ux-design`): Die UX-Spec `design/ux/brennpunkt.md` liegt vor, und das GDD hat ihre Nachzüge am 2026-12-08 und 2026-12-09 übernommen. In der Tabelle des GDD ist der Punkt nicht als erledigt markiert. Ob er geschlossen ist, entscheidet die Design-Seite; dieses Epic löst ihn nicht.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | [Stellschrauben Klasse B lesen und mit Klasse A kreuzprüfen](story-001-regeldaten-klasse-b-pruefen.md) | Logic | Ready | ADR-0004 |
| 002 | [Testgerüst: Netz BM-1, Regeldaten BM0 und Doubles](story-002-testgeruest-bm1-und-doubles.md) | Integration | Complete | ADR-0008, ADR-0005 |
| 003 | [Formeln `wartend_hl` und `frachtberg_teu`](story-003-formel-wartend-hl-und-frachtberg.md) | Logic | Complete | ADR-0005, ADR-0001 |
| 004 | [Formel `fuellung_pm` und Befund „leere Linie“](story-004-formel-fuellung-und-leere-linie.md) | Logic | Complete | ADR-0005, ADR-0001 |
| 005 | [Formeln der Schwere](story-005-formeln-schwere.md) | Logic | Complete | ADR-0005, ADR-0001 |
| 006 | [Lesesicht je Besitzer: vier Befundarten, kein Zustand](story-006-lesesicht-befunde-je-besitzer.md) | Logic | Complete | ADR-0005, ADR-0007 |
| 007 | [Verdeckung](story-007-verdeckung.md) | Logic | Complete | ADR-0005 |
| 008 | [Liste: Ordnung, Begrenzung und Gesamtzahl](story-008-liste-ordnung-und-gesamtzahl.md) | Logic | Complete | ADR-0005 |
| 009 | [Katalog je Brennpunkt, Ziel-Linie und Katalog-Grenzen](story-009-katalog-und-ziel-linie.md) | Logic | Complete | ADR-0005 |
| 010 | [Nur Annehmbares anbieten: `kommando_pruefen`, Gesperrt, keine Ziel-Linie](story-010-annehmbarkeit-ueber-kommando-pruefen.md) | Logic | Complete | ADR-0005 |
| 011 | [„Bearbeitet“ aus dem Log des laufenden Besuchs](story-011-bearbeitet-aus-dem-besuchslog.md) | Logic | Complete | ADR-0005, ADR-0001 |
| 012 | [Natürlicher Stopp des Besuchs](story-012-natuerlicher-stopp.md) | Logic | Complete | ADR-0005 |
| 013 | [Kandidaten für die Prognose und Neuprüfung](story-013-kandidaten-und-neupruefung.md) | Logic | Complete | ADR-0005 |
| 014 | [Bestätigen außerhalb von Live gesperrt: Feld der Lesesicht](story-014-sperre-ausserhalb-live.md) | Logic | Complete | ADR-0005, ADR-0007 |
| 015 | [Maßnahme erkennen und Hinweis „Ohne eigenen Nachweis“](story-015-hinweis-ohne-eigenen-nachweis.md) | Integration | Complete | ADR-0005, ADR-0001 |
| 016 | [Integration: jede Maßnahme ein Kommando mit eigener ID, ohne Kosten](story-016-integration-massnahme-und-kosten.md) | Integration | Complete | ADR-0005, ADR-0001 |
| 017 | [Integration: liegen bleiben, Schwellenwechsel, aufgelöste Linie](story-017-integration-stabilitaet-und-schwellenwechsel.md) | Integration | Complete | ADR-0005, ADR-0008 |
| 018 | [Integration: Determinismus über alle Befundarten, headless und Web](story-018-integration-determinismus.md) | Integration | Complete | ADR-0008, ADR-0005, ADR-0001 |
| 019 | [`ART_`/`NUTZ_` ohne fremde konkrete Klassen](story-019-art-und-nutz-ohne-fremde-klassen.md) | Logic | Complete | ADR-0005 |

QL-STORY-READY skipped — Lean mode (2026-12-14).

**Übertrag an das noch nicht angelegte Presentation-Epic Entscheidungs-Oberfläche (und Karte):** AC-27 (Doppeltipp, `wartet_auf_sicherung`, `nicht_gesichert` am Sheet), AC-31 bis AC-36 (Liste, Sheet, Sonderlagen, Übernahmezeitpunkte der Liste, Karte im Fokus, Sicherungsablauf) sowie die Anzeige-Teile von AC-8 und AC-26. TR-brennpunkte-009 (Übernahme der Liste nur bei Öffnen, Schließen, Annahme; erstes Bild ≤ 100 ms) liegt vollständig dort. Dieses Epic liefert die Daten dafür in der Lesesicht (Stories 008, 010 bis 015).

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/brennpunkte-und-massnahmen.md verified; criteria that only concern the display are verified together with the Presentation epic that owns the screen (`/create-stories` assigns them)
- Logic and Integration stories have passing tests in `tests/unit/brennpunkte/` and `tests/integration/brennpunkte/`
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
