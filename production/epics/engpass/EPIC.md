# Epic: Engpass und Grundsätze

> **Layer**: Core
> **GDD**: design/gdd/engpass-und-grundsaetze.md
> **Architecture Module**: `src/systeme/engpass/` (Core-Fachsystem Engpass)
> **Status**: Ready
> **Stories**: 34 stories (alle Ready), siehe Tabelle `## Stories`

## Overview

Dieses Epic baut unter `src/systeme/engpass/` das Fachsystem, das die Kais jeder Reederei und ihre drei Reederei-Grundsätze verwaltet. Es hält den Zustandsabschnitt `engpass` mit den Kais nur dort, wo sie von `start_kais` abweichen, der Belegung, den Warteschlangen ohne gespeicherte Reihenfolge und den Grundsätzen je Besitzer; die Ordnung der Warteschlange rechnet es bei jeder Zuweisung aus Grundsatz, Alterssicherung und `quelle` neu. Schiffe und Reisen fragt synchron über `kai_anfragen`, `kai_freigeben` und `kai_verlassen` an und erhält im selben Schritt den Rückruf `kai_zugewiesen`; Fracht und Nachfrage holt über `lade_regeln` die Wahl Beim Laden, die Höchstmenge und die Umsteige-Bremse. Das System besitzt die Kommandoart `grundsatz_setzen`, liefert `kais_setzen` als Teilwirkung von `kai_kaufen`, plant keine Ereignisse, zieht keinen Zufall und berechnet Engpässe beim Lesen, statt sie zu speichern. Beim Laden weist es nach gestiegenem `start_kais` als Schritt 9 der Ladefolge zu. Es meldet sich über den Modulvertrag `Fachsystem` beim Kern an (ADR-0005). TR-engpass-010 (Tippantwort ≤ 100 ms, die Wahl ändert nur die Anzeige) ist in ein späteres Presentation-Epic ausgelagert, weil sie allein das Verhalten des Grundsätze-Blatts beschreibt und nur durch ADR-0007 §5 und die Sonde aus ADR-0008 §7 gedeckt ist.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge | Ganzzahl-Pflicht und feste Ordnung im Kern (Constraints). Deckt TR-engpass-003. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. | HIGH |
| ADR-0002: Spielstand und Speicher-Port | Zustandsabschnitt je System im Format `LWSS`; Ladefolge nach §9 mit der Kai-Zuweisung von Engpass als Schritt 9, nach dem Fracht-Wegplan und vor der Invarianten-Prüfung. Deckt TR-engpass-006 und -009. Accepted mit Klausel „WebKit-Rollback-Test“. | HIGH |
| ADR-0004: Regeldaten, Weltdaten und Datenformat | `start_kais` und die Grenzwerte als Regeldaten; Regeldaten außerhalb des Bereichs sind ungültig, das Spiel startet nicht, einen Rückfall auf alte Regeldaten gibt es nicht (§5). Deckt TR-engpass-009. | HIGH (JSON-Verhalten; MEDIUM für den Rest) |
| ADR-0005: Fachsystem-Modulvertrag | `@abstract`-Basisklasse `Fachsystem`, Registrierung über `modul_registrieren`, Zustandsabschnitt, Kommandoprüfung und -anwendung, Lesesichten, synchrone Fachaufrufe, Besitzer und `quelle` (§6, Ausnahme Kaikapazität), Scheibengrenze `c_max_us`. Gilt für alle Core-Epics und deckt TR-engpass-001 bis -009. | HIGH |
| ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand | Lesesichten als einziger Leseweg der Darstellung (§1), auch im Zeitraffer mit dem Stand zur gelesenen Zeit. Deckt TR-engpass-008. | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-engpass-001 | Kaikapazität je (Besitzer 1–255, Hafen) ohne eigene `quelle`; Kern Regel 16 nennt diese Ausnahme inzwischen selbst (EG:28, EG:318). Zustand hält `kais` nur bei Abweichung von `start_kais` (EG:28). | ADR-0005 §6, §2 ✅ |
| TR-engpass-002 | Synchrone API: `kai_anfragen` (→ `am_kai`/`warten`), `kai_freigeben`, `kai_verlassen`; Rückruf `kai_zugewiesen(schiff)` an Schiffe im selben Schritt, Zuweisung Schiff für Schiff (EG:30-32, EG:110). Fehlaufrufe: nichts ändert sich, Kern-Fehlerzähler +1 (EG:285). | ADR-0005 ✅ |
| TR-engpass-003 | Warteschlange speichert keine Reihenfolge; Ordnung wird bei jeder Zuweisung aus Grundsatz + Alterssicherung + `quelle` berechnet (EG:50). | ADR-0005 §2; ADR-0001 Constraints ✅ (Modulvertrag) |
| TR-engpass-004 | `lade_regeln(besitzer, hafen)` liefert Wahl Beim Laden, Höchstmenge, `umstieg_grenze_teu`; Bremse prüft bei jedem Aufruf die aktuelle Kette, kein gespeicherter Bremszustand (EG:57, EG:300). | ADR-0005 §8 ✅ |
| TR-engpass-005 | Keine Ereignisse, keine Zufallsziehungen, `rund_div`, kein Fließkomma; einzige `ab_div`-Ausnahme `kais_noetig` (EG:75, EG:121). | ADR-0005 ✅ |
| TR-engpass-006 | Zustandsschlüssel `engpass` Version 1: abweichende `kais`, `belegt`, Warteschlangen mit `anfrage_t`, `stau_seit`, Grundsätze je Besitzer; Paare nach (Besitzer, Hafen), Warteschlangen nach `quelle`; bitgleich unabhängig von Einfügefolge (EG:76, AC-31 EG:588). Beim Laden nichts neu berechnet (EG:309). | ADR-0005; ADR-0002 ✅ |
| TR-engpass-007 | Kommandos `grundsatz_setzen` (eigen) und `kais_setzen` (nur Teil von `kai_kaufen`), Ablehnungsgründe in Reihenfolge (EG:80-85). | ADR-0005 §4 ✅ |
| TR-engpass-008 | Engpass ist gelesen, nicht gespeichert; Lesesicht je (Besitzer, Hafen) und je Besitzer höchstens `engpass_max` 3 nach Schwere plus Gesamtzahl; je Linie wartende Schiffe (EG:61, EG:73-74). Lesesicht im Zeitraffer liefert Stand zur gelesenen Zeit (EG:308). | ADR-0005 §3, §7; ADR-0007 §1 ✅ |
| TR-engpass-009 | Steigt `start_kais` durch neue Regeldaten, weist Engpass beim Laden nach Regel 4 zu: nach der Übernahme des Spielstands und dem Neubau des Fracht-Wegplans, vor der Invarianten-Prüfung und bevor die Journal-Einträge wirken (Schritt 9 der Ladefolge); je zugewiesenem Schiff im selben Schritt Rückruf `kai_zugewiesen` in Schiffe (EG:280; SP:49; ADR-0002 Abschnitt 9). Regeldaten außerhalb des Bereichs sind ungültig: Das Spiel startet nicht, beide Plätze bleiben unberührt, einen Rückfall auf alte Regeldaten gibt es nicht (EG:121; ADR-0004 Abschnitt 5). | ADR-0004; ADR-0002; ADR-0005 ✅ |

