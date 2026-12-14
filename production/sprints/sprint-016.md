# Sprint 16 — 2027-07-12 to 2027-07-25

> **PR-SPRINT:** übersprungen — Lean mode (`review_mode: lean` aus `modes.rigor: standard`). Es wurde kein Producer-Gate gestartet.
> **Milestone:** Es ist kein Milestone definiert (`production/milestones/` fehlt weiter). Der Sprint ist allein gegen den Story-Backlog unter `production/epics/` geplant.
> **Risk Register:** Es gibt kein Risk Register (`production/risk-register/` fehlt weiter). Die Risiken unten stammen aus diesem Sprint, aus Sprint 1 bis 15 und aus dem Lauf von `tools/produktion/story_graph.py`.
> **QA Plan:** Für Sprint 16 gibt es keinen QA-Plan (vorhanden ist nur `production/qa/qa-plan-sprint-001-2026-12-12.md`). `/qa-plan sprint` läuft vor Beginn der Umsetzung (Option [A], Empfehlung).
> **Planungsmodus:** Eigenständige Planung wie in Sprint 5 bis 15, ohne Rückfragen; jede Frage der Skill-Phasen ist mit der Empfehlung beantwortet. Vorlage ist `production/sprints/sprint-015.md`.
> **Auswahl:** Grundlage ist `python3 -I tools/produktion/story_graph.py . --frei` am 2026-12-14 nach Commit `e73b8308`: 341 Stories, 8 Epic-Kanten, **1 Zyklus** (11 Stories, alle Complete, unverändert), 19 freie Stories. Maßgeblich ist der Status in den Story-Dateien: **184 Complete** (davon `weltdaten/027` mit offener Freigabe), 152 Ready, 5 In Progress (`simulationskern/055`, `weltdaten/026`, `spielstand/028`, `029`, `weltdaten/011`), **0 Blocked**. Von Hand geprüft, weil das Werkzeug den Status Blocked nicht liest und den Plural „Epics …“ übersieht: Keine Story steht auf Blocked; keine der freien Stories hat eine Abhängigkeit auf „Epics …“ (der Plural steht nur in Fließtext und Vermerken). Die einzige Epic-Kante unter den freien Stories ist `host/018 → Epic Karte`; sie bleibt laut Vermerk des technical-director vom 2026-12-14 stehen, und bis zum Epic Karte ersetzt ein Fake `KarteSeams`.
> **Gerätepflicht:** Der Geräteblock S10-G braucht das iPhone. **Der Nutzer muss das iPhone dafür bedienen.** Browserläufe unter Chromium laufen über das Playwright-Plugin `playwright@claude-plugins-official`.

## Sprint Goal

Sprint 16 schließt `simulationskern/055` mit allen Überträgen aus 054 und dem Kern-Review ab (vier Teile in Bahn K, Vorrang vor allem anderen), baut die Host-Dienste für Darstellung, Drosselung und Anmeldungen vor dem Laden, legt die Zustandsabschnitte und `schiff_anlegen` in Schiffe sowie die nächsten Glieder von Liniennetz, Engpass, Fracht und Ereignisse an. Der Geräteblock S10-G und `weltdaten/026` kommen als Übertrag mit; beide hängen am Nutzer.

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| Echter `Kern` mit Planern, Strom, Sonde, Gründung, Laden (`simulationskern/050`, `054`) | exists (Complete) |
| `Kern.arbeit_offen` (055 AC-1 bis AC-4) | exists (Teil A gemergt, 973ce1b8) |
| Log-Abschnitt Version 2 (055 AC-B9 Teil B) | exists (e73b8308) |
| Hauptszene `src/host/host.tscn`, `run/main_scene` (host/008), Verdrahtung (host/009) | exists (Complete) |
| `HostScheiben` mit Budget und Überzug (host/006, 007) | exists (Complete) |
| Doubles `EG-Double`, `FN-Double`, Fixtures `W1`, `S1` (schiffe/006) | exists (Complete) |
| Regeldaten `ereignisse` mit Prüfungen 1 bis 7 (ereignisse/001) | exists (Complete) |
| `KarteSeams` für host/018 | **missing** — kein Epic Karte; die Story nutzt laut Vermerk ein Fake. Kein Bedarf für eine weitere Story. |
| Entscheidung zur längsten Distanz in `weltdaten/026` (855 statt etwa 670) | **missing** — Freigabe der Karte durch den Nutzer (V4) |

