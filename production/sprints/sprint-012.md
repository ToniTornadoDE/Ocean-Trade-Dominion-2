# Sprint 12 — 2027-05-17 to 2027-05-30

> **PR-SPRINT:** übersprungen — Lean mode (`review_mode: lean` aus `modes.rigor: standard`). Es wurde kein Producer-Gate gestartet.
> **Milestone:** Es ist kein Milestone definiert (`production/milestones/` fehlt weiter). Der Sprint ist allein gegen den Story-Backlog unter `production/epics/` geplant.
> **Risk Register:** Es gibt kein Risk Register (`production/risk-register/` fehlt weiter). Die Risiken unten stammen aus diesem Sprint, aus Sprint 1 bis 11, aus dem Kern-Review von Sprint 11 und aus dem Lauf von `tools/produktion/story_graph.py`.
> **QA Plan:** Für Sprint 12 gibt es keinen QA-Plan. `/qa-plan sprint` läuft vor Beginn der Umsetzung (Option [A], Empfehlung).
> **Planungsmodus:** Eigenständige Planung wie in Sprint 5 bis 11, ohne Rückfragen (Nutzervorgabe: zügig weiter, jeweils die Empfehlung). Vorlage ist `production/sprints/sprint-011.md`.
> **Auswahl:** Grundlage ist `python3 -I tools/produktion/story_graph.py . --frei` am 2026-12-14 nach Commit `4db9e0b7`: 299 Stories, **18 Epic-Kanten, 0 Zyklen**, 23 freie Stories (davon 4 In Progress, 3 Blocked). Stand der Story-Dateien: 127 Complete, 4 In Progress, 5 Blocked, 163 Ready.
> **Neue Pflichtstories (Koordinator, Kern-Review Sprint 11):** S12-01 und S12-02 verweisen auf `spielstand/story-044` und `spielstand/story-045`. **Beide Story-Dateien gibt es noch nicht.** Sie werden vor dem Sprintstart mit `/create-stories` angelegt (Vorbedingung V1). Bis dahin sind die Pfade reserviert.
> **Abhängigkeiten innerhalb des Sprints:** `spielstand/story-032` (nach S12-01), `spielstand/story-033` (nach `spielstand/032`, gleiche Spielstand-Dateien), `fracht/story-006` (nach `fracht/005`). Jede steht in der Spalte Dependencies als „im Sprint“.
> **Priorisierung:** (1) Pfad zum lauffähigen Kern: Pflichtstories S12-01 (Live ist bis dahin blockiert) und S12-02, danach Spielstand `032`, `033` und `liniennetz/010` (Verdrahtung `kommando_pruefen` am Kern); (2) Simulationskern ohne `kern.gd` (`039`); (3) Fracht `005`, `003`, `006`; (4) Vorstufe `wirtschaft/005` für `wirtschaft/014`; (5) Schiffe `007` als Nachrücker; (6) Geräteblock S10-G aus Sprint 10 und 11.
> **Gerätepflicht:** Der Geräteblock S10-G braucht das iPhone. **Der Nutzer muss das iPhone dafür bedienen.** Browserläufe unter Chromium laufen über das Playwright-Plugin `playwright@claude-plugins-official`.

## Sprint Goal

Sprint 12 macht den Kern über einen Neustart hinweg lauffähig: Der Abschnitt `kern` (E, Besitz, Warteschlange) wird gespeichert und geladen, die Ladecodes L11 und L12 steuern Sperre und Gründung, und der Spielstand arbeitet mit dem Kern bei Sicherungspunkten und Journal-Log. Dazu prüft das Liniennetz seine Kommandos wirkungsfrei am echten Kern, Fracht bekommt Testgerüst, Abschnitt und Zielformel, und Wirtschaft die Formeln Zinsen, Tilgung und Kreditrahmen. Der Geräteblock S10-G kommt unverändert mit.

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| Story-Datei `spielstand/story-044` (Abschnitt `kern` speichern und laden) | **missing** — noch nicht angelegt (V1) |
| Story-Datei `spielstand/story-045` (Ladecodes L11, L12) | **missing** — noch nicht angelegt (V1) |
| `Kern.abschnitte_schreiben`, `AbschnittMigration`, `Spielstand.lade_stand_bauen` | exists (`src/kern/kern.gd`, Spielstand); erweitert durch S12-01 |
| `Laden.gescheitert()` | exists (`src/kern/laden.gd`); erweitert durch S12-02 |
| Testgerüst Simulationskern (FakeSpeicher, Testsysteme) | exists |
| Szene oder Startsetting | None: das Ziel ist mit Integrationstests headless belegt, es gibt nichts im Spiel zu zeigen |

