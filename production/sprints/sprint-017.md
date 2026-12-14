# Sprint 17 — 2027-07-26 to 2027-08-08

> **PR-SPRINT:** übersprungen — Lean mode (`review_mode: lean` aus `modes.rigor: standard`). Es wurde kein Producer-Gate gestartet.
> **Milestone:** Es ist kein Milestone definiert (`production/milestones/` fehlt weiter). Der Sprint ist allein gegen den Story-Backlog unter `production/epics/` geplant.
> **Risk Register:** Es gibt kein Risk Register (`production/risk-register/` fehlt weiter). Die Risiken unten stammen aus diesem Sprint, aus Sprint 1 bis 16 und aus dem Lauf von `tools/produktion/story_graph.py`.
> **QA Plan:** Für Sprint 17 gibt es keinen QA-Plan (vorhanden ist nur `production/qa/qa-plan-sprint-001-2026-12-12.md`). `/qa-plan sprint` läuft vor Beginn der Umsetzung (Option [A], Empfehlung).
> **Planungsmodus:** Eigenständige Planung wie in Sprint 5 bis 16, ohne Rückfragen; jede Frage der Skill-Phasen ist mit der Empfehlung beantwortet. Vorlage ist `production/sprints/sprint-016.md`.
> **Auswahl:** Grundlage ist `python3 -I tools/produktion/story_graph.py . --frei` am 2026-12-14 nach Commit `b2479478`: 341 Stories, 8 Epic-Kanten, **1 Zyklus** (11 Stories, alle Complete, unverändert), 17 freie Stories (14 Ready, 3 In Progress des Geräteblocks). Maßgeblich ist der Status in den Story-Dateien: **201 Complete**, 136 Ready, 4 In Progress (`fracht/026`, `spielstand/028`, `029`, `weltdaten/011`), **0 Blocked**. `fracht/026` fehlt in der Liste der freien Stories, weil ihre Abhängigkeit `fracht/017` noch auf Ready steht (siehe Kanten). Unaufgelöste Bezüge unverändert: `host/018 → Epic Karte`, `spielstand/031 → Epic identitaet`, `spielstand/037 → Epic Presentation`.
> **Gerätepflicht:** Der Geräteblock S10-G braucht das iPhone. **Der Nutzer muss das iPhone dafür bedienen.** Browserläufe unter Chromium laufen über das Playwright-Plugin `playwright@claude-plugins-official`.

## Sprint Goal

Sprint 17 schließt `fracht/026` ab: Bahn K verdrahtet `geplante_ereignisse()`, `zufall_setzen` und `regionen_setzen` im Kern, Bahn F liefert den eigenen Zufall im Fork und das Ereignisbudget. Daneben kommen Gründung und Sichtbarkeit in den Host, der Zustandsabschnitt und die ersten Formeln in Ereignisse sowie die nächsten Glieder von Engpass, Schiffe und Liniennetz. Der Geräteblock S10-G kommt als Übertrag mit und hängt am Nutzer.

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| Lesesicht `Ladekontext.eingereihte_ereignisse` (simulationskern/055 AC-B1) | exists (Complete) |
| `Fracht.nach_laden` (fracht/026 AC-B4) | exists (Sprint 16) |
| Zufall in der Prüfsumme, Seed und Zufall im Abschnitt `kern` (055 AC-B2, AC-B7; ADR-0001- und ADR-0002-Nachtrag) | exists (Complete, vom Nutzer am 2026-12-14 freigegeben) |
| `Kern.welt_gruenden` (simulationskern/042, 051) | exists (Complete) |
| Modulhülle Ereignisse und Testgerüst (ereignisse/002, 003) | exists (Complete) |
| Testgerüst Engpass (engpass/004), Zustandsabschnitt Schiffe (schiffe/008) | exists (Complete) |
| Freigegebene Karte und Regeldaten Version 3 (weltdaten/026, 027) | exists (vom Nutzer am 2026-12-14 freigegeben) |
| Eine Stelle in `src/`, die Fracht erzeugt und beim Kern anmeldet | **missing** — heute ruft nichts in `src/` `Fracht.new`, `zufall_setzen`, `regionen_setzen` oder `geplante_ereignisse()` auf. Genau das liefert S17-01b. |