Keine fehlende Voraussetzung sperrt das Sprintziel. `weltdaten/026` steht außerhalb der Kapazität als Übertrag.

## Vorbedingungen vor dem Sprintstart

| ID | Vorbedingung | Warum | Wer entscheidet |
|----|--------------|-------|-----------------|
| V1 | Form von 055 AC-B1: Lesesicht auf eingereihte Ereignisse oder Hook mit den geplanten Ereignissen; dazu, ob die Fracht-Seite (`_entsteht_s` wiederherstellen) in 055 liegt oder als eigene Fracht-Story folgt. | Ohne Festlegung kann S16-01d nicht starten; der Schnitt bestimmt, ob Bahn K `src/systeme/fracht/fracht.gd` braucht. | technical-director |
| V2 | 055 AC-B7: Gehört eine Kurzfassung des Zufallszustands in die Prüfsummen-Sicht (ADR-0002 §6, Nachtrag)? | Folge für gepinnte Golden-Prüfsummen; nötig vor S16-01d. | technical-director |
| V3 | Umschnitt von `simulationskern/025` AC-80 („Zusammenfassungen gleichen … (AC-31)“) wie bei AC-31 in Story 024. | Ohne Umschnitt hängt 025 am Logbuch-Teil, der noch keine Story hat; nur nötig, wenn S16-15 startet. | technical-director |
| V4 | Freigabe der vorläufigen Karte und Entscheidung zur längsten Distanz 855 sm in `weltdaten/026` (Hafenlage ändern oder Band im GDD Weltdaten anpassen). | 026 kann sonst nicht schließen. Eine Bandänderung ist eine Designänderung (game-designer). | Nutzer, game-designer |
| V5 | Ein Termin für den Geräteblock S10-G. Der Nutzer bedient das iPhone. | Sonst bleiben `spielstand/028`, `029`, `weltdaten/011` den zehnten Sprint In Progress. | Nutzer |
| V6 | Kantenverengung für den Zyklus (`schiffe/005`, `weltdaten/003` → Epic `simulationskern`), offen seit Sprint 13. | DoD-Punkt „0 Zyklen“. | technical-director |
| V7 | Ist-Personenzeit von Sprint 1 bis 15 in `production/hours.md` buchen. | Kapazität bleibt sonst unkalibriert; offen seit Sprint 2. | Nutzer |

Keine Vorbedingung blockiert den Sprintstart. V1 und V2 betreffen erst Teil D von 055; Teil A bis C starten sofort.

## Capacity

Die Kapazität ist in **Personenstunden** gerechnet (Spalte „Est. Days“ führt Stunden), unkalibriert bei 1 h je S-Story, weil V7 offen ist.

- Total: 2 Wochen zu je 8 h = **16 h**
- Buffer (20 %): **3,2 h**
- Available: **12,8 h**
- Must Have: S16-01a bis -d 4 × 1 h, S16-02, S16-03, S16-05, S16-07, S16-10 je 1 h = **9,0 h**
- Should Have: S16-04, S16-08, S16-11 je 1 h = **3,0 h**
- Summe: **12,0 h**, 0,8 h unter der verfügbaren Kapazität
- Nice to Have: 5 × 1 h, Nachrücker 1 h; zusammen **6 h über der Kapazität**
- Übertrag außerhalb der Kapazität: `weltdaten/026` (0,5 h nach V4), Geräteblock S10-G (1,5 h Aufbau, Handzeit beim Nutzer)
- Story-Dateien im Sprint: **16** (9 Must und Should, 5 Nice to Have, 1 Nachrücker, 1 Übertrag), dazu der Geräteblock; mit den vier Teilen von 055 sind es **19 Einheiten**

