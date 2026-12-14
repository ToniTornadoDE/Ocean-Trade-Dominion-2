# Sprint 14 — 2027-06-14 to 2027-06-27

> **PR-SPRINT:** übersprungen — Lean mode (`review_mode: lean` aus `modes.rigor: standard`). Es wurde kein Producer-Gate gestartet.
> **Milestone:** Es ist kein Milestone definiert (`production/milestones/` fehlt weiter). Der Sprint ist allein gegen den Story-Backlog unter `production/epics/` geplant.
> **Risk Register:** Es gibt kein Risk Register (`production/risk-register/` fehlt weiter). Die Risiken unten stammen aus diesem Sprint, aus Sprint 1 bis 13 und aus dem Lauf von `tools/produktion/story_graph.py`.
> **QA Plan:** Für Sprint 14 gibt es keinen QA-Plan. `/qa-plan sprint` läuft vor Beginn der Umsetzung (Option [A], Empfehlung).
> **Planungsmodus:** Eigenständige Planung wie in Sprint 5 bis 13, ohne Rückfragen (Nutzervorgabe: zügig weiter, jeweils die Empfehlung). Vorlage ist `production/sprints/sprint-013.md`.
> **Auswahl:** Grundlage ist `python3 -I tools/produktion/story_graph.py . --frei` am 2026-12-14 nach Commit `3d6a0b57`: 304 Stories, **18 Epic-Kanten, 1 Zyklus** (11 Stories, alle Complete, unverändert seit Sprint 13), 15 freie Stories (davon 4 In Progress im Geräteblock oder als Übertrag, 3 Blocked). Stand der Story-Dateien: 155 Complete, 149 offen. Sprint 13 ist vollständig geliefert; die Suite hat 1678 grüne Tests.
> **Pflichtstories (Koordinator):** `spielstand/047` ist eingeplant (S14-02). `simulationskern/050` ist eingeplant (S14-03, in vier Teilen), unter der Bedingung, dass `simulationskern/024` vorher über den Umschnitt von AC-31 schließt (S14-01, Vorbedingung V1). `wirtschaft/013` mit AC-B1 ist eingeplant (S14-04). `engpass/011` mit AC-B1 ist **nicht** eingeplant, weil ihre Kette an Blocked-Stories der Weltdaten hängt (siehe Bewusst nicht eingeplant).
> **Abhängigkeiten innerhalb des Sprints:** `simulationskern/050` (nach `024`), `spielstand/035` (nach S14-03a), `liniennetz/014`, `019`, `023` (nach `liniennetz/013`), `fracht/012` (nach `fracht/011`), `engpass/006`, `015`, `024` (nach `engpass/005`). Jede steht in der Spalte Dependencies als „im Sprint“.
> **Priorisierung:** (1) Kern-Bahn, die Pflicht ist: Umschnitt von `024`, danach `spielstand/047` (ADR-Nachträge vom 2026-12-14) und `simulationskern/050` in vier Teilen; (2) Spielstand-Wächter `035` und Wirtschaft `013` am echten Kern; (3) die ersten Glieder der Core-Ketten Liniennetz `013`, Fracht `011` und Engpass `005`, `024`; (4) Nachfolger in denselben Ketten als Nice to Have und Nachrücker; (5) Geräteblock S10-G außerhalb der Kapazität.
> **Gerätepflicht:** Der Geräteblock S10-G braucht das iPhone. **Der Nutzer muss das iPhone dafür bedienen.** Browserläufe unter Chromium laufen über das Playwright-Plugin `playwright@claude-plugins-official`.

## Sprint Goal