Fixes für die fehlenden Story-Dateien: (a) vor dem Sprintstart mit `/create-stories` anlegen (Empfehlung), (b) S12-01 und S12-02 aus dem Ziel streichen und das Ziel auf Spielstand und Fachsysteme verengen.

## Vorbedingungen vor dem Sprintstart

| ID | Vorbedingung | Warum | Wer entscheidet |
|----|--------------|-------|-----------------|
| V1 | `spielstand/story-044` und `045` mit `/create-stories` anlegen. Inhalt laut Koordinator: siehe „Neue Stories“ unten. | Die Planung hat keine Story-Datei angelegt (kein vom Auftrag benannter Pfad). | Koordinator, Nutzer |
| V2 | Zwei ACs in bestehende Stories aufnehmen: (a) `simulationskern/story-050`: „Ein Zwischenstand-Fork zieht reproduzierbaren Zufall“; (b) AC-6-Test ohne Nachweis und ohne Fenster mit einer Folge von Ereignissen und Fehlern, Empfehlung als AC von `spielstand/story-044` (gleicher Vergleichslauf mit E > 0). | Auftrag aus dem Kern-Review von Sprint 11. Die Planung hat keine Story-Datei geändert. | Koordinator |
| V3 | Ist-Personenzeit von Sprint 1 bis 11 in `production/hours.md` buchen. | Weiter offen seit Sprint 2. | Nutzer |
| V4 | Ein Termin für den Geräteblock S10-G. Der Nutzer bedient das iPhone. | Sonst bleiben `spielstand/028`, `029`, `weltdaten/011` den sechsten Sprint In Progress. | Nutzer |
| V5 | Files-Abschnitte von `liniennetz/010`, `spielstand/032` und `044` um `src/kern/kern.gd` ergänzen. | Die ACs brauchen `kern.gd` (siehe Konflikte); die Files-Abschnitte nennen nur Testdateien. | technical-director |
| V6 | GDD-Lücke Einstieg Regel 2 und Spielstand Regel 11 (L11, L12) als offenen Punkt im GDD vermerken. | Teil von S12-02 laut Koordinator; `design/` war für diese Planung nicht freigegeben. | game-designer |

V1 blockiert S12-01 und S12-02 und damit S12-03. V2 blockiert den Sprintstart nicht. V5 muss vor S12-01 stehen.

## Neue Stories (Entwurf des Koordinators, Datei fehlt)

**`spielstand/story-044` — Abschnitt `kern` speichern und laden** (M, Pflicht, Vorbedingung für `spielstand/032`; Live ist blockiert, bis sie erledigt ist):
- `Kern.abschnitte_schreiben` schreibt den Abschnitt `kern` mit E, Besitz und Warteschlange.
- `AbschnittMigration` kennt den Schlüssel `kern`.
- `Spielstand.lade_stand_bauen` füllt `fehler_wert`, `besitz` und `schlange`.
- Test: ein Lauf mit Neuladen, geplanten Ereignissen und E > 0 gegen einen Lauf ohne Neuladen.
- Empfohlen (V2b): AC-6-Test ohne Nachweis und ohne Fenster mit einer Folge von Ereignissen und Fehlern.

