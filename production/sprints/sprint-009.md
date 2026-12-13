# Sprint 9 — 2027-04-05 to 2027-04-18

> **PR-SPRINT:** übersprungen — Lean mode (`review_mode: lean` aus `modes.rigor: standard`). Es wurde kein Producer-Gate gestartet.
> **Milestone:** Es ist kein Milestone definiert (`production/milestones/` fehlt weiter). Der Sprint ist allein gegen den Story-Backlog unter `production/epics/` geplant. Sprint 4 bis 8 hatten empfohlen, ein Milestone anzulegen; das ist nicht geschehen (siehe Risiken).
> **Risk Register:** Es gibt kein Risk Register (`production/risk-register/` fehlt weiter). Die Risiken unten sind aus dem Inhalt dieses Sprints, aus Sprint 1 bis 8, aus den Completion Notes und Reviews der In-Progress-Stories und aus dem Lauf des Prüfskripts `tools/produktion/story_graph.py` abgeleitet.
> **QA Plan:** Für Sprint 9 gibt es keinen QA-Plan (vorhanden ist nur `production/qa/qa-plan-sprint-001-2026-12-12.md`). `/qa-plan sprint` läuft vor Beginn der Umsetzung.
> **Planungsmodus:** Eigenständige Planung wie in Sprint 5 bis 8. Vorlage ist `production/sprints/sprint-008.md`; Aufbau, Kapazität, Risiken und Definition of Done sind von dort übernommen.
> **Auswahl:** Grundlage ist der Lauf `python3 -I tools/produktion/story_graph.py . --frei` am 2026-12-13 nach Commit `f1582916`. Das Skript meldet 292 Stories, 24 Epic-Kanten, 0 Zyklen und 17 freie Stories. Davon stehen 3 auf Blocked (`weltdaten/story-023`, `024`, `026`), 8 auf In Progress und **6 auf Ready**: `liniennetz/story-002`, `schiffe/story-002`, `simulationskern/story-033`, `simulationskern/story-043`, `spielstand/story-019` und `wirtschaft/story-001`. Fünf der sechs Ready-Stories sind eingeplant; `simulationskern/story-043` ist bewusst ausgelassen (siehe „Bewusst nicht eingeplant“).
> **Abhängigkeiten innerhalb des Sprints:** Anders als in Sprint 8 reichen die freien Ready-Stories nicht für 8 Stories. Deshalb sind fünf Stories aufgenommen, deren **einzige** offene Abhängigkeit eine Story dieses Sprints ist (`simulationskern/story-036`, `034`, `wirtschaft/story-007`, `003`, `schiffe/story-004`). Alle übrigen Abhängigkeiten dieser fünf sind Complete (geprüft am Abschnitt `Dependencies` der Story-Dateien). Jede solche Reihenfolge steht in der Spalte Dependencies als „im Sprint“.
> **Priorisierung:** Vorrang haben nach Auftrag (1) Stories, die In-Progress-Stories freimachen, (2) Stories zur Kern-Zusammenführung in `src/kern/kern.gd`, (3) Stories aus Schiffe, Liniennetz, Fracht und Wirtschaft. Für (2) gibt es keine Story im Backlog; sie ist unten als Lücke vorgeschlagen und nicht angelegt.
> **Gerätepflicht:** Keine neue Story dieses Sprints braucht ein Gerät. Die drei Übertragsstories aus Sprint 7 warten weiter nur auf den Gerätenachweis am iPhone (V2).

## Sprint Goal

Sprint 9 baut den Kontrollverlauf nach Regel 17 mit Zwischenständen und schließt damit die Klasse-B-Prüfung beim gescheiterten Laden (`simulationskern/story-032`) ab. Daneben beginnen die Core-Ketten von Wirtschaft (Regeldaten, Testgerüst, Erlösformeln), Liniennetz (Taktstufen) und Schiffe (Zeitformeln, Flottengrenze), und im Spielstand kommt der Ablauf des Ersetzens dazu. Für die vier In-Progress-Stories des Kerns, die kein vorhandener Story-Schnitt freimachen kann, schlägt der Plan vier Lücken-Stories vor.

## Vorbedingungen vor dem Sprintstart

| ID | Vorbedingung | Warum | Wer entscheidet |
|----|--------------|-------|-----------------|
| V1 | Ist-Personenzeit von Sprint 1 bis 8 in `production/hours.md` buchen (Umsetzung, `/code-review`, `/story-done`) und gegen die Schwelle 0,4 h je Story halten. Liegt sie darüber, fällt vor dem Sprintstart eine Entscheidung über den Umfang (`/estimate`), und dieser Plan wird mit `/sprint-plan update` angepasst. | Weiter offen aus Sprint 2 bis 8. Die Stunden kann nur der Nutzer angeben. | Nutzer |
| V2 | Das iPhone ist für die Handläufe von Ü-1, Ü-2 und Ü-3 verfügbar. | Alle drei Übertragsstories aus Sprint 7 bleiben In Progress, bis der Lauf am Gerät im Beleg steht. | Nutzer |
| V3 | Entscheidung über die vier Lücken-Stories L1 bis L4 (anlegen mit `/create-stories`, umschneiden oder verwerfen). | Ohne L1 können `simulationskern/story-030`, `037`, `038` und `028` nie Complete werden (versteckter Zyklus, siehe Konflikte). Ohne L3 bleibt `simulationskern/story-046` offen, ohne L4 `simulationskern/story-024`. | Nutzer, fachlich technical-director |
| V4 | Entscheidung, ob vor oder während des Sprints die Feature-Epics angelegt werden (`/create-epics layer: feature`, danach `/create-stories`). | Weiter offen aus Sprint 8 (dort V3). Der Backlog liefert erneut nur 6 freie Ready-Stories. | Nutzer |