Keine fehlende Voraussetzung sperrt das Sprintziel.

## Offene Entscheidungen (V-Liste)

| ID | Frage | Warum | Wer entscheidet |
|----|-------|-------|-----------------|
| V1 | Melden die Startfehler des Hosts (`FEHLER_TAGS` usw.) nur über `Ergebnis.fehler`, oder zusätzlich über das Protokoll bzw. den FehlerPort? | Bestimmt die Fehlerwege von host/015 und host/013; ein Nachtrag in `host.gd` danach wäre ein zweiter Umbau in Bahn H. | technical-director |
| V2 | Reicht der Zähler F in Ereignisse ohne Meldung von Art und Kennung (`ereignisse/006`)? | Bestimmt Format und Tests des Zustandsabschnitts `ereignisse` v1; eine spätere Meldung ändert die Bytes des Abschnitts. | technical-director |
| V3 | Bekommt `SpeicherBruecke` einen FehlerPort für ihre stillen -1-Pfade? | Ohne FehlerPort bleiben Speicherfehler unsichtbar. Die Datei liegt in Bahn K; ein Ja wird ein Teil von S17-01b oder eine eigene Story. | technical-director |
| V4 | Termin für den Geräteblock S10-G am iPhone, jetzt mit Golden-Run-Referenzen nach `simulationskern/055` AC-B7 (Zufall in der Prüfsumme) und den Messwerten für Leerlauf (host/012) und Drosselung (host/016, host/023). | Sonst bleiben `spielstand/028`, `029`, `weltdaten/011` den elften Sprint In Progress. | Nutzer |
| V5 | Kantenverengung für den Zyklus (`schiffe/005`, `weltdaten/003` → Epic `simulationskern`), offen seit Sprint 13. Dazu: Bleibt `fracht/026 → fracht/017` stehen, obwohl 026 schon in Arbeit ist? | DoD-Punkt „0 Zyklen“; Konsistenz des Graphen. | technical-director |
| V6 | Ist-Personenzeit von Sprint 1 bis 16 in `production/hours.md` buchen. | Kapazität bleibt sonst unkalibriert; offen seit Sprint 2. | Nutzer |

Keine Entscheidung blockiert den Sprintstart. V1 betrifft host/015 und host/013 (vor dem Merge klären), V2 betrifft ereignisse/006 (vor dem Merge klären), V3 kann S17-01b um einen Teil erweitern.

**Entschieden (TD 2026-12-14):**
- V1 entschieden: Startfehler über `Ergebnis.fehler` plus einmal an `Eingaben.fehler_senke`, nie über den FehlerPort; AC-B1 in host/015, Vermerk in host/013; ADR-0003-Nachtrag, Freigabe durch Nutzer offen.
- V2 entschieden: F allein reicht, Abschnitt `ereignisse` v1 ohne Art und Kennung; Vermerk in ereignisse/006, kein ADR-Nachtrag.
- V3 entschieden: kein FehlerPort in `SpeicherBruecke`; ID unter 0 gilt im Kern als gescheitert, Diagnose-Senke; neuer Teil von S17-01b als fracht/026 AC-B5; ADR-0002-Nachtrag, Freigabe durch Nutzer offen.
- V5 entschieden: Epic-Kanten verengt auf simulationskern/015 (schiffe/005) und simulationskern/001 (weltdaten/003), Kante fracht/026 → 017 entfernt; `story_graph.py` meldet 0 Zyklen.

## Capacity

Die Kapazität ist in **Personenstunden** gerechnet (Spalte „Est. Days“ führt Stunden), unkalibriert bei 1 h je S-Story, weil V6 offen ist.