**Geschwindigkeit aus Sprint 15:** 14 von 16 geplanten Story-Dateien geliefert (alle Must und Should, dazu 5 von 7 Nice to Have und Nachrückern), zusammen 18,5 h nach Plan bei 12,8 h verfügbarer Kapazität. Die Plan-Stunden je S-Story sind damit weiter zu hoch angesetzt; die Zahl der Story-Dateien (14 bis 16 je Sprint seit Sprint 11) ist die belastbarere Größe. Sprint 16 plant deshalb wieder 16 Story-Dateien.

**Warum `simulationskern/055` mit 4 h zählt:** Die Story trägt „S (bis 4 h)“, hat nach Teil A und B aber noch acht offene ACs (AC-B1 bis B5, B7, B8 und den Rest von B9) aus drei Quellen (fracht/013, Übertrag aus 054, Review von Sprint 15). Sie wird wie 054 in vier Teile in Bahn K geschnitten (S16-01a bis -d, je etwa 1 h). Die Teile sind Commits innerhalb derselben Story-Datei; `055` steht erst nach Teil D auf done. S16-01d ist die Schnittlinie: Rutscht der Teil, gehen seine ACs als neue Story nach Sprint 17.

## Tasks

Bearbeitungsreihenfolge und Bahnen (Datei-Hotspots unten, Lane-Datei des Koordinators):

- **Bahn K (`src/kern/`, Ladeweg im Spielstand, hart seriell, Vorrang):** S16-01a → -b → -c → -d → S16-15 (Nice to Have, nach V3).
- **Bahn H (`src/host/`, hart seriell):** S16-02 → S16-04 → S16-03 → S16-12 → Nachrücker S16-16 (host/012, erst nach S16-01d).
- **Bahn S (`src/systeme/schiffe/`, seriell):** S16-05 → S16-13.
- **Bahn N (`src/systeme/liniennetz/abfahrt/`, `lage/`, seriell):** S16-07 → S16-11 → S16-14.
- **Bahn E (Engpass-Testgerüst):** S16-10.
- **Bahn F (Fracht-Integrationstests):** S16-09.
- **Bahn V (Ereignisse und Regeldaten-Bestand, seriell):** S16-08 → Übertrag S16-17 (weltdaten/026, erst nach V4).
- **Geräteblock:** S10-G jederzeit, sobald V5 steht.

