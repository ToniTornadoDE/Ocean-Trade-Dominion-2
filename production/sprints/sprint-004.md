# Sprint 4 — 2027-01-25 to 2027-02-07

> **PR-SPRINT:** übersprungen — Lean mode (`review_mode: lean` aus `modes.rigor: standard`). Es wurde kein Producer-Gate gestartet.
> **Milestone:** Es ist kein Milestone definiert (`production/milestones/` fehlt). Der Sprint ist allein gegen den Story-Backlog unter `production/epics/` geplant.
> **Risk Register:** Es gibt kein Risk Register (`production/risk-register/` fehlt). Die Risiken unten sind aus dem Inhalt dieses Sprints, aus Sprint 1 bis 3 und aus den offenen Punkten nach dem Abschluss von Sprint 3 abgeleitet.
> **QA Plan:** Für Sprint 4 gibt es noch keinen QA-Plan (vorhanden ist nur `production/qa/qa-plan-sprint-001-2026-12-12.md`). Phase-5-Antwort war [A], autonom nach der Empfehlung gewählt: `/qa-plan sprint` läuft vor Beginn der Umsetzung.
> **Planungsmodus:** Der Nutzer hat eigenständige Planung verlangt („Ja, Sprint 4“). Rückfragen dieses Laufs sind mit der Empfehlung beantwortet und nicht gestellt worden.
> **Story-Anzahl über dem Band:** Der Sprint plant 12 Stories (10 Must und Should, 2 Could). Das liegt über dem Band von `story_granularity: balanced` (6 bis 10). Die Größe wie in Sprint 3 hat der Nutzer ausdrücklich verlangt; Sprint 3 schaffte alle 12.
> **Auswahlregel:** Geplant sind nur Stories mit Status Ready, deren Abhängigkeiten im Abschnitt Dependencies am 2026-12-13 alle Complete sind. Eine Story, deren Text einen noch nicht gebauten Baustein fachlich voraussetzt (etwa den Weltdaten-Lader), gilt wie in Sprint 3 nicht als frei. Es gibt keine Ausnahme und keine Kette innerhalb des Sprints. Reihenfolge nach Schichten: zuerst alle freien Foundation-Stories (simulationskern, spielstand, weltdaten, host), danach Core.
> **Gerätepflicht:** Keine der 12 Stories braucht das iPhone. Es ist keine Story mit [iPhone] markiert und es gibt in diesem Sprint keinen Geräteblock.

## Sprint Goal

Sprint 4 öffnet die drei Wege, an denen die Foundation-Schicht als Nächstes hängt: Besitzer und Terminkalender im Simulationskern (Voraussetzung für das Kommando-Log), Fehlerinjektion, Datenprüfsumme und Wertbaum-Einbindung im Spielstand (Voraussetzung für Ladepipeline und Platzschreiben), Abdruck und WeltLeser in den Weltdaten (Voraussetzung für den Lader), dazu das erste Brücken-Skript für den `IdbAdapter`, den Einstieg ins Bauwerkzeug und die ersten zwei Core-Stories ohne offene Abhängigkeit.

## Vorbedingungen vor dem Sprintstart