- Total: 2 Wochen zu je 8 h = **16 h**
- Buffer (20 %): **3,2 h**
- Available: **12,8 h**
- Must Have: S17-01a, S17-01b, S17-02 bis S17-06 je 1 h = **7,0 h**
- Should Have: S17-01c, S17-07 bis S17-10 je 1 h = **5,0 h**
- Summe: **12,0 h**, 0,8 h unter der verfügbaren Kapazität
- Nice to Have: S17-11 (M, 2 h), S17-12, S17-13 je 1 h, Nachrücker S17-14, S17-15 je 1 h; zusammen **6 h über der Kapazität**
- Übertrag außerhalb der Kapazität: Geräteblock S10-G (1,5 h Aufbau, Handzeit beim Nutzer)
- Story-Dateien im Sprint: **16** (10 Must und Should, 5 Nice to Have und Nachrücker, dazu `host/023` im Geräteblock), dazu `simulationskern/043` und die drei In-Progress-Stories im Geräteblock; mit den drei Teilen von `fracht/026` sind es **18 Einheiten**

**Geschwindigkeit aus Sprint 16:** Alle 16 geplanten Story-Dateien geliefert (Must, Should, Nice to Have, Nachrücker und der Übertrag `weltdaten/026`), dazu außerhalb des Plans `ereignisse/003` (Complete) und AC-B4 von `fracht/026`. **17 Story-Dateien Complete**, Gesamtsuite grün mit 2237 Tests (HEAD `b2479478`). Der Backlog blieb bei 341 Stories. Die Plan-Stunden je S-Story sind weiter zu hoch angesetzt; maßgeblich bleibt die Zahl der Story-Dateien (14 bis 17 je Sprint seit Sprint 11). Sprint 17 plant deshalb wieder 16 Story-Dateien.

**Warum `fracht/026` mit 3 h zählt:** Die Story trägt „S (bis 4 h)“, hat nach AC-B4 aber drei offene ACs in drei Bahnen-Zuschnitten: AC-B1 (Zufall im Fork, `fracht.gd`), AC-B2 (Kern-Verdrahtung, `src/kern/`), AC-B3 (Messlauf und Nachweis). Sie wird in drei Teile geschnitten (S17-01a bis -c); `/story-done` läuft erst nach dem letzten Teil.

## Tasks

Bearbeitungsreihenfolge und Bahnen (Datei-Hotspots unten, Lane-Datei des Koordinators):

- **Bahn K (`src/kern/`, Ladeweg im Spielstand, Vorrang):** S17-01b (fracht/026 AC-B2, Kern-Seite).
- **Bahn F (`src/systeme/fracht/`, Fracht-Tests, seriell):** S17-01a (AC-B1) → S17-01c (AC-B3).
- **Bahn H (`src/host/`, hart seriell):** S17-02 → S17-07 → S17-09 → S17-12 → Nachrücker S17-15.
- **Bahn V (`src/systeme/ereignisse/`, seriell):** S17-03 → S17-08 → S17-11.
- **Bahn E (`src/systeme/engpass/`, seriell):** S17-04 → Nachrücker S17-14.
- **Bahn S (`src/systeme/schiffe/`):** S17-05.
- **Bahn N (Liniennetz-Lesesicht und -Testgerüst, seriell):** S17-06 → S17-10.
- **Bahn P (Web-Spike, nur `prototypes/` und Nachweis):** S17-13.
- **Geräteblock:** S10-G jederzeit, sobald V4 steht.