### Must Have (Critical Path)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S16-01a | **Vorrang, Teil A von `simulationskern/055`.** Gründung, Seed und Zufall — `production/epics/simulationskern/story-055-kern-arbeit-offen.md` | godot-gdscript-specialist | 1 h | 055 Teil A und B (gemergt, 973ce1b8, e73b8308); erster Slot in Bahn K | AC-B2 (erster Platz einer neuen Welt trägt den Abschnitt `kern` mit Seed und Zufall; `GruendungAblauf.kern_hilfen_setzen`, Haken `kern_werte`; Gründen, dann Laden zieht denselben Zufall), AC-B8 (`Kern._auf_laden_bereit` und `GruendungAblauf.welt_gruenden` in Schritte teilen, je höchstens 40 Zeilen). |
| S16-01b | **Teil B.** Halt, Nachholen-Sicherung, Rückstand aus Klasse B | godot-gdscript-specialist | 1 h | S16-01a (im Sprint, `kern.gd`) | AC-B3 (Halt für einen Kontrollauftrag nach dem Fensterende; `Nachholen._sicherung_pruefen` beim Aufholen in Live getestet; `live_rueckstand_max_s` aus Klasse B statt `rueckstand_max_setzen`). |
| S16-01c | **Teil C.** Fork, Regelwechsel, Fensterdaten, verworfene Kommandos | godot-gdscript-specialist | 1 h | S16-01b (im Sprint, `kern.gd`) | AC-B4 (Fork erbt `journal_pruefung_setzen`; AC-B16 über die Prüfsumme am echten Kern; `RegelWechsel.schlange_neu` null meldet Startfehler über den FehlerPort), AC-B5 (Fensterdaten unter `Kern.FENSTER_SCHLUESSEL` im Platz, Durchreichen durch `AbschnittMigration` bis `LadePipeline.Ergebnis.migration`), Rest von AC-B9 (Prüfsummentest mit einem zur Laufzeit verworfenen Kommando; Produktions-Brücke setzt Version 2 für `log`). |
| S16-01d | **Teil D, Schnittlinie.** Ereignis-Lesesicht und Zufall in der Prüfsumme | godot-gdscript-specialist | 1 h | S16-01c (im Sprint, `kern.gd`); V1, V2 | AC-B1 in der von V1 festgelegten Form (Test mit geladenem Stand), AC-B7 nach V2 (zwei Läufe mit verschiedenem Zufall haben verschiedene Prüfsummen, falls V2 so entscheidet). Danach `/story-done` für `055`. Rutscht der Teil: auslagern, Übertrag. |
| S16-02 | Host-Dienste für die Darstellung — `production/epics/host/story-011-host-dienste-fuer-darstellung.md` | godot-gdscript-specialist | 1 h | host/006, host/008 (Complete); erster Slot in Bahn H | Wie in der Story-Datei. Schaltet zusammen mit 055 host/012 frei. |
| S16-03 | Adapterwahl und Anmeldungen vor dem Laden — `production/epics/host/story-010-host-anmeldungen-vor-dem-laden.md` | godot-gdscript-specialist | 1 h | host/009, spielstand 004, 009, 027, simulationskern 013, 049 (Complete); nach S16-04 (`host.gd`-Reihenfolge); mergt nach S16-01a | Wie in der Story-Datei. Mergt nach S16-01a, weil Teil A den Ladeweg (`_auf_laden_bereit`) umbaut. |
| S16-05 | Zustandsabschnitt `schiffe` schreiben, lesen, kopieren — `production/epics/schiffe/story-008-zustandsabschnitt-schreiben-lesen-kopieren.md` | godot-gdscript-specialist | 1 h | schiffe 005, 007, simulationskern 008, 014, spielstand 007 (Complete) | Wie in der Story-Datei; `kopieren()` in der Größenordnung des Spike-Forks (442 KB, 0,56 ms). |
| S16-07 | Taktwechsel in derselben Sekunde und Aufrufreihenfolge — `production/epics/liniennetz/story-016-abfahrten-neu-reihenfolge-und-sekunde.md` | godot-gdscript-specialist | 1 h | liniennetz/015 (Complete) | Wie in der Story-Datei; `abfahrten_neu.gd` nur bei einem Befund. |
| S16-10 | Testgerüst `EG-Netz`, `SR-Double`, `FN-Double`, Wirtschaft-Double — `production/epics/engpass/story-004-testgeruest-fixtures-und-doubles.md` | godot-gdscript-specialist | 1 h | engpass 001, 003, simulationskern 011, schiffe 006, 007, fracht 002 (Complete) | Wie in der Story-Datei; nur `tests/`. Schaltet die Logic- und Integrationsstories von Engpass ab Story 008 frei. |