Sprint 14 verdrahtet die gebauten Kern-Bausteine im echten `Kern`: Die Log-Grenzen stehen im Abschnitt `kern`, Platzhalter tragen einen eigenen Marker, und `Kern.bild()` rechnet über `RechenPlaner`, `KontrollPlaner` und `NachweisVorlauf`. Forks ziehen denselben Zufall aus dem Hauptverlauf, Ereignisstrom und Kostensonde hängen am Kern, und „woanders geöffnet“ hält auch in Laden und Gründung. Dazu prüft der Spielstand den Wächter bei zwei Instanzen, Wirtschaft belegt Log und Journal mit Namen, und die Core-Ketten Liniennetz (`abfahrt_erfolgt`), Fracht (`nachfrage_wandel`) und Engpass (Datenmodell, statische Prüfung) gehen den nächsten Schritt. Der Geräteblock S10-G kommt unverändert mit.

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| `RechenPlaner`, `KontrollPlaner`, `NachweisVorlauf` (`simulationskern/039`, `035`, `040`) | exists (Complete); Verdrahtung durch S14-03b |
| `KernFork`, `Ereignisstrom`, `EreignisKostenSonde` (`simulationskern/026`, `024`, `047`) | exists; `024` In Progress bis S14-01; Verdrahtung durch S14-03c |
| `Generation` mit `loesen()` (`src/kern/generation.gd`, `simulationskern/031`) | exists; Aufruf durch S14-03a |
| Abschnitt `log`, `LogAbschnittLeser` (`spielstand/046`) | exists (Complete); Feinschliff durch S14-02 |
| ADR-0002 §6 und ADR-0001 Entscheidung 2, Nachträge vom 2026-12-14 (Commit `3d6a0b57`) | exists (Accepted, freigegeben) |
| Fixture `tests/fixtures/simulationskern/kern_regeln.json` | exists; wird um Kontingent- und Vorlaufwerte ergänzt (S14-03b) |
| Testgerüste Liniennetz, Fracht, Wirtschaft, Engpass-Hülle (`engpass/003`) | exists |
| Szene oder Startsetting | None: Das Ziel ist mit Unit- und Integrationstests headless belegt, es gibt nichts im Spiel zu zeigen |

Kein Bedarf ist **missing**. Einzige Bedingung ist V1: Ohne den Umschnitt von `024` bleibt `050` formal gesperrt.

## Vorbedingungen vor dem Sprintstart

| ID | Vorbedingung | Warum | Wer entscheidet |
|----|--------------|-------|-----------------|
| V1 | **Umschnitt von `simulationskern/024` AC-31 (Lücke L4).** Der offene Teil „Logbuch-Zusammenfassungen gleich“ geht als Vermerk an das künftige Epic „Zeitraffer, Rückkehr, Logbuch“; danach schließt `024` mit `/story-done`. Empfehlung: Umschnitt, wie schon in `production/sprints/sprint-009.md` (L4) als schnellerer Weg genannt. | Für die Zusammenfassungen gibt es weder Story noch Epic; sie gehören fachlich zur Feature-Schicht. Ohne Umschnitt bleibt `050` über die Kante gesperrt. | game-designer, technical-director |
| V2 | Kantenverengung für den Zyklus (`schiffe/005`, `weltdaten/003` → Epic `simulationskern`), offen seit Sprint 13. | Der DoD-Punkt „0 Zyklen“ fällt sonst. | technical-director |
| V3 | Ist-Personenzeit von Sprint 1 bis 13 in `production/hours.md` buchen. | Weiter offen seit Sprint 2. | Nutzer |
| V4 | Ein Termin für den Geräteblock S10-G. Der Nutzer bedient das iPhone. | Sonst bleiben `spielstand/028`, `029`, `weltdaten/011` den achten Sprint In Progress; an `weltdaten/011` hängen zudem 13 offene Stories. | Nutzer |
| V5 | Die GDD-Signatur in `design/gdd/wirtschaft-und-abrechnung.md` (Kommandotabelle, `kein_konto` nach `betrag_ungueltig`) zieht game-designer mit S14-04 nach. | Teil von `wirtschaft/013` AC-B1. | game-designer |

V1 blockiert nur S14-03, nicht den Sprintstart. Fällt V1 aus, rückt S14-03 ganz nach Sprint 15, und die Kern-Bahn endet nach S14-02 (siehe Risiken).

## Capacity

Die Kapazität ist in **Personenstunden** gerechnet (Spalte „Est. Days“ führt Stunden), unkalibriert bei 1 h je S-Story, weil V3 offen ist. Sprint 13 hat alle 14 Stories samt beiden Nachrückern geliefert; die Geschwindigkeit liegt seit Sprint 11 bei 14 bis 15 Stories.

- Total: 2 Wochen zu je 8 h = **16 h**
- Buffer (20 %): **3,2 h**
- Available: **12,8 h**
- Must Have: S14-01 0,5 h, S14-02 1,5 h, S14-03 4 × 1 h, S14-04 1 h, S14-05 1 h = **8,0 h**
- Should Have: 4 × 1 h = **4,0 h**
- Summe: **12,0 h**, 0,8 h unter der verfügbaren Kapazität
- Geräteblock S10-G: **nicht Teil der Kapazität** (Vorgabe Koordinator; die Handzeit am iPhone zählt beim Nutzer, der Aufbau läuft aus dem Puffer)
- Nice to Have: 4 × 1 h, Nachrücker 2 × 1 h = 6,0 h, **über der Kapazität**
- Story-Dateien im Sprint: 15 (9 Must und Should, 4 Nice to Have, 2 Nachrücker), dazu der Geräteblock

