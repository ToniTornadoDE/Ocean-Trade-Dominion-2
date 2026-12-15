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

- [ ] Must Have erledigt: S19-01 (nach V1), S19-02, S19-06, S19-07, S19-08, S19-09, S19-10, S19-11
- [ ] E2E-Test durch den echten Kern ohne eingespeistes Register grün (mit S19-01)
- [ ] Alle Logic- und Integration-Stories mit grünen Tests; Suite 0 Fehler
- [ ] Start mit den echten Regeldaten: kein `ereignisphase_fehlt`, E = 0
- [ ] QA-Plan, Smoke-Check, `/team-qa sprint` (S19-A11)
- [ ] Retained Screenshot in `production/qa/evidence/` für jede Story mit sichtbarer Änderung
- [ ] `story_graph.py` weiter 0 Zyklen