### Should Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S16-04 | Drosselungs-Erkennung, Durchsatz-Proxy und 30-Hz-Deckel — `production/epics/host/story-016-drosselung-durchsatz-proxy.md` | godot-gdscript-specialist | 1 h | host/006, host/008 (Complete); S16-02 (im Sprint, `host_scheiben.gd`) | Wie in der Story-Datei. |
| S16-08 | Modulhülle, Ereignisarten und Anmeldung beim Kern — `production/epics/ereignisse/story-002-modulhuelle-api-und-anmeldung.md` | godot-gdscript-specialist | 1 h | simulationskern/008, ereignisse/001 (Complete) | Wie in der Story-Datei. Die drei Ereignisarten trägt die Story im Abschnitt `ereignisse` von `assets/data/regeldaten/quelle/regeldaten_quelle.json` ein und lässt das Werkzeug im selben Commit laufen (siehe Konflikte). |
| S16-11 | `abfahrt_storniert` — `production/epics/liniennetz/story-017-abfahrt-storniert.md` | godot-gdscript-specialist | 1 h | liniennetz 012, 015 (Complete); S16-07 (im Sprint, gemeinsame Zeitfolge) | Wie in der Story-Datei. |

### Übertrag und Geräteblock (außerhalb der Kapazität)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S16-17 | **Übertrag.** Integration, MVP-Datenbestand in der realen Datendatei — `production/epics/weltdaten/story-026-integration-mvp-datenbestand.md` | godot-gdscript-specialist | 0,5 h (nach V4) | V4 (Nutzer); nach S16-08 in Bahn V | Offen ist allein das Band der Distanzen (längste 855 sm statt etwa 670). Nach V4 entweder neue Hafenlage mit Werkzeuglauf oder Band nach GDD-Änderung; Test `weltdaten_mvp_bestand_test.gd` grün. |
| S10-G | **Geräteblock iPhone. Der Nutzer bedient das iPhone.** (a) Golden-Run — `production/epics/simulationskern/story-043-golden-run.md`; (b) `production/epics/spielstand/story-028-tab-app-erkennung.md`; (c) Handlauf AC 4 `production/epics/spielstand/story-029-web-testbau-adapter.md`; (d) Messlauf `production/epics/weltdaten/story-011-lader-startbudget-messung.md`; (e) Brückenlauf `journal_ersetzen` | godot-gdscript-specialist (Aufbau), Nutzer (Bedienung am Gerät) | 1,5 h (außerhalb der Kapazität) | V5; (a) mit `log_voll` aus 054 | Belege und Screenshots in `production/qa/evidence/`; Chromium über das Playwright-Plugin. |

### Nice to Have (über der Kapazität)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S16-09 | Determinismus und Nachholen — `production/epics/fracht/story-025-determinismus-und-nachholen.md` | godot-gdscript-specialist | 1 h | fracht/013, simulationskern 009, 010, 012, 023, liniennetz/007 (Complete) | AC-42, AC-43 wie in der Story-Datei; nur Tests. Kein Laden eines Spielstands, deshalb unabhängig von 055 AC-B1. |
| S16-12 | MessbauSteuerung, Erzeugung und `zeichnen_erzwingen` — `production/epics/host/story-018-messbau-steuerung-grundlage.md` | godot-gdscript-specialist | 1 h | host/009 (Complete); S16-03 (im Sprint, `host.gd`); Epic Karte über Fake | Wie in der Story-Datei; `KarteSeams` als Fake. |
| S16-13 | Teilprüfung und Teilwirkung `schiff_anlegen` — `production/epics/schiffe/story-010-schiff-anlegen.md` | godot-gdscript-specialist | 1 h | schiffe 001, 005, 007, weltdaten/007, simulationskern/015 (Complete); S16-05 (im Sprint, Bahn S) | Wie in der Story-Datei. |
| S16-14 | `lage`: Stillstand, `ohne_schiffe` und `lage_grund` — `production/epics/liniennetz/story-020-lage-stillstand-und-grund.md` | godot-gdscript-specialist | 1 h | liniennetz 014, 019 (Complete); nach S16-11 in Bahn N | Wie in der Story-Datei. |
| S16-15 | Snapshot und `t_lauf` als Rechengrenze — `production/epics/simulationskern/story-025-snapshot-und-t-lauf.md` | godot-gdscript-specialist | 1 h | simulationskern/024 (Complete); S16-01d (im Sprint, Bahn K); V3 | AC-33, AC-80 (nach Umschnitt V3). |
| S16-16 | **Nachrücker.** Leerlaufmodus nach offener Arbeit — `production/epics/host/story-012-leerlaufmodus.md` | godot-gdscript-specialist | 1 h | host/008 (Complete); S16-02 und `simulationskern/055` Complete (nach S16-01d) | Wie in der Story-Datei. Laut Graph heute nicht frei; startet erst, wenn 055 auf Complete steht. |