### Must Have (Critical Path)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S17-01a | **Übertrag, Teil A von `fracht/026`.** Zufall im Fork — `production/epics/fracht/story-026-speichern-laden-und-fork.md` | godot-gdscript-specialist | 1 h | fracht/026 AC-B4 (Sprint 16); erster Slot in Bahn F | AC-B1 (Fork zieht aus eigener, gleich geseedeter Quelle; gleiche Ergebnisse nach Freigabe der Quelle des Hauptverlaufs oder gemeldeter Fehler; nicht-ganzzahliges Ergebnis von `zufall.call` erkannt). |
| S17-01b | **Übertrag, Teil B von `fracht/026`.** Kern-Verdrahtung von `geplante_ereignisse()`, `zufall_setzen` und `regionen_setzen` | godot-gdscript-specialist | 1 h | simulationskern/042, 051, 055 (Complete); erster Slot in Bahn K; V3 kann einen Teil ergänzen | AC-B2: `zufall_setzen` an `Kern.zufall_zustand().ziehen(...)`, `zufall_rein_setzen` an `Zufall.zufall_wert` (je Fork neu), `regionen_setzen` aus den Weltdaten, `geplante_ereignisse()` bei Start und Gründung eingereiht, **nicht beim Laden** (Klarstellung TD in der Story). Beleg: Kernstart mit `welt_gruenden`, an einem Hafen entsteht eine Ladung, das Folgeereignis ist eingereiht, `nachfrage_wandel` wirkt an zwei Folgetagen. Danach AC-45 und AC-48 über den echten Kern. **Teil V3 (TD 2026-12-14):** AC-B5 (ID unter 0 im Kern als gescheitert, Diagnose-Senke in `SpeicherBruecke`, kein FehlerPort). Braucht die Verdrahtung `fracht.gd`, Befund an Bahn F; braucht sie `host.gd`, Befund an Bahn H. |
| S17-02 | Gründung und Welt-Seed — `production/epics/host/story-015-gruendung-und-welt-seed.md` | godot-gdscript-specialist | 1 h | host/009, 010, simulationskern/042, 051 (Complete); erster Slot in Bahn H; V1 vor dem Merge | Wie in der Story-Datei. |
| S17-03 | Zustandsabschnitt `ereignisse` v1 schreiben, lesen, kopieren — `production/epics/ereignisse/story-006-zustandsabschnitt-schreiben-lesen.md` | godot-gdscript-specialist | 1 h | ereignisse/002, 003 (Complete); erster Slot in Bahn V; V2 vor dem Merge | Wie in der Story-Datei; Zähler F nach V2. |
| S17-04 | Kaikapazität und Belegung lesen — `production/epics/engpass/story-007-kaikapazitaet-und-belegung-lesen.md` | godot-gdscript-specialist | 1 h | engpass/004, 005 (Complete) | Wie in der Story-Datei. |
| S17-05 | Zähler `wartezeit_kai_s` je Besitzer — `production/epics/schiffe/story-009-wartezeit-zaehler.md` | godot-gdscript-specialist | 1 h | schiffe/008 (Complete) | Wie in der Story-Datei. |
| S17-06 | Lesesicht je Linie — `production/epics/liniennetz/story-022-lesesicht-je-linie.md` | godot-gdscript-specialist | 1 h | liniennetz/013, 020, 021, simulationskern/006 (Complete) | Wie in der Story-Datei. |

### Should Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S17-01c | **Übertrag, Teil C von `fracht/026`.** Ereignisbudget im Messlauf | godot-gdscript-specialist | 1 h | S17-01a (Bahn F); S17-01b (echte Kernanbindung für den 30-Tage-Lauf) | AC-B3 (30-Tage-Lauf meldet je Ereignisart Anzahl, Summe und Maximum der Kosten ohne Überschreitung von `c_max_us`; Ergebnis in `production/qa/evidence/fracht-ereignisbudget.md`). Danach `/story-done` für `fracht/026`. Rutscht der Teil: AC-B3 als eigene Story auslagern, Übertrag. |
| S17-07 | Sichtbarkeit, Callbacks und Sicherungsanstoß über den Kern — `production/epics/host/story-013-sichtbarkeit-callbacks.md` | godot-gdscript-specialist | 1 h | host/008, 011, simulationskern/019, 050 (Complete); nach S17-02 (`host.gd`); V1 | Wie in der Story-Datei. |
| S17-08 | Formeln `ereignis_index` und `hafen_wahl` — `production/epics/ereignisse/story-004-formeln-index-und-hafenwahl.md` | godot-gdscript-specialist | 1 h | ereignisse/003 (Complete); nach S17-03 in Bahn V | Wie in der Story-Datei. |
| S17-09 | Drosselung, Battery API und Aufheben — `production/epics/host/story-017-drosselung-battery-api-und-aufheben.md` | godot-gdscript-specialist | 1 h | host/016 (Complete); nach S17-07 in Bahn H | Wie in der Story-Datei. |
| S17-10 | `SR-Double` und Szenario `LT` — `production/epics/liniennetz/story-024-sr-double-und-szenario-lt.md` | godot-gdscript-specialist | 1 h | liniennetz/007, 015, 017, 018 (Complete); nach S17-06 in Bahn N | Wie in der Story-Datei. Schaltet liniennetz/025 und 026 frei. |

