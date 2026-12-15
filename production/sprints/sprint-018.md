# Sprint 18 — 2027-08-09 to 2027-08-22

> **PR-SPRINT:** übersprungen, Lean mode (`review_mode: lean`).
> **Milestone, Risk Register, QA-Plan:** fehlen weiter (wie in Sprint 17).
> **Planungsmodus:** Eigenständig nach Nutzervorgabe; jede Frage mit der Empfehlung beantwortet. Vorlage `sprint-017.md`.
> **Auswahl:** `python3 -I tools/produktion/story_graph.py . --frei` am 2026-12-14 nach Commit `2123b44b`: 342 Stories, 6 Epic-Kanten, **0 Zyklen**. Story-Dateien: **223 Complete**, 115 Ready, 4 In Progress (`fracht/026`, `spielstand/028`, `029`, `weltdaten/011`). Neu angelegt: `simulationskern/057` (343).
> **Gerätepflicht:** Der Geräteblock S18-G braucht das iPhone. **Der Nutzer muss das iPhone bedienen.** Chromium-Läufe über das Playwright-Plugin `playwright@claude-plugins-official`.

## Sprint Goal

Sprint 18 füllt das `LesesichtRegister` im Kern (`simulationskern/057`) und verdrahtet Ereignisse im Host (`ereignisse/008` mit AC-B1). Fracht rechnet den Wegplan neu, und Engpass, Schiffe und Liniennetz bekommen ihre nächsten Glieder. Der Geräteblock S18-G schließt mit `fracht/029` AC-B1 die Story `fracht/026` ab, sobald der Nutzer einen Termin nennt.

## Offene Entscheidungen

| ID | Frage | Wer |
|----|-------|-----|
| V1 | Freigabe des ADR-0005-Nachtrags §3/§8 (LesesichtRegister, 2026-12-14). Ohne ihn startet S18-01 nicht. | Nutzer |
| V2 | Freigabe des ADR-0002-Nachtrags vom 2026-12-11. | Nutzer |
| V3 | Termin für den Geräteblock S18-G. | Nutzer |
| V4 | Ist-Personenzeit in `production/hours.md` (offen seit Sprint 2). | Nutzer |

## Capacity

Wie Sprint 17: 16 h, 20 % Puffer, 12,8 h verfügbar. Maßgeblich ist die Zahl der Story-Dateien: Sprint 17 lieferte 22. Geplant sind **17 Story-Dateien in Must und Should und Nice to Have, 5 Nachrücker, 3 Aufgaben** über 7 Bahnen, dazu der Geräteblock außerhalb der Kapazität.

## Bahnen

Keine zwei Bahnen schreiben dieselbe Datei. Host-Teile anderer Stories laufen in Bahn H.

- **Bahn K** (`src/kern/**`, Vorrang): S18-01 → S18-02 → S18-03
- **Bahn H** (`src/host/**`, hart seriell): S18-04 → S18-05 → S18-06 → Nachrücker S18-N5
- **Bahn V** (`src/systeme/ereignisse/**`): S18-07 → S18-08 → S18-09 → S18-N3
- **Bahn E** (`src/systeme/engpass/**`; dazu `design/gdd/engpass-und-grundsaetze.md` für S18-13): S18-10 → S18-11 → S18-12 → S18-N2; S18-N1 nach S18-01
- **Bahn F** (`src/systeme/fracht/**`): S18-14 → S18-15 → S18-16 → S18-17
- **Bahn N** (`src/systeme/liniennetz/**`, `brennpunkte`-Testgerüst): S18-18 (erster Slot) → S18-19
- **Bahn S** (`src/systeme/schiffe/**`): S18-20 → S18-21 (nach S18-18) → S18-22 → S18-N4; Aufgabe S18-23
- **Geräteblock S18-G** (Bahn P, `prototypes/` und Nachweis): wartet auf V3

## Tasks

