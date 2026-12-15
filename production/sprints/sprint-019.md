# Sprint 19 — 2027-08-23 to 2027-09-05

> **PR-SPRINT:** übersprungen, Lean mode (`review_mode: lean`).
> **Milestone, Risk Register, QA-Plan:** fehlen weiter (wie in Sprint 18).
> **Planungsmodus:** Eigenständig nach Nutzervorgabe; Reihenfolge nach der Empfehlung des unabhängigen Reviews von Sprint 18 (technical-director, 2026-12-15, APPROVED WITH NOTES). Vorlage `sprint-018.md`.
> **Auswahl:** `python3 -I tools/produktion/story_graph.py . --frei` am 2026-12-15 nach Commit `b54fb8d1`: vor dem Anlegen 344 Stories, danach **358**, 6 Epic-Kanten, **0 Zyklen**. Story-Dateien: **277 Complete**, 71 Ready, 9 In Progress, 1 Blocked (`simulationskern/058`). Neu angelegt (14): `simulationskern/059`, `060`, `061`; `host/024`, `025`; `weltdaten/028`, `029`; `schiffe/036`; `liniennetz/029`; `fracht/031`; `engpass/035`, `036`; `brennpunkte/019`, `020`.
> **Gerätepflicht:** Der Geräteblock S19-G braucht das iPhone. **Der Nutzer muss das iPhone bedienen.** Chromium-Läufe über das Playwright-Plugin `playwright@claude-plugins-official`.

## Sprint Goal

Sprint 19 macht die Arbeit von Sprint 18 im echten Kern wirksam. `simulationskern/057` füllt das `LesesichtRegister`, sobald der Nutzer den ADR-0005-Nachtrag freigibt; ein End-to-End-Test durch den echten Kern belegt Ankunft, Laden, Abliefern und Erlös. Danach folgen die Anbindungen (`engpass/036`, `brennpunkte/020`). Bis zur Freigabe laufen der systemweite §8-Scan, das Verschieben fremder Klassen, die Startstelle im Host, `betriebskosten_tag` und die Regeldaten-Phasen. Bahn S öffnet mit `schiffe/016` und `017` die Schiffe-Kette, an der Engpass, Fracht und Liniennetz hängen.

## Offene Entscheidungen

| ID | Frage | Wer |
|----|-------|-----|
| V1 | Freigabe der ADR-0005-Nachträge §3/§8 (LesesichtRegister, 2026-12-14) und §1 (Folgeplan nach Kommandos, 2026-12-14). Ohne sie starten S19-01 und S19-05 nicht; danach auch S19-21, S19-22. | Nutzer |
| V2 | Freigabe des ADR-0005-§7-Nachtrags `LogEintrag.nutzdaten` und Besuchsgrenze (`KernStatus.besuch_log_beginn`). Der Entwurf fehlt noch (S19-A7). Bis dahin bleibt `brennpunkte/011` gesperrt, und mit ihr 012, 015, 016, 018. | Nutzer (nach Entwurf durch technical-director) |
| V3 | Freigabe des ADR-0002-Nachtrags `zuletzt_aktiv` (vom 2026-12-11). | Nutzer |
| V4 | Freigabe des ADR-Nachtrags zu `wert_ersatz` (§8), Entwurf S19-A6. | Nutzer (nach Entwurf) |
| V5 | Termin für den Geräteblock S19-G. | Nutzer |
| V6 | Ist-Personenzeit in `production/hours.md` (offen seit Sprint 2). | Nutzer |

## Capacity

Wie Sprint 18: 16 h, 20 % Puffer, 12,8 h verfügbar. Maßgeblich ist die Zahl der Story-Dateien: Sprint 18 lieferte 54, davon 36 vorgezogen. Diese Zahl taugt nicht als Maß: Der freie Vorrat ist aufgebraucht, und vieles hängt jetzt an V1, V2 und am Gerät. Geplant sind **20 Story-Dateien und 11 Aufgaben** in **4 parallelen Bahnen**, dazu der Geräteblock außerhalb der Kapazität.