V1, V3 und V4 blockieren den Sprintstart nicht. V2 blockiert nur den Abschluss der Übertragsstories. Wird L1 vor dem Sprintstart angelegt, kann sie über `/sprint-plan update` in diesen Sprint rücken (siehe Kapazität).

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| Logik- und Integrationsstories S9-01 bis S9-11 | None: Tests unter `tests/unit/` und `tests/integration/`, nichts zu zeigen außer Testläufen |
| Testsysteme und KI-Stub, Kommando-Log, Fork (für S9-01) | exists (aus `simulationskern/story-011`, `018`, `026`) |
| Besitzer, `quelle` und Eingriffs-ID (für S9-11) | exists (aus `simulationskern/story-015`) |
| Fehlerwege in `src/kern/laden.gd` (für S9-03) | exists (aus `simulationskern/story-032`, headless umgesetzt) |
| `rund_div` aus der Festkomma-Arithmetik (für S9-05, S9-06, S9-09, S9-10) | exists (aus `simulationskern/story-002`) |
| Regeldaten-Schema und das Muster der Regeldatenprüfung (für S9-04) | exists (aus `weltdaten/story-006`, `liniennetz/story-001`) |
| Datenmodell Konto und Hauptbuch, Fakes, Testsysteme (für S9-07) | exists (aus `wirtschaft/story-006`, `simulationskern/story-009`, `011`) |
| Regeldaten Schiffe (für S9-06) | exists (aus `schiffe/story-001`) |
| Import-Vergleich, Platzschreiben, Journal mit Kürzen (für S9-08) | exists (aus `spielstand/story-018`, `012`, `013`) |
| Playwright-Plugin `playwright@claude-plugins-official` für die Browserläufe der Übertragsstories | exists (in Sprint 3 bis 8 benutzt) |
| iPhone für die Handläufe von Ü-1 bis Ü-3 | V2 |

## Capacity

Die Kapazität ist wie in Sprint 1 bis 8 in **Personenstunden** gerechnet, nicht in Tagen (`production/estimates/mvp-estimate-2026-11-21.md`: 1 h je Story, Spanne 0,5 h bis 2 h). Die Spalte „Est. Days“ führt Stunden. Weil die Ist-Zeit von Sprint 1 bis 8 nicht gebucht ist (V1), bleibt der Satz unkalibriert bei 1 h je Story. Alle zehn neuen Story-Dateien tragen die Größe S („bis 4 h“). Für den Abschluss von `simulationskern/story-032` ist 0,5 h angesetzt, weil nur AC-48 offen ist; für den Übertrag aus Sprint 7 je 0,5 h für den restlichen Gerätenachweis.

- Total days: 2 Wochen zu je 8 h = **16 h**
- Buffer (20%): **3,2 h** für ungeplante Arbeit und Fehlerbehebung
- Available: **12,8 h**
- Geplant (Must Have + Should Have): **8,5 h** erwartet
  - Must Have: 3 × 1 h + 0,5 h = 3,5 h (mit S9-12, nachgetragen 2026-12-13)
  - Should Have: 5 × 1 h = 5,0 h
- Nice to Have: 2,0 h (2 × 1 h; S9-11 herausgenommen)
- Übertrag aus Sprint 7 (Gerätenachweis): 3 × 0,5 h = 1,5 h
- In-Progress-Stories ohne erreichbaren Abschluss (`simulationskern/story-024`, `028`, `030`, `046`): 0 h, nur geführt
- Summe aller Posten: 12,0 h. Bis zur verfügbaren Kapazität sind **0,8 h frei**.
- Neue Stories: 10, im Band von `story_granularity: balanced` (6 bis 10); dazu ein Abschluss (`simulationskern/story-032`)
- Carryover: 3 Stories mit Gerätenachweis aus Sprint 7, 4 In-Progress-Stories des Kerns ohne einplanbaren Abschluss

**Nachtrag 2026-12-13:** L1 ist als `simulationskern/story-048` angelegt und als S9-12 Must Have eingeplant. Auf Anweisung fällt dafür S9-11 (`simulationskern/story-034`) heraus und geht in den Übertrag; die Summe aller Posten bleibt bei 12,0 h. `simulationskern/story-033` (S9-01) ist seit Commit a63b00bb Complete; damit sind `036` und `034` frei. L1 hat Vorrang vor allen Nice-to-Have-Stories, weil sie drei In-Progress-Stories freimacht.

Die Stunden laufen im Topf Bau und zählen gegen die 40 h von Prüfpunkt A (`production/hours.md`).

## Tasks

Die Reihenfolge der IDs ist die empfohlene Bearbeitungsreihenfolge. Fünf neue Stories und der Abschluss S9-03 hängen von einer anderen Story dieses Sprints ab (Spalte Dependencies, „im Sprint“). Gruppen mit gemeinsamen Dateien laufen jeweils nacheinander (siehe Konflikte):

- Kontrollverlauf: S9-01, danach S9-02 und S9-11, danach S9-03.
- Wirtschaft: S9-04, danach S9-07 und S9-10 (getrennte Dateien, parallel möglich).
- Schiffe: S9-06, danach S9-09 (gleiche Datei `src/systeme/schiffe/schiffe_formeln.gd`).
- Unabhängig: S9-05 (Liniennetz) und S9-08 (Spielstand) können parallel zu allen anderen laufen.

