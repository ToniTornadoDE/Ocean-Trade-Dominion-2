# Gate Check: Pre-Production → Production

**Date**: 2026-12-12
**Checked by**: gate-check skill (Koordinator-Session)
**Workflow**: standard · **Review mode**: lean · **qa.level**: standard · **team.size**: individual
**Director Panel**: technical-director (TD-PHASE-GATE: CONCERNS), producer (PR-PHASE-GATE: CONCERNS)

Panel: 2 von 4 (`workflow: standard` aus `modes.rigor: standard`). Die Sichten von Creative und Art wurden nicht eingeholt. Für das volle Panel `modes.rigor` auf `full` setzen.

## Required Artifacts: 2/2 Pflicht vorhanden, 4 von 9 Empfehlungen vorhanden

- [x] Epics in `production/epics/`: 9 Epics (Foundation: simulationskern, weltdaten, spielstand, host; Core: liniennetz, fracht, schiffe, engpass, wirtschaft) mit 290 Stories, davon 5 Blocked
- [x] Erster Sprint-Plan: `production/sprints/sprint-001.md` (10 Stories, 2026-12-14 bis 2026-12-27), dazu `production/sprint-status.yaml` und `production/qa/qa-plan-sprint-001-2026-12-12.md`
- [x] Alle MVP-GDDs vollständig: 20 GDDs mit allen Pflichtabschnitten; simulationskern, prognose und nachweis (`system_overrides: full`) mit allen 8 Abschnitten (`gdd-structure-check.sh`)
- [x] `docs/architecture/architecture.md`
- [x] Mindestens 3 Foundation-ADRs: 5 (ADR-0001, -0002, -0003, -0004, -0008)
- [x] Alle Foundation- und Core-ADRs Accepted: 8 von 8 Accepted (`adr-status.sh`)
- [x] Control Manifest (empfohlen): `docs/architecture/control-manifest.md`, Version 2026-12-12
- [x] UX-Specs (empfohlen): 8 Specs in `design/ux/`, alle mit `/ux-review`; Hauptbildschirm, Einstieg, Brennpunkt und Spielstand APPROVED, Panels, Kontor und Investieren nach Lauf 2 mit behobenen Blockern (Regel „höchstens ein Re-Review“)
- [ ] Art Bible vollständig (empfohlen): 4 von 9 Abschnitten, Status Draft; Sign-off übersprungen — lean mode (zählt nicht als fehlend)
- [ ] HUD-Dokument `design/ux/hud.md` (empfohlen): fehlt; `design/ux/hauptbildschirm.md` übernimmt die Rolle
- [ ] Entity-Inventory (empfohlen): fehlt
- [ ] Vertical Slice mit Build, Playtest und Bericht (empfohlen, nicht blockierend): fehlt

## Quality Checks

- [x] Tests: gdUnit4 über `tools/ci/run-tests.sh`, Exit 0 (noch kein Spielcode unter `src/`)
- [x] Sprint-Plan nennt echte Story-Pfade: alle 10 Pfade existieren; Abhängigkeiten von `host/story-004` und `simulationskern/story-008` auf die echten Vorgänger gesetzt
- [x] Alle ADRs mit Engine Compatibility und ADR Dependencies (TD per Grep geprüft)
- [x] Keine offene Architekturfrage in Foundation oder Core; zwei Zeilen in `architecture.md` sind veraltet (WebKit-Rollback, Phase des KI-Zugs) und werden nachgezogen
- [~] Kohärenz GDDs, Architektur, Epics: für Foundation und Core belegt; Lücken in der Matrix von ADR-0005 §8 (siehe Concern 2)
- [~] Spaß des Kern-Loops: nur durch `prototypes/linienwerk-tiefe-concept/REPORT.md` belegt (PROCEED, Hypothese PARTIALLY CONFIRMED, eine externe Person); das gebaute Design hat keinen Playtest
- [ ] Vertical Slice komplett: nicht gebaut — CONCERNS laut Gate-Regel, kein FAIL
- [?] Kern-Fantasie durch unvoreingenommene Person beschrieben: nicht bewertet (creative-director nicht im Panel); nicht als bestanden gezählt