## Bahnen

Eine Bahn je Dateibereich; keine zwei Bahnen schreiben dieselbe Datei. Das Verschieben fremder Klassen ist je System geteilt und liegt in der Bahn, der das Verzeichnis gehört.

- **Bahn K** (`src/kern/**`, Kern-Tests, `tests/support/`): S19-02 → S19-03 → S19-04 → S19-A8; S19-01 sobald V1 da ist (Vorrang vor allem), danach S19-05
- **Bahn H** (`src/host/**`, hart seriell): S19-06 (nach S19-09) → S19-07 (nach S19-08)
- **Bahn D** (`assets/data/regeldaten/**`, `src/weltdaten/**`, dann seriell `liniennetz`, `fracht`, `engpass`, `brennpunkte`): S19-09 → S19-08 → S19-15 → S19-16 → S19-17 → S19-18; nach S19-01: S19-21 → S19-22
- **Bahn S** (`src/systeme/schiffe/**`): S19-10 → S19-11 → S19-12 → S19-13 → S19-14
- **Übergaben zwischen Bahnen:** `assets/data/regeldaten/regeldaten.json` gehört Bahn D. Bahn S trägt neue Schiffe-Ereignisarten mit Phase (Muster `schiffe/016` AC-B2, betrifft 017, 019, 020) erst nach S19-09 ein, jeweils allein in dieser Datei. Die Scan-Datei aus S19-02 (`tests/unit/simulationskern/simulationskern_architektur_scan_systeme_test.gd`) geht nach S19-02 an Bahn D über; S19-16, S19-17 und S19-18 streichen dort ihre Ausnahme.
- **Geräteblock S19-G** (Bahn P, `prototypes/` und Nachweis): wartet auf V5

## Tasks

