# Sprint 15 — 2027-06-28 to 2027-07-11

> **PR-SPRINT:** übersprungen — Lean mode (`review_mode: lean` aus `modes.rigor: standard`). Es wurde kein Producer-Gate gestartet.
> **Milestone:** Es ist kein Milestone definiert (`production/milestones/` fehlt weiter). Der Sprint ist allein gegen den Story-Backlog unter `production/epics/` geplant.
> **Risk Register:** Es gibt kein Risk Register (`production/risk-register/` fehlt weiter). Die Risiken unten stammen aus diesem Sprint, aus Sprint 1 bis 14 und aus dem Lauf von `tools/produktion/story_graph.py`.
> **QA Plan:** Für Sprint 15 gibt es keinen QA-Plan. `/qa-plan sprint` läuft vor Beginn der Umsetzung (Option [A], Empfehlung).
> **Planungsmodus:** Eigenständige Planung wie in Sprint 5 bis 14, ohne Rückfragen; jede Frage der Skill-Phasen ist mit der Empfehlung beantwortet. Vorlage ist `production/sprints/sprint-014.md`.
> **Auswahl:** Grundlage ist `python3 -I tools/produktion/story_graph.py . --frei` am 2026-12-14 nach Commit `11997450`: 339 Stories, **9 Epic-Kanten, 1 Zyklus** (11 Stories, alle Complete, unverändert), 17 freie Stories (davon 3 In Progress im Geräteblock, 1 Blocked). Maßgeblich ist der Status in den Story-Dateien, nicht `production/sprint-status.yaml`: 170 Complete, 165 Ready, 3 In Progress, 1 Blocked (`weltdaten/026`). Sprint 14 ist vollständig geliefert (alle 15 Story-Dateien done); `simulationskern/050` schloss nach Teil C, die Reste stehen in `simulationskern/054`.
> **Entscheidungen des Nutzers vom 2026-12-14:** (1) Feature-Epics vor der Presentation-Schicht; die ersten freien Glieder von Ereignisse und Brennpunkte sind eingeplant. (2) Reale Weltdaten: Agenten bauen einen vorläufigen MVP-Datenbestand als eigene Story (`weltdaten/027`, neu); der Nutzer gibt ihn später anhand eines Kartenbilds frei. `weltdaten/026` ist von Blocked auf Ready gesetzt, mit einer Kante auf 027. (3) Die Presentation-ADRs 0009 bis 0012 stehen auf Proposed; es gibt keine Presentation-Stories in diesem Sprint.
> **Neue Stories:** `production/epics/weltdaten/story-027-vorlaeufiger-mvp-quelldatenbestand.md` und `production/epics/simulationskern/story-055-kern-arbeit-offen.md` (Lücke `arbeit_offen`; die Kante von `host/012` ist darauf verengt).
> **Gerätepflicht:** Der Geräteblock S10-G braucht das iPhone. **Der Nutzer muss das iPhone dafür bedienen.** Browserläufe unter Chromium laufen über das Playwright-Plugin `playwright@claude-plugins-official`.

## Sprint Goal

Sprint 15 schließt die Kern-Zusammenführung mit den Resten aus Sprint 14 ab (`simulationskern/054`, in vier Teilen), belegt den Regeldaten-Wechsel und die entfernte Kennung im Standardszenario, baut den Host von den Zeitscheiben bis zur Hauptszene mit verdrahtetem Kern und legt den vorläufigen MVP-Weltdatenbestand mit Kartenbild an. Dazu beginnen die Feature-Epics Brennpunkte und Ereignisse mit ihren Regeldaten, und der Geräteblock S10-G kommt unverändert mit.

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| Echter `Kern` mit Planern, Fork, Strom, Sonde (`simulationskern/050`) | exists (Complete) |
| Standardszenario `SZ`, Nachholen, Kern-Laden, Regeldaten-Wechsel (`simulationskern/012`, `023`, `029`, Kern-Laden) | exists (Complete) |
| `ScheibenPort` (`simulationskern/005`), Klasse-B-Lader (`weltdaten/008`) | exists (Complete) |
| Hauptszene `src/host/host.tscn` und `run/main_scene` in `project.godot` | built by host/008 (S15-06) |
| Fake-Kern für den Host-Test | built by host/008 (S15-06) |
| Bauwerkzeug (`tools/weltdaten/werkzeug_lauf.gd`, `weltdaten/022`) | exists (Complete) |
| Quelldaten unter `assets/data/regeldaten/quelle/` | built by weltdaten/027 (S15-08) |
| Weg zum Kartenbild (Skript oder Web-Testbau mit Screenshot) | built by weltdaten/027 (S15-08); es gibt kein Epic Karte |
| Regeldaten-Schema und Lader (`src/welt/welt_schema.gd`, `lader.gd`) | exists (Complete) |
| **Bildschirm der Startfehler-Meldung** („Spieldaten beschädigt …“, host/009 AC-B1) | **missing** |