## Blockers

Keine.

## Concerns

1. **Umfang weit über der Schätzung (PR).** 290 Stories für 9 von 21 Epic-Bereichen gegen 120 geschätzte für das ganze MVP; die Foundation allein hat 137 Stories gegen 39 bis Prüfpunkt A. Deckel, Stopp und Prüfpunkt A halten nur bei deutlich unter 1 h Personenzeit je Story, und das ist ungemessen. 12 MVP-Systeme haben noch kein Epic.
2. **Lücken im Core-Vertrag (TD).** In der Matrix von ADR-0005 §8 fehlen `UmlaufQuelle` (Liniennetz liest `umlauf_s` bei Schiffe), Fracht → Engpass `wert_ersatz`, die Teilwirkung `schiffszahl_setzen` der Investitionen und der Leseweg Engpass → Fracht-Lesesicht. Es fehlen eine Regel für Konstruktor-Zyklen (Engpass ↔ Schiffe, Liniennetz ↔ Schiffe), ein Hook für Schritt 9 der Ladefolge und die Festlegung des Testordners. Frist: Nachtrag zu ADR-0005 vor dem ersten Core-Sprint; der Hook und der Testordner möglichst vor S1-05.
3. **Fristen in sichtbarer Zeit ohne ADR-Schnittstelle (TD).** `journal_frist_ms`, `platz_frist_ms` und `nachhol_sicherung_s` misst der Host, wirken aber im Kern und im Spielstand. Vor Sprint 1 festlegen, dass `UhrPort` unverändert bleibt; den Nachtrag zu ADR-0003 und ADR-0001 vor `host/story-014` schreiben.
4. **Kein Story-Satz für Prüfpunkt A, Prognose-Epic fehlt (PR).**
5. **Buchhaltung lückenhaft (PR).** `production/hours.md` endet am 2026-12-06, das Ende von Technical Setup ist nicht gesetzt; der Zähler für Prüfpunkt A kann nicht laufen. Vor dem Sprintstart schließen.
6. **WebKit-Rollback-Spike nicht eingeplant (TD, PR).** Spielstand 001 bis 003 sperren das Spielstand-Epic; scheitern sie, wird ADR-0002 wieder geöffnet. Spätestens in Sprint 2, mit dem Preset `testbau` davor.
7. **Architektur im Build unerprobt, kein Vertical Slice, kein Playtest des gebauten Designs (TD, PR).** Risiko später Kurswechsel im Design.
8. **Weder Milestone-Datei noch Risk Register (PR).**
9. **UX-Fristen „vor `/create-epics`“ überschritten (PR).** Offene Fragen wie HB-OQ-4 und HB-OQ-5 hängen an der fehlenden ADR zum Web-Plattform-Bündel; sie betreffen erst die Presentation-Epics.
10. **Grenzwerte der Revisionsklauseln fehlen (TD, PR).** Nur D5 hat eine Schwelle. Zeile 192 der MVP-Schätzung und der letzte Absatz der Messliste nennen die Kern-ADR noch Proposed.
11. **Empfohlene Artefakte fehlen.** Art Bible 4 von 9, kein Entity-Inventory, kein eigenes HUD-Dokument.
12. **Blockierte Stories.** Weltdaten 023 bis 025 tragen eine veraltete Begründung; Weltdaten 026 hängt am MVP-Datenbestand aus Karte und Netzdarstellung, für die es kein Epic gibt.

## Recommendations

