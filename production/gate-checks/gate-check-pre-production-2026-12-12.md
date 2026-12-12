## Gate Check: Technical Setup → Pre-Production (zweiter Lauf)

**Date**: 2026-12-12
**Checked by**: gate-check skill (Hauptsession), `workflow: standard`, `qa.level: standard`, `review_mode: lean`, `team.size: individual`
**Stand**: Commit 9acce390 (CI grün, Run 49025372625)
**Voriger Lauf**: `gate-check-pre-production-2026-12-10.md`, Verdikt FAIL (Blocker B1: alle ADRs Proposed)

### Required Artifacts: 9/9 present (standard)
- [x] Engine gewählt: Godot 4.7.2 (`CLAUDE.md`, `.godot-sdk/`)
- [x] `project.yaml`: engine, naming und performance gesetzt (`draw_call_limit: null`, `memory_ceiling_mb: 512` als Annahme, siehe Bedenken)
- [x] Foundation-ADRs: 8 ADRs, davon 5 Foundation (0001 Kern, 0002 Spielstand, 0003 Host, 0004 Regeldaten, 0008 Test); **alle Accepted (2026-12-11)**, ADR-0001, -0003 und -0006 mit Klausel „Messung an Prüfpunkt A“, ADR-0002 mit Klausel „WebKit-Rollback-Test“
- [x] Engine-Referenz `docs/engine-reference/godot/`
- [x] Test-Framework: `tests/unit/`, `tests/integration/` (leer)
- [x] CI `.github/workflows/tests.yml` (GdUnit4, Godot 4.7.2), letzte Läufe grün
- [x] Beispieltest `tests/unit/testgeruest/`
- [x] `docs/architecture/architecture.md`
- [x] `/architecture-review` im Modus full: `architecture-review-2026-12-11.md`, Verdikt CONCERNS, mit Nachtrag zum Re-Review; Blocker I1–I5 und R1 behoben

Empfohlen bei `standard`, alle vorhanden: Art Bible §1–4, sieben UX-Specs (Approved), `design/accessibility-requirements.md`, `design/ux/interaction-patterns.md`, `docs/architecture/requirements-traceability.md` (216 von 242 gedeckt).

Workflow-Katalog Technical Setup (`artifact-check.sh --phase technical-setup`): 7/7 PRESENT, NO_CHECK 0. Das Control Manifest liegt vor (`docs/architecture/control-manifest.md`, Version 2026-12-12), ADR-Widersprüche bereinigt (337bd122, 9acce390).

### Quality Checks: 8/9 passing
- [x] ADRs decken Kernsysteme ab (Simulation, Speicher, Host und Schleife, Daten, Module, Prognose, Darstellung und Eingabe, Test)
- [x] Naming-Regeln und Budgets gesetzt (zwei Budgets ungemessen, siehe Bedenken)
- [x] Alle ADRs haben „Engine Compatibility“ und „GDD Requirements Addressed“ und nennen Godot 4.7.2
- [x] Keine veraltete Engine-API (Review 2026-12-11; `duplicate_deep()` seit 337bd122 nach Engine-Referenz)
- [x] HIGH-RISK-Domänen in `architecture.md` den ADRs zugeordnet
- [x] Null Foundation-Lücken (15 geplante Anforderungen gehören zu Presentation)
- [x] Kein Zyklus zwischen ADRs (`adr-dep-graph.sh`: kein `CYCLE`, keine unausgefüllte Abhängigkeit)
- [x] Tests: CI mit GdUnit4 grün
- [~] Integrationstests: `tests/integration/` leer (TD)

### Director Panel Assessment

Technical Director: **CONCERNS**
Alle Pflichtartefakte liegen vor, alle ADRs Accepted, kein Zyklus, keine veraltete API; B1 geschlossen. Bedenken: Budgets teils ungemessen, drei ADRs hängen an Revisionsklauseln für Prüfpunkt A, `tests/integration/` leer, ADR-0003 deckt das Web-Plattform-Bündel nur zum Teil (Zoom, Safe Area, Bildschirmtastatur, AccessKit, Schriftskalierung, Offline und PWA fehlen; laut `architecture.md` vor den Presentation-Epics fällig). Für Foundation und Core vertretbar.

Producer: **CONCERNS**
B1 geschlossen; Umfang, Budget und Stopp-Datum tragen den Eintritt (Design 18,5 von 90 h, Bau 5,1 von 300 h, Setup 3,0 von 35 h). Lücken in der Buchhaltung: `production/hours.md` seit 2026-12-06 nicht nachgetragen; Ende von Technical Setup nicht festgelegt, obwohl Prüfpunkt A erst ab dann zählt; `mvp-estimate-2026-11-21.md` Z.192 nennt noch „Proposed“; mehrere UX-Fragen tragen die Frist „vor `/create-epics`“.

Panel: 2 von 4 (`workflow: standard`). Creative und Art wurden nicht befragt; dafür `modes.rigor: full` oder `modes.workflow: full` setzen.