| ID | Task | Bahn | Owner | Est. | Dependencies | Prio |
|----|------|------|-------|------|--------------|------|
| S19-01 | **`simulationskern/057` LesesichtRegister befüllen**, als erster Schritt derselben Story der E2E-Test durch den echten Kern ohne eingespeistes Register (Ankunft, Laden, Abliefern, Erlös). Der Test kommt mit 057 in denselben Commit, nie rot in den Hauptzweig. | K | godot-gdscript-specialist | 1,5 h | V1 | Must, kritischer Pfad |
| S19-02 | `simulationskern/059` §8-Scan über alle `src/systeme/*`, mit schrumpfender Ausnahmeliste | K | godot-gdscript-specialist | 1 h | keine | Must |
| S19-03 | `simulationskern/060` Fork-Kopie von Ereignisse mit FrachtApi (`fork_verdrahten`) | K | godot-gdscript-specialist | 1 h | keine | Should |
| S19-04 | `simulationskern/061` Gründung und Fork erfassen den ersten Fehlertyp | K | godot-gdscript-specialist | 0,5 h | keine | Should |
| S19-05 | `simulationskern/058` Folgeplan nach Kommandos und über Systemgrenzen | K | godot-gdscript-specialist | 1 h | V1, S19-01 | Should |
| S19-06 | `host/024` Startstelle: Systeme anmelden, `Kern.starten`, Startweg | H | godot-gdscript-specialist | 1 h | S19-09 (sonst 5× `ereignisphase_fehlt`) | Must |
| S19-07 | `host/025` Wirtschaft anmelden, `Fracht.apis_verdrahten` holt `WirtschaftApi`, `Engpass.wirtschaft_setzen` | H | godot-gdscript-specialist | 1 h | S19-06, S19-08 | Must |
| S19-08 | `weltdaten/028` `betriebskosten_tag(klasse)` in den echten Weltdaten | D | godot-gdscript-specialist | 0,5 h | keine | Must |
| S19-09 | `weltdaten/029` Regeldaten: Phasen der 5 Fracht-Ereignisarten, Kostenprobe-Werte aus `ereignisse/011` | D | godot-gdscript-specialist | 0,5 h | keine | Must |
| S19-10 | `schiffe/016` Rest: AC-B1 Austritt (mit 017) | S | godot-gdscript-specialist | 0,5 h | keine | Must |
| S19-11 | `schiffe/017` Kai zugewiesen, Löschen und Laden | S | godot-gdscript-specialist | 1 h | S19-10 | Must; öffnet `schiffe/018`, `019`, `engpass/025`, `028` |
| S19-12 | `schiffe/036` `SchiffZustand` und `am_kai()` in die Lesesicht; Kosten des Aufbaus messen | S | godot-gdscript-specialist | 1 h | keine | Should |
| S19-13 | `schiffe/019` Liegezeit-Ende und Abfahrt reservieren | S | godot-gdscript-specialist | 1 h | S19-11 | Should |
| S19-14 | `schiffe/018` Ladung prüfen und zurückgeben | S | godot-gdscript-specialist | 1 h | S19-11 | Nice |
| S19-15 | `liniennetz/029` `Linie.Status`/`Richtung` über Api bzw. Lesesicht | D | godot-gdscript-specialist | 0,5 h | keine | Should |
| S19-16 | `fracht/031` Linie-Enums über Api, `FrachtLesesicht` tief kopieren oder Test, Doc `fracht.gd:716` auf E | D | godot-gdscript-specialist | 1 h | S19-15, S19-02 | Should |
| S19-17 | `engpass/035` Am Kai über `SchiffeLesesicht.am_kai()` statt Zahl 4 | D | godot-gdscript-specialist | 0,5 h | S19-12, S19-02 | Should |
| S19-18 | `brennpunkte/019` `ART_`/`NUTZ_` ohne fremde konkrete Klassen | D | godot-gdscript-specialist | 0,5 h | S19-15, S19-12, S19-02 | Should |
| S19-21 | `engpass/036` Quelle `wartend_b` an `Fracht.lesesicht` | D | godot-gdscript-specialist | 1 h | S19-01 | Should |
| S19-22 | `brennpunkte/020` Adapter für `BrennpunkteQuellen` und `BrennpunktKatalogSichten` | D | godot-gdscript-specialist | 1 h | S19-01, S19-18 | Should |

### Nachrücker

| ID | Task | Dependencies |
|----|------|--------------|
| S19-N1 | `schiffe/020` Abfahrt-Ereignis und Reise | S19-13 |
| S19-N2 | `engpass/025` Integration Ladefolge Schritt 9 | S19-11 |
| S19-N3 | `engpass/028` Integration kurz Laden | S19-11 (nach S19-17 in Bahn D) |
| S19-N4 | `schiffe/022` Senken anwenden, Linie bedient | S19-14 |

### Aufgaben (keine Story-Datei)