**`spielstand/story-045` — Ladecodes L11 `woanders_geoeffnet` und L12 `lesen_gescheitert`** (S, Pflicht):
- `Laden.gescheitert()` erkennt beide Codes.
- L11 heißt gesperrt, die Gründung liefert −1.
- L12 heißt Laden gescheitert, die Gründung ist erlaubt.
- Die GDD-Lücke (Einstieg Regel 2, Spielstand Regel 11) wird als offener Punkt vermerkt.

## Capacity

Die Kapazität ist in **Personenstunden** gerechnet (Spalte „Est. Days“ führt Stunden), unkalibriert bei 1 h je S-Story und 2 h je M-Story, weil V3 offen ist. Sprint 11 hat elf von zwölf neuen Stories samt beiden Nachrückern geliefert; offen ist nur `spielstand/031`.

- Total: 2 Wochen zu je 8 h = **16 h**
- Buffer (20 %): **3,2 h**
- Available: **12,8 h**
- Must Have: 1 × 2 h + 5 × 1 h = **7,0 h**
- Should Have: 4 × 1 h = **4,0 h**
- Geräteblock S10-G: **1,5 h** (die Handzeit am iPhone zählt beim Nutzer)
- Summe: **12,5 h**, 0,3 h unter der verfügbaren Kapazität
- Nice to Have: 2 × 1 h = 2,0 h, **über der Kapazität**, nur als Nachrücker
- Neue Stories: 12 (davon 2 Nachrücker, 2 Story-Dateien fehlen noch), dazu Übertrag `spielstand/031` und Geräteblock

## Tasks

Bearbeitungsreihenfolge und Bahnen (siehe Datei-Hotspots):

- **Bahn K (`src/kern/kern.gd`, hart seriell, höchstens 3 Stories):** S12-01 → S12-03 → S12-05. Vorher muss der Übertrag `spielstand/031` aus Sprint 11 gemergt sein.
- **Bahn L (Ladeweg ohne `kern.gd`):** S12-02 parallel zu S12-01 (`src/kern/laden.gd`, `gruendung_ablauf.gd`); danach S12-04 (nach S12-03, gleiche Spielstand-Dateien).
- **Bahn P (Kern-Planer):** S12-07, unabhängig.
- **Bahn F (Fracht):** S12-06 und S12-08 parallel (getrennte Dateien), danach S12-09 (nach S12-06).
- **Bahn W (Wirtschaft):** S12-10, unabhängig.
- **Nachrücker:** S12-11 (Schiffe), S12-12 (Spielstand, nach S12-04). S10-G jederzeit, sobald V4 steht.

### Must Have (Critical Path)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S12-01 | **Kritischer Pfad (Pflicht, Kern-Review S11). Live ist blockiert, bis sie erledigt ist.** Abschnitt `kern` speichern und laden — `production/epics/spielstand/story-044-abschnitt-kern-speichern-und-laden.md` (**Datei fehlt, V1**) | godot-gdscript-specialist | 2 h | spielstand/030 (Complete); Übertrag `spielstand/031` gemergt (`kern.gd`); V1, V5 | Siehe „Neue Stories“: Abschnitt `kern` mit E, Besitz, Warteschlange; `AbschnittMigration` kennt `kern`; `lade_stand_bauen` füllt `fehler_wert`, `besitz`, `schlange`; Vergleichslauf mit Neuladen gleich Lauf ohne Neuladen |
| S12-02 | **Pflicht (Kern-Review S11).** Ladecodes L11 `woanders_geoeffnet` und L12 `lesen_gescheitert` — `production/epics/spielstand/story-045-ladecodes-l11-l12.md` (**Datei fehlt, V1**) | godot-gdscript-specialist | 1 h | spielstand/030, simulationskern/051 (Complete); V1, V6 | Siehe „Neue Stories“: `Laden.gescheitert()` erkennt beide Codes; L11 gesperrt, Gründung −1; L12 Gründung erlaubt; offener Punkt im GDD |
| S12-03 | Mit dem Kern — Sicherungspunkte (Nachholen, Verstecken) — `production/epics/spielstand/story-032-kern-sicherungspunkte.md` | godot-gdscript-specialist | 1 h | S12-01 (im Sprint, Koordinator); spielstand 011, 012, 030 (Complete); V5 | Wie in der Story-Datei |
| S12-05 | Prüfketten wirkungsfrei am Kern, Annahme und Phase 255 — `production/epics/liniennetz/story-010-pruefketten-wirkungsfrei-am-kern.md` | godot-gdscript-specialist | 1 h | liniennetz 006, 008, 009, simulationskern 011, 014, 018, 019 (Complete); nach S12-03 mergen (`kern.gd`); V5 | Wie in der Story-Datei; `kommando_pruefen` ist am `Kern` erreichbar (Verdrahtung über `KommandoDienst`), P, E, Zufallsindex und Log-Länge unverändert |
| S12-06 | Testgerüst Fracht: Fixtures, `ZW-Stub` und Doubles — `production/epics/fracht/story-005-testgeruest-fixtures-und-doubles.md` | godot-gdscript-specialist | 1 h | fracht 001, 002 (Complete); Epics laut Story (Skript: frei) | Wie in der Story-Datei; schaltet `fracht/006`, `009`, `010` frei |
| S12-08 | Abschnitt `fracht` Version 1 schreiben und lesen — `production/epics/fracht/story-003-abschnitt-schreiben-lesen.md` | godot-gdscript-specialist | 1 h | fracht 001, 002, simulationskern 001, 010 (Complete) | Wie in der Story-Datei |