**Warum `simulationskern/050` mit 4 h zählt:** Die Story trägt „S (bis 4 h)“ aus der Zeit, als sie nur AC-1 bis AC-4 hatte. Seit Sprint 13 hat sie sieben Nachträge (AC-B1 bis AC-B7), zusammen elf ACs, und alle ändern `src/kern/kern.gd`. Eine einzelne Einheit von 1 h wäre daher falsch. Die Story wird in vier Teile in der Kern-Bahn geschnitten (S14-03a bis S14-03d), je etwa 1 h. Neue Story-Dateien werden dafür nicht angelegt, weil `/story-done` und `production/sprint-status.yaml` eine echte Story-Datei erwarten; die Teile sind Commits innerhalb derselben Story. `050` steht erst auf done, wenn alle vier Teile geliefert sind. S14-03d ist die ausdrückliche Schnittlinie: Rutscht der Teil, wird er mit `/create-stories` als eigene Story ausgelagert und Übertrag nach Sprint 15.

**Warum `spielstand/047` mit 1,5 h zählt:** acht ACs in fünf Dateien, davon `kern.gd`, `kommando_log.gd` und der Ladeweg; AC-B7 verlangt B2 vor oder mit B1.

## Tasks

Bearbeitungsreihenfolge und Bahnen (siehe Datei-Hotspots und Lane-Datei des Koordinators):

- **Bahn K (`src/kern/`, hart seriell):** S14-02 → S14-03a → S14-03b → S14-03c → S14-03d. S14-01 ist reine Doku und läuft vorab oder parallel; S14-03a beginnt erst, wenn `024` Complete ist.
- **Bahn S (Spielstand-Test am Kern):** S14-05, beginnt nach dem Merge von S14-03a.
- **Bahn W (Wirtschaft):** S14-04, unabhängig.
- **Bahn N (Liniennetz):** S14-06 zuerst; danach S14-10, S14-11 und Nachrücker S14-14 parallel auf getrennten Dateien.
- **Bahn F (Fracht):** S14-07, danach S14-13 (`fracht.gd`).
- **Bahn E (Engpass):** S14-08 → S14-09 (statische Prüfung); danach S14-12 → Nachrücker S14-15 (`engpass.gd`).
- **Geräteblock:** S10-G jederzeit, sobald V4 steht.