| ID | Aufgabe | Owner | Dependencies |
|----|---------|-------|--------------|
| S19-A1 | Kante `wirtschaft/017 → simulationskern/044` prüfen. Sie sperrt über `044 → 043` (Gerät) die Wirtschaft-Kette 017 bis 023 und 027. | technical-director | keine |
| S19-A2 | Epic Einstieg unter `production/epics/einstieg/` anlegen (`EPIC.md`) oder `host/024` dort bestätigen; `simulationskern/EPIC.md` (Zeilen 053 bis 061, Text „Alle 52 Stories“) und `production/epics/index.md` (Zahlen je Epic) nachziehen | producer | keine |
| S19-A3 | Fracht-GDD Z. 228: „zählt in F“ auf E (Review NIEDRIG 4). Vorher `git status`; schreibt eine andere Session in `design/gdd/`, anhalten und melden. | general-purpose als game-designer | keine |
| S19-A4 | Wirtschaft-GDD klarstellen (Befund wirtschaft/015): Periodenangaben „+x“ relativ zu T_W; Reihenfolge Stichtag vor Ablieferung derselben Sekunde (AC-35) gegen AC-21 (Phase 30 vor Stichtag) | general-purpose als game-designer | wie S19-A3 |
| S19-A5 | Brennpunkte-GDD klären (Befund brennpunkte/010): AC-8 (`takt_unveraendert` in der Lesesicht) gegen AC-17; Folge für Story 013 | general-purpose als game-designer | wie S19-A3 |
| S19-A6 | ADR-Nachtrag zu `wert_ersatz` (§8) entwerfen, Vorlage für V4 | technical-director | `git status` in `docs/` |
| S19-A7 | ADR-0005-§7-Nachtrag entwerfen: `LogEintrag.nutzdaten` (Kopie) und `KernStatus.besuch_log_beginn`; Kern-Double erweitern erst nach V2 | technical-director | `git status` in `docs/` |
| S19-A8 | [x] Helfer unter `tests/support/` für das doppelte Test-Setup (erledigt 2026-12-15: `ereignisse_aufbau.gd`, vier Ereignisse-Integrationstests umgestellt) | godot-gdscript-specialist (Bahn K) | S19-04 |
| S19-A9 | `ereignisse/014` AC-17 mit echter KI wiederholen | qa-tester | Stories im Epic KI-Reederei (`/create-stories ki`); in Sprint 19 nicht möglich |
| S19-A10 | `simulationskern/043`: Chrome-, Safari- und Referenzwerte nach `058` neu aufnehmen | qa-tester | S19-05, V5 |
| S19-A11 | QA-Plan, Smoke-Check, `/team-qa sprint` | qa-lead | vor Sprintende |

### Geräteblock S19-G (außerhalb der Kapazität, wartet auf V5)

`host/019` AC-2; `host/020`, `021`, `022`, `023`; `fracht/026` AC-B3 über `fracht/029` AC-B1; `simulationskern/043` mit dem Safari-Teil (nach S19-05); `spielstand/028`, `029`; `weltdaten/011`.

## Carryover

| Story | Grund |
|-------|-------|
| `simulationskern/057` | V1 fehlt seit Sprint 18 |
| `simulationskern/058` | Blocked, V1 |
| `schiffe/016` | AC-B1 Austritt gehört zu `schiffe/017` |
| `brennpunkte/011` | gesperrt bis V2 |
| `fracht/026`, `host/019`, `020`, `022`, `023`, `simulationskern/043`, `spielstand/028`, `029`, `weltdaten/011` | Geräteblock nicht gelaufen |
| `host/021`, `fracht/029` | hängen an `host/020` bzw. an der Schiffe-Kette (`schiffe/031`) |

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| V1 kommt wieder nicht; 057, 058, `engpass/036`, `brennpunkte/020` stehen, und die Hälfte des Werts von Sprint 18 bleibt in Produktion unwirksam | mittel | hoch | Freigabe vor Sprintstart erbitten; K, H, D, S haben bis dahin genug freie Arbeit |
| **Neu:** Der Geräteblock sperrt jetzt auch Kernarbeit: `simulationskern/044` hängt an 043, und daran hängen `wirtschaft/017` bis `023`, `027`, `liniennetz/028`, `schiffe/033`, `034` | hoch | hoch | S19-A1 (Kante prüfen); Termin V5 |
| Freier Vorrat erschöpft: ohne V1, V2 und Gerät bleiben nach Sprint 19 fast nur die Schiffe-Kette und Integrationsstories | hoch | mittel | Schiffe-Kette in Bahn S zuerst; `/create-stories` für Epics ohne Stories |
| E2E-Test rot im Hauptzweig | niedrig | mittel | Test nur zusammen mit 057 einchecken |
| Bahn D schreibt nacheinander in vier Systemordner | mittel | niedrig | streng seriell; Bahn S schreibt nur `schiffe` |
| GDD- und ADR-Aufgaben kollidieren mit der parallelen Session in `design/` und `docs/` | mittel | niedrig | `git status` vorher, anhalten und melden |
| Geräteblock fällt zum dreizehnten Mal aus | hoch | mittel | Termin V5 vor Sprintstart |