### Bewusst nicht eingeplant

- **Presentation-Stories**: keine; die ADRs 0009 bis 0012 stehen weiter auf Proposed.
- **Fracht-Seite von 055 AC-B1** (`_entsteht_s` nach dem Laden wiederherstellen): nur, wenn V1 sie in 055 legt; sonst eigene Fracht-Story für Sprint 17.
- **Epics ohne Stories** (Karte, Einstieg, Zeitraffer und Logbuch, Presentation): nicht planbar, bis `/create-stories` gelaufen ist.

## Kanten

Diese Planung ändert keine Kante und legt keine Story an. Weiter offen: V6 (Zyklus) und die unaufgelösten Bezüge `host/018 → Epic Karte`, `spielstand/031 → Epic identitaet`, `spielstand/037 → Epic Presentation`.

## Versteckte Zyklen

`story_graph.py` meldet weiter **einen Zyklus mit 11 Stories**, alle Complete; er sperrt keine offene Story. Unter den eingeplanten Stories wurde kein versteckter Zyklus gefunden. Geprüft: S16-16 ↔ S16-01 (host/012 nutzt `arbeit_offen`, 055 braucht nichts vom Host), S16-03 ↔ S16-01a (Host meldet vor dem Laden an, Teil A baut den Ladeweg um; nur Merge-Reihenfolge), S16-09 ↔ S16-01d (Fracht-Tests ohne Laden; AC-B1 betrifft nur geladene Stände), S16-08 ↔ S16-17 (beide schreiben den Regeldaten-Bestand; seriell in Bahn V).

## Konflikte

### Versteckte Bedarfe an Dateien (geprüft)

- `simulationskern/055` nennt unter Files nur `kern.gd`, `kern_status.gd` und den Test. Die offenen ACs brauchen zusätzlich `gruendung_ablauf.gd` (B2, B8), `nachholen.gd` und `kontroll_verwaltung.gd` (B3), `regel_wechsel.gd` (B4), `kern_abschnitt.gd` (B7, B9), `src/spielstand/spielstand.gd` (`_kern_uebernehmen`, B2), `src/spielstand/abschnitt_migration.gd` und die Ladepipeline unter `src/spielstand/` (B5), die Brücke zum Speicher-Port (B9). Alle liegen in Bahn K. Nachtrag unter Files durch den Koordinator vor S16-01a empfohlen.
- 055 AC-B1 kann `src/systeme/fracht/fracht.gd` berühren. Brauchen `ereignisse/002` (Anmeldung beim Kern) oder `schiffe/008` (Zustandsabschnitt) einen Eintrag in `src/host/host.gd`, geht der Befund an Bahn H; keine direkte Änderung. Bahn F schreibt in diesem Sprint nur `tests/integration/fracht/`; legt V1 die Fracht-Seite in 055, gehört `fracht.gd` für S16-01d zu Bahn K.
- `ereignisse/002` nennt `assets/data/` (Regeldatei der Ereignisarten). Das ist der Abschnitt `ereignisse` in `assets/data/regeldaten/quelle/regeldaten_quelle.json`; der Werkzeuglauf erzeugt `regeldaten.json`, `abdruecke.json`, `kennungen.json` neu, also die Dateien von `weltdaten/026`. **Regel:** Bahn V ist einziger Besitzer von `assets/data/regeldaten/**` und `assets/data/darstellung/`; S16-08 vor S16-17. Ändert S16-17 nach V4 eine Hafenlage, läuft das Werkzeug im selben Commit, und der Abschnitt `ereignisse` bleibt erhalten.
- `host/010`, `011`, `018` und `012` schreiben alle `src/host/host.gd`; `011` und `016` schreiben `host_scheiben.gd`. Bahn H ist hart seriell.
- `schiffe/008` und `010` erweitern beide das Modul aus Story 007 (`schiffe_system.gd`, `api/schiffe_api.gd`); seriell in Bahn S. `engpass/004` liest die Schiffe-Fixtures `W1`, `S1` nur.