### Must Have (Critical Path)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S14-01 | **Vorbedingung für S14-03.** Umschnitt AC-31 und Abschluss — `production/epics/simulationskern/story-024-ereignisstrom-puffer-und-ueberspringen.md` | Koordinator (Story-Datei), game-designer und technical-director (Entscheidung V1) | 0,5 h | V1 | Der Teil „Logbuch-Zusammenfassungen gleich“ von AC-31 steht als Vermerk mit Ziel Epic „Zeitraffer, Rückkehr, Logbuch“ in der Story-Datei; AC-31 im Übrigen und AC-32 sind belegt (Tests bestehen); `/story-done` setzt `024` auf Complete. Kein Code. |
| S14-02 | **Kritischer Pfad (Pflicht).** Feinschliff am Log-Abschnitt — `production/epics/spielstand/story-047-log-abschnitt-feinschliff.md` | godot-gdscript-specialist | 1,5 h | spielstand/046, simulationskern/031 (Complete); erster Slot in Bahn K | AC-B1 bis AC-B8 wie in der Story-Datei. Es gelten die Nachträge vom 2026-12-14 (Commit `3d6a0b57`): **ADR-0002 §6** — `log_ende` und `log_beginn` stehen als Einträge im Abschnitt `kern` des Platzes, `log_beginn` bleibt VORLÄUFIG bis zur GDD-Formel; **ADR-0001 Entscheidung 2** — Platzhalter unter `log_beginn` tragen einen eigenen Marker, werden nie gespeichert, und jeder Leser überspringt sie. B2 vor oder mit B1 (AC-B7). |
| S14-03a | **Pflicht, Teil A von `simulationskern/050`.** „woanders geöffnet“ in Laden und Gründung, `Generation.loesen()` — `production/epics/simulationskern/story-050-kern-zusammenfuehrung-fork-strom-sonde.md` | godot-gdscript-specialist | 1 h | S14-01 (`024` Complete), simulationskern 026, 047, 049 (Complete); nach S14-02 mergen (`kern.gd`) | AC-B6 (`_uhr_lesen` überschreibt den Grund `woanders_geoeffnet` oder „Sichern hängt“ nicht) und AC-B7 (`_auf_laden_bereit` und die Gründung prüfen `woanders_geoeffnet()` erneut; der Kern ruft `Generation.loesen()`, wenn ein neuer Kern denselben Speicher übernimmt). |
| S14-03b | **Pflicht, Teil B von `simulationskern/050`.** Planer-Verdrahtung | godot-gdscript-specialist | 1 h | S14-03a (im Sprint, `kern.gd`) | AC-B2 (`Kern.bild()` rechnet über `RechenPlaner`, Kontrollrechner als Adapter über `KontrollVerwaltung`, Ruhe bei unsichtbarem Tab oder `gedrosselt`, `prognose_verwerfen()` beim Rückfall), AC-B3 (`klasse_b_uebernehmen` → `KontrollPlaner.aus_klasse_b`, Verdrahtung mit `ZwischenstandAblauf`, Fixture mit beiden Kontingentwerten; es gilt der Nachtrag ADR-0001 Entscheidung 6) und AC-B4 (`NachweisVorlauf` am echten `Nachholen`, Werte als Klasse-B-Text aus `kern_regeln.json`). |
| S14-03c | **Pflicht, Teil C von `simulationskern/050`.** Fork, Fork-Zufall, Ereignisstrom und Kostensonde | godot-gdscript-specialist | 1 h | S14-03b (im Sprint, `kern.gd`) | AC-1 bis AC-4 (Fork, Puffer, Gegendruck, Sonde am echten `Kern`) und AC-B1 (`_besuch_verdrahten` leitet den `ZufallZustand` deterministisch aus dem Hauptverlauf ab; zwei Forks gleicher Zeit enden mit gleicher Prüfsumme). Testdatei `tests/integration/simulationskern/simulationskern_kern_fork_strom_test.gd`. |
| S14-03d | **Pflicht, Teil D von `simulationskern/050`, Schnittlinie.** Phasen aus den Regeldaten, Fensterdaten im Ladeweg | godot-gdscript-specialist | 1 h | S14-03c (im Sprint, `kern.gd`) | AC-B5 (a) bis (e) wie in der Story-Datei: `Regeldaten` liefert die Phase je Ereignisart, `Kern.ereignisphasen_setzen` entfällt; `LadeStand` trägt die Fensterdaten; `t_z` des Fensters für verworfene Journal-Kommandos; Gültigkeit zum Kommandozeitpunkt; Journal-Kommando vor KI-Kommando derselben Sekunde. Danach `/story-done` für `050`. Rutscht der Teil: auslagern, Übertrag. |
| S14-04 | Prüfketten wirkungsfrei, Log und Journal mit Namen — `production/epics/wirtschaft/story-013-pruefketten-wirkungsfrei-und-log-mit-namen.md` | godot-gdscript-specialist | 1 h | wirtschaft 011, 012, simulationskern 018, 027, 030 (Complete) | Wie in der Story-Datei, **mit AC-B1** (Prüfsumme vor und nach `kommando_pruefen` für `kredit_aufnehmen` und `kredit_tilgen`; E bei `kauf_buchen` nur für den Spieler; kein E im Kontrollverlauf in Wirtschaft und Liniennetz; GDD-Tabelle über V5). Der Liniennetz-Teil wird nur getestet; braucht er Code in `src/systeme/liniennetz/`, geht er als AC-Bn an eine offene Liniennetz-Story zum Kontrollverlauf (Bahn N besitzt die Dateien). |
| S14-05 | Mit dem Kern — Wächter bei zwei Instanzen — `production/epics/spielstand/story-035-kern-waechter-zwei-instanzen.md` | godot-gdscript-specialist | 1 h | simulationskern/031, spielstand 004, 022, 030 (Complete); nach S14-03a (im Sprint, woanders-Semantik) | Wie in der Story-Datei (AC-44 mit zwei echten Kern-Instanzen auf `FS`); nur Testdatei, kein Produktivcode. Schaltet `spielstand/036` nach dem Geräteblock frei. |