**Fehlender Bedarf:** Kein Bildschirm zeigt die Startfehler-Meldung; host/009 AC-B1 verlangt aber deren Screenshot. Drei Wege sind offen: (a) eine Ready-Story einziehen, die den Bildschirm baut — es gibt keine, das Epic Einstieg ist nicht angelegt; (b) mit `/create-stories` zuerst eine Story dafür schreiben, was an der Presentation-Schicht hängt (Entscheidung 3 schließt das aus); (c) AC-B1 aus host/009 in ein späteres Einstieg-Epic übertragen. **Empfehlung (c)**, vom Koordinator ausdrücklich zugelassen. Diese Planung ändert host/009 nicht; der Übertrag geschieht als Vermerk beim Abschluss von host/009 (S15-07) durch den Koordinator. Bis das Epic Einstieg besteht, steht der Vermerk mit Ziel „künftiges Epic Einstieg“ in host/009.

## Vorbedingungen vor dem Sprintstart

| ID | Vorbedingung | Warum | Wer entscheidet |
|----|--------------|-------|-----------------|
| V1 | Übertrag von host/009 AC-B1 (Screenshot der Startfehler-Meldung) in ein künftiges Epic Einstieg, als Vermerk in host/009. | Ohne Bildschirm kann host/009 nicht schließen, und weltdaten/023 bleibt gesperrt. | Koordinator (zugelassen), technical-director |
| V2 | Auslegung „angemeldeter Ereignisstrom-Abnehmer“ in `simulationskern/055` (Empfehlung: Abnehmer angemeldet und Puffer nicht leer). | ADR-0003 §5 wörtlich hielte den Takt bei jedem Abnehmer dauerhaft hoch. Nur nötig, wenn S15-12 startet. | technical-director |
| V3 | Kantenverengung für den Zyklus (`schiffe/005`, `weltdaten/003` → Epic `simulationskern`), offen seit Sprint 13. | DoD-Punkt „0 Zyklen“. | technical-director |
| V4 | Ein Termin für den Geräteblock S10-G. Der Nutzer bedient das iPhone. | Sonst bleiben `spielstand/028`, `029`, `weltdaten/011` den neunten Sprint In Progress. | Nutzer |
| V5 | Ist-Personenzeit von Sprint 1 bis 14 in `production/hours.md` buchen. | Weiter offen seit Sprint 2. | Nutzer |

Keine Vorbedingung blockiert den Sprintstart. V1 betrifft nur den Abschluss von S15-07 und den Nachrücker S15-16.

## Capacity

Die Kapazität ist in **Personenstunden** gerechnet (Spalte „Est. Days“ führt Stunden), unkalibriert bei 1 h je S-Story, weil V5 offen ist. Sprint 14 hat alle 15 Story-Dateien geliefert, zusammen 18 h nach Plan; die Geschwindigkeit liegt seit Sprint 11 bei 14 bis 15 Stories.

- Total: 2 Wochen zu je 8 h = **16 h**
- Buffer (20 %): **3,2 h**
- Available: **12,8 h**
- Must Have: S15-01 4 × 1 h, S15-02 bis S15-07 je 1 h = **10,0 h**
- Should Have: S15-08 1,5 h, S15-09 1 h = **2,5 h**
- Summe: **12,5 h**, 0,3 h unter der verfügbaren Kapazität
- Geräteblock S10-G: **nicht Teil der Kapazität** (Handzeit am iPhone zählt beim Nutzer, der Aufbau läuft aus dem Puffer)
- Nice to Have: 1 + 2 + 1 + 1 + 1 = 6 h, Nachrücker 2 × 1 h; zusammen **8 h über der Kapazität**
- Story-Dateien im Sprint: **16** (9 Must und Should, 5 Nice to Have, 2 Nachrücker), dazu der Geräteblock