| ID | Vorbedingung | Warum | Wer entscheidet |
|----|--------------|-------|-----------------|
| V1 | Ist-Personenzeit von Sprint 1 bis 3 in `production/hours.md` buchen (Umsetzung, `/code-review`, `/story-done`) und gegen die Schwelle 0,4 h je Story halten. Liegt sie darüber, fällt vor dem Sprintstart eine Entscheidung über den Umfang (`/estimate`), und dieser Plan wird mit `/sprint-plan update` angepasst. | Weiter offen aus Sprint 2 und 3. Die Stunden kann nur der Nutzer angeben. Ohne Buchung bleibt der Satz von 1 h je Story unkalibriert. | Nutzer |
| V2 | **ADR-0004-Nachtrag:** Listenschlüssel (`regionen`, `haefen`, `distanzen`, `schiffsklassen`) und `welt`-Mantel (Bündel mit `regeldaten_version`, Abschnitt `welt` mit eigenem Abdruck) festschreiben. | S4-05 (`weltdaten/story-003`) sortiert die Einträge „je Liste“ und muss wissen, welche Schlüssel Listen sind und wo der Abdruck liegt. S4-06 (`weltdaten/story-007`) baut `Regeldaten` mit dem Feld `welt`. Die Fixture `M` aus Sprint 3 hat keinen Mantel (Review-Notiz in `weltdaten/story-002`). Ohne Entscheidung bauen zwei Must-Stories auf einer Annahme. | Nutzer mit technical-director |
| V3 | **GDD Simulationskern, Formel `pruefsumme`:** „Systemschlüssel sortiert“ an die Systemordnung angleichen (`kern` zuerst, dann `Kern.SYSTEMORDNUNG`), wie es ADR-0005 §1, `simulationskern/story-014` und der Code tun. | S4-04 (`spielstand/story-008`) ruft in AC-05 die Kern-`pruefsumme` auf. Ein Review gegen das GDD meldet sonst einen falschen Befund. Auf Golden-Run-Werte wirkt der Widerspruch, sobald es welche gibt. | Nutzer mit game-designer |
| V4 | **ADR-0001-Nachtrag:** Zeit-API und die vier Port-Felder, vermutlich die vier Felder von `PlatzKopf` (`spielzeit_s`, `schema_version`, `regeldaten_version`, `journal_basis`) in die ADR aufnehmen. | Die Felder stehen nur im Code (`simulationskern/story-005`, „ADR nennt keine Felder“). S4-02 (`simulationskern/story-017`) arbeitet gegen ADR-0001 Entscheidung 1, S4-08 (`spielstand/story-007`) baut den Platz, der den Kopf trägt. | Nutzer mit technical-director |
| V5 | **ADR-0002-Nachtrag:** Format von `lesen_alle` und die 16-Byte-Journal-Schlüssel (Log-Index, dann Generation, je 8 Byte Big Endian, belegt in `production/qa/evidence/spielstand-pruefbruecke-schluessel.md`) festschreiben. | Gilt vor `spielstand/story-026` und `027`, nicht vor S4-07 (`story-025` öffnet nur und beansprucht). Der `FakeAdapter` aus Sprint 3 nennt 8-Byte-Schlüssel; S4-03 erweitert ihn und darf die Abweichung nicht festschreiben. | Nutzer mit technical-director |
| V6 | ADR-0003 §3 korrigieren: Quelle der Zeitzone (dort `Time.get_time_zone_from_system()`, umgesetzt `Date.getTimezoneOffset` in `host/story-005`). | Weiter offen aus Sprint 3 (dort V2). Keine Story dieses Sprints prüft gegen ADR-0003 §3; `spielstand/story-017` (Dateiname mit Zeitzonenversatz) wird sie treffen. | Nutzer mit technical-director |
| V7 | Schnittstelle der sichtbaren Fristen (`journal_frist_ms`, `platz_frist_ms`, `nachhol_sicherung_s`; Nachtrag zu ADR-0003 und ADR-0001) entscheiden. | Weiter offen aus Sprint 3 (dort V3). Gilt vor `host/story-014`, `spielstand/story-012` und `simulationskern/story-028`; keine davon ist in diesem Sprint. | Nutzer mit technical-director |

V2 und V4 gelten vor S4-05, S4-06, S4-02 und S4-08. Fehlen sie am Sprintstart, beginnen diese Stories nicht vor der Entscheidung, siehe Risiken.

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| Kern-, Spielstand-, Weltdaten- und Core-Stories S4-01 bis S4-06 und S4-08 bis S4-12 | None: Logik und Daten mit Unit-Tests unter `tests/unit/`, nichts zu zeigen außer Testläufen |
| Preset „Testbau“ in `export_presets.cfg` (für den Chromium-Smoke-Lauf von S4-07) | exists (`[preset.2]` `name="Testbau"`, aus `host/story-002`) |
| Testgerüst-Szene als Startpunkt im Testbau | exists (`tests/web/`, aus `host/story-002`) |
| Brücken-Skript `src/spielstand/adapter/idb_bruecke.js` und Smoke-Test `tests/web/bruecke_smoke.gd` | built by S4-07 (`spielstand/story-025`) |
| Ladeweg des Brücken-Skripts zur Laufzeit aus `res://` (`FileAccess.get_file_as_string` und `JavaScriptBridge.eval`) | exists als Beleg aus Sprint 3 (`production/qa/evidence/spielstand-pruefbruecke-schluessel.md`, auf Chromium und iPhone bestanden) |
| `src/spielstand/adapter/idb_bruecke.js` im exportierten Paket des Testbaus | **missing** — der Testbau hat `include_filter="tests/web/*"`. Eine `.js`-Datei ist keine Godot-Ressource und kommt vermutlich nur über den Include-Filter ins Paket (Annahme, vor S4-07 mit einem Testexport bestätigen). Das Prüfskript aus Sprint 3 lag deshalb unter `tests/web/`; der Ort aus `story-025` liegt außerhalb. Keine Story dieses Sprints ändert `export_presets.cfg`. Siehe Risiken. |
| Playwright-Plugin `playwright@claude-plugins-official` für den Chromium-Lauf | exists (in Sprint 3 für die Prüfbrücken benutzt) |