### Should Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S14-06 | `abfahrt_erfolgt` und das Fenster `abstaende` — `production/epics/liniennetz/story-013-abfahrt-erfolgt-und-abstaende.md` | godot-gdscript-specialist | 1 h | liniennetz/012, simulationskern/002 (Complete) | Wie in der Story-Datei, mit AC-B1 (`LiniennetzAbschnitt` lehnt einen Zähler `abfahrt` außerhalb 0 bis 2^32 ab; berührt `liniennetz_abschnitt.gd`). Schaltet `liniennetz/014`, `019`, `023` frei. |
| S14-07 | Ereignis `nachfrage_wandel`: Wachstum und Tageszähler — `production/epics/fracht/story-011-ereignis-nachfrage-wandel.md` | godot-gdscript-specialist | 1 h | fracht 002, 009, 010, simulationskern 013, 016 (Complete) | Wie in der Story-Datei; schaltet `fracht/012` frei. |
| S14-08 | Datenmodell: Kai-Paar, Anfrage und Grundsätze — `production/epics/engpass/story-005-datenmodell-kai-paar-und-grundsaetze.md` | godot-gdscript-specialist | 1 h | engpass/003 (Complete) | Wie in der Story-Datei (`engpass_zustand.gd`, neu); schaltet `engpass/006`, `015` frei. |
| S14-09 | Statische Prüfung: ohne Zufall, Ereignisse und Fließkomma — `production/epics/engpass/story-024-statische-pruefung-determinismus.md` | godot-gdscript-specialist | 1 h | engpass/003, simulationskern/021 (Complete); nach S14-08 (im Sprint, Scan erfasst `engpass_zustand.gd`) | Wie in der Story-Datei; nur Testdatei. Der Scan bleibt in der Suite und prüft so auch S14-12 und S14-15. |

### Geräteblock (eine Aufgabe, Übertrag aus Sprint 10 bis 13, unverändert, nicht Teil der Kapazität)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S10-G | **Geräteblock iPhone. Der Nutzer bedient das iPhone.** (a) Golden-Run aufbauen und laufen lassen — `production/epics/simulationskern/story-043-golden-run.md`; (b) Gerätenachweis `production/epics/spielstand/story-028-tab-app-erkennung.md` (Brücke im Browser und als Home-Screen-App); (c) Handlauf AC 4 `production/epics/spielstand/story-029-web-testbau-adapter.md`; (d) Messlauf `production/epics/weltdaten/story-011-lader-startbudget-messung.md`; (e) Brückenlauf `journal_ersetzen` aus `idb_bruecke.js` (offen aus `spielstand/story-019`, kein AC) | godot-gdscript-specialist (Aufbau), Nutzer (Bedienung am Gerät) | 1,5 h (außerhalb der Kapazität) | simulationskern 012, 023 (Complete); V4 | Golden-Run headless, Chromium und Safari am iPhone mit gleichem Ergebnis; je Nachweis Beleg in der Story-Datei und Screenshot in `production/qa/evidence/`. Chromium-Läufe über das Playwright-Plugin. Danach `/story-done` für 043, `spielstand/028`, `029`, `weltdaten/011` |

### Nice to Have (über der Kapazität)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S14-10 | Wirkung von `takt_setzen` — `production/epics/liniennetz/story-014-takt-setzen-wirkung.md` | godot-gdscript-specialist | 1 h | liniennetz 008, 011 (Complete); S14-06 (im Sprint) | Wie in der Story-Datei (`wirkung/takt_setzen_wirkung.gd`) |
| S14-11 | `lage`: Fenster- und Frühurteil — `production/epics/liniennetz/story-019-lage-fensterurteil.md` | godot-gdscript-specialist | 1 h | liniennetz/002 (Complete); S14-06 (im Sprint) | Wie in der Story-Datei (`lage/lage_urteil.gd`) |
| S14-12 | Zustandsabschnitt `engpass` schreiben und lesen — `production/epics/engpass/story-006-zustandsabschnitt-schreiben-lesen.md` | godot-gdscript-specialist | 1 h | simulationskern/014 (Complete); S14-08 (im Sprint) | Wie in der Story-Datei (`engpass.gd`, `engpass_zustand.gd`) |
| S14-13 | Ereignis `fracht_entsteht` — `production/epics/fracht/story-012-ereignis-fracht-entsteht.md` | godot-gdscript-specialist | 1 h | fracht 006, 007, 008, 010, simulationskern/016 (Complete); S14-07 (im Sprint, `fracht.gd`) | Wie in der Story-Datei |
| S14-14 | **Nachrücker.** Konstante Kosten von Reservierung und `abfahrt_erfolgt` — `production/epics/liniennetz/story-023-konstante-kosten-der-aufrufe.md` | godot-gdscript-specialist | 1 h | liniennetz/011 (Complete); S14-06 (im Sprint) | Wie in der Story-Datei (Seam in `liniennetz_zustand.gd`) |
| S14-15 | **Nachrücker.** `grundsatz_setzen`: Prüfkette und Kommandoname — `production/epics/engpass/story-015-grundsatz-setzen-pruefkette.md` | godot-gdscript-specialist | 1 h | engpass/003, simulationskern/018 (Complete); S14-08 (im Sprint); nach S14-12 mergen (`engpass.gd`) | Wie in der Story-Datei |