**Warum `simulationskern/054` mit 4 h zählt:** Die Story trägt „S (bis 4 h)“, hat aber 14 ACs (AC-B8 bis AC-B21) aus drei Quellen (Teile A bis D von 050, spielstand/047, Review von Sprint 14). Sie wird wie 050 in Sprint 14 in vier Teile in Bahn K geschnitten (S15-01a bis -d, je etwa 1 h). Die Teile sind Commits innerhalb derselben Story-Datei; `054` steht erst nach Teil D auf done. S15-01d ist die Schnittlinie: Rutscht der Teil, gehen seine ACs als neue Story nach Sprint 16.

**Warum `ereignisse/001` mit 2 h zählt:** Die Story trägt „M (etwa 1 Tag)“, also das Doppelte einer S-Story.

**Warum `weltdaten/027` mit 1,5 h zählt:** Handarbeit an 12 Hafenlagen, Küstenumrissen und 66 Bogenpaaren, mehrere Läufe des Werkzeugs bis zum Bestehen, dazu der Weg zum Kartenbild. Der Probelauf vom 2026-11-08 zeigt, dass 9 Paare zwei Bögen brauchen.

## Tasks

Bearbeitungsreihenfolge und Bahnen (Datei-Hotspots unten, Lane-Datei des Koordinators):

- **Bahn K (`src/kern/`, hart seriell):** S15-01a → -b → -c → -d → S15-12 (Nice to Have).
- **Bahn T (Weltdaten-Integrationstests):** S15-02 → S15-03 (gemeinsame Fixture `regeldaten_varianten.gd`).
- **Bahn H (`src/host/`, hart seriell):** S15-04 → S15-05 (`host_scheiben.gd`) → S15-06 → S15-07 (`host.gd`; S15-06 schreibt `project.godot`) → Nachrücker S15-16 (weltdaten/023).
- **Bahn R (`assets/data/regeldaten/`, seriell):** S15-08 → S15-10.
- **Bahn V (`src/welt/` Schema und Lader, seriell):** S15-09 → S15-11.
- **Bahn S (Schiffe-Doubles):** S15-13.
- **Bahn F (Fracht):** S15-14.
- **Bahn N (Liniennetz):** Nachrücker S15-15.
- **Geräteblock:** S10-G jederzeit, sobald V4 steht.