Abdeckung: 9 von 9 Anforderungen dieses Epics sind durch Accepted-ADRs gedeckt (Quelle: `docs/architecture/requirements-traceability.md`, Stand 2026-12-11). Ausgelagert in ein späteres Presentation-Epic: TR-engpass-010.

## Untraced Requirements

Keine.

## Offene Punkte vor Stories

- **K1, Kommandoart in Journal und Log — erledigt (2026-12-12):** Journal und Kommando-Log kodieren die Kommandoart als Namen, nie als Nummer (ADR-0002, ADR-0005 Abschnitt 4, Control Manifest).
- Das GDD hat keine offene Frage mit einer Frist vor Epics oder vor Stories; die übrigen offenen Fragen (`umstieg_grenze_teu`, Lesbarkeit der Marke, Töne) haben die Frist Prüfpunkt A oder Audio.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Regeldaten von Engpass prüfen | Logic | Ready | ADR-0004 |
| 002 | Formeln Schwere, Kai-Last und kurze Liegezeit | Logic | Ready | ADR-0001 |
| 003 | Modulhülle `Engpass`, `EngpassApi` und Anmeldung beim Kern | Integration | Ready | ADR-0005 |
| 004 | Testgerüst: Fixture `EG-Netz`, `SR-Double`, `FN-Double`, Wirtschaft-Double | Config/Data | Ready | ADR-0008 |
| 005 | Datenmodell: Kai-Paar, Anfrage und Grundsätze | Logic | Ready | ADR-0005 |
| 006 | Zustandsabschnitt `engpass` schreiben und lesen | Logic | Ready | ADR-0002 |
| 007 | Kaikapazität und Belegung lesen | Logic | Ready | ADR-0005 |
| 008 | `kai_anfragen` | Logic | Ready | ADR-0005 |
| 009 | `kai_freigeben` und Zuweisung Schiff für Schiff | Logic | Ready | ADR-0005 |
| 010 | `kai_verlassen` und Fehlaufrufe | Logic | Ready | ADR-0005 |
| 011 | `kais_setzen`: Teilprüfung | Logic | Ready | ADR-0005 |
| 012 | `kais_setzen`: Teilwirkung | Logic | Ready | ADR-0005 |
| 013 | Grundsatz Am Kai: Ordnungen `zuerst_da`, `dichter_takt`, `wenig_arbeit` | Logic | Ready | ADR-0005 |
| 014 | Alterssicherung | Logic | Complete | ADR-0005 |
| 015 | `grundsatz_setzen`: Prüfkette und Kommandoname | Logic | Ready | ADR-0005 |
| 016 | `grundsatz_setzen`: Wirkung | Logic | Complete | ADR-0005 |
| 017 | `lade_regeln` für Fracht | Logic | Complete | ADR-0005 |
| 018 | `wert_ersatz` für die Wahl `wertvoll` | Logic | Complete | ADR-0005 |
| 019 | Lesesicht je (Besitzer, Hafen): Felder, Lage und Bremse | Logic | Complete | ADR-0005, ADR-0007 |
| 020 | Lesesicht: Warteschlange in Reihenfolge und wartende Schiffe je Linie | Logic | Complete | ADR-0005 |
| 021 | Lesesicht je Besitzer: Engpassliste und Gesamtzahl | Logic | Complete | ADR-0005, ADR-0007 |
| 022 | Invariante `belegt` gegen Schiffe Am Kai | Logic | Complete | ADR-0005, ADR-0002 |
| 023 | Zuweisung beim Laden bei gestiegenem `start_kais` | Logic | Complete | ADR-0002 |
| 024 | Statische Prüfung: ohne Zufall, Ereignisse und Fließkomma | Logic | Ready | ADR-0001 |
| 025 | Integration: Kai-Zuweisung als Schritt 9 der Ladefolge | Integration | Complete | ADR-0002, ADR-0004 |
| 026 | Integration: Wartende gehen vor neu Ankommenden (Phase 20 vor 40) | Integration | Complete | ADR-0005 |
| 027 | Integration: Wahlen Beim Laden mit echtem Fracht | Integration | Complete | ADR-0005 |
| 028 | Integration: `kurz_laden` mit echtem Fracht und Schiffe | Integration | Complete | ADR-0005 |
| 029 | Integration: Umsteige-Bremse und zurückgegebene Ladung | Integration | Complete | ADR-0005 |
| 030 | Integration: keine Verklemmung der Umsteige-Bremse | Integration | Complete | ADR-0005 |
| 031 | Integration: Stabilität der Umsteige-Bremse über 60 Tage | Integration | Complete | ADR-0008, ADR-0005 |
| 032 | Integration: bitgleiche Doppelläufe | Integration | Complete | ADR-0001, ADR-0008 |
| 033 | Integration: live, Nachholen und Speichern/Laden | Integration | Complete | ADR-0002 |
| 034 | Integration: Fork mit `grundsatz_setzen` und `kai_kaufen` | Integration | Complete | ADR-0001, ADR-0005 |
| 035 | Am Kai über `SchiffeLesesicht.am_kai()` statt Zahl 4 | Logic | Complete | ADR-0005 |
| 036 | `EngpassPaarSicht.Quelle.wartend_b` an `Fracht.lesesicht` anbinden | Integration | Complete | ADR-0005 |
| 037 | Engpass holt `WirtschaftApi` über `apis_verdrahten`, auch im Fork | Integration | Complete | ADR-0005 |
| 038 | Grundsatz Am Kai liest Takt und Lösch-Menge aus den Lesesichten | Integration | Complete | ADR-0005 |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/engpass-und-grundsaetze.md verified, except the presentation criteria AC-33 to AC-43 (Visual/Feel, UI and the outsourced TR-engpass-010), which the Presentation epic verifies, AC-5, which Investitionen und Netzstile verifies, and the web part of AC-29, which the web platform measurement verifies
- Logic and Integration stories have passing tests in the test root (`tests/unit/engpass/`, `tests/integration/engpass/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