### Bewusst nicht eingeplant

- **`engpass/story-011`** (`kais_setzen`: Teilprüfung, mit AC-B1 `besitzer`): **nicht erreichbar.** Kette: `engpass/011` → `engpass/007` → `engpass/004` (Testgerüst) → `schiffe/006` → `weltdaten/011` (Geräteblock, In Progress) sowie `weltdaten/023`, `024`, `025`, `026` (Blocked). AC-B1 bleibt in der Story-Datei; kein AC verschoben.
- **`simulationskern/story-025`** (Snapshot und `t_lauf`): wird mit S14-01 frei, aber AC-80 verlangt ebenfalls „Zusammenfassungen gleich (AC-31)“, also denselben Logbuch-Teil wie L4, und `t_lauf` als Rechengrenze wirkt in `Nachholen` (Bahn K). Kandidat für Sprint 15, wenn der Umschnitt aus V1 auch für AC-80 gilt (Entscheidung zusammen mit V1).
- **`spielstand/story-036`** (Web-Testbau mit Kern): hängt an `spielstand/029` (Geräteblock).
- **`wirtschaft/story-022`**: hängt zusätzlich an `wirtschaft/019`.
- **`liniennetz/028`, `weltdaten/023` bis `026`**: Blocked.

## Kanten

In dieser Planung wurde **keine Kante geändert.** Die Vorschläge aus Sprint 13 (V3 dort, hier V2) gelten unverändert:

| Story | Heute | Vorschlag | Grund |
|-------|-------|-----------|-------|
| `schiffe/story-005` | Epic `simulationskern` | die konkreten Simulationskern-Stories für Besitzer, `quelle` und Stammobjekt | Die Epic-Kante schließt mit `simulationskern/053 → schiffe/007` einen Zyklus. |
| `weltdaten/story-003` | Wertbaum-Kodierer „aus dem Epic simulationskern“ | die konkrete Story des Wertbaum-Kodierers | Gleicher Zyklus; der Vermerk ist veraltet. |

Aus Sprint 12 weiter offen: `wirtschaft/009`, `schiffe/008`, `schiffe/010`. Weiter unaufgelöst: `host/018 → Epic Karte`, `spielstand/031 → Epic identitaet`, `spielstand/037 → Epic Presentation`.

## Versteckte Zyklen (Schritt 4)

`story_graph.py` meldet weiter **einen Zyklus mit 11 Stories**, alle Complete; er sperrt keine offene Story. **Kein AC verschoben.** Lösung über V2.

Unter den eingeplanten Stories wurde kein versteckter Zyklus gefunden. Geprüft: S14-03 ↔ S14-02 (beide `kern.gd`, fachlich unabhängig; nur Dateireihenfolge), S14-05 ↔ S14-03a (035 testet die woanders-Semantik, die 03a schärft; 035 läuft deshalb danach, braucht aber keinen Code aus 03a), S14-04 ↔ Liniennetz (nur Test, kein Liniennetz-Code), S14-01 ↔ S14-03 (Doku-Umschnitt vor Code).

## Konflikte

### Versteckte Bedarfe an `src/kern/` (geprüft)