### Übertrag und Geräteblock (außerhalb der Kapazität)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S10-G | **Geräteblock iPhone. Der Nutzer bedient das iPhone.** (a) Golden-Run — `production/epics/simulationskern/story-043-golden-run.md`, Referenzen neu nach 055 AC-B7 (Zufall in der Prüfsumme); (b) `production/epics/spielstand/story-028-tab-app-erkennung.md`; (c) Handlauf AC 4 `production/epics/spielstand/story-029-web-testbau-adapter.md`; (d) Messlauf `production/epics/weltdaten/story-011-lader-startbudget-messung.md`; (e) Brückenlauf `journal_ersetzen`; (f) Messwerte Leerlauf (host/012) und Drosselung (host/016); (g) Spike `production/epics/host/story-023-spike-stromsparmodus-30hz.md` | godot-gdscript-specialist (Aufbau), Nutzer (Bedienung am Gerät) | 1,5 h (außerhalb der Kapazität) | V4 | Belege und Screenshots in `production/qa/evidence/`; Chromium über das Playwright-Plugin. |

### Nice to Have (über der Kapazität)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S17-11 | Formeln `anlass_wahl`, `faktor_dauer` und `abstand_plan` — `production/epics/ereignisse/story-005-formeln-anlass-faktor-abstand.md` | godot-gdscript-specialist | 2 h (M) | ereignisse/001, 003 (Complete); nach S17-08 (`ereignis_formeln.gd`) | Wie in der Story-Datei. Mit 004 und 006 wird ereignisse/007 frei. |
| S17-12 | Speicher-Sonde im Messbau (WASM-Heap-Höchststand) — `production/epics/host/story-019-messbau-speicher-sonde.md` | godot-gdscript-specialist | 1 h | host/001, 018 (Complete); nach S17-09 in Bahn H | Wie in der Story-Datei; Browserlauf über das Playwright-Plugin. |
| S17-13 | Spike `_process`-Takt und `Engine.max_fps` im Web — `production/epics/host/story-020-spike-process-takt-und-max-fps.md` | godot-gdscript-specialist | 1 h | host/001, 012 (Complete); Bahn P | Wie in der Story-Datei; nur `prototypes/host-process-takt-2026-12/` und Nachweis. Schaltet host/021 frei. |
| S17-14 | **Nachrücker.** `kai_anfragen` — `production/epics/engpass/story-008-kai-anfragen.md` | godot-gdscript-specialist | 1 h | nach S17-04 (`engpass.gd`) | Wie in der Story-Datei. Heute nicht frei; startet nach engpass/007. |
| S17-15 | **Nachrücker.** Lücken-Erkennung und Fristen in sichtbarer Zeit — `production/epics/host/story-014-luecken-erkennung-und-fristen.md` | godot-gdscript-specialist | 1 h | nach S17-07 und S17-12 (`host_sichtbarkeit.gd`, `host.gd`) | Wie in der Story-Datei. Heute nicht frei; startet nach host/013. |

### Bewusst nicht eingeplant

- **`fracht/017`** (Wegplan nach Laden und Fork): nicht frei; Abhängigkeiten offen. Ihre Kante sperrt formal `fracht/026` (V5).
- **Presentation-Stories**: keine; die ADRs 0009 bis 0012 stehen weiter auf Proposed.
- **Epics ohne Stories** (Karte, Einstieg, Zeitraffer und Logbuch, Presentation): nicht planbar, bis `/create-stories` gelaufen ist.

## Kanten

Diese Planung ändert keine Kante und legt keine Story an. Abweichung im Graphen: `fracht/026` steht auf In Progress, obwohl ihre Abhängigkeit `fracht/017` auf Ready steht; AC-B4 wurde in Sprint 16 als Folge der TD-Entscheidung zu 055 AC-B1 vorgezogen. Klärung in V5. Weiter offen: der Zyklus (V5) und die unaufgelösten Bezüge `host/018 → Epic Karte`, `spielstand/031 → Epic identitaet`, `spielstand/037 → Epic Presentation`.