**Zum fehlenden Include-Filter:** Der Plan löst die Lücke nicht. Möglich sind drei Wege. Erstens eine Ready-Story nachziehen, die das Preset anpasst; im Backlog gibt es keine. Zweitens mit `/create-stories` eine kleine Host-Story „Include-Filter für Plattform-Skripte in Testbau und Spieler“ schreiben und vor S4-07 einplanen. Drittens das Ziel von S4-07 auf den Smoke-Lauf mit einem Skript unter `tests/web/` beschränken; das widerspricht aber der Regel im Control Manifest, nach der Plattformcode nur in `idb_adapter.gd` und `idb_bruecke.js` liegt. Empfohlen ist der zweite Weg. Er betrifft auch das Preset „Spieler“, das `include_filter=""` hat.

## Capacity

Die Kapazität ist wie in Sprint 1 bis 3 in **Personenstunden** gerechnet, nicht in Tagen (`production/estimates/mvp-estimate-2026-11-21.md`: 1 h je Story, Spanne 0,5 h bis 2 h). Die Spalte „Est. Days“ führt Stunden. Weil die Ist-Zeit von Sprint 1 bis 3 nicht gebucht ist (V1), bleibt der Satz unkalibriert bei 1 h je Story. S4-07 bekommt 1,5 h, weil sie einen Web-Export und einen Chromium-Lauf enthält.

- Total days: 2 Wochen zu je 8 h = **16 h**
- Buffer (20%): **3,2 h** für ungeplante Arbeit und Fehlerbehebung
- Available: **12,8 h**
- Geplant (Must Have + Should Have): **10,5 h** erwartet
  - Must Have: 6 × 1 h = 6,0 h
  - Should Have: 1 × 1,5 h + 3 × 1 h = 4,5 h
- Nice to Have: 2,0 h (2 × 1 h), aus den freien 2,3 h bis zur verfügbaren Kapazität, und nur, wenn Must und Should fertig sind
- Neue Stories: 12, über dem Band von `story_granularity: balanced` (6 bis 10), auf ausdrücklichen Wunsch des Nutzers
- Carryover: keine

Die Stunden laufen im Topf Bau und zählen gegen die 40 h von Prüfpunkt A (Zähler ab 2026-12-14, `production/hours.md`).

## Tasks

Die Reihenfolge der IDs ist die empfohlene Bearbeitungsreihenfolge innerhalb jeder Gruppe. Keine Story dieses Sprints hängt von einer anderen Story dieses Sprints ab, und die Dateilisten der Stories überschneiden sich nicht. Alle 12 können parallel laufen. Die Reihenfolge folgt deshalb nur der Schicht und der Zahl der freigeschalteten Stories.