| ID | Task | Bahn | Owner | Est. | Dependencies | Prio |
|----|------|------|-------|------|--------------|------|
| S18-01 | **`simulationskern/057` LesesichtRegister befüllen** | K | godot-gdscript-specialist | 1 h | V1 (ADR-0005-Nachtrag §3/§8) | Must, kritischer Pfad |
| S18-02 | Test aus dem Review: `ereignisphase_fehlt` über den echten Kern | K | godot-gdscript-specialist | 0,5 h | keine | Should |
| S18-03 | Test aus dem Review: Fehlerweg bei `Gruendung.stammobjekt_vergeben` | K | godot-gdscript-specialist | 0,5 h | keine | Should |
| S18-04 | `host/019` Speicher-Sonde im Messbau (Übertrag) | H | godot-gdscript-specialist | 1 h | keine | Should |
| S18-05 | `ereignisse/008` AC-B1: Startweg meldet Ereignisse an, `haefen_setzen` | H | godot-gdscript-specialist | 1 h | S18-07 (Systemseite) | Must |
| S18-06 | `fracht/029` AC-B2: Regionen über den Startweg | H | godot-gdscript-specialist | 1 h | S18-05 (`host.gd`) | Should |
| S18-07 | `ereignisse/008` Beginn, Ende, Aufräumen (Systemseite, M) | V | godot-gdscript-specialist | 2 h | keine | Must |
| S18-08 | `ereignisse/012` Testvektor und statische Prüfung | V | godot-gdscript-specialist | 1 h | S18-07 | Should |
| S18-09 | `ereignisse/010` Verteilung, Höchstzahl, k-Grenze | V | godot-gdscript-specialist | 1 h | S18-07 | Nice |
| S18-10 | `engpass/012` `kais_setzen` Teilwirkung | E | godot-gdscript-specialist | 1 h | keine | Must |
| S18-11 | `engpass/013` Grundsatz Am Kai, Ordnungen | E | godot-gdscript-specialist | 1 h | S18-10 (`engpass.gd`) | Should |
| S18-12 | `engpass/019` Lesesicht je (Besitzer, Hafen) | E | godot-gdscript-specialist | 1 h | S18-11 | Nice |
| S18-13 | GDD-Nachzug engpass: `kais_setzen` mit `besitzer` | E (nur GDD) | general-purpose als game-designer | 0,5 h | vorher `git status`; schreibt eine andere Session in `design/gdd/`, anhalten und melden | Should |
| S18-14 | `fracht/015` Wegplan neu rechnen genau einmal (Distanz 0 = unbekannt, TD 2026-12-14) | F | godot-gdscript-specialist | 1 h | keine | Must |
| S18-15 | `fracht/016` Besitz-Rückfall | F | godot-gdscript-specialist | 1 h | S18-14 | Should |
| S18-16 | `fracht/018` `ladung_holen` Grundablauf | F | godot-gdscript-specialist | 1 h | S18-15 | Should |
| S18-17 | `fracht/024` statische Prüfung | F | godot-gdscript-specialist | 1 h | S18-16 | Nice |
| S18-18 | `liniennetz/027` Architektur-Scan | N | godot-gdscript-specialist | 1 h | keine; schaltet `schiffe/015` frei | Must |
| S18-19 | `brennpunkte/002` Testgerüst BM-1 (M) | N | godot-gdscript-specialist | 2 h | S18-18 | Nice |
| S18-20 | `schiffe/013` Auswahl beim Senken | S | godot-gdscript-specialist | 1 h | keine | Must |
| S18-21 | `schiffe/015` Zuteilen, Überführung, Wendehafen | S | godot-gdscript-specialist | 1 h | S18-20, S18-18 | Should |
| S18-22 | `schiffe/016` Ankunft und Kai-Anfrage (AC-B1 `fehler_melden`) | S | godot-gdscript-specialist | 1 h | S18-21 | Should |
| S18-23 | Aufgabe: Notiz in `schiffe/019`: `kai_freigeben` vor dem Wechsel aus Am Kai | S (nur Story-Datei) | technical-director | 0,25 h | keine | Should |

### Nachrücker