## Versteckte Zyklen

`story_graph.py` meldet weiter **einen Zyklus mit 11 Stories**, alle Complete; er sperrt keine offene Story. Unter den eingeplanten Stories wurde kein versteckter Zyklus gefunden. Geprüft: S17-01b ↔ S17-02 (Kern reiht bei der Gründung ein, Host ruft die Gründung auf; Host braucht nichts aus 01b außer einem möglichen Anmeldeeintrag, Befund an Bahn H), S17-01b ↔ S17-01a (verschiedene Dateien; Zufall je Fork in beiden, Kern-Seite bindet, Fracht-Seite prüft), S17-03 ↔ S17-08 (Abschnitt und Formeln, keine gegenseitige Nutzung).

## Konflikte

### Versteckte Bedarfe an Dateien (geprüft)

- `fracht/026` nennt unter Files nur `fracht.gd` und Fracht-Tests. AC-B2 braucht die Kern-Seite: `src/kern/gruendung_ablauf.gd` (Einreihen bei der Gründung), `src/kern/kern.gd` (Zufall-Bindung je Fork, Anmeldung), Weltdaten-Zugriff für die Regionen. Alle in Bahn K. Der Test liegt in einer eigenen Datei `tests/integration/fracht/fracht_kern_anbindung_test.gd`, die allein Bahn K besitzt. Nachtrag unter Files durch den Koordinator vor S17-01b empfohlen.
- Ob Fracht im Spielerbetrieb in `src/host/host.gd` erzeugt und angemeldet wird, ist offen. Braucht S17-01b das, geht ein Befund an Bahn H; Bahn K ändert `host.gd` nicht.
- `ereignisse/004` und `005` schreiben beide `src/systeme/ereignisse/formeln/ereignis_formeln.gd`; seriell in Bahn V.
- `host/015`, `013`, `014` schreiben `src/host/host.gd`; `013` und `014` schreiben `host_sichtbarkeit.gd`; `016` (Complete) und `017` teilen `drosselung.gd`; `018` (Complete) und `019` teilen `messbau_steuerung.gd`. Bahn H ist hart seriell.
- `engpass/007` und `008` schreiben beide `src/systeme/engpass/engpass.gd`; seriell in Bahn E.
- `liniennetz/024` legt `tests/integration/liniennetz/doubles/sr_double.gd` an; die gleichnamige Datei aus engpass/004 liegt unter `tests/fixtures/engpass_und_grundsaetze/` und bleibt unberührt.

### Datei-Hotspots in diesem Sprint

| Datei | Stories | Art | Regel |
|-------|---------|-----|-------|
| `src/kern/**`, `src/spielstand/spielstand.gd`, `abschnitt_migration.gd`, Ladepipeline, `SpeicherBruecke` | S17-01b | weich | nur Bahn K |
| `src/systeme/fracht/**`, `tests/integration/fracht/` (außer `fracht_kern_anbindung_test.gd`), `tests/support/fracht/` | S17-01a, S17-01c | **hart** | S17-01a → S17-01c, nur Bahn F |
| `src/host/host.gd` | S17-02, S17-07, S17-15 | **hart** | S17-02 → S17-07 → S17-09 → S17-12 → S17-15 |
| `src/host/host_sichtbarkeit.gd` | S17-07, S17-15 | **hart** | S17-07 → S17-15 |
| `src/systeme/ereignisse/formeln/ereignis_formeln.gd` | S17-08, S17-11 | **hart** | S17-08 → S17-11 |
| `src/systeme/ereignisse/zustand/**` | S17-03 | weich | nur Bahn V |
| `src/systeme/engpass/engpass.gd` | S17-04, S17-14 | **hart** | S17-04 → S17-14 |
| `src/systeme/schiffe/**` | S17-05 | weich | nur Bahn S |
| `src/systeme/liniennetz/lesesicht/**`, `tests/integration/liniennetz/doubles/`, `tests/fixtures/liniennetz-und-takt/` | S17-06, S17-10 | Abhängigkeit | S17-06 → S17-10 |
| `prototypes/host-process-takt-2026-12/` | S17-13 | weich | nur Bahn P |