### Must Have (Critical Path)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S4-01 | **Kritischer Pfad.** Besitzer, `quelle` und Eingriffs-ID — `production/epics/simulationskern/story-015-besitzer-quelle-und-eingriffs-id.md` | godot-gdscript-specialist | 1 h | simulationskern 002, 013 (Complete) | AC-22: Eingriffs-ID nur in Kommando und Log, jedes Objekt hat einen Besitzer; AC-23: Entität ohne gültigen Besitzer entsteht nicht, E steigt um 1; AC-56: Besitzer 255 und Laufnummer 2^23−1 ergeben `quelle` 2^31−1, weiteres Stammobjekt aus einem Ereignis entsteht nicht. Test: `tests/unit/simulationskern/simulationskern_kennungen_test.gd` |
| S4-02 | **Kritischer Pfad.** Terminkalender-Lauf und Sekundengrenze — `production/epics/simulationskern/story-017-terminkalender-und-sekundengrenze.md` | godot-gdscript-specialist | 1 h | simulationskern 011, 013, 016 (Complete); V4 | AC-03: Ereignisse feuern genau bei t1 und t2, dazwischen bleiben alle Systemabschnitte wortgleich; AC-06: bei `ereignisse_je_sekunde_max` + 2 Ereignissen laufen genau die Höchstzahl und beide Kommandos, zwei Ereignisse wandern mit unveränderter Phase, Quelle und Nummer. Schwelle aus der Datendatei (Klasse A). Test: `tests/unit/simulationskern/simulationskern_terminkalender_test.gd` |
| S4-03 | FakeAdapter — Einreihung und Fehlerinjektion — `production/epics/spielstand/story-005-fake-adapter-fehlerinjektion.md` | godot-gdscript-specialist | 1 h | spielstand 004 (Complete) | Überlappende Lese-Schreib-Transaktionen laufen nacheinander; je Auftrag einstellbar: Verzögerung, `onerror`, `onabort`, Schweigen, Halbschreiben, `speicher_voll`; ohne Datenbank scheitert das Öffnen, Protokoll zeigt 0 Schreibvorgänge; Abbruch lässt den Store bytegleich. Test: `tests/unit/spielstand/spielstand_fake_adapter_fehler_test.gd` |
| S4-04 | Datenprüfsumme über den ganzen Block — `production/epics/spielstand/story-008-datenpruefsumme.md` | godot-gdscript-specialist | 1 h | spielstand 006, simulationskern 014 (Complete); V3 | AC-06: `01 00 00 00 FF` mit n = 5 ergibt w = [5, 0, 1, 255], h1(1) = 1000008, Wert gleich `pruefsumme_ref.txt`; n = 4 und n = 5 verschieden; jede Einzelbyte-Änderung an `platz_st.bin` ändert den Wert; AC-05: Plätze, die sich nur in `verwaltung` oder `messung` unterscheiden, haben dieselbe Kern-`pruefsumme`. Die Referenz-Fixture entsteht extern, nicht aus der eigenen Implementierung. Test: `tests/unit/spielstand/spielstand_daten_pruefsumme_test.gd` |
| S4-05 | **Kritischer Pfad (Lader).** Abdruck mit Normalisierung und SHA-256 — `production/epics/weltdaten/story-003-abdruck-kodierung.md` | godot-gdscript-specialist | 1 h | weltdaten 001 (Complete); Wertbaum-Kodierer `src/gemeinsam/wertbaum/` (exists, simulationskern 001); V2 | `Abdruck.rechnen` liefert 64 Hex-Zeichen klein; `"65"` und `"65.0"` gleicher Abdruck, `"65.5"` bleibt Text; Reihenfolge in einer Liste ändert den Abdruck nicht; `regeldaten_version` und Abdruck-Eintrag zählen nicht mit; Helfer `mit_abdruck(roh)` unter `tests/fixtures/weltdaten/`. `HashingContext` gegen `docs/engine-reference/godot/` prüfen. Test: `tests/unit/weltdaten/weltdaten_abdruck_test.gd` |
| S4-06 | **Kritischer Pfad (Lader).** WeltLeser, Regeldaten-Objekt und `hat_kennung` — `production/epics/weltdaten/story-007-welt-leser.md` | godot-gdscript-specialist | 1 h | weltdaten 002, 006 (Complete); V2 | Aus verwürfeltem `M`: Kennungen aufsteigend, Distanzpaare (1,2), (1,3), (1,4), (2,3), (2,4), (3,4); Rückgaben sind Kopien, der Leser hat keine schreibende Methode; `hat_kennung(&"hafen", 4)` wahr, 5, 0 und unbekannte Art falsch; `distanz` und `feld` liefern Ganzzahlen. `@abstract` (4.5) und typisierte Rückgaben (4.7) gegen die Engine-Referenz. Test: `tests/unit/weltdaten/weltdaten_leser_test.gd` |