| ID | Task | Dependencies |
|----|------|--------------|
| S18-N1 | `engpass/022` Invariante belegt (AC-B1 Rest aus engpass/010) | S18-01, Lesesicht „Schiff am Kai“ aus Schiffe |
| S18-N2 | `engpass/014` Alterssicherung | S18-11 |
| S18-N3 | `ereignisse/011` Kosten je Spieltag | S18-07 |
| S18-N4 | `schiffe/014` `zuteilung_vorschau` | S18-20 |
| S18-N5 | `host/021` Rückfallregel `low_processor_usage_mode` | `host/020` aus S18-G |

### Geräteblock S18-G (außerhalb der Kapazität, wartet auf V3)

`host/020`, `host/022`, `host/023` (Spikes); `fracht/029` AC-B1 (Gerätenachweis `c_max_us`, schließt `fracht/026` AC-B3); `simulationskern/043` Golden-Run; `spielstand/028`, `029`; `weltdaten/011`; Brückenlauf `journal_ersetzen`. `fracht/029` selbst ist erst nach `fracht/016` und `fracht/023` abschließbar (023 braucht 022, 022 braucht 020).

## Carryover

| Story | Grund |
|-------|-------|
| `fracht/026` | AC-B3 am Gerät, über `fracht/029` AC-B1 |
| `host/019`, `host/020`, `host/023` | in Sprint 17 nicht begonnen |
| `simulationskern/043`, `spielstand/028`, `029`, `weltdaten/011` | Geräteblock nicht gelaufen |

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| V1 kommt spät, S18-01 und engpass/022 stehen | mittel | hoch | Freigabe vor Sprintstart erbitten; Bahn K beginnt mit S18-02, S18-03 |
| Bahn H trägt Teile von drei Epics in `host.gd` | mittel | mittel | hart seriell; Systemseite zuerst in V und F |
| Kante N → S (`liniennetz/027` vor `schiffe/015`) | niedrig | mittel | S18-18 im ersten Slot |
| GDD-Nachzug kollidiert mit paralleler Session in `design/gdd/` | mittel | niedrig | `git status` vorher, anhalten und melden |
| Geräteblock fällt zum zwölften Mal aus; `fracht/026` bleibt offen | hoch | mittel | Termin V3 vor Sprintstart |

## Ausblick bis MVP

343 Stories, 223 Complete, **120 offen**.

- Mit 22 je Sprint (Sprint 17): 120 / 22 = 5,5, also **6 Sprints** (bis Sprint 23).
- Mit 17 je Sprint (Sprint 16): 7,1, also **8 Sprints** (bis Sprint 25).
- Mit 14 je Sprint (vorsichtig): 8,6, also **9 Sprints** (bis Sprint 26).

**Das ist eine Untergrenze mit geringer Sicherheit.** Fünf Feature-Epics haben ein GDD, aber noch keine Stories: Investitionen, Nachweis, Prognose, KI-Reederei, Test-Messung. Karte, Einstieg, Zeitraffer und Logbuch sowie Presentation haben noch kein Epic mit Stories. Bei 20 bis 30 Stories je Epic kommen 180 bis 270 Stories dazu, also weitere 8 bis 16 Sprints. Eine belastbare Zahl gibt es erst nach `/create-stories` für diese Epics.

## Definition of Done

- [ ] Must Have erledigt: S18-01, S18-05, S18-07, S18-10, S18-14, S18-18, S18-20
- [x] Alle Logic- und Integration-Stories mit grünen Tests; Suite 0 Fehler
- [ ] QA-Plan, Smoke-Check, `/team-qa sprint`
- [ ] `fracht/026` Complete nach S18-G oder ausdrücklicher Entscheidung des technical-director
- [ ] Retained Screenshot in `production/qa/evidence/` für jede Story mit sichtbarer Änderung
- [x] `story_graph.py` weiter 0 Zyklen

## Abschluss (2026-12-15)

**Sprintziel nicht erreicht.** `simulationskern/057` bleibt Ready, weil die Freigabe des ADR-0005-Nachtrags §3/§8 (V1) fehlt. `fracht/026` bleibt In Progress, weil der Geräteblock S18-G zum zwölften Mal nicht lief. Die Host-Verdrahtung von Ereignisse (`ereignisse/008` AC-B1) ist geliefert.