### Must Have (Critical Path)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S15-01a | **Pflicht, Teil A von `simulationskern/054`.** Gründung und Laden — `production/epics/simulationskern/story-054-kern-zusammenfuehrung-rest.md` | godot-gdscript-specialist | 1 h | simulationskern/050 (Complete); erster Slot in Bahn K | AC-B9 (`woanders_geoeffnet` von `welt_anlegen` erreicht `Generation`), AC-B13 (Welt-Seed aus Laden und Gründung, Zufallszustand im Spielstand), AC-B18 (Strom-Bemessung bei spätem Abnehmer und in `GruendungAblauf._beenden`). |
| S15-01b | **Pflicht, Teil B.** Budget, Halte, Live-Arbeit | godot-gdscript-specialist | 1 h | S15-01a (im Sprint, `kern.gd`) | AC-B10 (Budget je Aufruf in `Nachholen.scheibe_rechnen`), AC-B11 (Kern setzt `KontrollAuftrag.halt`, Fenster auch im Nachholen), AC-B12 (`HauptRechner.hat_arbeit` in Live; Reihenfolge Nachholen vor Kontrolle). |
| S15-01c | **Pflicht, Teil C.** Regeldaten-Wechsel und Journal | godot-gdscript-specialist | 1 h | S15-01b (im Sprint, `kern.gd`) | AC-B14 (Gültigkeit zum Laufzeitpunkt), AC-B16 (Quelle der Journal-Kommandos im Replay), AC-B19 (`klasse_b_uebernehmen` atomar, Paare geprüft, erneutes `_planer_verdrahten`), AC-B20 (Startfehler bei leerer Phasentabelle). |
| S15-01d | **Pflicht, Teil D, Schnittlinie.** Log-Schalter, Fensterdaten, Prüfsumme, `log_beginn` | godot-gdscript-specialist | 1 h | S15-01c (im Sprint, `kern.gd`) | AC-B8 (`Kern.log_voll` für Golden-Run und CI-Bau), AC-B15 (`kontrolle_nicht_ermittelt`, `LadeStand.fensterdaten` aus `Spielstand.lade_stand_bauen`), AC-B17 (Prüfsumme unabhängig von den Log-Grenzen; Folge von `KernAbschnitt.VERSION` 2 für gepinnte Golden-Prüfsummen klären), AC-B21 (Formel `log_beginn` an einer Stelle). Danach `/story-done` für `054`. Rutscht der Teil: auslagern, Übertrag. |
| S15-02 | **Pflicht.** Integration, Regeldaten-Wechsel im Standardszenario — `production/epics/weltdaten/story-024-integration-regeldatenwechsel.md` | godot-gdscript-specialist | 1 h | weltdaten/010, simulationskern 012, 023, 029 (Complete) | Wie in der Story-Datei (Fixture `SZ_M`, Testsysteme `leser_test`, `kennung_test`). Schaltet `weltdaten/025` frei. |
| S15-03 | **Pflicht.** Integration, entfernte Kennung in Zustand und Kommando — `production/epics/weltdaten/story-025-integration-entfernte-kennung.md` | godot-gdscript-specialist | 1 h | S15-02 (im Sprint, `regeldaten_varianten.gd`) | Wie in der Story-Datei. |
| S15-04 | `HostScheiben`, Messen und Budget-Formel — `production/epics/host/story-006-host-scheiben-messen-und-budget.md` | godot-gdscript-specialist | 1 h | simulationskern/005, weltdaten/008 (Complete) | Wie in der Story-Datei. Schaltet host/007 und host/011 frei. |
| S15-05 | `HostScheiben`, Überzugsregel — `production/epics/host/story-007-host-scheiben-ueberzugsregel.md` | godot-gdscript-specialist | 1 h | S15-04 (im Sprint, `host_scheiben.gd`) | Wie in der Story-Datei. Nicht in der Kandidatenliste, aber Voraussetzung für host/008. |
| S15-06 | **Pflicht.** Host-Knoten und Hauptschleife — `production/epics/host/story-008-host-knoten-hauptschleife.md` | godot-gdscript-specialist | 1 h | S15-04, S15-05 (im Sprint), simulationskern/050 (Complete) | Wie in der Story-Datei; `src/host/host.tscn` wird Hauptszene in `project.godot` (einzige Story des Sprints, die `project.godot` schreibt). |
| S15-07 | **Pflicht.** Verdrahtung von Kern, Ports und Einstellungen — `production/epics/host/story-009-host-verdrahtung-kern.md` | godot-gdscript-specialist | 1 h | S15-06 (im Sprint, `host.gd`); host 004, 005 (Complete) | Wie in der Story-Datei. **AC-B1** (Screenshot der Startfehler-Meldung) geht über V1 als Vermerk an ein künftiges Epic Einstieg. Mergt nach S15-01a, falls 054 Teil A die Signatur des Ladewegs ändert. Schaltet weltdaten/023 frei. |

### Should Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S15-08 | **Neu.** Vorläufiger MVP-Quelldatenbestand mit Kartenbild — `production/epics/weltdaten/story-027-vorlaeufiger-mvp-quelldatenbestand.md` | godot-gdscript-specialist (Werkzeug, Daten), technical-artist (Kartenbild-Weg) | 1,5 h | weltdaten/022 (Complete) | AC-1 bis AC-5 wie in der Story-Datei: 12 Hafenlagen, Küsten, Bögen für 66 Paare, Klassenwerte aus GDD Weltdaten `Wertebereiche`, Werkzeuglauf `--nur-pruefen` ohne Abbruch, Kartenbild als PNG in `production/qa/evidence/`. Die Freigabe durch den Nutzer bleibt offen und ist kein Abschlusskriterium. Schaltet weltdaten/026 frei. |
| S15-09 | Stellschrauben Klasse B lesen und mit Klasse A kreuzprüfen — `production/epics/brennpunkte/story-001-regeldaten-klasse-b-pruefen.md` | godot-gdscript-specialist | 1 h | weltdaten 006, 008, 009 (Complete) | Wie in der Story-Datei (AC-37 und drei weitere). Erstes freies Glied des Epics Brennpunkte und Maßnahmen. |