### Must Have (Critical Path)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S9-01 | **Kritischer Pfad (Kern).** Kontrollverlauf nach Regel 17 — `production/epics/simulationskern/story-033-kontrollverlauf-regel-17.md` | godot-gdscript-specialist | 1 h | simulationskern 011, 018, 026 (Complete) | Wie in der Story-Datei: AC-35 (Kontrollverlauf vom Zwischenstand bis zum Fensterende nach Regel 17, KI-Kommandos weichen vom Log ab, das ohne Eingriff ungültige Kommando wird verworfen) und AC-36 (KI-Kommandos vor dem geloggten Spielerkommando in derselben Sekunde). Neue Datei `src/kern/kontrollverlauf.gd`, Testsystem `tests/support/testsysteme/test_nachweis.gd`. Test: `tests/integration/simulationskern/simulationskern_kontrollverlauf_test.gd` |
| S9-02 | **Kritischer Pfad (Kern).** Zwischenstände, Verdrängung und begrenzte Versuche — `production/epics/simulationskern/story-036-zwischenstaende-und-versuche.md` | godot-gdscript-specialist | 1 h | S9-01 (im Sprint) | Wie in der Story-Datei: AC-37 (fehlender Zwischenstand oder Abbruch in jedem von `kontroll_versuche_max` Versuchen ergibt „nicht ermittelt“, der Eingriff wirkt normal, kein weiterer Versuch) und AC-38 (nie mehr als `zwischenstand_max` Zwischenstände, der älteste Auftrag wird „nicht ermittelt“). Grenzwerte aus Klasse B, nicht im Code. Neue Datei `src/kern/kontroll_verwaltung.gd`. Test: `tests/integration/simulationskern/simulationskern_zwischenstaende_versuche_test.gd` |
| S9-12 | **Kritischer Pfad (Kern), nachgetragen 2026-12-13.** Sicherungs-Seam in `Nachholen` (Lücke L1) — `production/epics/simulationskern/story-048-sicherungs-seam-in-nachholen.md` | godot-gdscript-specialist | 1 h | simulationskern 023 (Complete) | Wie in der Story-Datei: Haken feuert am Ereignisrand genau ab `nachhol_sicherung_s` · 1000 sichtbarer ms (Klasse B), nie bei offenem Journal-Eintrag, Vergleich beginnt nach jeder Sicherung neu, Prüfsumme mit und ohne Haken gleich, geschriebener Platz trägt `journal_basis` der offenen Einträge. Danach schließt `simulationskern/story-030` AC-43 und AC-71 selbst. Test: `tests/integration/simulationskern/simulationskern_nachholen_sicherung_test.gd` |
| S9-03 | **Abschluss (In Progress).** Laden scheitert ganz und Klasse-B-Änderung, Rest AC-48 — `production/epics/simulationskern/story-032-laden-scheitert-ganz.md` | godot-gdscript-specialist | 0,5 h | S9-02 (im Sprint) | Nur der offene Teil von AC-48: Bei geänderter Klasse-B-Datei bleiben neben Prüfsumme und Regeldaten-Version auch die Zwischenstände aus S9-02 gleich, mit Gegenprobe. Danach `/code-review` und `/story-done`. Der Befund „keine Verdrahtung in `Kern`“ aus dem Review bleibt ADVISORY und geht an L2a. Test: `tests/integration/simulationskern/simulationskern_laden_scheitert_test.gd` (erweitert) |

### Should Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S9-04 | Regeldaten Wirtschaft laden und prüfen — `production/epics/wirtschaft/story-001-regeldaten-wirtschaft-pruefen.md` | godot-gdscript-specialist | 1 h | weltdaten 006, liniennetz 001 (Complete) | Wie in der Story-Datei: `WA0` besteht; je ein Wert knapp außerhalb seines Bereichs scheitert mit dem Feldnamen; die Summe `erloes_grund + erloes_je_sm · 1000` ≤ 10^9 scheitert mit beiden Namen; `skala_geld` ≠ 100 scheitert. Neue Datei `src/systeme/wirtschaft/wirtschaft_regeldaten.gd`. Test: `tests/unit/wirtschaft/wirtschaft_regeldaten_test.gd` |
| S9-05 | Taktstufen und Planungsformeln — `production/epics/liniennetz/story-002-taktstufen-und-planungsformeln.md` | godot-gdscript-specialist | 1 h | liniennetz 001, simulationskern 002 (Complete) | Wie in der Story-Datei: AC-7 (Index 0 bis 3 ergibt `takt_s` 86400, 43200, 28800, 21600; gespeichert wird nur der Index), AC-30 (`abfahrten_je_tag` 1 bis 4), AC-33 (Netzformel 576 und `anteil_pm` 66); ein Index außerhalb des Bereichs liefert einen Fehler, nie einen Standardwert. Neue Datei `src/systeme/liniennetz/taktstufen.gd`. Test: `tests/unit/liniennetz/liniennetz_taktstufen_test.gd` |
| S9-06 | Zeitformeln `reise_s`, `liegezeit_s` und `halt_s` — `production/epics/schiffe/story-002-zeitformeln-reise-liegezeit-halt.md` | godot-gdscript-specialist | 1 h | schiffe 001, simulationskern 002 (Complete) | Wie in der Story-Datei: AC-1 bis AC-3 mit den Tabellenwerten der Story, Rundung über `rund_div`. Neue Datei `src/systeme/schiffe/schiffe_formeln.gd`. Test: `tests/unit/schiffe/schiffe_formeln_zeit_test.gd` |
| S9-07 | Doubles, Fixtures und Test-Seams für Wirtschaft — `production/epics/wirtschaft/story-007-doubles-fixtures-und-seams.md` | godot-gdscript-specialist | 1 h | S9-04 (im Sprint); wirtschaft 006, simulationskern 009, 011 (Complete) | Wie in der Story-Datei: Fixtures `WA0`, `WA-R` und `W1`, Doubles für SR-Lesesicht, FA und IN, Seams nur im `testbau`. Nur neue Dateien unter `tests/fixtures/wirtschaft/` und `tests/support/wirtschaft/`. Test: `tests/unit/wirtschaft/wirtschaft_testgeruest_test.gd` |
| S9-09 | Ereignislast und Flottengrenze `flotte_grenze` — `production/epics/schiffe/story-004-flottengrenze-formeln.md` | godot-gdscript-specialist | 1 h | S9-06 (im Sprint) | Wie in der Story-Datei: AC-4 (`e_schiff_max` mit Ganzzahldivision über die Tabellenwerte) und AC-5 (`flotte_grenze` für die Tabellenfälle mit `besitzer_anz` 2). Erweitert `src/systeme/schiffe/schiffe_formeln.gd` aus S9-06. Test: `tests/unit/schiffe/schiffe_flottengrenze_test.gd` |