1. Vor dem Sprintstart am 2026-12-14: Ende von Technical Setup setzen (Vorschlag 2026-12-13) und `production/hours.md` ab 2026-12-06 nachtragen.
2. Schwelle für die Neuberechnung nach Sprint 1: Liegt die gemessene Personenzeit über etwa 0,4 h je Story, ist vor Sprint 2 eine Entscheidung über den Umfang fällig (`/estimate`).
3. Sammelnachtrag zu ADR-0005 (Status bleibt Accepted): fehlende Matrixpfade, Zyklusregel mit zwei Phasen (`apis_verdrahten(register)` nach dem Bau aller Systeme, vor `ableiten`, genau einmal), Hook `nach_laden(ladekontext)` für Schritt 9, Testwurzel plus Epic-Name als Testordner.
4. Story-Satz für Prüfpunkt A markieren und das Prognose-Epic früh anlegen.
5. Sprint 2 mit Spielstand 001 bis 003 als Must Have, davor `host/story-002` (Preset `testbau`).
6. Schlanke Milestone-Datei mit A, B, C, Deckel und Stopp sowie ein Risk Register.
7. `architecture.md` (zwei veraltete Zeilen), Messliste Z.51 und MVP-Schätzung Z.192 nachziehen; Grenzwerte je Revisionsklausel vor Prüfpunkt A eintragen.
8. UX-Fristen auf „vor den Presentation-Epics“ umschreiben; HB-OQ-4 und HB-OQ-5 an die ADR zum Web-Plattform-Bündel hängen.
9. Weltdaten 023 bis 025 auf echte Story-Pfade umstellen.
10. Vertical Slice oder Playtest des ersten spielbaren Builds an Prüfpunkt A oder B; creative-director bewertet die Kern-Fantasie.

## Chain-of-Verification

- Könnte ein Concern ein Blocker sein? Concern 1 (Umfang) wäre ohne die festgeschriebene Neuberechnung nach Sprint 1 NOT READY (PR). Bleibt CONCERNS unter dieser Bedingung.
- Löst sich der Concern in der nächsten Stage? Concerns 2, 3 und 5 haben Fristen vor bestimmten Stories bzw. vor dem Sprintstart; sie wachsen, wenn sie liegen bleiben.
- FAIL zu CONCERNS geschönt? Nein: Der Vertical Slice wurde nicht gebaut, laut Gate-Regel CONCERNS; Pflichtartefakte vorhanden; Tests grün.
- [TOOL ACTION] `production/hours.md`: letzte Buchung „Prüfpunkt A, ab Setup-Ende 0“ — bestätigt Concern 5.
- [TOOL ACTION] Grep Blocked-Status in `production/epics`: 5 Stories — bestätigt die Angabe; MVP-Schätzung Z.192 nennt die Kern-ADR noch Proposed — bestätigt Concern 10.
- Zusammen blockierend? Nur, wenn Empfehlung 1 und 2 nicht vor bzw. nach Sprint 1 umgesetzt werden.

### Verdict: CONCERNS

### Accepted Risks

Der Nutzer hat am 2026-12-12 alle 12 Concerns oben als Risiken angenommen und den Wechsel nach Production freigegeben. Bedingungen und Entscheidungen derselben Antwort:

- Concerns 1 bis 12 — accepted by the user, 2026-12-12.
- Neuberechnung nach Sprint 1 mit verbindlicher Schwelle: Liegt die gemessene Personenzeit über 0,4 h je Story, fällt vor der Planung von Sprint 2 eine Entscheidung über den Umfang.
- Ende von Technical Setup: 2026-12-13. `production/hours.md` wird ab 2026-12-06 nachgetragen (Concern 5 wird damit vor dem Sprintstart geschlossen, nicht nur angenommen).
- Nachtrag zu ADR-0005 (Status bleibt Accepted) vor S1-05: fehlende Matrixpfade, Zyklusregel in zwei Phasen, Hook `nach_laden` für Schritt 9, Testordner gleich Testwurzel plus Epic-Name; dazu die Festlegung, dass `UhrPort` für die sichtbaren Fristen unverändert bleibt.