### Geräteblock (eine Aufgabe, Übertrag aus Sprint 10 bis 14, unverändert, nicht Teil der Kapazität)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S10-G | **Geräteblock iPhone. Der Nutzer bedient das iPhone.** (a) Golden-Run — `production/epics/simulationskern/story-043-golden-run.md`; (b) Gerätenachweis `production/epics/spielstand/story-028-tab-app-erkennung.md`; (c) Handlauf AC 4 `production/epics/spielstand/story-029-web-testbau-adapter.md`; (d) Messlauf `production/epics/weltdaten/story-011-lader-startbudget-messung.md`; (e) Brückenlauf `journal_ersetzen` aus `idb_bruecke.js` (offen aus `spielstand/story-019`, kein AC) | godot-gdscript-specialist (Aufbau), Nutzer (Bedienung am Gerät) | 1,5 h (außerhalb der Kapazität) | V4; für (a) mit `log_voll` aus S15-01d | Belege und Screenshots in `production/qa/evidence/`; Chromium über das Playwright-Plugin. |

### Nice to Have (über der Kapazität)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S15-10 | Integration, MVP-Datenbestand in der realen Datendatei — `production/epics/weltdaten/story-026-integration-mvp-datenbestand.md` | godot-gdscript-specialist | 1 h | weltdaten/022 (Complete); S15-08 (im Sprint) | Wie in der Story-Datei (Werkzeuglauf ohne `--nur-pruefen`, 6/12/66/2, `dreiecke_geprueft` 660, `kennungen.json`). |
| S15-11 | Regeldaten `ereignisse` laden und prüfen (Prüfungen 1 bis 7) — `production/epics/ereignisse/story-001-regeldaten-laden-und-pruefen.md` | godot-gdscript-specialist | 2 h | weltdaten/006, simulationskern/007 (Complete); nach S15-09 (im Sprint, `src/welt/`); Abschnitt in der Quelldatei erst nach S15-10 | Wie in der Story-Datei. Erstes freies Glied des Epics Ereignisse. Den Abschnitt `ereignisse` in `regeldaten_quelle.json` trägt die Story erst nach dem Merge von S15-10 ein und lässt das Werkzeug im selben Commit neu laufen (siehe Konflikte). |
| S15-12 | **Neu.** Kern meldet `arbeit_offen` — `production/epics/simulationskern/story-055-kern-arbeit-offen.md` | godot-gdscript-specialist | 1 h | simulationskern 006, 050 (Complete); S15-01d (im Sprint, `kern.gd`); V2 | AC-1 bis AC-4 wie in der Story-Datei. Schaltet host/012 zusammen mit host/008 und host/011 frei. |
| S15-13 | Doubles `EG-Double`, `FN-Double` und Fixtures — `production/epics/schiffe/story-006-doubles-und-fixtures-fuer-integration.md` | godot-gdscript-specialist | 1 h | engpass/003, fracht/002, weltdaten 002, 007 (Complete) | Wie in der Story-Datei; nur `tests/`. Schaltet `engpass/004` und die Schiffe-Integrationsstories ab 015 frei. |
| S15-14 | Einplanung je Hafen und Messung des Ereignisbudgets — `production/epics/fracht/story-013-einplanung-und-ereignisbudget.md` | godot-gdscript-specialist | 1 h | fracht 009, 011, 012, simulationskern 007, 042 (Complete) | Wie in der Story-Datei, mit Nachweis `production/qa/evidence/fracht-ereignisbudget.md`. |
| S15-15 | **Nachrücker.** `abfahrten_neu` beim Taktwechsel — `production/epics/liniennetz/story-015-abfahrten-neu-taktwechsel.md` | godot-gdscript-specialist | 1 h | liniennetz/014 (Complete) | Wie in der Story-Datei (`abfahrt/abfahrten_neu.gd`). |
| S15-16 | **Nachrücker.** Integration, ungültige Regeldaten stoppen den Start — `production/epics/weltdaten/story-023-integration-ladefehler-start.md` | godot-gdscript-specialist | 1 h | S15-06, S15-07 (im Sprint); V1 | Wie in der Story-Datei; den Screenshot-Anteil trägt host/009 AC-B1 (über V1 übertragen). |

### Bewusst nicht eingeplant