### Nice to Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S9-08 | Ersetzen — Ablauf mit neuer Generation — `production/epics/spielstand/story-019-ersetzen-ablauf.md` | godot-gdscript-specialist | 1 h | spielstand 012, 013, 018 (Complete) | Wie in der Story-Datei: AC-31 (Reihenfolge im Protokoll: Generation, Platz A mit Nummer 9, Platz B mit Nummer 10, eine Journal-Transaktion; beide Plätze tragen die Sicherungszeit des Blocks). Neue Datei `src/spielstand/ersetzen.gd`. Test: `tests/integration/spielstand/spielstand_ersetzen_ablauf_test.gd` |
| S9-10 | Formeln Erlös je TEU, nächster Stichtag und Periodennummer — `production/epics/wirtschaft/story-003-formeln-erloes-stichtagsindex-periodennummer.md` | godot-gdscript-specialist | 1 h | S9-04 (im Sprint); simulationskern 002 (Complete) | Wie in der Story-Datei: AC-1 bis AC-3 mit den Tabellenwerten der Story, darunter `naechster_stichtag(2^40)` = 1 099 511 647 200. Neue Datei `src/systeme/wirtschaft/wirtschaft_formeln.gd`. Test: `tests/unit/wirtschaft/wirtschaft_formeln_erloes_test.gd` |
| ~~S9-11~~ | **Am 2026-12-13 für S9-12 herausgenommen, Übertrag nach Sprint 10.** Stabile Kennungen im Kontrollverlauf — `production/epics/simulationskern/story-034-kennungen-im-kontrollverlauf.md` | — | 0 h | S9-01 (Complete seit a63b00bb); simulationskern 015 (Complete) | Wie in der Story-Datei: AC-55 (KI-Entität hat im Kontrollverlauf ohne Spielerkommando dieselbe `quelle` und Ziehung) und AC-65 (Bewegungsobjekte eines anderen Stammobjekts behalten Kennungen und Ziehungen). Ändert `src/kern/kennungen.gd` nur, wenn der Test eine Lücke zeigt. Test: `tests/integration/simulationskern/simulationskern_kennungen_kontrollverlauf_test.gd` |

### Warum diese Reihenfolge

- **S9-01** ist die einzige freie Story, die auf eine In-Progress-Story zuläuft: Sie schaltet `simulationskern/story-034`, `035`, `036`, `037` und `039` frei. Über `036` (S9-02) schließt sie `simulationskern/story-032`. `037` braucht zusätzlich `030` und bleibt deshalb gesperrt (siehe Konflikte).
- **S9-02** liefert die Zwischenstände, die das Review von `simulationskern/story-032` als einzigen Grund für „NOT ASSESSED“ nennt (AC-48). Sie macht außerdem `041` und `045` einen Schritt freier.
- **S9-03** schließt `simulationskern/story-032`. Danach ist im Kern-Epic eine In-Progress-Story weniger offen, und `liniennetz/story-004` verliert eine ihrer Abhängigkeiten (siehe Risiken: Epic-Kanten).
- **S9-04** ist das erste Glied der Wirtschaftskette 001 → 007 → 008. `wirtschaft/story-008` (Modulhülle) bindet Wirtschaft an `Kern.fehler_melden`; das ist ein Teil des Weges zu `simulationskern/story-046`, aber nicht der ganze (siehe L3). S9-04 schaltet zusätzlich `wirtschaft/story-003` und `005` frei.
- **S9-05** schaltet die Prüfketten `liniennetz/story-006`, `008` und `011` einen Schritt frei; alle drei brauchen zusätzlich `liniennetz/story-005`.
- **S9-06** schaltet `schiffe/story-004` sofort frei und `003`, `014`, `015` einen Schritt.
- **S9-07** schaltet `wirtschaft/story-008` sofort frei (alle übrigen Abhängigkeiten sind Complete).
- **S9-09** setzt S9-06 in derselben Datei fort und liefert `flotte_grenze`, die der Engpass- und Ereignisbudget-Pfad braucht.
- **S9-08**, **S9-10** und **S9-11** liegen außerhalb der drei Vorrangstufen oder am Ende einer Kette. Sie sind Nice to Have und fallen als Erste weg, wenn L1 eingeplant wird.