Vor jedem Commit `git log -5 --oneline` und `git status` prüfen; bearbeitet eine andere Session dieselbe Datei, anhalten und melden. Eine andere Instanz schreibt parallel in `design/ux/` und `design/gdd/`; keine Bahn ändert dort etwas. `project.godot` und `assets/data/regeldaten/**` ändert in diesem Sprint keine Story.

## Carryover from Previous Sprint

| Story | Reason | New Estimate |
|-------|--------|--------------|
| `fracht/story-026` | In Sprint 16 außerhalb des Plans begonnen; AC-B4 erledigt; offen AC-B1 bis AC-B3 | 3 h (S17-01a bis -c) |
| `simulationskern/story-043`, `spielstand/story-028`, `029`, `weltdaten/story-011`, Brückenlauf `journal_ersetzen` | Geräteblock S10-G nicht gelaufen (V4) | in S10-G |

Die Übertragsstories behalten ihre bestehenden Einträge in `production/sprint-status.yaml` (`fracht-026` wurde beim Abschluss von Sprint 16 nachgetragen); neu angelegt sind dort nur die Stories, die vorher in keinem Sprint standen.

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| **Kern-Verdrahtung von Fracht ist Neuland**: Heute meldet keine Stelle in `src/` Fracht beim Kern an; AC-B2 kann eine Anmeldeschnittstelle für Fachsysteme im Kern nötig machen. | mittel | hoch | Erster Slot in Bahn K; Teil C hängt daran und ist Should Have; Rutscht Teil B, AC-B2 und AC-B3 auslagern. |
| **Doppeltes Einreihen beim Laden** bräche die Invariante aus AC-B4. | mittel | hoch | Klarstellung TD in der Story: nur bei Start und Gründung; Test mit geladenem Stand in S17-01b. |
| **V1 und V2 kommen spät** und ändern host/015, host/013 bzw. die Bytes von `ereignisse` v1. | mittel | mittel | Entscheidung vor dem Merge der betroffenen Story; Abschnitts-Fixture erst nach V2 pinnen. |
| **Bahn H hat fünf harte Glieder.** | mittel | mittel | Start in Welle 1; host/019 und host/014 sind Nice to Have bzw. Nachrücker. |
| **Golden-Run-Referenzen veraltet** durch den Zufall in der Prüfsumme (055 AC-B7). | sicher | mittel | Referenzen im Geräteblock neu erzeugen (V4). |
| **Plan-Stunden zu hoch, Kapazität unkalibriert.** | sicher | niedrig | Planung nach Story-Dateien (16); V6 offen. |
| Zyklus mit 11 Stories; Kante `fracht/026 → fracht/017`. | sicher | niedrig | V5; sperrt nichts. |
| Geräteblock fällt zum elften Mal aus. | hoch | mittel | Termin mit dem Nutzer vor Sprintstart (V4). |
| Kein Milestone, kein Risk Register, kein QA-Plan seit Sprint 2; Personenzeit offen. | hoch | mittel | Wie in Sprint 16. |

## Dependencies on External Factors

- Entscheidungen des technical-director zu V1, V2, V3 und V5.
- iPhone-Termin mit dem Nutzer (S10-G, V4).
- Review der Presentation-ADRs 0009 bis 0012 (Proposed); bis zur Annahme keine Presentation-Stories.

## Ausblick

341 Stories, 201 Complete, also **140 offen**. Sprint 16 lieferte 17 Story-Dateien; der Backlog wuchs nicht.

- Mit 17 je Sprint: 140 / 17 = 8,2, also **9 Sprints** (bis Sprint 25).
- Mit 14 je Sprint (Mittel seit Sprint 11, vorsichtig): 140 / 14 = 10, also **10 Sprints** (bis Sprint 26).
- Liefert Sprint 17 alle 16 Story-Dateien, bleiben 124 offen.