- **`simulationskern/025`** (Snapshot und `t_lauf`): frei, aber AC-80 verlangt „Zusammenfassungen gleich (AC-31)“, also den Logbuch-Teil, der in Sprint 14 aus 024 ausgelagert wurde; `t_lauf` wirkt in `nachholen.gd` (Bahn K, belegt durch 054). Kandidat für Sprint 16 nach Bahn K, wenn derselbe Umschnitt auch für AC-80 gilt.
- **`schiffe/008`, `schiffe/010`, `liniennetz/020`**: frei, ohne Dateikonflikt, nur aus Kapazitätsgründen nicht eingeplant; erste Nachrücker für Sprint 16.
- **`host/011`**: wird mit S15-04 frei; nicht in der Kandidatenliste, Sprint 16.
- **`host/012`**: Kante verengt auf `simulationskern/055`; bleibt in diesem Sprint unerreichbar, weil host/011 fehlt.
- **Presentation-Stories**: keine (Entscheidung 3, ADR-0009 bis 0012 Proposed).

## Kanten

In dieser Planung wurden zwei Kanten geändert und zwei Stories angelegt:

| Story | Vorher | Nachher | Grund |
|-------|--------|---------|-------|
| `weltdaten/story-026` | Blocked; „Quelldaten aus der Arbeit am GDD Karte und Netzdarstellung und aus Wirtschaft und Abrechnung“ | Ready; `weltdaten/022`, `weltdaten/027` | Entscheidung 2 des Nutzers; die Geld-Felder stehen vorläufig in GDD Weltdaten `Wertebereiche` |
| `host/story-012` | `host/008`, `host/011`; Epic Simulationskern (`arbeit_offen`) | `host/008`, `host/011`, `simulationskern/055` | Lücke `arbeit_offen` geschlossen |

Weiter offen: V3 (Zyklus), die unaufgelösten Bezüge `host/018 → Epic Karte`, `spielstand/031 → Epic identitaet`, `spielstand/037 → Epic Presentation`. Nach dieser Planung gibt es keine Story mehr im Status Blocked.

## Versteckte Zyklen (Schritt 4)

`story_graph.py` meldet weiter **einen Zyklus mit 11 Stories**, alle Complete; er sperrt keine offene Story. **Kein AC verschoben.** Lösung über V3.

Unter den eingeplanten Stories wurde kein versteckter Zyklus gefunden. Geprüft: S15-12 ↔ S15-01 (055 nutzt die Live-Arbeit aus 054 AC-B12, 054 braucht nichts aus 055), S15-07 ↔ S15-01a (Host verdrahtet den Ladeweg, 054 Teil A ändert ihn; nur Merge-Reihenfolge), S15-10 ↔ S15-11 (026 baut ohne Abschnitt `ereignisse`, 001 ergänzt ihn danach), S15-02 ↔ S15-09 (024 nutzt Regeldaten-Varianten, 001 erweitert das Schema; nur Fixture-Nachzug).

## Konflikte

### Versteckte Bedarfe an Dateien (geprüft)

- `simulationskern/054` nennt `kern.gd`, `nachholen.gd`, `kontroll_verwaltung.gd`, `generation.gd`, `gruendung_ablauf.gd`. Die ACs brauchen zusätzlich `regel_wechsel.gd` und den `EreignisLauf` (AC-B14, B16), `kern_abschnitt.gd` (AC-B17), `rechen_planer.gd` (AC-B10, B12), `src/spielstand/spielstand.gd` (`lade_stand_bauen`, AC-B15) und `src/spielstand/journal.gd` (AC-B21). Alle liegen in Bahn K. Nachtrag unter Files durch den Koordinator vor S15-01 empfohlen.
- `brennpunkte/001` nennt „Schema- und Vorgabedateien der Regeldaten“; laut Implementation Notes sind das `src/welt/welt_schema.gd` und der `RegeldatenLader` (`src/welt/lader.gd`). `ereignisse/001` erweitert dasselbe Schema. Beide laufen daher seriell in Bahn V.
- `ereignisse/001` nennt `assets/data/` (Abschnitt `ereignisse`). Das ist `assets/data/regeldaten/quelle/regeldaten_quelle.json`, die Datei von Bahn R. **Regel:** S15-10 baut ohne Abschnitt `ereignisse`; danach geht die Quelldatei an Bahn V über. Macht ein Schema-Nachzug (S15-09 oder S15-11) ein Feld zur Pflicht, ergänzt dieselbe Story die Quelldatei und lässt das Werkzeug im selben Commit neu laufen, damit der Test der realen Datei (S15-10) grün bleibt.
- `host/008` schreibt `project.godot` (`run/main_scene`). Keine andere Bahn darf `project.godot` ändern.
- `weltdaten/024` und `025` sind reine Tests am echten Kern. Ändert Bahn K eine Signatur, die die Fixture `SZ_M` nutzt, meldet Bahn T den Befund an Bahn K.