### Should Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S4-07 | Brücken-Skript — Datenbank öffnen, Beanspruchen und Wächter — `production/epics/spielstand/story-025-bruecke-oeffnen-beanspruchen.md` | godot-specialist | 1,5 h | spielstand 024 (Complete); Include-Filter für `src/spielstand/adapter/*.js` im Testbau (**missing**, siehe Goal Prerequisites) | Brücke öffnet `linienwerk_spielstand` mit `klein`, `journal`, `plaetze` und meldet `keine_datenbank`; Beanspruchen in einer Transaktion über drei Stores, Generation +1, beide Wächterkopien, Marke `ersetzen_offen` lesen und löschen; `durability: 'strict'` wo vorhanden; nur Übersetzung. Generationen über `DataView.getBigInt64`. Werte in Base64 (Beleg Brücke A), Laden zur Laufzeit aus `res://` (Beleg Brücke B). Evidenz: Chromium-Lauf über das Playwright-Plugin `playwright@claude-plugins-official` im Preset Testbau, `production/qa/evidence/spielstand-bruecke-oeffnen.md` |
| S4-08 | Wertbaum-Einbindung — Kodierfehler im Platzschreiben und int64 im Platz — `production/epics/spielstand/story-007-wertbaum-einbindung.md` | godot-gdscript-specialist | 1 h | spielstand 006, simulationskern 001 (Complete); V4 | AC-04 (Spielstand-Teil): gemischte Schlüssel oder ein Fließkommawert im Systemabschnitt lassen das Kodieren scheitern, das Platzschreiben gilt als gescheitert; AC-01 (im Platz): {"b": 2^62+1, "a": −1} kommt aus gebautem und gelesenem Platz bitgleich zurück. Test: `tests/unit/spielstand/spielstand_wertbaum_einbindung_test.gd` |
| S4-09 | Bauwerkzeug, Kartenlänge und Startwert einer Distanz — `production/epics/weltdaten/story-014-bau-kartenlaenge-startwert.md` | godot-gdscript-specialist | 1 h | keine | A (192, 102), K (160, 120), B (175, 160) ergibt `kartenlaenge` 6710, mit K = A die Sehne 6044; Pfadlänge aus zwei Bögen als `floor(x + 0,5)` nach der Summe; 6710 und 11650 ergeben `distanz_start` 67 und 117. Fließkomma nur im Werkzeug. Test: `tests/unit/weltdaten_bau/weltdaten_bau_kartenlaenge_test.gd` |
| S4-10 | Bauwerkzeug, Namensschlüssel und Texttabelle — `production/epics/weltdaten/story-020-bau-name-key.md` | godot-gdscript-specialist | 1 h | keine | Fehlender `name_key` bricht den Build mit Eintrag und Schlüssel ab; `"Hamburg"` und `"hafen-hamburg"` brechen ab, `"hafen.hamburg"` besteht; eine Änderung nur an der Texttabelle ändert Abdruck und `regeldaten_version` nicht. Test: `tests/unit/weltdaten_bau/weltdaten_bau_namen_test.gd` |

### Nice to Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S4-11 | Regeldaten von Engpass prüfen — `production/epics/engpass/story-001-regeldaten-pruefen.md` | godot-gdscript-specialist | 1 h | weltdaten 006 (Complete) | AC-1: bei `kapazitaet_max` 300 werden `stau_dauer_s` 21600, 9600, 9599 angenommen, nur 9599 warnt; AC-3: `umstieg_grenze_teu` 600 angenommen, 599 abgelehnt, alte Regeldaten bleiben; AC-4 (Warnung): `kurz_teu` 120 bei `kapazitaet_min` 120 warnt; Werte knapp außerhalb liefern Fehler mit Namen. Reine Prüffunktion, Weltwerte als Parameter. Test: `tests/unit/engpass/engpass_regeldaten_test.gd` |
| S4-12 | Sättigende Geldrechnung und Fehlerzähler-Senke — `production/epics/wirtschaft/story-002-saettigende-geldrechnung.md` | godot-gdscript-specialist | 1 h | simulationskern 002 (Complete) | 2^63−1−100 + 1000 ergibt 2^63−1, Senke zählt 1; −(2^63−1)+100 − 1000 ergibt −(2^63−1), Senke zählt 1; 2^63−1−100 + 100 ergibt genau 2^63−1, Senke zählt 0; 2^63−1 + 1 liefert 2^63−1, nicht negativ. Verhalten am Rand am Build 4.7.2 prüfen. Test: `tests/unit/wirtschaft/wirtschaft_geld_rechnung_test.gd` |

### Warum diese Reihenfolge