Bewusst nicht eingeplant:

- **`simulationskern/story-043` (Golden-Run, frei, Ready):** braucht den Web-Build, das Preset `testbau` und einen Safari-Lauf am iPhone, ist also gerätepflichtig. Sie macht nur `044` frei, und `044` hängt zusätzlich an `040` und damit am Zyklus um `030` (siehe Konflikte). Sie hilft keiner In-Progress-Story. Kandidat für Sprint 10, gebündelt mit einem Geräteblock.
- **`simulationskern/story-035`, `039`:** werden mit S9-01 frei, sind aber nicht aufgenommen, um die Kontrollverlauf-Gruppe auf drei aufeinanderfolgende Merges zu begrenzen. Nachrücker.
- **`schiffe/story-003`:** hängt zusätzlich am ganzen Epic `weltdaten`, das Blocked-Stories hat. Nicht frei, auch nach S9-06.
- **`spielstand/story-020`:** wird mit S9-08 frei, ändert aber dieselbe Datei `src/spielstand/ersetzen.gd`. Nachrücker.
- **Blocked:** `weltdaten/story-023`, `024` und `026` (unverändert aus Sprint 8; für `024` gilt: Nachholen und Kern-Laden sind headless gebaut, aber nicht in `kern.gd` verdrahtet, siehe L2).
- **Abhängigkeiten auf nicht vorhandene Epics** (vom Prüfskript gemeldet): `host/story-018` → „Epic Karte“, `spielstand/story-031` → „Epic identitaet“, `spielstand/story-037` → „Epic Presentation“.

### Nachrücker-Kandidaten

Werden durch Stories dieses Sprints sofort frei und kommen über `/sprint-plan update` in Frage, sobald ihre Vorgängerin gemergt ist:

| Nach | Wird frei |
|------|-----------|
| S9-01 | `simulationskern/story-035`, `039` |
| S9-04 | `wirtschaft/story-005` (braucht auch S9-10) |
| S9-07 | `wirtschaft/story-008` |
| S9-08 | `spielstand/story-020` |

## Offene In-Progress-Stories des Kerns

Fünf Stories des Simulationskerns sind headless umgesetzt und reviewt, stehen aber auf In Progress, weil ein Teil eines ACs von einem Baustein abhängt, den es noch nicht gibt. Nur eine davon (`032`) lässt sich mit vorhandenen Stories schließen. Die Zuordnung ist an den Abschnitten Completion Notes und Review der Story-Dateien geprüft:

| Story | Was fehlt (laut Review) | Macht frei | In Sprint 9 |
|-------|-------------------------|------------|-------------|
| `simulationskern/story-032` Laden scheitert ganz | AC-48: Zwischenstände | `simulationskern/story-036` (S9-02), davor `033` (S9-01) | **ja**, S9-03 |
| `simulationskern/story-024` Ereignisstrom | AC-31, Teil „Logbuch-Zusammenfassungen gleich“; der Kern hat keine Zusammenfassungen | keine Story im Backlog; `grep` findet „Logbuch“ nur im GDD „Zeitraffer, Rückkehr, Logbuch“ (Feature-Schicht, noch kein Epic) | nein, Lücke L4 |
| `simulationskern/story-030` Wiedergabe aus Platz und Journal | AC-43: Sicherungs-Seam in `Nachholen`; AC-71: geschriebener Platz und Neuladen als Generation 6 | laut Review „Story 038/044“, aber beide hängen selbst an `030` (Zyklus) | nein, Lücke L1 |
| `simulationskern/story-028` Journal-Frist | AC-77 Fall 2: Fenster schließen und gleicher Hauptwert | `simulationskern/story-037`, `038`; beide hängen an `030` | nein, über L1 |
| `simulationskern/story-046` `fehler_melden` | AC-7: Liste `BEKANNT` im Scan leer, d. h. `src/systeme/fracht/fracht_zustand.gd` und `src/systeme/wirtschaft/geld_rechnung.gd` melden über `Kern.fehler_melden` | keine Story nennt diese Dateien: `fracht/story-002` und `wirtschaft/story-008` legen nur neue Modulhüllen an (`fracht.gd`, `wirtschaft.gd`) | nein, Lücke L3 |

Diese vier Stories bleiben auf In Progress und sind in `production/sprint-status.yaml` als Übertrag mit Blocker-Text eingetragen, damit `/story-done` sie findet. Es ist keine Zeit für sie angesetzt.

## Konflikte

### Versteckter Zyklus um `simulationskern/story-030`

Das Review von `030` macht den Abschluss von einem Sicherungs-Seam in `Nachholen` abhängig und nennt dafür „Story 038/044“. Laut `Depends on:` gilt aber: `037` hängt an `030` und `033`, `038` an `030` und `037`, `044` an `040` und `043`, `040` an `038`. Damit kann `030` nie Complete werden, und mit ihr bleiben `037`, `038`, `040`, `041`, `044`, `045` und `028` gesperrt. Das Prüfskript meldet 0 Zyklen, weil die Rückkante nur im Review-Text steht, nicht im Abschnitt Dependencies. **Auflösung:** Lücken-Story L1, die nur von `023` abhängt. Bis dahin sind `037` und `038` nicht einplanbar.

### Datei-Hotspots in diesem Sprint