### Datei-Hotspots in diesem Sprint

| Datei | Stories | Art | Regel |
|-------|---------|-----|-------|
| `src/kern/kern.gd` | S15-01a bis -d, S15-12 | **hart** | seriell in dieser Reihenfolge, nie parallel |
| `src/kern/nachholen.gd`, `kontroll_verwaltung.gd`, `rechen_planer.gd`, `generation.gd`, `gruendung_ablauf.gd`, `regel_wechsel.gd`, `ereignis_lauf.gd`, `kern_abschnitt.gd`, `kern_status.gd` | S15-01, S15-12 | weich | nur Bahn K |
| `src/spielstand/spielstand.gd`, `journal.gd` | S15-01d | weich | nur Bahn K |
| `tests/fixtures/weltdaten/regeldaten_varianten.gd`, `sz_m.gd` | S15-02, S15-03 | Abhängigkeit | S15-02 → S15-03 |
| `src/host/host_scheiben.gd` | S15-04, S15-05 | **hart** | S15-04 → S15-05 |
| `src/host/host.gd`, `host.tscn`, `project.godot` | S15-06, S15-07 | **hart** | S15-06 → S15-07; `project.godot` nur S15-06 |
| `assets/data/regeldaten/**`, `assets/data/darstellung/weltkarte.json` | S15-08, S15-10, danach S15-11 | **hart** | S15-08 → S15-10 → Übergabe an S15-11 |
| `src/welt/welt_schema.gd`, `lader.gd`, `regel_leser.gd` | S15-09, S15-11 | **hart** | S15-09 → S15-11 |
| `tests/support/fakes/`, `tests/fixtures/schiffe/` | S15-13 | weich | nur Bahn S |
| `src/systeme/fracht/fracht.gd`, `formeln/ereignisbudget.gd` | S15-14 | weich | nur Bahn F |
| `src/systeme/liniennetz/abfahrt/abfahrten_neu.gd` | S15-15 | weich | nur Bahn N |
| `tests/integration/weltdaten/weltdaten_ladefehler_start_test.gd` | S15-16 | weich | nur Bahn H, nach S15-07 |

Vor jedem Commit `git log -5 --oneline` und `git status` prüfen; bearbeitet eine andere Session dieselbe Datei, anhalten und melden. Eine andere Instanz schreibt parallel in `design/ux/` und `design/gdd/`; keine Bahn ändert dort etwas.

## Carryover from Previous Sprint

| Story | Reason | New Estimate |
|-------|--------|--------------|
| `simulationskern/story-043` | Geräteblock S10-G nicht gelaufen (V4) | in S10-G |
| `spielstand/story-028`, `029`, `weltdaten/story-011` | Gerätenachweis offen | in S10-G |
| Brückenlauf `journal_ersetzen` | Teil von S10-G | in S10-G |