### Should Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S12-04 | Mit dem Kern — Journal vor Wirkung, Log und Wiedergabe — `production/epics/spielstand/story-033-kern-journal-log.md` | godot-gdscript-specialist | 1 h | S12-03 (im Sprint, gleiche Spielstand-Dateien); spielstand 013, 030, simulationskern 014, 018, 027 (Complete) | Wie in der Story-Datei. Darf `kern.gd` nicht ändern; braucht sie es doch, wartet sie hinter S12-05 und Bahn K bleibt bei drei gleichzeitigen Stories |
| S12-07 | Rangfolge der Rechenarbeit in Live — `production/epics/simulationskern/story-039-rangfolge-der-rechenarbeit.md` | godot-gdscript-specialist | 1 h | simulationskern 009, 026, 033 (Complete) | Wie in der Story-Datei (`src/kern/rechen_planer.gd`) |
| S12-09 | Formel Ziel — `production/epics/fracht/story-006-formel-ziel.md` | godot-gdscript-specialist | 1 h | S12-06 (im Sprint); fracht 004, simulationskern 002, 003 (Complete) | Wie in der Story-Datei |
| S12-10 | Formeln Zinsen, Tilgung und Kreditrahmen — `production/epics/wirtschaft/story-005-formeln-zinsen-tilgung-kreditrahmen.md` | godot-gdscript-specialist | 1 h | wirtschaft 001, 003 (Complete) | Wie in der Story-Datei; Vorstufe für `wirtschaft/014` |

### Geräteblock (eine Aufgabe, Übertrag aus Sprint 10 und 11, unverändert)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S10-G | **Geräteblock iPhone. Der Nutzer bedient das iPhone.** (a) Golden-Run aufbauen und laufen lassen — `production/epics/simulationskern/story-043-golden-run.md`; (b) Gerätenachweis `production/epics/spielstand/story-028-tab-app-erkennung.md` (Brücke im Browser und als Home-Screen-App); (c) Handlauf AC 4 `production/epics/spielstand/story-029-web-testbau-adapter.md`; (d) Messlauf `production/epics/weltdaten/story-011-lader-startbudget-messung.md`; (e) Brückenlauf `journal_ersetzen` aus `idb_bruecke.js` (offen aus `spielstand/story-019`, kein AC) | godot-gdscript-specialist (Aufbau), Nutzer (Bedienung am Gerät) | 1,5 h | simulationskern 012, 023 (Complete); V4 | Golden-Run headless, Chromium und Safari am iPhone mit gleichem Ergebnis; je Nachweis Beleg in der Story-Datei und Screenshot in `production/qa/evidence/`. Chromium-Läufe über das Playwright-Plugin. Danach `/story-done` für 043, `spielstand/028`, `029`, `weltdaten/011` |