Die Zahl ist eine **Untergrenze**: Die Epics Karte, Einstieg, Zeitraffer und Logbuch sowie Presentation haben noch keine Stories, und Stories wie 055 und fracht/026 zählen als eine Datei, brauchen aber mehrere Einheiten.

## Definition of Done for this Sprint

- [ ] All Must Have tasks completed
- [ ] All tasks pass acceptance criteria
- [ ] QA plan exists (`/qa-plan sprint`)
- [x] All Logic/Integration stories have passing unit/integration tests
- [ ] Smoke check passed (`/smoke-check sprint`)
- [ ] QA sign-off report: APPROVED or APPROVED WITH CONDITIONS (`/team-qa sprint`)
- [ ] No S1 or S2 bugs in delivered features
- [ ] Design documents updated for any deviations
- [x] Code reviewed and merged
- [ ] `fracht/026` Complete oder AC-B3 als eigene Story ausgelagert; `geplante_ereignisse()` wird bei Start und Gründung, nicht beim Laden eingereiht
- [x] host/015 und host/013 Complete; Host-Start weiter mit verdrahtetem Kern (Retained Screenshot nur, wo eine Story Sichtbares ändert)
- [ ] S10-G: Belege und Screenshots in `production/qa/evidence/`, Chromium über das Playwright-Plugin
- [x] `story_graph.py` zeigt 0 Zyklen (nach V5)

## Abschluss (2026-12-14)

**Sprintziel nicht erreicht.** `fracht/026` bleibt In Progress: AC-B3 verlangt den Gerätenachweis für `c_max_us`. Im Debug-Bau am Rechner liegt das Maximum von `fracht_entsteht` mit 11,9 bis 42,6 ms über der Grenze (2000 µs). Der Beleg hängt an `fracht/029` AC-B1 im Geräteblock von Sprint 18.

- **Bearbeitet:** 23 Story-Dateien, davon **22 Complete**, 1 In Progress (`fracht/026`). Zählung nach den Story-Dateien (Quelle der Wahrheit), Stand Commit `2123b44b`.
- **Geplant und Complete:** host/013, 014, 015, 017; ereignisse/004, 005, 006; engpass/007, 008; schiffe/009; liniennetz/022, 024.
- **Vorgezogen und Complete:** engpass/009, 010, 011; ereignisse/007; fracht/014; liniennetz/025, 026; schiffe/011, 012; simulationskern/056 (neu angelegt am 2026-12-14).
- **engpass/010:** Nach dem Review wieder geöffnet. Entscheidung TD 2026-12-14 (Commit `2123b44b`): Engpass erfährt „Schiff am Kai“ über die Lesesicht von Schiffe. Der Rest von AC-15 geht freigegeben nach engpass/022 AC-B1. Damit ist die Story wieder Complete.
- **Nicht begonnen, Übertrag:** host/019, host/020 (Sprint 18), host/023 und Geräteblock S10-G (V4 offen, jetzt S18-G).
- **Suite:** 2471 Tests, 0 Fehler.
- **Graph:** `story_graph.py` meldet 342 Stories, 6 Epic-Kanten, 0 Zyklen. V5 ist erledigt.
- **ADR:** Der Nutzer hat am 2026-12-14 die Nachträge zu ADR-0002, ADR-0003 und ADR-0005 freigegeben. Offen sind der ADR-0002-Nachtrag vom 2026-12-11 und der neue ADR-0005-Nachtrag §3/§8 vom 2026-12-14 (LesesichtRegister).
- **Commits:** `6f66405a` bis `2123b44b`. `9b55a345` bis `fbcb8456` gehören zum Abschluss von Sprint 16.
- **Offen in der DoD:** QA-Plan, Smoke-Check und `/team-qa` sind nicht gelaufen. Must Have ist wegen `fracht/026` nicht vollständig. Der Geräteblock ist zum elften Mal nicht gelaufen.
- **Geschwindigkeit:** 22 Story-Dateien Complete, Sprint 16 waren es 17. Die Plan-Stunden je S-Story sind weiter zu hoch angesetzt (V6 offen).