- `spielstand/047` nennt `kern.gd` und `kommando_log.gd` unter Files. Nach den Nachträgen kommen voraussichtlich `kern_abschnitt.gd` (Log-Grenzen im Abschnitt `kern`), `kommando.gd` (Marker) und der Ladeweg (`spielstand.gd: lade_stand_bauen`, `log_abschnitt_leser.gd`) dazu. Alle liegen in Bahn K.
- `simulationskern/050` nennt nur `kern.gd`. AC-B5 braucht zusätzlich `src/welt/regeldaten.gd`, `src/kern/lade_stand.gd`, `src/kern/laden.gd` und `src/kern/regel_wechsel.gd`, AC-B3 die Fixture `kern_regeln.json`. Nachtrag unter Files durch den Koordinator vor S14-03 empfohlen (wie bei 031 und 041 in Sprint 13).
- `simulationskern/025` braucht wahrscheinlich `nachholen.gd`; nicht eingeplant.
- `liniennetz/013` nennt `liniennetz_abschnitt.gd` nicht unter Files, AC-B1 braucht sie. Die Datei gehört in diesem Sprint S14-06.

### Datei-Hotspots in diesem Sprint

| Datei | Stories | Art | Regel |
|-------|---------|-----|-------|
| `src/kern/kern.gd` | S14-02, S14-03a, -b, -c, -d | **hart** | seriell in dieser Reihenfolge, nie parallel |
| `src/kern/laden.gd`, `lade_stand.gd`, `regel_wechsel.gd` | S14-02, S14-03d | weich | folgt Bahn K |
| `src/kern/kommando_log.gd`, `kommando.gd`, `kern_abschnitt.gd` | S14-02 | weich | nur Bahn K |
| `src/kern/generation.gd`, `uhr_pruefung.gd`, `gruendung_ablauf.gd` | S14-03a | weich | nur Bahn K |
| `src/kern/kontroll_planer.gd`, `nachweis_vorlauf.gd`, `rechen_planer.gd`, `zwischenstand_ablauf.gd`, `kontroll_verwaltung.gd`, `tests/fixtures/simulationskern/kern_regeln.json` | S14-03b | weich | nur Bahn K |
| `src/kern/kern_fork.gd`, `ereignisstrom.gd`, `ereignis_kosten_sonde.gd`, `zufall_zustand.gd` | S14-03c | weich | nur Bahn K |
| `src/welt/regeldaten.gd` | S14-03d | weich | nur Bahn K |
| `src/spielstand/spielstand.gd`, `log_abschnitt_leser.gd` | S14-02 | weich | nur Bahn K |
| `tests/integration/spielstand/spielstand_kern_waechter_test.gd` | S14-05 | weich | nur Bahn S |
| `src/systeme/wirtschaft/wirtschaft.gd`, `tests/integration/wirtschaft/` | S14-04 | weich | nur Bahn W |
| `src/systeme/liniennetz/liniennetz.gd`, `liniennetz_abschnitt.gd`, `abfahrt/` | S14-06 | weich | nur S14-06 |
| `src/systeme/liniennetz/wirkung/takt_setzen_wirkung.gd`, `lage/`, `liniennetz_zustand.gd` | S14-10, S14-11, S14-14 | Abhängigkeit | nach S14-06, untereinander parallel |
| `src/systeme/fracht/fracht.gd` | S14-07, S14-13 | Abhängigkeit | S14-07 → S14-13 |
| `src/systeme/engpass/engpass.gd` | S14-12, S14-15 | Abhängigkeit | S14-12 → S14-15 |
| `src/systeme/engpass/engpass_zustand.gd` | S14-08, S14-12 | Abhängigkeit | S14-08 → S14-12 |

Vor jedem Commit `git log -5 --oneline` und `git status` prüfen; bearbeitet eine andere Session dieselbe Datei, anhalten und melden.

## Carryover from Previous Sprint

| Story | Reason | New Estimate |
|-------|--------|--------------|
| `simulationskern/story-043` | Geräteblock S10-G nicht gelaufen (V4) | in S10-G |
| `spielstand/story-028`, `029`, `weltdaten/story-011` | Gerätenachweis offen | in S10-G |
| Brückenlauf `journal_ersetzen` | Teil von S10-G | in S10-G |
| `simulationskern/story-024` | Lücke L4 offen | 0,5 h als S14-01 (Umschnitt) |