## Ausblick bis MVP

358 Stories, 277 Complete, **81 offen**. Davon hängen mindestens 25 am Gerät, an V1 oder an V2.

- Mit 22 je Sprint (Sprint 17): 81 / 22 = 3,7, also **4 Sprints** (bis Sprint 22).
- Mit 14 je Sprint (vorsichtig): 5,8, also **6 Sprints** (bis Sprint 24).
- Die 54 aus Sprint 18 taugen nicht als Maß: Sie räumten einen aufgestauten freien Vorrat ab.

**Das ist eine Untergrenze mit geringer Sicherheit.** Investitionen, Nachweis, Prognose, KI-Reederei und Test-Messung haben ein GDD, aber keine Stories; Karte, Einstieg, Zeitraffer und Logbuch sowie Presentation haben kein Epic mit Stories. Bei 20 bis 30 Stories je Epic kommen 180 bis 270 Stories dazu, also weitere 8 bis 16 Sprints.

## Definition of Done

- [x] Must Have erledigt: S19-01 (nach V1), S19-02, S19-06, S19-07, S19-08, S19-09, S19-10, S19-11
- [ ] E2E-Test durch den echten Kern ohne eingespeistes Register grün (mit S19-01). Beim Abschluss nicht gefunden: `simulationskern/057` belegt das Register mit 4 Integrationstests (AC-10 bis AC-13) und 2 zum `NachweisPort`; einen Test durch den echten Kern über Ankunft, Laden, Abliefern und Erlös nennt keine Story-Datei.
- [x] Alle Logic- und Integration-Stories mit grünen Tests; Suite 0 Fehler (zuletzt belegt in `simulationskern/043`, Commit `40e039bd`: 3195 Tests, 0 Fehler, Exit 0; beim Abschluss nicht neu gelaufen)
- [x] Start mit den echten Regeldaten: kein `ereignisphase_fehlt`, E = 0 (`production/qa/smoke-2026-12-15.md`, Abschnitt `weltdaten/029`)
- [ ] QA-Plan, Smoke-Check, `/team-qa sprint` (S19-A11)
- [ ] Retained Screenshot in `production/qa/evidence/` für jede Story mit sichtbarer Änderung (beim Abschluss nicht einzeln geprüft)
- [x] `story_graph.py` weiter 0 Zyklen

## Abschluss (2026-12-15)

**Sprintziel teilweise erreicht.** Im Kern wirkt die Arbeit von Sprint 18 jetzt: `simulationskern/057` füllt das `LesesichtRegister`; Integrationstests belegen die Sichten von Liniennetz und Schiffe im echten Kern. Der geplante E2E-Test über Ankunft, Laden, Abliefern und Erlös ist in keiner Story-Datei belegt. `engpass/036` und `brennpunkte/020` lesen über das Register. Die Schiffe-Kette ist offen und bis `schiffe/033` geschlossen. Zwei Teile fehlen noch. Erstens läuft das Spiel in Produktion noch nicht über diesen Weg: `Eingaben.systeme_starten` hat keinen Produktionsaufrufer (`host/026`, AC-5), und die Brennpunkte-Adapter sind im Host nicht verdrahtet. Zweitens fehlt der E2E-Test durch den echten Kern. Drittens sind vier Gerätestories offen, und QA-Plan und `/team-qa` sind nicht gelaufen.