### Nice to Have (Nachrücker, über der Kapazität)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S12-11 | Modulhülle `Schiffe`, `SchiffeApi` und Anmeldung beim Kern — `production/epics/schiffe/story-007-modulhuelle-api-und-anmeldung.md` | godot-gdscript-specialist | 1 h | schiffe 005, simulationskern 008, 011, liniennetz 005, fracht 002 (Complete) | Wie in der Story-Datei; nutzt `modul_registrieren`, ändert `kern.gd` nicht |
| S12-12 | Mit dem Kern — Ersetzen nach Import — `production/epics/spielstand/story-034-kern-ersetzen.md` | godot-gdscript-specialist | 1 h | S12-04 (im Sprint, gleiche Spielstand-Dateien); spielstand 018, 019, 020, 030 (Complete) | Wie in der Story-Datei; kein Zugriff auf Kern-Interna, ändert `kern.gd` nicht |

### Bewusst nicht eingeplant

- **`wirtschaft/story-014`** (Stichtag, Schritte 1 bis 4): in diesem Sprint nicht erreichbar. Sie hängt an `wirtschaft/009` und `schiffe/030`; die Kette dahinter (`schiffe/030` ← `009`, `014` ← `012` ← `011` ← `liniennetz/022` ← `013`, `020`, `021`) braucht mehrere Sprints. Die Vorbedingung Klassen-Schlüssel (Klassen-ID → Schlüssel, Test Kaufmarke gegen Flotte) bleibt in der Story. Eingeplant ist nur die Vorstufe `wirtschaft/005` (S12-10).
- **`simulationskern/story-031`** (zweite Instanz, „woanders geöffnet“ in `kern_status()`) und **`041`** (Regelwechsel im Ladeweg): brauchen voraussichtlich `kern.gd`. Bahn K ist mit S12-01, S12-03, S12-05 voll. Kandidaten für Sprint 13; `031` passt fachlich zu S12-02 (L11).
- **`simulationskern/story-035`**: frei, „S, oberer Rand“, über der Kapazität.
- **`simulationskern/story-050`**: hängt weiter an `simulationskern/024` (Lücke L4). Bekommt laut Koordinator das AC „reproduzierbarer Zufall im Zwischenstand-Fork“ (V2a).
- `liniennetz/story-011`, `018`, `fracht/009`, `010`: frei bzw. mit S12-06 frei, über der Kapazität.

## Kanten

In dieser Planung wurde **keine Kante geändert und keine Story-Datei bearbeitet.** Vorschläge für eine spätere Runde (Muster: Vermerk im Abschnitt Dependencies, wie in Sprint 11):

| Story | Heute | Vorschlag | Grund |
|-------|-------|-----------|-------|
| `wirtschaft/story-009` | `wirtschaft/003`, `008`; „Aufrufer: `fracht/020`“ | `wirtschaft/003`, `008` | Das Skript zählt den Aufrufer als Abhängigkeit. AC-9, AC-11, AC-12 rufen `fracht_abgeliefert` direkt; die Ablieferung durch die echte Fracht ist schon `wirtschaft/026`. Danach wäre 009 frei. |
| `schiffe/story-008` | Epic `spielstand` (Wertbaum-Einbindung) | konkrete Spielstand-Stories | Epic `spielstand` hat offene Gerätestories (028, 029); die Kante sperrt die Schiffe-Kette ab 008. |
| `schiffe/story-010` | Epic `weltdaten` (`hat_kennung`) | `weltdaten`-Story mit `hat_kennung` | Epic `weltdaten` hat Blocked-Stories (023, 024, 026). |

## Versteckte Zyklen (Schritt 4)

**Kein versteckter Zyklus gefunden; kein AC als AC-Bn verschoben.** Geprüft:

- `wirtschaft/009` ↔ `fracht/020`: `fracht/020` hängt an `wirtschaft/008`, nicht an 009. Kein Zyklus, nur eine falsche Kante (siehe Kanten).
- `wirtschaft/014` ↔ `schiffe/030`: `schiffe/030` gibt Epic `wirtschaft` frei; die Schiffe-Kette 007 bis 014 hängt nicht an Wirtschaft-Stories. Kein Zyklus.
- `spielstand/032` ↔ S12-01: Die Abhängigkeit setzt der Koordinator fest; S12-01 braucht nichts aus 032.
- `liniennetz/010` ↔ Simulationskern: Die Verdrahtung nutzt `KommandoDienst` (simulationskern/018, Complete).

## Konflikte

### Neue Pflichtstories ohne Story-Datei

S12-01 und S12-02 stehen im Plan, obwohl die Dateien `spielstand/story-044` und `045` fehlen. Der Skill erlaubt sonst keine Story, die der Backlog nicht hält. Die Ausnahme folgt dem Auftrag des Koordinators; die Dateien entstehen über `/create-stories` (V1). Die Pfade sind reserviert, die Endung des Dateinamens kann `/create-stories` anders setzen; dann den Pfad in `production/sprint-status.yaml` nachziehen.

### `kern.gd` ohne Files-Angabe

Keine der Stories nennt `src/kern/kern.gd` im Abschnitt Files. Faktisch brauchen sie die Datei: S12-01 (`Kern.abschnitte_schreiben`), S12-03 (der Kern ruft `klein_schreiben` für `zuletzt_aktiv` und `zielzeit`), S12-05 (`kommando_pruefen` des Kerns; heute nur in `KommandoDienst` und `ZwischenstandAblauf`). Wie bei `spielstand/030` in Sprint 11: Files ergänzen (V5).

### AC-6-Test ohne Nachweis und Fenster

Der Koordinator verlangt ihn in einer „passenden Kern-Story“. `simulationskern/052` (AC-6) ist Complete. Empfehlung: als AC in `spielstand/044`, deren Vergleichslauf schon Ereignisse und E > 0 fährt (V2b).

### Offen aus Sprint 10 und 11 (Stand nicht geprüft)

- ADR-0005 §8 Port `UmlaufQuelle` (V5 aus Sprint 11); Control Manifest und ADR-0001/-0003 zu „Gründung aus Sichern hängt“; ADR-0002 Nachtrag `journal_ersetzen`.
- Lücke L4: `simulationskern/024` In Progress, `050` gesperrt.

### Datei-Hotspots in diesem Sprint

| Datei | Stories | Art | Regel |
|-------|---------|-----|-------|
| `src/kern/kern.gd` | Übertrag `spielstand/031`, dann S12-01, S12-03, S12-05 | **hart** | seriell in dieser Reihenfolge, nie parallel, höchstens drei Sprint-12-Stories |
| `src/kern/laden.gd`, `gruendung_ablauf.gd` | S12-02; S12-01 möglich (Ladeweg) | weich | S12-02 vor dem Merge von S12-01 rebasen |
| `src/kern/abschnitt_migration.gd` bzw. Migrationsort | S12-01 | weich | nur S12-01 |
| `src/spielstand/spielstand.gd`, `lade_pipeline.gd` | S12-01 (`lade_stand_bauen`), S12-03, S12-04, S12-12 | Abhängigkeit | S12-01 → S12-03 → S12-04 → S12-12 |
| `src/kern/rechen_planer.gd` | S12-07 | weich | nur S12-07 |
| `src/systeme/fracht/fracht.gd` | S12-08 | weich | nur S12-08 |
| `tests/fixtures/fracht_und_nachfrage/` | S12-06 (anlegen), S12-09 (nutzen) | Abhängigkeit | S12-06 → S12-09 |
| `src/systeme/fracht/formeln/ziel_wahl.gd` | S12-09 | weich | nur S12-09 |
| `src/systeme/wirtschaft/wirtschaft_formeln.gd` | S12-10 | weich | nur S12-10 |
| `src/systeme/schiffe/` | S12-11 | weich | nur S12-11 |