### Blockers
Keine.

### Concerns
1. **Web-Plattform-Bündel ohne ADR** (TD): sperrt die Presentation-Epics, nicht Foundation und Core.
2. **Wer `zuletzt_aktiv` schreibt** (TD): ADR-0003 §6 lässt den Host beim Verstecken „Platz und `zuletzt_aktiv`“ über `SpeicherPort` sichern; das Manifest (Z.80) lässt den Kern über `klein_schreiben` schreiben. Vor der Kern-Story klären.
3. **R3, dritter Web-Preset für den Testbuild** (TD): Der Abbruchtest am iPhone erreicht heute kein Preset. Vor der ersten Spielstand-Story in ADR-0003 §1 eintragen.
4. **Rahmenwerte der Revisionsklauseln** (TD): Ohne feste Grenzwerte je Klausel lässt sich „außerhalb des Rahmens, dann Superseded“ nicht entscheiden. In `production/estimates/pruefpunkt-a-messliste.md` je Klausel festlegen.
5. **Ungemessene Budgets** (TD): `draw_call_limit: null`, `memory_ceiling_mb: 512` als Annahme; `performance.enforce: warn` beibehalten.
6. **Leere Integrationstests** (TD): Für `simulationskern`, `prognose` und `nachweis` (Stufe full) Pflicht ab der ersten Story, die Kern und Spielstand zusammenführt.
7. **Buchhaltung** (Producer): Stunden ab 2026-12-06 21:40 fehlen; Ende Technical Setup und Topf für Manifest, Epics und Stories fehlen.
8. **UX-Fristen „vor `/create-epics`“** (Producer): EI-UX-OQ-13, -15, -16, -17, HB-OQ-12, BP-OQ-12, BP-OQ-6, SP-OQ-3 u. a. Wortlaut auf „vor den Presentation-Epics“ ändern oder vorher schließen; sonst verstößt schon `/create-epics layer: foundation` gegen den Wortlaut.

### Recommendations
1. `/create-epics` nur für Foundation und Core; Presentation erst nach Accepted der ADR zum Web-Plattform-Bündel (TD 1, Producer 6).
2. Stories bis Prüfpunkt A an Schätzzeile 2 ausrichten (47 h: Kern, Weltdaten, Netz minimal, Spielstand, Prognose) (Producer 6).
3. WebKit-Rollback-Test als frühe Spike-Story vor die übrige Spielstand-Arbeit (TD 4).
4. Review-Befunde I6–I12, E7–E10, K1, K2, A1 und V8–V14 je einer Ziel-Story oder einem Epic zuordnen (TD 8).
5. Fristen von OQ-PJ-1 und der 100-ms-Sonde auf B oder C legen oder in die Messliste A aufnehmen (Producer 4).
6. `mvp-estimate-2026-11-21.md` Z.192 auf Accepted mit Revisionsklausel nachziehen (Producer 5).
7. Sprint- oder Bauplan bis Prüfpunkt A vor dem ersten Sprint anlegen (Producer 7).
8. Nicht versioniertes `design/gdd/production/` löschen oder ignorieren (Producer 8).

### Verdict: CONCERNS
Alle Pflichtartefakte und Qualitätsprüfungen sind erfüllt, B1 ist geschlossen, beide Direktoren melden CONCERNS ohne Blocker. Kein Prüfpunkt ist NOT ASSESSED. Die Stage bleibt **Technical Setup**, bis der Nutzer die Bedenken ausdrücklich annimmt.

Chain-of-Verification: 5 Fragen geprüft, davon 2 mit Werkzeug (Fundstelle `zuletzt_aktiv` im Manifest Z.80 bestätigt; Frist „vor `/create-epics`“ in acht Design-Dateien bestätigt). Keine Bedenken ist für sich ein Blocker für Foundation und Core; zusammen verlangen sie eine Reihenfolge (Klärungen 2 und 3 vor den betroffenen Stories, Bündel-ADR vor Presentation). Verdikt unverändert.

### Accepted Risks
Der Nutzer hat am 2026-12-12 alle acht Bedenken (Concerns 1–8 oben) ausdrücklich angenommen und den Wechsel der Stage auf **Pre-Production** freigegeben:
1. Web-Plattform-Bündel ohne ADR — angenommen, 2026-12-12
2. Schreiber von `zuletzt_aktiv` widersprüchlich — angenommen, 2026-12-12
3. R3, dritter Web-Preset fehlt — angenommen, 2026-12-12
4. Rahmenwerte der Revisionsklauseln fehlen — angenommen, 2026-12-12
5. Ungemessene Budgets — angenommen, 2026-12-12
6. Leere Integrationstests — angenommen, 2026-12-12
7. Buchhaltung in `production/hours.md` — angenommen, 2026-12-12
8. UX-Fristen „vor `/create-epics`“ — angenommen, 2026-12-12
