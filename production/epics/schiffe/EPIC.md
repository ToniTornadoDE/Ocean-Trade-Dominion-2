# Epic: Schiffe und Reisen

> **Layer**: Core
> **GDD**: design/gdd/schiffe-und-reisen.md
> **Architecture Module**: `src/systeme/schiffe/` (Core-Fachsystem Schiffe)
> **Status**: Ready
> **Stories**: 37 stories (037 In Review, 2026-12-24; siehe Abschnitt Stories)

## Overview

Dieses Epic baut unter `src/systeme/schiffe/` das Fachsystem, das die Flotte jeder Reederei bewegt. Es hält den Zustandsabschnitt `schiffe` mit den Schiffen als Stammobjekten, einer Zustandsmaschine mit sechs Zuständen und den Reisen als Bewegungsobjekten; jede Etappe ist ein geplantes Ereignis (`liegezeit_ende` Phase 20, `abfahrt` Phase 30, `ankunft` Phase 40), und veraltete Ereignisse verwirft das System über die `planungsnummer`. Es besitzt die Kommandoart `schiffszahl_setzen`, liefert `schiff_anlegen` als Teilwirkung von `schiff_kaufen` und ruft im selben Ereignis Liniennetz (Abfahrtszeiten), Fracht (Ladung holen und abgeben) und Engpass (Kai anfragen und freigeben) synchron auf. Es stellt Lesesichten je Schiff, je Linie und je Besitzer sowie `zuteilung_vorschau` bereit und meldet sich über den Modulvertrag `Fachsystem` beim Kern an (ADR-0005). TR-schiffe-008 (Render-Budget für 150 fahrende Rümpfe) ist in ein späteres Presentation-Epic für Karte oder Schiffsdarstellung ausgelagert. Ebenso ausgelagert ist TR-schiffe-012 (Tippantwort ≤ 100 ms ohne Kommando, Karte ändert sich erst nach Journal-Bestätigung), weil beide Teile Verhalten von Oberfläche und Karte beschreiben und nur durch ADR-0007 §5 und die Sonde aus ADR-0008 §7 gedeckt sind.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge | Keine Tag-Listen (Entscheidung 5); Burst-Grenze je Spielsekunde mit Überlauf nach t + 1 (Entscheidung 1). Deckt TR-schiffe-001 und -006. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. | HIGH |
| ADR-0002: Spielstand und Speicher-Port | Zustandsabschnitt je System im Format `LWSS`; Ladefolge nach §9, in der neue Regeldaten erst ab der Übernahme gelten. Deckt TR-schiffe-005 und -011. Accepted mit Klausel „WebKit-Rollback-Test“. | HIGH |
| ADR-0004: Regeldaten, Weltdaten und Datenformat | Schiffsklassen als Klasse-A-Regeldaten; neue Regeldaten wirken ab der nächsten Reise oder Liegezeit (§9). Deckt TR-schiffe-011. | HIGH (JSON-Verhalten; MEDIUM für den Rest) |
| ADR-0005: Fachsystem-Modulvertrag | `@abstract`-Basisklasse `Fachsystem`, Registrierung über `modul_registrieren`, Zustandsabschnitt, Ereignisarten mit Phase, Kommandoprüfung und -anwendung, Lesesichten, synchrone Fachaufrufe, Scheibengrenze `c_max_us`. Gilt für alle Core-Epics und deckt TR-schiffe-001 bis -004, -009 und -010. | HIGH |
| ADR-0008: Test- und Messinfrastruktur | gdUnit4 headless, Fakes, Test-Seams, Golden-Run und Sonden für die Scheibenzeit. Deckt TR-schiffe-007 (Gerätebudget für 7 000 Ereignisse). | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-schiffe-001 | Schiff ist Stammobjekt mit Feldern (`quelle`, `besitzer`, `klasse`, `linie`, `hafen`, `richtung`, `abschnitt`, `zustand`, `t_start`, `t_ankunft`, `t_abfahrt`, `planungsnummer`, `ausscheidend`, Posten), ohne Tag-Liste; Reise ist Bewegungsobjekt mit Zähler je Schiff, eine Überführung ist eine Reise mit eigenem Zählerwert (SR:33, SR:50, SR:113). Ein Posten besteht aus Kennung, Menge und Ausstiegshafen (SR:58). | ADR-0005 §2; ADR-0001 Entscheidung 5 ✅ (Modulvertrag; nur der Tag-Teil ist überholt, ADR-0005 §10) |
| TR-schiffe-002 | Zustandsmaschine mit sechs Zuständen (Unzugeteilt, Überführung, Fährt, Wartet auf Kai, Am Kai, Wartet auf Abfahrt) (SR:77-84). | ADR-0005 §2, §5 ✅ (Modulvertrag) |
| TR-schiffe-003 | Ereignisarten `liegezeit_ende` (Phase 20), `abfahrt` (Phase 30), `ankunft` (Phase 40); keine Zufallsziehungen (SR:110-111). Veraltete Ereignisse über `planungsnummer` verworfen, kein Fehler (SR:51-52, SR:264) – Kern braucht kein Löschen geplanter Ereignisse. | ADR-0005 ✅ |
| TR-schiffe-004 | Kommandos `schiffszahl_setzen` (eigen) und `schiff_anlegen` (Teil von `schiff_kaufen`), Ablehnungsgründe in Reihenfolge, keine Teilzuteilung (SR:68-73). Startzustand ruft Teilwirkungen ohne Kommando-Log (SR:34). | ADR-0005 ✅ |
| TR-schiffe-005 | Zustandsschlüssel `schiffe` Version 1, Schiffe aufsteigend nach `quelle`, inkl. Zähler `wartezeit_kai_s` je Besitzer (`wz_summe`, `wz_n`, `wz_t`, int64, monoton) in der Prüfsumme (SR:64, SR:114, AC-45 SR:684, AC-63 SR:729). | ADR-0002 ✅ |
| TR-schiffe-006 | Burst-Grenze des Kerns 7000 Ereignisse je Spielsekunde; Überschuss (größte `quelle`) nach t+1, E steigt (AC-59/60 SR:725-726). Ein Schiff erzeugt ≤ 2 Ereignisse je Sekunde (SR:204). | ADR-0001 Entscheidung 1 ✅ |
| TR-schiffe-007 | Gerätebudget iPhone 18 Pro/Safari: 7000 Ereignisse in ≤ 1000 ms Wanduhr, Kern bleibt Live, Rückstand < `live_rueckstand_max_s` 5, ≤ 3 Bildintervalle ≥ 33 ms (AC-61 SR:727). Schwellen sind Vorschlag. | ADR-0008 ✅ |
| TR-schiffe-009 | `flotte_max` 150 je Besitzer ist aus Ereignisbudget abgeleitet (`flotte_grenze` = `ereignisse_pro_tag`·`anteil_schiffe_pm`/(1000·`besitzer_anz`·`e_schiff_max`); Platzhalter 26 000, Anteil 700 ‰) (SR:184-202, SR:315-316). | ADR-0005 ✅ |
| TR-schiffe-010 | Lesesicht je Schiff, je Linie (`schiffe_zugeteilt`), je Besitzer (Flotte je Klasse, `wartezeit_kai_s(t)`), `zuteilung_vorschau(linie, soll)` ohne Zustandsänderung (SR:116). | ADR-0005 ✅ |
| TR-schiffe-011 | Neue Regeldaten wirken erst ab nächster Reise/Liegezeit; geplante Ereignisse bleiben (SR:268); `kapazitaet` kann unter Ladung fallen (SR:269). | ADR-0002 §9 Schritt 7; ADR-0004 §9 ✅ |