| Datei | Stories | Art | Regel |
|-------|---------|-----|-------|
| `src/kern/kontrollverlauf.gd` | S9-01 legt an; S9-02 (`kontroll_verwaltung.gd`) und S9-11 (nur Test, `kennungen.gd` nur bei einer Lücke) bauen darauf auf | Abhängigkeit; laut Abschnitt Files kein Dateikonflikt, eine Änderung an `kontrollverlauf.gd` durch S9-02 ist aber wahrscheinlich | S9-01 zuerst mergen; S9-02 vor S9-11 |
| `src/kern/laden.gd` | S9-03 | weich | erst nach S9-02; Commit `51efb0da` hat die Datei zuletzt geändert |
| `src/systeme/schiffe/schiffe_formeln.gd` | S9-06 legt an, S9-09 erweitert | hart (gleiche Datei) | S9-06 vor S9-09 mergen, nicht parallel |
| `src/systeme/wirtschaft/` | S9-04 (`wirtschaft_regeldaten.gd`), S9-10 (`wirtschaft_formeln.gd`), S9-07 (nur `tests/`) | keine Überschneidung | S9-07 und S9-10 nach S9-04, untereinander parallel möglich |
| `src/kern/nachholen.gd` | S9-12 (Seam, additiv) | weich | unabhängig von der Kontrollverlauf-Gruppe; danach erweitert `simulationskern/story-030` nur ihren Test |
| `src/kern/kern.gd` | keine Story dieses Sprints | — | Bleibt frei für L2. Wird L2a in den Sprint geholt, kollidiert sie mit S9-03 auf `src/kern/laden.gd` und läuft danach |

Keine zwei Stories dieses Sprints sollen gleichzeitig auf derselben Datei arbeiten. Vor jedem Commit `git log -5 --oneline` und `git status` prüfen; bearbeitet eine andere Session dieselbe Datei, anhalten und melden.

## Vorgeschlagene Lücken-Stories

**Nachtrag 2026-12-13:** L1, L2a bis L2c und L3 sind angelegt: L1 = `production/epics/simulationskern/story-048-sicherungs-seam-in-nachholen.md`, L2a = `story-049-kern-zusammenfuehrung-laden.md`, L2b = `story-050-kern-zusammenfuehrung-fork-strom-sonde.md`, L2c = `story-051-kern-zusammenfuehrung-gruendung-journal.md` (alle unter `production/epics/simulationskern/`), L3 = `production/epics/fracht/story-030-fehler-ueber-kern-melden.md` und `production/epics/wirtschaft/story-028-geldrechnung-meldet-ueber-kern.md`. `simulationskern/story-030` hängt jetzt formal an 048; der versteckte Zyklus ist aufgelöst (`story_graph.py`: 0 Zyklen). L4 bleibt offen.

Ursprünglicher Text: Diese Stories gibt es im Backlog nicht. Sie sind nicht angelegt; die Entscheidung liegt beim Nutzer (V3), das Anlegen bei `/create-stories`.

| ID | Vorschlag | Epic | Hängt ab von | Macht frei | Begründung |
|----|-----------|------|--------------|-----------|------------|
| L1 | **Sicherungs-Seam in `Nachholen`:** `Nachholen` bietet einen Haken am Ereignisrand nach `nachhol_sicherung_s` (Klasse B, nicht hartcodiert), an dem ein Aufrufer sichern kann. Der Test von `030` ruft diesen Haken statt der eigenen Schleife mit Fake-Wanduhr. | simulationskern | `023` (Complete) | `030` AC-43, danach `031`, `037`, `038`, `045`, `spielstand/story-030`; über `037`/`038` auch `028` | Bricht den Zyklus. Ohne L1 bleiben acht Kern-Stories und die Kern-Übernahme im Spielstand gesperrt. |
| L2 | **Kern-Zusammenführung in `src/kern/kern.gd`.** Wegen des Hotspots in drei Stories geteilt: **L2a** Laden, Journal-Wiedergabe und Nachholen in der Ladereihenfolge (Schritte 7 bis 11; Wechsel Laden → Nachholen → Live; `Laden` hält einen Bezug zum Kern, sodass „Kern bleibt in Laden“ echt belegt ist). **L2b** Fork, Ereignisstrom und Kostensonde (Strom anlegen, `bemessen` mit Abwesenheit und `ereignisse_pro_tag`, `abonnieren` über den Port; `ereignis_kosten_sonde.gd` im `messbau`). **L2c** Gründung und Journalweg (`gruendung_ablauf.gd` im Kern-Aufbau, `JournalWeg` und `JournalFrist` vom Kern selbst verdrahtet, `journal_frist_ms` per `Ganzzahl.lesen` aus Klasse B). | simulationskern | L2a: `029`, `030`, `032`; L2b: `024`, `026`, `047`; L2c: `028`, `042` | `weltdaten/story-024` (Blocker „Kern-Laden“), echte Belege für die ADVISORY-Befunde in `024`, `028`, `030`, `032` | Die Completion Notes von `024` („Anbindung an `kern.gd` gehört nach 029“), `030` („Verdrahtung Schritt 11“), `032` („keine Verdrahtung in `Kern`“) und `028` („kein `Kern`-Aufbau verdrahtet `JournalWeg`“) schieben die Verdrahtung jeweils weiter. Keine Story nimmt sie auf. |
| L3 | **Fracht und Wirtschaft auf `Kern.fehler_melden` umstellen:** `src/systeme/fracht/fracht_zustand.gd` (`_fehler`, `fehler_zaehlen`) und `src/systeme/wirtschaft/geld_rechnung.gd` (`senke.erhoehen()`) melden über den `FehlerPort`; beide Einträge aus `BEKANNT` im Architektur-Scan streichen. | fracht und wirtschaft (je eine Story) oder eine Querschnitts-Story | `simulationskern/story-046` (headless fertig), `fracht/story-001`, `wirtschaft/story-002` (Complete); sinnvoll nach `fracht/story-002` und `wirtschaft/story-008` | `simulationskern/story-046` AC-7 | Keine vorhandene Story nennt die beiden Dateien. |
| L4 | **Logbuch-Zusammenfassungen im Kern** oder **Umschnitt von AC-31**: Entweder eine Story, die die Zusammenfassungen anlegt, die `024` vergleicht, oder ein Vermerk in `024`, der den Teil „Zusammenfassungen gleich“ an das künftige Epic „Zeitraffer, Rückkehr, Logbuch“ übergibt. | simulationskern oder künftiges Feature-Epic | GDD „Zeitraffer, Rückkehr, Logbuch“ | `simulationskern/story-024`, danach `025` | Die Zusammenfassungen gehören fachlich zur Feature-Schicht; der Umschnitt ist der schnellere Weg. Entscheidung mit game-designer und technical-director. |