- **S4-01 und S4-02** schalten zusammen `simulationskern/story-018` (Kommando-Log) frei, von der `019`, `026`, `027` und `033` und damit fast der ganze restliche Kern abhängen. S4-01 schaltet außerdem `simulationskern/story-034`, `wirtschaft/story-006` und `schiffe/story-005` frei, S4-02 auch `simulationskern/story-023` und `wirtschaft/story-017`.
- **S4-03 und S4-04** schalten mit Spielstand 009 und 011 aus Sprint 3 die Ladepipeline `spielstand/story-010` frei. S4-03 schaltet dazu `012`, `019`, `020` und `022` frei, S4-04 auch `016` und `018`.
- **S4-05 und S4-06** schalten zusammen `weltdaten/story-008` frei, den ersten Lader-Schritt. Am Lader hängen `host/story-006`, `simulationskern/story-012` und die Regeldaten-Stories der Core-Epics (`liniennetz/story-001`, `schiffe/story-001`). S4-05 schaltet außerdem `weltdaten/story-004` und `021` frei.
- **S4-07** ist Should und nicht Must, weil ihre Folgestory `spielstand/story-026` ohnehin auf V5 wartet. Sie ist die erste Should-Story, weil sie den Weg zum `IdbAdapter` (`spielstand/story-027`) öffnet.
- **S4-08** schaltet mit S4-03 und Spielstand 011 `spielstand/story-012` (Platzschreiben) frei, dazu mit `010` die `014`.
- **S4-09 und S4-10** sind Foundation, schalten aber nur das Bauwerkzeug frei (S4-09: `weltdaten/story-015`, `016`, `018`, `019`; S4-10: nur `022`). Dessen Ende `weltdaten/story-026` ist blockiert, bis die Arbeit am GDD Karte und Netzdarstellung die Bögen festlegt. Sie stehen deshalb am Ende der Should-Gruppe. Sprint 3 hatte beide als erste Kandidaten für Sprint 4 genannt.
- **S4-11 und S4-12** sind die zwei Core-Stories. Unter den vier freien Core-Stories schalten sie im nächsten Sprint sofort je eine weitere frei: S4-11 die `engpass/story-002`, S4-12 mit S4-01 die `wirtschaft/story-006`. `fracht/story-001` und `liniennetz/story-003` sind auch frei, ihre Folgestories warten aber zusätzlich auf `LiniennetzApi` oder den Lader.

Bewusst nicht eingeplant:

- **Frei, aber über dem Band von 12 Stories:** `fracht/story-001` (Ladung, Kennung, Zustand) und `liniennetz/story-003` (Zustandsklasse der Linie). Sie sind die ersten Kandidaten für ein `/sprint-plan update`, falls Kapazität frei wird, oder für Sprint 5.
- **Nicht frei, weil der Text den Weltdaten-Lader verlangt:** `host/story-006` (Klasse-B-Lader), `simulationskern/story-012` (Lader für `R1`), `liniennetz/story-001`, `schiffe/story-001`. Der Lader entsteht erst mit `weltdaten/story-008` bis `010`. `simulationskern/story-035` verlangt ihn ebenfalls und wartet zusätzlich auf `033`.
- **Nicht frei aus demselben Grund:** `wirtschaft/story-001` folgt dem Muster von `liniennetz/story-001`, `schiffe/story-005` braucht Besitzer und `quelle` (nach S4-01), `fracht/story-002` braucht `LiniennetzApi`.
- **In-Sprint-Ketten**, die erst nach Stories dieses Sprints frei würden: `simulationskern/story-018` (nach S4-01, S4-02), `spielstand/story-010` (nach S4-03, S4-04), `spielstand/story-012` (nach S4-03, S4-08), `weltdaten/story-008` (nach S4-05, S4-06), `spielstand/story-026` (nach S4-07, dazu V5), `weltdaten/story-004` und `021` (nach S4-05). Die Auswahlregel lässt sie aus.
- **Host 007 bis 023:** hängen alle an `host/story-006` und sind nicht erreichbar. Damit gibt es in diesem Sprint keine freie Host-Story.
- **`simulationskern/story-021` (Architektur-Scan):** wartet auf `simulationskern/story-019`.

## Carryover from Previous Sprint

Keine. Alle 12 Stories aus Sprint 3 stehen in `production/sprint-status.yaml` auf `done` und in ihren Story-Dateien auf Complete. Die zwei Prüfbrücken S3-10 und S3-12 sind auch am iPhone gelaufen (Commit `6d13c57a`).