Sprint 14 hat keinen Übertrag aus eigenen Stories; die Reste von `simulationskern/050` stehen als eigene Story `054` im Backlog und sind hier neu eingeplant. Die Übertragsstories behalten ihre bestehenden Einträge in `production/sprint-status.yaml`.

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| **`simulationskern/054` ist mit 14 ACs breiter als 050** (AC-B16, B19 und B21 sind offene Entwurfsfragen). | hoch | hoch | Vier Teile, Teil D als Schnittlinie; offene Fragen in B14, B16, B17 klärt technical-director bei Bedarf im Teil, nicht vorab. |
| **Bahn H hat vier harte Glieder** (006 → 007 → 008 → 009); weltdaten/023 hängt am Ende. | mittel | hoch | Bahn H startet in Welle 1; 023 ist nur Nachrücker. |
| **Startfehler-Bildschirm fehlt** (host/009 AC-B1). | sicher | mittel | V1: Übertrag in ein künftiges Epic Einstieg; ohne V1 bleibt host/009 In Review. |
| **`weltdaten/027` konvergiert nicht**: Werkzeug bricht für einzelne Paare wiederholt ab (Land, Band, Dreiecksregel). | mittel | mittel | Beispielkarte des Probelaufs vom 2026-11-08 als Startpunkt; Hafenlage oder Küste anpassen, wie GDD Weltdaten Edge Cases vorgibt; 026 rückt sonst nach Sprint 16. |
| **Vorläufiger Datenbestand wird vom Nutzer geändert.** | mittel | niedrig | Freigabe ist kein Abschlusskriterium; eine Änderung ist eine Folge-Story mit neuem Werkzeuglauf und höherer Regeldaten-Version. |
| **Schema-Nachzug von Brennpunkte und Ereignisse macht Fixtures oder die reale Datei rot** (Bahn T, Bahn R). | mittel | mittel | Regel unter Konflikte: Pflichtfelder samt Quelldatei und Werkzeuglauf im selben Commit; Bahn T meldet Fixture-Befunde. |
| Host-Verdrahtung (S15-07) trifft einen Ladeweg, den 054 Teil A ändert. | mittel | mittel | S15-07 mergt nach S15-01a. |
| Auslegung `arbeit_offen` bei Ereignisstrom-Abnehmer unklar (V2). | mittel | niedrig | Entscheidung vor S15-12; S15-12 ist Nice to Have. |
| `fracht/013`: Kosten je Ereignisart (ADR-0005 §11) liefert keine Kern-Story. | mittel | niedrig | Messung im Fracht-Test selbst; sonst Lücke an den Koordinator. |
| Zyklus mit 11 Stories. | sicher | niedrig | V3; sperrt nichts. |
| Geräteblock fällt zum neunten Mal aus. | hoch | mittel | Termin mit dem Nutzer vor Sprintstart (V4). |
| Kein Milestone, kein Risk Register, kein QA-Plan seit Sprint 1; Personenzeit offen. | hoch | mittel | Wie in Sprint 14. |

## Dependencies on External Factors

- Übertrag von host/009 AC-B1 (V1).
- Auslegung `arbeit_offen` (V2, technical-director).
- iPhone-Termin mit dem Nutzer (S10-G, V4).
- Freigabe des vorläufigen Weltdatenbestands durch den Nutzer anhand des Kartenbilds (nach S15-08, außerhalb des Sprintabschlusses).
- Review der Presentation-ADRs 0009 bis 0012 (Proposed); bis zur Annahme keine Presentation-Stories.

## Ausblick

Vor dieser Planung waren 169 Stories offen; mit den zwei neuen Stories sind es **171**. Liefert Sprint 15 alle 16 Story-Dateien, bleiben **155 offen**; liefert auch der Geräteblock, sind es **151**. Liefert er nur Must und Should (9 Dateien), bleiben 162. Bei 14 bis 16 Stories je Sprint sind das rechnerisch **10 bis 11 weitere Sprints**, ohne die noch nicht angelegten Epics (Karte, Einstieg, Zeitraffer und Logbuch, Presentation). Mit der Entsperrung von `weltdaten/026` gibt es keine Story mehr im Status Blocked; die freie Front wächst mit host/008, host/009, weltdaten/027 und 026 und den ersten Gliedern von Brennpunkte und Ereignisse.

## Definition of Done for this Sprint

- [ ] All Must Have tasks completed
- [ ] All tasks pass acceptance criteria
- [ ] QA plan exists (`/qa-plan sprint`)
- [ ] All Logic/Integration stories have passing unit/integration tests
- [ ] Smoke check passed (`/smoke-check sprint`)
- [ ] QA sign-off report: APPROVED or APPROVED WITH CONDITIONS (`/team-qa sprint`)
- [ ] No S1 or S2 bugs in delivered features
- [ ] Design documents updated for any deviations
- [ ] Code reviewed and merged
- [ ] S15-01a bis -d nacheinander auf `kern.gd` gemergt; `simulationskern/054` Complete oder Teil D als eigene Story ausgelagert
- [ ] `src/host/host.tscn` ist Hauptszene; Host-Start mit verdrahtetem Kern belegt (S15-06, S15-07); host/009 AC-B1 per Vermerk übertragen (V1)
- [ ] Kartenbild des vorläufigen Weltdatenbestands in `production/qa/evidence/weltdaten-mvp-karte-vorlaeufig.png` (S15-08); Freigabe des Nutzers angefragt
- [ ] S10-G: Belege und Screenshots in `production/qa/evidence/`, Chromium über das Playwright-Plugin
- [ ] `story_graph.py` zeigt 0 Zyklen (nach V3)