### Datei-Hotspots in diesem Sprint

| Datei | Stories | Art | Regel |
|-------|---------|-----|-------|
| `src/kern/kern.gd` | S16-01a bis -d, S16-15 | **hart** | seriell in dieser Reihenfolge, nie parallel |
| `src/kern/*.gd` (übrige), `src/spielstand/spielstand.gd`, `abschnitt_migration.gd`, Ladepipeline, Journal | S16-01, S16-15 | weich | nur Bahn K |
| `src/systeme/fracht/fracht.gd` | S16-01d (nur nach V1) | weich | nur Bahn K |
| `src/host/host.gd` | S16-02, S16-03, S16-12, S16-16 | **hart** | S16-02 → S16-04 → S16-03 → S16-12 → S16-16 |
| `src/host/host_scheiben.gd` | S16-02, S16-04 | **hart** | S16-02 → S16-04 |
| `src/systeme/schiffe/**`, `tests/fixtures/schiffe/` | S16-05, S16-13 | **hart** | S16-05 → S16-13 |
| `src/systeme/liniennetz/abfahrt/**`, `lage/**` | S16-07, S16-11, S16-14 | Abhängigkeit | S16-07 → S16-11 → S16-14 |
| `assets/data/regeldaten/**`, `assets/data/darstellung/` | S16-08, S16-17 | **hart** | S16-08 → S16-17 |
| `src/systeme/ereignisse/**` | S16-08 | weich | nur Bahn V |
| `tests/fixtures/engpass_und_grundsaetze/`, `tests/unit/engpass/` | S16-10 | weich | nur Bahn E |
| `tests/integration/fracht/` | S16-09 | weich | nur Bahn F |

Vor jedem Commit `git log -5 --oneline` und `git status` prüfen; bearbeitet eine andere Session dieselbe Datei, anhalten und melden. Eine andere Instanz schreibt parallel in `design/ux/` und `design/gdd/`; keine Bahn ändert dort etwas. `project.godot` ändert in diesem Sprint keine Story.

## Carryover from Previous Sprint

| Story | Reason | New Estimate |
|-------|--------|--------------|
| `simulationskern/story-055` | In Sprint 15 als Nice to Have gestartet; Teil A (973ce1b8) und Teil B (e73b8308) gemergt; offen AC-B1 bis B5, B7, B8, Rest von B9 | 4 h (S16-01a bis -d, Must Have mit Vorrang) |
| `weltdaten/story-026` | Längste Distanz 855 sm statt etwa 670; hängt an der Kartenfreigabe durch den Nutzer | 0,5 h nach V4 (S16-17, außerhalb der Kapazität) |
| `simulationskern/story-043`, `spielstand/story-028`, `029`, `weltdaten/story-011`, Brückenlauf `journal_ersetzen` | Geräteblock S10-G nicht gelaufen (V5) | in S10-G |