| Task | Reason | New Estimate |
|------|--------|-------------|
| — | — | — |

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| **Include-Filter fehlt (Goal Prerequisite missing).** `src/spielstand/adapter/idb_bruecke.js` kommt mit `include_filter="tests/web/*"` nicht ins Paket des Testbaus. Der Chromium-Lauf von S4-07 findet das Skript dann nicht unter `res://`. Das Preset Spieler hat dieselbe Lücke. | hoch | mittel | Vor S4-07 mit `/create-stories` eine kleine Host-Story für den Include-Filter schreiben und mit `/sprint-plan update` einplanen (siehe Goal Prerequisites). Ohne sie geht S4-07 als Carryover in Sprint 5. Kein Must hängt daran. |
| **ADR-0004 offen (V2).** Listenschlüssel und `welt`-Mantel fehlen. S4-05 und S4-06 sind Must und bauen sonst auf Annahmen, die `weltdaten/story-008` wieder umwerfen kann. | hoch | hoch | V2 in der ersten Sprintwoche entscheiden. S4-05 und S4-06 beginnen erst danach; bis dahin laufen S4-01 bis S4-04 und die Should-Stories. Ist V2 bis zur Sprintmitte (2027-01-31) nicht entschieden, gehen S4-05 und S4-06 als Carryover in Sprint 5, und `fracht/story-001` und `liniennetz/story-003` rücken nach. |
| **ADR-0001 offen (V4).** Zeit-API und die vier `PlatzKopf`-Felder stehen nur im Code. S4-02 und S4-08 werden gegen eine ADR geprüft, die die Felder nicht nennt. | mittel | niedrig | V4 vor S4-02 entscheiden. Bis dahin gilt der Code aus `simulationskern/story-005` (Entscheidung „kept 2026-12-13“); das Review nennt die Lücke und meldet sie nicht als Befund. |
| **`pruefsumme` im GDD widerspricht der Systemordnung (V3).** S4-04 ruft die Kern-`pruefsumme` auf. Ein Review gegen das GDD meldet „sortiert“ als Abweichung. | hoch | niedrig | V3 vor S4-04. Bis dahin gilt die Systemordnung (ADR-0005 §1, Drift-Wächter-Test gegen `Kern.SYSTEMORDNUNG`). |
| **ADR-0002 offen (V5).** Format von `lesen_alle` und 16-Byte-Journal-Schlüssel fehlen. S4-03 erweitert den `FakeAdapter`, der 8-Byte-Schlüssel nennt; `spielstand/story-026` und `027` brauchen beides. | mittel | mittel | S4-03 ändert das Schlüsselformat nicht und schreibt keine neue Annahme fest. V5 vor der Planung von `spielstand/story-026` (Sprint 5). Der Beleg für 16-Byte-Schlüssel liegt in `production/qa/evidence/spielstand-pruefbruecke-schluessel.md`. |
| **`rund_div` gegen Abschneiden (sk/022).** Die Engine Notes von `simulationskern/story-022` nennen `rund_div`, die AC verlangen Abschneiden; umgesetzt ist Abschneiden. Folgestories, die sich auf die Engine Notes berufen, könnten falsch runden. S4-12 nennt `rund_div` für spätere Divisionen. | mittel | niedrig | Die Engine Notes von `simulationskern/story-022` berichtigen (ADVISORY aus dem Code-Review). S4-12 baut nur Addition und Subtraktion und ist nicht betroffen. Das Review jeder Story mit Division prüft, ob die AC Runden oder Abschneiden verlangen. |
| **Fristen-Schnittstelle offen (V7).** Betrifft `host/story-014`, `spielstand/story-012` und `simulationskern/story-028`. | mittel | niedrig | Nicht in diesem Sprint. V7 vor der Planung einer dieser Stories entscheiden; `spielstand/story-012` ist der wahrscheinlichste Kandidat für Sprint 5. |
| **ADR-0003 §3 widerspricht dem Code (V6).** | hoch | niedrig | Keine Story dieses Sprints prüft dagegen. V6 vor `spielstand/story-017`. Bis dahin gilt der Code mit TR-messung-002 und ADR-0002 §6. |
| Die Schwelle von 0,4 h je Story ist weiter nicht gemessen (V1). `production/hours.md` hat keine Buchung für die Bauarbeit von Sprint 1 bis 3. Liegt die Ist-Zeit darüber, ist auch dieser Plan zu groß. | mittel | hoch | V1 vor dem Sprintstart schließen; die Stunden gibt nur der Nutzer an. Bei Überschreitung `/estimate` und `/sprint-plan update`; dann zuerst die Could-Stories, danach S4-10 und S4-09 verschieben. |
| **`HashingContext` und JSON-Zahlen.** S4-05 nutzt `HashingContext` (Verification Required (2) in ADR-0004), S4-11 liest eine JSON-Fixture, deren Zahlen als `float` ankommen. | mittel | niedrig | S4-05 prüft `HashingContext` gegen `docs/engine-reference/godot/` und einen Referenz-Hash. Die Prüffunktion von S4-11 nimmt nur `int`; wie die JSON-Fixture `E0` ohne Lader zu `int` wird, klärt `/dev-story`, nicht über `int()` auf einem `float`. |
| **Kern-Scan unvollständig.** Der Scan-Test prüft nicht ganz `src/kern/`. Neue Dateien aus S4-01 und S4-02 (`kennungen.gd`, `besitz.gd`, `ereignis_lauf.gd`) können verbotene Aufrufe enthalten, ohne dass ein Test anschlägt. | mittel | mittel | Code-Review von S4-01 und S4-02 prüft die neuen Dateien von Hand gegen das Control Manifest. Der vollständige Scan kommt mit `simulationskern/story-021`, die auf `story-019` wartet. |
| **Kern-Dateien parallel.** S4-01 und S4-02 haben getrennte Dateilisten, müssen aber vermutlich beide an `src/kern/kern.gd` angebunden werden (nicht geprüft; `kern.gd` steht in keiner der beiden Dateilisten). | niedrig | niedrig | Bei paralleler Arbeit S4-01 und S4-02 nacheinander mergen und vor jedem Commit `git log -5 --oneline` und `git status` prüfen. |
| **Keine ADR zur Web-Plattform** vor den Presentation-Epics. | hoch (später) | mittel | Weiter offen aus Sprint 3. Vor der Planung des ersten Presentation-Epics eine ADR zur Web-Plattform schreiben (`/architecture-decision`). Kein Sprint plant bis dahin Presentation-Stories. |
| **Kein Milestone und kein Risk Register.** Weiter offen aus Sprint 3. Risiken leben nur in den Sprint-Plänen; die Vorbedingungen wachsen von Sprint zu Sprint (Sprint 3: 4, Sprint 4: 7). | hoch | mittel | Vor Sprint 5 ein Milestone aus `.claude/docs/templates/milestone-definition.md` und ein Risk Register aus `.claude/docs/templates/risk-register-entry.md` anlegen. |
| Sprint 1 bis 3 wurden vor ihren Startdaten umgesetzt (Commits bis 2026-12-13). Velocity über Sprintdaten ist verzerrt. | hoch | niedrig | Velocity und Prüfpunkt A werden über `production/hours.md` gemessen, nicht über die Sprintdaten (hängt an V1). |
| 12 Stories liegen über dem Band von `story_granularity: balanced` (6 bis 10). | mittel | niedrig | Must und Should zusammen sind 10 Stories und 10,5 h, unter den verfügbaren 12,8 h. Die zwei Could-Stories kommen nur aus der Restzeit. |

## Dependencies on External Factors

- **Entscheidungen von Nutzer und technical-director** zu V2 (ADR-0004), V4 (ADR-0001), V5 (ADR-0002), V6 (ADR-0003 §3) und V7 (Fristen-Schnittstelle); von Nutzer und game-designer zu V3 (GDD `pruefsumme`).
- **Stundenbuchung** durch den Nutzer (V1).
- **Kein iPhone nötig.** Keine Story dieses Sprints braucht das Gerät. S4-07 läuft nur in Chromium über das Playwright-Plugin.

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
- [ ] Die Ist-Personenzeit von Sprint 1 bis 4 steht in `production/hours.md`
- [ ] V2 (ADR-0004) ist entschieden, bevor S4-05 und S4-06 schließen
- [ ] S4-07: Chromium-Protokoll liegt in `production/qa/evidence/spielstand-bruecke-oeffnen.md`, oder S4-07 steht wegen des fehlenden Include-Filters als Carryover mit Grund im nächsten Plan