Vor jedem Commit `git log -5 --oneline` und `git status` prüfen; bearbeitet eine andere Session dieselbe Datei, anhalten und melden.

## Carryover from Previous Sprint

| Story | Reason | New Estimate |
|-------|--------|--------------|
| `spielstand/story-031` | Läuft noch in Sprint 11 (Test `spielstand_kern_neue_welt_test.gd` liegt ungetrackt im Arbeitsbaum) | Rest in Sprint 11; muss vor S12-01 gemergt sein |
| `simulationskern/story-043` | Geräteblock S10-G nicht gelaufen (V4) | in S10-G |
| `spielstand/story-028`, `029`, `weltdaten/story-011` | Gerätenachweis offen | in S10-G |
| Brückenlauf `journal_ersetzen` | Teil von S10-G | in S10-G |
| `simulationskern/story-024` | Lücke L4 offen | 0 h, nur geführt |

Die Übertragsstories behalten ihre bestehenden Einträge in `production/sprint-status.yaml`; der Sprint-12-Block legt sie nicht doppelt an.

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| Story-Dateien `spielstand/044`, `045` fehlen (Goal Prerequisite **missing**). | hoch | hoch | `/create-stories` vor dem Sprintstart (V1); sonst Ziel verengen. |
| S12-01 (M, 2 h) ist die Sperre für Live und für S12-03; Format des Abschnitts `kern` berührt Spielstand-Format und Migration. | mittel | hoch | Am ersten Tag beginnen; läuft S12-01 über 3 h, zuerst S12-10, dann S12-09 zurückstellen. |
| `kern.gd` als Engpass: Übertrag 031 → S12-01 → S12-03 → S12-05. | mittel | mittel | Feste Reihenfolge; Bahnen L, P, F, W laufen parallel ohne `kern.gd`. |
| S12-04 oder S12-12 brauchen doch `kern.gd`. | niedrig | mittel | Dann hinter S12-05; nie mehr als drei gleichzeitig. |
| `wirtschaft/014` bleibt mehrere Sprints gesperrt (Schiffe-Kette bis 030, falsche Kante an 009). | hoch | mittel | Kanten-Vorschläge zu `wirtschaft/009`, `schiffe/008`, `010` in Sprint 13 entscheiden. |
| Schiffe-Kette steht nach 007 an Epic-Kanten. | hoch | mittel | Wie oben. |
| Geräteblock fällt zum sechsten Mal aus. | hoch | mittel | Termin mit dem Nutzer vor Sprintstart (V4). |
| L4 offen: `simulationskern/024`, `050` gesperrt. | hoch | mittel | Entscheidung game-designer und technical-director. |
| Kein Milestone, kein Risk Register, kein QA-Plan seit Sprint 1; Personenzeit offen. | hoch | mittel | Wie in Sprint 11. |

## Dependencies on External Factors

- iPhone-Termin mit dem Nutzer (S10-G).
- Koordinator: Story-Dateien `spielstand/044`, `045` und die beiden ACs (V1, V2).

## Definition of Done for this Sprint

- [ ] All Must Have tasks completed
- [ ] All tasks pass acceptance criteria
- [ ] QA plan exists (`/qa-plan sprint`)
- [ ] All Logic/Integration stories have passing unit/integration tests
- [ ] Smoke check passed (`/smoke-check sprint`)
- [ ] QA sign-off report: APPROVED or APPROVED WITH CONDITIONS (`/team-qa sprint`)
- [ ] No S1 or S2 bugs in delivered features
- [ ] Design documents updated for any deviations (GDD-Lücke L11/L12 vermerkt)
- [ ] Code reviewed and merged
- [ ] Übertrag 031, S12-01, S12-03, S12-05 nacheinander auf `kern.gd` gemergt
- [ ] Live nach S12-01 entsperrt (Vergleichslauf mit Neuladen grün)
- [ ] S10-G: Belege und Screenshots in `production/qa/evidence/`, Chromium über das Playwright-Plugin
- [ ] `story_graph.py` zeigt 0 Zyklen