- **Bearbeitet und Complete:** **59 Story-Dateien**, gezählt aus dem Status der Story-Dateien zwischen `b54fb8d1` und `a3cab55c`. Gesamtstand **336 von 364 Complete**, 24 Ready, 4 In Progress, 0 Blocked.
- **Geplant und Complete (20 von 20):** simulationskern/057, 058, 059, 060, 061; host/024, 025; weltdaten/028, 029; schiffe/016, 017, 018, 019, 036; liniennetz/029; fracht/031; engpass/035, 036; brennpunkte/019, 020.
- **Nachrücker und Complete (4 von 4):** schiffe/020, 022; engpass/025, 028.
- **Übertrag und Geräteblock, Complete (7):** brennpunkte/011 (nach V2); host/019, 020, 022, 023; simulationskern/043; fracht/029.
- **Im Sprint angelegt und Complete (6):** host/026, identitaet/001, investitionen/001, ki/001, simulationskern/062, weltdaten/030.
- **Vorgezogen und Complete (22):** brennpunkte/012, 015, 016; engpass/026, 030 bis 034; fracht/027, 028; schiffe/021, 023 bis 029, 031, 032, 033.
- **Übertragen (5; 4 Gerät, 1 hängt am Gerätebericht):** fracht/026, spielstand/028, 029, weltdaten/011 (In Progress); host/021 (Ready, schließt laut eigenem AC als „nicht nötig“, weil der Bericht zu host/020 „voller Takt“ sagt). In Sprint 20 bekommt nur host/021 einen Platz; die vier Gerätestories warten auf eine iPhone-Sitzung.
- **Blockiert:** 0.
- **Entscheidungen:** V1 freigegeben (`c503d028`), V2 nach Entwurf S19-A7 freigegeben (`560e4222`, `04222b65`), V3 freigegeben (`38fef21d`), V5 erledigt (iPhone-Sitzung 2026-12-15). Offen bleibt V4 (`wert_ersatz`, Entwurf S19-A6 fehlt). V6 entfällt: Ist-Stunden werden nach Entscheidung des Nutzers nicht erfasst.
- **Aufgaben:** erledigt S19-A7, S19-A8, S19-A10 (Golden-Run neu aufgenommen, `simulationskern/043` Complete). Offen und nach Sprint 20 übertragen: S19-A1 (Kante `wirtschaft/017` → `simulationskern/044`), S19-A2 (Epic Einstieg, `simulationskern/EPIC.md` sagt weiter „Alle 52 Stories“, `epics/index.md`), S19-A3 bis S19-A5 (GDD-Nachzüge in `design/`), S19-A6 (Entwurf zu V4), S19-A11 (QA-Plan, Smoke-Check, `/team-qa sprint`). S19-A9 ist weiter nicht möglich (KI-Reederei hat nur die Modulhülle `ki/001`).
- **Suite:** zuletzt belegt mit 3195 Tests, 0 Fehler, Exit 0 (`simulationskern/043`, `40e039bd`; Sprint 18: 2877). Beim Abschluss nicht neu gelaufen.
- **Graph:** 364 Stories, 7 Epic-Kanten, 0 Zyklen. Unaufgelöst: `host/018` → Epic Karte, `spielstand/037` → Epic Presentation. Widerspruch: `schiffe/033` ist Complete, seine Abhängigkeit `simulationskern/044` ist Ready.
- **Commits:** 78, von `b54fb8d1` (ausschließlich) bis `a3cab55c`.
- **`sprint-status.yaml`:** 25 Einträge auf `done` nachgezogen: die 20 geplanten (darunter die Überträge schiffe/016, simulationskern/057, 058), die 4 Nachrücker und host/019. 29 Stories, die Complete waren und keinen Eintrag hatten, stehen im Nachtrag-Block von Sprint 19, darunter schiffe/033.
- **Offen in der DoD:** E2E-Test durch den echten Kern (nicht belegt); QA-Plan, Smoke-Check und `/team-qa sprint` (S19-A11); Screenshots nicht einzeln geprüft.
- **Geschwindigkeit:** 59 Story-Dateien, davon 22 vorgezogen. Der freie Vorrat ohne Gerät ist danach fast leer (siehe Sprint 20); die Zahl ist kein Maß für Sprint 20.

### Nutzerannahme statt Messung