**Empfehlung:** L1 und L2a zuerst. L1 ist klein (ein Haken in `nachholen.gd` plus Umbau eines Tests) und öffnet den größten Teil des Kern-Backlogs. L2a ist die Voraussetzung für `weltdaten/story-024` und für einen echten Nachweis der Ladewege.

## Offen aus Sprint 7

Drei Stories aus Sprint 7 sind headless umgesetzt und reviewt, bleiben aber In Progress, weil der Gerätenachweis fehlt. Sie werden nicht neu eingeplant; offen ist nur der Nachweis. Der Geräteblock aus Sprint 8 (V2) hat nicht stattgefunden.

| ID | Story | Offen | Rest-Est. |
|----|-------|-------|-----------|
| Ü-1 | `production/epics/weltdaten/story-011-lader-startbudget-messung.md` | Messlauf im Testbau unter Chromium und auf dem iPhone; außerdem die Entscheidung, ob CI `tools/ci/weltdaten_startbudget.gd` aufruft | 0,5 h |
| Ü-2 | `production/epics/spielstand/story-028-tab-app-erkennung.md` | Brücken-Skript im echten Browser und als Home-Screen-App auf dem iPhone ausführen | 0,5 h |
| Ü-3 | `production/epics/spielstand/story-029-web-testbau-adapter.md` | Handlauf auf dem iPhone (AC 4); den Chromium-Lauf mit dem Playwright-Plugin wiederholen | 0,5 h |

## Carryover from Previous Sprint

| Story | Reason | New Estimate |
|-------|--------|--------------|
| `simulationskern/story-028` (S8-06) | headless umgesetzt, AC-77 Fall 2 hängt an `037`/`038` (Zyklus um `030`) | 0 h, wartet auf L1 |
| `weltdaten/story-011` (Übertrag in Sprint 8) | Gerätenachweis offen | 0,5 h (Ü-1) |
| `spielstand/story-028`, `029` (Sprint 7) | Gerätenachweis offen | je 0,5 h (Ü-2, Ü-3) |