- **Bearbeitet und Complete:** **54 Story-Dateien** (Vorgabe „etwa 56“; gezählt aus dem Status der Story-Dateien zwischen `125937d5` und `b54fb8d1`). Gesamtstand 277 von 344 Complete (223 + 54).
- **Geplant und Complete (18):** ereignisse/008, 010, 011, 012; engpass/012, 013, 014, 019, 022; fracht/015, 016, 018, 024; liniennetz/027; brennpunkte/002; schiffe/013, 014, 015.
- **Vorgezogen und Complete (36):** brennpunkte/003 bis 010, 013, 014; engpass/016, 017, 018, 020, 021, 023, 027, 029; ereignisse/009, 013, 014, 015, 016; fracht/017, 019 bis 023; schiffe/030; wirtschaft/009, 014, 015, 016, 024, 025.
- **Nicht Complete:** simulationskern/057 (V1); schiffe/016 In Progress (AC-B1 Austritt gehört zu schiffe/017); host/019 In Progress (AC-2 am Gerät); host/022, 023 In Progress (Testbau bereit, Gerätenachweis offen); simulationskern/043 In Progress; fracht/029 Ready (hängt an der Schiffe-Kette); host/021 nicht begonnen (hängt an host/020).
- **Neu angelegt:** simulationskern/058 (Blocked, ADR-0005-Nachtrag §1 offen).
- **Aufgaben:** S18-13 erledigt (`888e64a2`, `8ac94903`); S18-23 erledigt (Notiz `kai_freigeben` in schiffe/019); S18-02 belegt über `tests/integration/schiffe/schiffe_startweg_test.gd` (schiffe/016 AC-B2); S18-03: `stammobjekt_vergeben` kommt in `tests/integration/simulationskern/simulationskern_gruendung_stammobjekt_test.gd` vor; ob dort der Fehlerweg geprüft wird, ist nicht einzeln nachgeprüft.
- **Suite:** Gesamtlauf des Koordinators am 2026-12-15: 2877 Tests, 0 Fehler, Exit 0 (Sprint 17: 2471).
- **Review:** unabhängig, technical-director, 2026-12-15: **APPROVED WITH NOTES**. HOCH: `LesesichtRegister.sicht()` liefert in Produktion null; `ladung_holen`, Wegplan, Schiffe-Sichten und die Engpass-Invariante sind im echten Kern unwirksam und nur über `lesesichten_setzen` in Tests belegt. MITTEL: fremde konkrete Klassen trotz ADR-0005 §8 (Brennpunkte, Fracht), kein systemweiter §8-Scan. NIEDRIG: flache Kopie in `fracht_lesesicht.gd:49`; GDD Fracht Z. 228 und Doc `fracht.gd:716` sagen F statt E; Kopierkosten in `schiffe_lesesicht.gd:48`. Alle Punkte sind in Sprint 19 eingeplant.
- **Sprintende-Befunde:** als Stories (`simulationskern/059` bis `061`, `host/024`, `025`, `weltdaten/028`, `029`, `schiffe/036`, `liniennetz/029`, `fracht/031`, `engpass/035`, `036`, `brennpunkte/019`, `020`) oder Aufgaben in `sprint-019.md`. `brennpunkte/011` ist gesperrt, bis ein ADR-0005-§7-Nachtrag geschrieben und freigegeben ist.
- **Graph:** 344 Stories, 6 Epic-Kanten, 0 Zyklen (vor dem Anlegen für Sprint 19).
- **Commits:** 67, von `125937d5` (ausschließlich) bis `b54fb8d1`.
- **Offen in der DoD:** Must Have unvollständig (S18-01); QA-Plan, Smoke-Check und `/team-qa` sind nicht gelaufen; `fracht/026` offen; Geräteblock nicht gelaufen.
- **Geschwindigkeit:** 54 Story-Dateien, davon 36 vorgezogen. Der Sprint hat den freien Vorrat abgearbeitet; die Zahl ist kein Maß für Sprint 19.