Abdeckung: 10 von 10 Anforderungen dieses Epics sind durch Accepted-ADRs gedeckt (Quelle: `docs/architecture/requirements-traceability.md`, Stand 2026-12-11). Ausgelagert in ein späteres Presentation-Epic: TR-schiffe-008 (dort ⚠️ teilweise gedeckt, die Zeichentechnik für 150 Rümpfe mit ≤ 1 Draw-Call fehlt) und TR-schiffe-012.

## Untraced Requirements

Keine.

## Offene Punkte vor Stories

- **K1, Kommandoart in Journal und Log — erledigt (2026-12-12):** Journal und Kommando-Log kodieren die Kommandoart als Namen, nie als Nummer (ADR-0002, ADR-0005 Abschnitt 4, Control Manifest).
- **Ereignisbudget je System und `flotte_max`:** Nach `docs/architecture/architecture.md` (Open Questions, Zeile „Ereignisbudget je System“, Nutzerentscheidung vom 2026-11-24) misst die Story, die `flotte_max` festlegt (TR-schiffe-009), die Aufteilung der rund 38 µs je Ereignis mit dem Werkzeug aus ADR-0008; `ereignisse_pro_tag` ist bis dahin nur der Platzhalter 26 000.
- Das GDD hat keine offene Frage mit einer Frist vor Epics oder vor Stories. Die Messungen zu `ereignisse_pro_tag`, `anteil_schiffe_pm` und den Schwellen von AC-61 (GDD Open Questions, Frist „vor der Produktion“) gehören in die Abnahmekriterien der Story zu TR-schiffe-007.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Regeldaten von Schiffe und Reisen lesen und prüfen | Logic | Ready | ADR-0004 |
| 002 | Zeitformeln `reise_s`, `liegezeit_s` und `halt_s` | Logic | Ready | ADR-0001 |
| 003 | Bezugsklasse einer Linie für die Planung | Logic | Ready | ADR-0005 |
| 004 | Ereignislast und Flottengrenze `flotte_grenze` | Logic | Ready | ADR-0005 |
| 005 | Datenmodell Schiff, Posten, Zustand und Reise | Logic | Ready | ADR-0005 |
| 006 | Doubles `EG-Double` und `FN-Double` und Fixtures | Logic | Ready | ADR-0008 |
| 007 | Modulhülle `Schiffe`, `SchiffeApi` und Anmeldung beim Kern | Logic | Ready | ADR-0005 |
| 008 | Zustandsabschnitt `schiffe` schreiben, lesen und kopieren | Logic | Ready | ADR-0005, ADR-0002 |
| 009 | Zähler `wartezeit_kai_s` je Besitzer | Logic | Ready | ADR-0002 |
| 010 | Teilprüfung und Teilwirkung `schiff_anlegen` | Logic | Ready | ADR-0005 |
| 011 | Prüfkette von `schiffszahl_setzen` | Logic | Complete | ADR-0005 |
| 012 | Auswahl der Schiffe beim Erhöhen der Schiffszahl | Logic | Complete | ADR-0005 |
| 013 | Auswahl der Schiffe beim Senken der Schiffszahl | Logic | Ready | ADR-0005 |
| 014 | Lesesicht `zuteilung_vorschau` | Logic | Complete | ADR-0005 |
| 015 | Zuteilen: Überführung und Ankunft am Wendehafen | Integration | Complete | ADR-0005 |
| 016 | Ereignis `ankunft` und Kai-Anfrage | Integration | Complete | ADR-0005 |
| 017 | Kai-Zuweisung, Löschen, Laden und Beginn der Liegezeit | Integration | Complete | ADR-0005 |
| 018 | Gelieferte Ladung prüfen und überzählige Posten zurückgeben | Integration | Complete | ADR-0005, ADR-0004 |
| 019 | Ereignis `liegezeit_ende`, Kai freigeben und Abfahrt reservieren | Integration | Complete | ADR-0005 |
| 020 | Ereignis `abfahrt`, Reise und `planungsnummer` | Logic | Complete | ADR-0005 |
| 021 | Umlauf über die ganze Linie | Integration | Complete | ADR-0005 |
| 022 | Senken anwenden: sofort unzugeteilt, `kai_verlassen`, Ladung zurück | Integration | Complete | ADR-0005 |
| 023 | `ausscheidend` markieren und zurückholen | Integration | Complete | ADR-0005 |
| 024 | Ausscheiden am Ende von Abschnitt oder Liegezeit | Integration | Complete | ADR-0005 |
| 025 | Abfahrten neu planen bei Taktwechsel und Storno | Integration | Complete | ADR-0005 |
| 026 | Auflösung einer Linie (`linie_aufgeloest`) | Integration | Complete | ADR-0005 |
| 027 | Phasenreihenfolge und Kommandosekunde | Integration | Complete | ADR-0005, ADR-0001 |
| 028 | Zustandsübergänge im Gesamtszenario | Integration | Complete | ADR-0005 |
| 029 | Neue Regeldaten wirken erst ab der nächsten Reise oder Liegezeit | Integration | Complete | ADR-0002, ADR-0004 |
| 030 | Lesesichten je Schiff, je Linie und je Besitzer | Logic | Complete | ADR-0005 |
| 031 | Standardszenario `SR` und Determinismus | Integration | Complete | ADR-0001, ADR-0008 |
| 032 | Burst-Grenze von 7000 Ereignissen je Spielsekunde | Integration | Complete | ADR-0001 |
| 033 | Gerätebudget für 7000 Ereignisse und Messung von `ereignisse_pro_tag` | Integration | Complete | ADR-0008 |
| 034 | Ereignisbudget je System messen und `flotte_max` festlegen | Integration | Complete | ADR-0005, ADR-0008 |
| 035 | Umlaufzeit `umlauf_s` als Quelle für Liniennetz und Takt | Logic | Ready | ADR-0005 |
| 036 | `SchiffZustand` und `am_kai()` in die Lesesicht | Logic | Complete | ADR-0005 |
| 037 | Startschiff legt beladen ab | Integration | In Review | ADR-0005 |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/schiffe-und-reisen.md verified, except the presentation criteria AC-49 to AC-58 and AC-62 (Visual/Feel, UI and the outsourced TR-schiffe-008 and TR-schiffe-012), which the Presentation epic verifies, and the web part of AC-43, which the host golden run verifies
- Logic and Integration stories have passing tests in the test root (`tests/unit/schiffe/`, `tests/integration/schiffe/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