**Abweichung vom Skill:** `simulationskern/055` steht als Übertrag zusätzlich unter Must Have (S16-01a bis -d), weil der Koordinator ihr Vorrang gegeben hat; in `production/sprint-status.yaml` hat sie weiter nur einen Eintrag, dessen Priorität bewusst von nice-to-have auf must-have gehoben ist. Die Übertragsstories behalten ihre bestehenden Einträge in `production/sprint-status.yaml`; neu angelegt werden dort nur die Stories, die vorher in keinem Sprint standen.

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| **055 ist so breit wie 054**: acht offene ACs, zwei davon (B1, B7) mit offener Entwurfsfrage; B8 ist ein Umbau von `_auf_laden_bereit` unter laufender Arbeit. | hoch | hoch | Vier Teile, Teil D als Schnittlinie; B1 und B7 erst nach V1 und V2; B8 gleich in Teil A, damit die übrigen Teile auf dem geteilten Code arbeiten. |
| **Bahn K blockiert host/012 und sk/025**: Rutscht Teil D, bleiben beide unerreichbar. | mittel | mittel | Beide sind Nice to Have bzw. Nachrücker; kein Must hängt an Teil D. |
| **Ladeweg ändert sich unter host/010** (S16-01a teilt `_auf_laden_bereit`). | mittel | mittel | S16-03 mergt nach S16-01a; Bahn H hält die Reihenfolge 011 → 016 → 010. |
| **Bahn H hat vier harte Glieder** plus Nachrücker. | mittel | mittel | Bahn H startet in Welle 1; host/018 und host/012 sind Nice to Have. |
| **Werkzeuglauf von S16-08 ändert die Ausgabe von weltdaten/026**, bevor V4 entschieden ist. | mittel | niedrig | Bahn V besitzt beide; S16-08 lässt den Test der realen Datei grün oder meldet den Befund. |
| **Karte wird vom Nutzer geändert oder das Band angepasst** (V4). | mittel | niedrig | 026 außerhalb der Kapazität; eine größere Kartenänderung ist eine Folge-Story mit höherer Regeldaten-Version. |
| **Plan-Stunden zu hoch, Kapazität unkalibriert**: Sprint 15 lieferte 18,5 Plan-Stunden bei 12,8 h verfügbar. | sicher | niedrig | Planung nach Story-Dateien (16); V7 offen. |
| Zyklus mit 11 Stories. | sicher | niedrig | V6; sperrt nichts. |
| Geräteblock fällt zum zehnten Mal aus. | hoch | mittel | Termin mit dem Nutzer vor Sprintstart (V5). |
| Kein Milestone, kein Risk Register, kein QA-Plan seit Sprint 2; Personenzeit offen. | hoch | mittel | Wie in Sprint 15. |

## Dependencies on External Factors

- Entscheidungen des technical-director zu 055 AC-B1 (V1), AC-B7 (V2) und sk/025 AC-80 (V3).
- Kartenfreigabe und Distanzband durch den Nutzer (V4).
- iPhone-Termin mit dem Nutzer (S10-G, V5).
- Review der Presentation-ADRs 0009 bis 0012 (Proposed); bis zur Annahme keine Presentation-Stories.

## Ausblick

341 Stories, 184 Complete, also **157 offen**. Sprint 15 lieferte 14 Story-Dateien; der Backlog wuchs im selben Sprint um 2 Stories (339 auf 341), netto also etwa 12 je Sprint.

- Brutto (14 je Sprint): 157 / 14 = 11,2, also **12 Sprints** (bis Sprint 27).
- Netto (12 je Sprint): 157 / 12 = 13,1, also **13 bis 14 Sprints** (bis Sprint 28 oder 29).
- Liefert Sprint 16 alle 16 Story-Dateien, bleiben 141 offen.

Die Zahl ist eine **Untergrenze**: Die Epics Karte, Einstieg, Zeitraffer und Logbuch sowie Presentation haben noch keine Stories, und Stories wie 054 und 055 zählen als eine Datei, brauchen aber vier Einheiten.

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
- [ ] S16-01a bis -d nacheinander auf `kern.gd` gemergt; `simulationskern/055` Complete oder Teil D als eigene Story ausgelagert
- [ ] host/011, host/016, host/010 Complete; Host-Start weiter mit verdrahtetem Kern (Retained Screenshot nur, wo eine Story Sichtbares ändert)
- [ ] S10-G: Belege und Screenshots in `production/qa/evidence/`, Chromium über das Playwright-Plugin
- [ ] `story_graph.py` zeigt 0 Zyklen (nach V6)