Sprint 13 hat keinen Übertrag aus eigenen Stories. Die Übertragsstories und `simulationskern/024` behalten ihre bestehenden Einträge in `production/sprint-status.yaml`; der Sprint-14-Block legt sie nicht doppelt an.

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| **Bahn K hat fünf serielle Einheiten auf `kern.gd`** (S14-02, S14-03a bis -d); Sprint 13 hatte höchstens drei. Jede Verzögerung schiebt alle folgenden Teile. | hoch | hoch | Feste Reihenfolge; die übrigen Bahnen laufen parallel ohne `src/kern/`. S14-03d ist Schnittlinie und geht bei Verzug als eigene Story nach Sprint 15. |
| V1 fällt aus oder kommt spät: `024` bleibt In Progress, `050` formal gesperrt. | mittel | hoch | Entscheidung vor Sprintstart; fällt sie aus, endet Bahn K nach S14-02, und die frei werdenden 4 h gehen an die Nice-to-Have-Stories. |
| `050` ist trotz Schnitt größer als 4 h (AC-B2 und AC-B5 sind breit, AC-B5 hat fünf Unterpunkte). | mittel | mittel | Teil D zuletzt; Teile A bis C sind für sich lauffähig und testbar. |
| `047` braucht mehr als 1,5 h (acht ACs, Ladeweg, Marker in allen Lesern). | mittel | mittel | Die ADR-Nachträge legen die Lösungen fest; keine neue Entscheidung nötig. |
| **101 von 149 offenen Stories hängen transitiv an Blocked-Stories** (`weltdaten/023` bis `026`, `liniennetz/028`; inklusive Epic-Kanten), 13 weitere nur am Geräteblock. Die freie Front ist schmal: Heute sind 8 Stories ohne Geräteblock und Blocked sofort frei, und nur 43 offene Stories hängen nicht an einem Blocker. | sicher | hoch | Entblockung der Weltdaten (Host, Kern-Laden, GDD Karte) priorisieren; Kantenverengungen prüfen, die Epic-Kanten überzeichnen den Bedarf. Ohne das kann Sprint 15 oder 16 nicht mehr auf 14 Stories aufgefüllt werden. |
| `engpass/011` und die ganze Engpass-Wirkungskette (`007`, `008`, `012` …) hängen über `engpass/004` und `schiffe/006` an Weltdaten-Blockern. | sicher | mittel | Wie oben; Prüfen, ob `schiffe/006` wirklich alle Weltdaten-Stories braucht (Kantenverengung, technical-director). |
| `wirtschaft/013` AC-B1 braucht Code im Liniennetz. | niedrig | niedrig | Dann AC-Bn an eine Liniennetz-Story, Bahn N bleibt unberührt. |
| Zyklus mit 11 Stories. | sicher | niedrig | V2; sperrt nichts. |
| Geräteblock fällt zum achten Mal aus. | hoch | mittel | Termin mit dem Nutzer vor Sprintstart (V4). |
| Kein Milestone, kein Risk Register, kein QA-Plan seit Sprint 1; Personenzeit offen. | hoch | mittel | Wie in Sprint 13. |

## Dependencies on External Factors

- Entscheidung zu L4 und Umschnitt von `024` (V1).
- iPhone-Termin mit dem Nutzer (S10-G, V4).
- GDD-Nachzug Wirtschaft-Kommandotabelle (V5).

## Ausblick

Nach Sprint 14 sind bei voller Lieferung der 15 Story-Dateien noch **134 Stories offen** (149 heute). Liefert auch der Geräteblock, sind es 130. Bei 14 bis 15 Stories je Sprint wären das rechnerisch **9 bis 10 weitere Sprints**. Diese Zahl gilt nur, wenn die Weltdaten-Blocker fallen. Heute sind 43 offene Stories ohne Blocked-Abhängigkeit erreichbar, davon 26 ohne Geräteblock (alle 15 Sprint-14-Stories gehören dazu). Ohne Entblockung bleiben nach Sprint 14 also nur 11 Stories ohne Gerät und 17 weitere mit dem Geräteblock erreichbar, zusammen höchstens zwei Sprints Arbeit; danach steht das Team (Zählung mit `story_graph.py`, transitiv, inklusive Epic-Kanten).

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
- [ ] `simulationskern/024` Complete über den Umschnitt (V1, S14-01)
- [ ] S14-02 und S14-03a bis -d nacheinander auf `kern.gd` gemergt; `simulationskern/050` Complete oder Teil D als eigene Story ausgelagert
- [ ] Log-Grenzen im Abschnitt `kern`, Platzhalter mit eigenem Marker (S14-02, ADR-Nachträge vom 2026-12-14)
- [ ] S10-G: Belege und Screenshots in `production/qa/evidence/`, Chromium über das Playwright-Plugin
- [ ] `story_graph.py` zeigt 0 Zyklen (nach V2)