**host/020 (Safari-Teil), host/022 und host/023 sind auf Annahme des Nutzers geschlossen, nicht gemessen.** Der Nutzer hat am 2026-12-15 entschieden, sie als erfolgreich anzunehmen. Die Berichte in `production/qa/evidence/` trennen gemessen und angenommen ausdrücklich. Bei `fracht/029` AC-B1 ist das Safari-Maximum wegen der 1-ms-Auflösung ebenfalls nur angenommen. **Prüfpunkt A braucht echte Messungen** für diese Punkte: `visibilitychange` vor dem Einfrieren (host/022), 30-Hz-Takt im Stromsparmodus (host/023), `_process`-Takt in Safari (host/020). Bis dahin bleibt die Timer-Sicherung aus host/022 Pflicht und der 30-Hz-Deckel aus host/023 Reserve.

### Sprintende-Befunde

Quelle: Sammelliste der Sprint-19-Befunde (aus dem Gedächtnis wiederhergestellt, weil der alte Scratchpad verloren ging). Jeder Befund ist am 2026-12-15 gegen den Code geprüft; der Stand steht in der Spalte Stand.

| # | Befund | Stand 2026-12-15 | Empfänger |
|---|--------|------------------|-----------|
| B1 | Wirtschaft: `flotte_quelle` ist im Host `null`; `WeltLeser.kaufpreis` fehlt. Kreditrahmen und Kaufdeckung rechnen in Produktion nicht. | offen: `host_systeme.gd` baut `Wirtschaft.new(…, welt, null, BESITZER)` | Backlog (Vorschlag neue Story Host/Wirtschaft); vor `wirtschaft/027` klären |
| B2 | `systeme_starten` hat keinen Produktionsaufrufer; Ereignisse und Identitaet melden keine Api an. | offen: nur `tests/integration/host/host_spielstart_test.gd` setzt den Schalter | producer (Epic Einstieg, S20-A5); Api-Anmeldung: Backlog, solange kein Konsument |
| B3 | GDD Schiffe: Übergangstabelle hat noch Am Kai → Fährt direkt. | offen | game-designer (GDD-Nachzug, S20-A4) |
| B4 | Neuplanungs-Dedupe braucht die Zeit (für 058; 058 ließ Identität und Zeit über den Schlüsselvergleich). | offen | technical-director (S20-A2) |
| B5 | GDD Engpass AC-30: Im Szenario steht an Tag 12 keine Schlange an Hafen 3; die erste kommt an Tag 14,7. | offen | game-designer (GDD-Nachzug, S20-A4) |
| B6 | Determinismus, Nachholen und Fork sind nur auf Systemebene bewiesen, nicht über `Kern.fork`, `laden_starten` und Journal (058 deckt Fork und Journal-Wiedergabe teilweise). | offen | technical-director (S20-A2); Backlog |
| B7 | Ungeklärt, warum `bediente_linien()` vor der ersten Zuteilung `[1]` liefert. | offen | technical-director (S20-A2) |
| B8 | 058 AC-8: Messwert am echten Fracht fehlt; der Host schaltet `einreihen_messung_setzen` im Messbau nicht ein. | offen | Backlog (Vorschlag); Prüfpunkt A |
| B9 | `engpass/036`: Der Fehler `engpass_fracht_sicht_fehlt` zählt je Abfrage. | offen | technical-director (S20-A2) |
| B10 | `brennpunkte/020`: `LinienSicht` ohne Stufe und Bezugsklasse; Adapter nirgends verdrahtet; Fracht-Teile ungetestet; `takt_teile` leer. | offen: außerhalb `src/systeme/brennpunkte/` nutzt kein Code die Register | Backlog (Vorschlag neue Story); Sprint 20 nur über `brennpunkte/017` mittelbar |
| B11 | `simulationskern/062`: Beim Laden ruft der Kern `Besuch.oeffnen_feststellen` nicht auf; ein Laden mit Öffnen schreibt `zuletzt_aktiv` nicht neu und startet kein Fenster (älter als 062). | offen: Aufruf nur in `_oeffnen_pruefen` (Weg Pausiert → Öffnen, `kern.gd:288`) | technical-director (Einordnung); Backlog (Vorschlag neue Kern-Story) |
| B12 | 062: Die Grenzen-Ableitung zählt nur Spielerkommandos, die Journal-Wiedergabe nach dem Laden nicht (sichere Richtung, Wortlaut ADR „Einträge“). | offen | technical-director (S20-A2) |
| B13 | `brennpunkte/011`: Nutzdaten-Schlüssel `hafen` (`kai_kaufen`) und `haefen` (`linie_kaufen`) sind angenommen, nicht gegen Investitionen geprüft; kein Test gegen den echten Kern. | offen | Backlog (mit den Investitionen-Stories) |
| B14 | `brennpunkte/011` (advisory): `lesen()` ohne Schutz gegen einen Port ohne wachsenden `log_index`; Kopfzeile in `kern_double` über 120 Zeichen. | offen | Backlog (lead-programmer) |
| B15 | `brennpunkte/015`: Die Lesesicht liefert das Flag `bm_ohne_nachweis` noch nicht; `eingriffe_nachweis_max` ist für Brennpunkte nicht lesbar. | offen | technical-director (Kern-Story oder Regeldaten-Zugang, S20-A2) |
| B16 | 043 Golden-Run: alle drei Welt-Seeds gleiche Prüfsumme, `system_zaehler` leer. | **erledigt** in `40e039bd` (Zähler aller neun Systeme, Testsystem `identitaet` zieht Zufall) | keiner |
| B17 | `assert` mit Seiteneffekten in `tests/fixtures/weltdaten/sz_m.gd` (Zeilen 127, 134, 135, 170) und `tests/support/sz_fabrik.gd` (143, 145, 151); im Release-Export laufen sie nicht. | offen | Backlog (Vorschlag neue Story, lead-programmer) |
| B18 | `fracht/029`: Der Host lädt `kern_klasse_b.json` nirgends, die Kostensonde entsteht im Spiel nicht. Das Messbau-Preset schließt `tests/*` aus; Messszenen laufen im Testbau (ADR-0003 „Messbau an“ nicht erfüllt). | offen: kein Treffer für `kern_klasse_b` in `src/` | technical-director (S20-A3); Backlog (Vorschlag) |
| B19 | `host/022` Teillauf: 2 von 3 Wechseln mit `visibilitychange_hidden`, 0 `pagehide`, iOS lädt verworfene Tabs neu. Urteil nur angenommen. | offen | Prüfpunkt A (Messung); Timer-Sicherung bleibt Pflicht |
| B20 | `host/020`, `host/023`: Safari nicht gemessen (Annahme des Nutzers); 30-Hz-Deckel bleibt Reserve. | offen | Prüfpunkt A |
| B21 | `fracht_entsteht`: Chromium Maximum 19 000 µs über `c_max_us` 2000; Safari nur mit 1-ms-Auflösung. Profil fehlt. | offen | technical-director (S20-A3) |
| B22 | `schiffe/033`: `ereignisse_pro_tag` 40,4 gegen Platzhalter 26 000, `anteil_schiffe_pm` 1000 gegen 700. Die Abhängigkeit `simulationskern/044` steht noch auf Ready. | offen | technical-director (Schwellen, S20-A3) |
| B23 | `fracht/029` AC-B2: Der Aufruf des Startwegs im Spiel fehlt. `HostStart.starten` ruft `Startweg.vor_start` und `nach_start`, aber nur hinter `systeme_starten` (B2). | offen, gleiche Ursache wie B2 | producer (Epic Einstieg, S20-A5) |
| B24 | `host/020`: Die Messseite nennt 9,8 Hz mit Zeichnen „voller Takt“; der Fall mit Deckel trennt nichts. | offen | technical-director (S20-A3, vor S20-10) |
| B25 | `simulationskern/043`: alte Abschnitte „bleibt In Progress“ in den Completion Notes. | offen | producer (Story-Datei bereinigen, S20-A6) |