Dazu kommen die drei In-Progress-Stories `simulationskern/story-024`, `030` und `046`. Sie waren in Sprint 8 Nachrücker ohne Eintrag in `production/sprint-status.yaml` und sind im Block von Sprint 9 als Übertrag eingetragen. Im Block von Sprint 8 ist der Status von `simulationskern-028` bei dieser Umstellung von `ready-for-dev` auf `in-progress` gesetzt worden, passend zum Status In Progress in der Story-Datei. Alle anderen Sprint-8-Stories (`023`, `029`, `spielstand/017`, `022`, `weltdaten/018`) sind Complete.

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| **Versteckter Zyklus um `simulationskern/story-030`.** Acht Kern-Stories und `spielstand/story-030` bleiben gesperrt, solange niemand den Sicherungs-Seam baut. Das Prüfskript erkennt den Zyklus nicht. | hoch | hoch | L1 anlegen (V3). Künftig Rückverweise aus Reviews („offen bis Story X“) gegen `Depends on:` prüfen, bevor eine Story auf In Progress zurückgeht. |
| **Kern-Zusammenführung ohne Story.** Vier Stories verschieben die Verdrahtung in `kern.gd` weiter; die Ladewege sind nur gegen Einzelklassen belegt. | hoch | hoch | L2a bis L2c anlegen; L2a vor `weltdaten/story-024` und vor `spielstand/story-030`. |
| **Nur 6 freie Ready-Stories, fünf Stories mit Abhängigkeit innerhalb des Sprints.** Verzögert sich S9-01, S9-04 oder S9-06, rutschen jeweils die Folgestories mit. | mittel | mittel | Die Ketten früh im Sprint beginnen (S9-01, S9-04, S9-06 am ersten Tag). Fällt eine Kette, zuerst die Nice-to-Have-Stories derselben Kette zurückstellen. |
| **Kaum freie Kapazität (0,8 h).** Die drei Kern-Stories nennen „S (bis 4 h)“; angesetzt ist 1 h. | mittel | mittel | Läuft eine Kern-Story über 2 h, S9-11, dann S9-10, dann S9-08 zurückstellen. |
| **Epic-weite Kanten.** `liniennetz/story-004` hängt außer an `simulationskern/story-032` an den ganzen Epics `weltdaten` und `spielstand`; `schiffe/story-003` am ganzen Epic `weltdaten`. Beide Epics haben Blocked- oder gerätegebundene Stories. Auch nach S9-03 wird `liniennetz/story-004` nicht frei, und damit bleiben `liniennetz/story-005` und alles dahinter (`006`, `008`, `011`, `fracht/story-002`) gesperrt. | hoch | hoch | Mit technical-director die Kanten wie vor Sprint 8 auf einzelne Stories verengen (Muster: Vermerk 2026-12-13 in `liniennetz/story-002`). Danach `story_graph.py --frei` erneut laufen lassen. |
| **`simulationskern/story-046` und die Wirtschaftskette.** S9-04 und S9-07 bringen `wirtschaft/story-008` nur in Reichweite; die Umstellung von `geld_rechnung.gd` steht in keiner Story. | mittel | mittel | L3 anlegen; nicht annehmen, dass `wirtschaft/story-008` sie mit erledigt. |
| **Gerätenachweise wandern seit Sprint 7.** Drei Stories stehen headless fertig auf In Progress; der Geräteblock aus Sprint 8 hat nicht stattgefunden. | hoch | mittel | Einen Geräteblock zu Sprintbeginn einplanen (V2), alle drei Läufe bündeln, Browserläufe nur über das Playwright-Plugin. `simulationskern/story-043` in Sprint 10 in denselben Block legen. |
| **Gemeinsamer Kern-Quelltext mit parallelen Sessions.** `src/kern/laden.gd` und `kern.gd` wurden zuletzt in Commit `51efb0da` und `ef27fbd4` geändert. | mittel | mittel | Hotspot-Regeln oben einhalten; nach S9-03 den Architektur-Scan (`simulationskern/story-021`) erneut laufen lassen. |
| **Abhängigkeiten auf nicht vorhandene Epics.** Weiter offen: `host/story-018` → „Epic Karte“, `spielstand/story-031` → „Epic identitaet“, `spielstand/story-037` → „Epic Presentation“. | hoch | mittel | Mit den Feature- und Presentation-Epics (V4) anlegen oder die Bezüge auf vorhandene Stories umstellen. |
| **Keine ADR zur Web-Plattform** vor den Presentation-Epics. | hoch | mittel | Weiter offen aus Sprint 3 bis 8 (`/architecture-decision`). |
| **Gegenseitige API-Abhängigkeit Schiffe und Engpass** (`schiffe/story-007` gegen eine abstrakte `EngpassApi`). | mittel | hoch (später) | Kein Task in diesem Sprint. Vor der Planung von `schiffe/story-007` mit technical-director klären. |
| Die Schwelle von 0,4 h je Story ist weiter nicht gemessen (V1). | mittel | hoch | V1 vor dem Sprintstart schließen; die Stunden gibt nur der Nutzer an. |
| **Kein Milestone, kein Risk Register, kein QA-Plan seit Sprint 1.** | hoch | mittel | Milestone aus `.claude/docs/templates/milestone-definition.md` und Risk Register aus `.claude/docs/templates/risk-register-entry.md` anlegen; `/qa-plan sprint` vor der ersten Story. |
| Sprint 1 bis 8 wurden vor ihren Startdaten umgesetzt (Commits bis 2026-12-13). Velocity über Sprintdaten ist verzerrt. | hoch | niedrig | Velocity über `production/hours.md` messen (hängt an V1). |

## Dependencies on External Factors

- **Stundenbuchung** durch den Nutzer (V1).
- **iPhone** für die Gerätenachweise von Ü-1 bis Ü-3 (V2).
- **Entscheidung über die Lücken-Stories** L1 bis L4 (V3), fachlich mit technical-director; für L4 zusätzlich game-designer.
- **Entscheidung über die Feature-Epics** und die fehlenden Epics Karte, identitaet und Presentation (V4).
- **Verengung der Epic-weiten Kanten** auf `weltdaten` und `spielstand` durch technical-director.

## Definition of Done for this Sprint

- [ ] All Must Have tasks completed
- [ ] All tasks pass acceptance criteria
- [ ] QA plan exists (`production/qa/qa-plan-[sprint-slug]-[date].md`, from `/qa-plan sprint`)
- [ ] All Logic/Integration stories have passing unit/integration tests
- [ ] Smoke check passed (`/smoke-check sprint`)
- [ ] QA sign-off report: APPROVED or APPROVED WITH CONDITIONS (`/team-qa sprint`)
- [ ] No S1 or S2 bugs in delivered features
- [ ] Design documents updated for any deviations
- [ ] Code reviewed and merged
- [ ] Die Ist-Personenzeit von Sprint 1 bis 9 steht in `production/hours.md`
- [ ] S9-01, S9-02 und S9-03 sind nacheinander gemergt, `simulationskern/story-032` ist Complete, und der Architektur-Scan besteht danach
- [ ] S9-06 ist vor S9-09 gemergt
- [ ] Ü-1 bis Ü-3: Gerätenachweise liegen im jeweiligen Beleg, Browserläufe über das Playwright-Plugin
- [ ] Es gibt eine Entscheidung zu den Lücken-Stories L1 bis L4 (V3) — L1 bis L3 am 2026-12-13 angelegt, L4 offen
- [ ] S9-12 (`simulationskern/story-048`) ist gemergt, und `simulationskern/story-030` hat AC-43 und AC-71 mit dem Seam belegt
