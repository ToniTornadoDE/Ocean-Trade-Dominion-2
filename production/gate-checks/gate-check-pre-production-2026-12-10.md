## Gate Check: Technical Setup → Pre-Production

**Date**: 2026-12-10
**Checked by**: gate-check skill (Hauptsession), `workflow: standard`, `qa.level: standard`, `review_mode: lean`, `team.size: individual`
**Stand**: Commit bf7062e7 (CI grün, Run 48635970499)

### Required Artifacts: 9/9 present (standard)
- [x] Engine gewählt: Godot 4.7.2 (`CLAUDE.md`, `.godot-sdk/`)
- [x] `project.yaml`: engine, naming und performance gesetzt (`draw_call_limit: null`, siehe Bedenken)
- [x] Foundation-ADRs: 8 ADRs, davon 5 Foundation (0001 Kern, 0002 Spielstand, 0003 Host, 0004 Regeldaten, 0008 Test); alle Proposed
- [x] Engine-Referenz `docs/engine-reference/godot/`
- [x] Test-Framework: `tests/unit/`, `tests/integration/` (nur Platzhalter)
- [x] CI `.github/workflows/tests.yml` (GdUnit4, Godot 4.7.2), letzter Lauf grün
- [x] Beispieltest `tests/unit/testgeruest/testgeruest_lauf_test.gd`
- [x] `docs/architecture/architecture.md`
- [x] `/architecture-review` im Modus full: `architecture-review-2026-12-07.md`, Verdikt CONCERNS

Empfohlen bei `standard`, alle vorhanden: Art Bible §1–4, sieben UX-Specs (alle Approved), `design/accessibility-requirements.md` (Stufe „Standard, Touch-Zuschnitt“), `design/ux/interaction-patterns.md`, `docs/architecture/requirements-traceability.md`.

Nicht in der Gate-Datei, im Workflow-Katalog aber Pflicht für Technical Setup: `docs/architecture/control-manifest.md` fehlt (`artifact-check.sh`: ABSENT).

### Quality Checks
- [x] Alle ADRs haben „Engine Compatibility“ und „GDD Requirements Addressed“ und nennen Godot 4.7.2
- [x] Keine veraltete Engine-API (Review 2026-12-07; Nachträge danach ohne neue API, TD)
- [x] HIGH-RISK-Domänen in `architecture.md` behandelt oder mit Termin geführt
- [x] Null Foundation-Lücken (Review 2026-12-07; TD hat die 15 „geplant“-Anforderungen Presentation-Systemen zugeordnet)
- [x] Kein Zyklus zwischen ADRs (`adr-dep-graph.sh`: 17 Kanten, keine unausgefüllte Abhängigkeit)
- [x] Tests: CI mit GdUnit4 grün
- [~] Review-Frische: Seit dem Review 13 Commits mit Änderungen an 13 GDDs, ADR-0002, ADR-0007, ADR-0008, `architecture.md` und `tr-registry.yaml` (TD Bedenken 1)

### Director Panel Assessment

Technical Director: **CONCERNS**
Alle Pflichtpunkte erfüllt, kein Blocker. Bedenken: veralteter Review (Kopf `LWSS` mit Sicherungszeit ungeprüft: Uhrweg, Bytegleichheit, Registry-Nachträge vom 2026-12-09); alle ADRs Proposed; Control Manifest fehlt; 21 teilweise gedeckte Anforderungen; Web-Plattform-Bündel ohne ADR; `draw_call_limit` und `memory_ceiling_mb` ungemessen; `tests/integration/` leer; Befund E1 in ADR-0001 unberichtigt.

Producer: **NOT READY**
Umfang, Budget und Stopp-Datum tragen den Eintritt (Design etwa 25 bis 31 von 90 h, davon 18,5 h gebucht). Blocker B1: Alle acht ADRs sind Proposed; `/create-stories`, `/story-readiness`, `/dev-story` und `/create-epics` sperren damit jede Story. ADR-0001, ADR-0003 und ADR-0006 werden erst mit Messungen an Prüfpunkt A Accepted, und diese Messungen brauchen gebaute Stories. Die Entscheidung vom 2026-11-23 („Bau bis A stützt sich auf den Entwurf“) kennen die Werkzeuge nicht.

Panel: 2 von 4 (`workflow: standard`). Creative und Art wurden nicht befragt; dafür `modes.rigor: full` oder `modes.workflow: full` setzen.

### Blockers
1. **B1 (Producer): Zirkulärer Weg zum ersten Bau.** Schließen durch eine Entscheidung des Nutzers:
   (a) ADR-0004, ADR-0005, ADR-0007 und ADR-0008 freigeben (nach einem neuen Architektur-Review, TD Bedenken 1);
   (b) für ADR-0001, ADR-0002, ADR-0003 und ADR-0006 entweder Accepted mit Revisionsklausel (Messung an A bzw. WebKit-Rollback-Test; bei Abweichung Superseded) oder Bau bis A ausdrücklich als Spike außerhalb der Story-Pipeline.

### Recommendations
1. `/architecture-review full` vor dem ersten Accepted (TD 1): Uhrweg der Sicherungszeit in ADR-0002, Wortlaut Bytegleichheit, Registry-Nachträge und Quellzeile der Matrix.
2. `production/hours.md` ab 2026-12-06 21:40 nachtragen und Wochenabgleich ausführen (Producer 1).
3. Ende von Technical Setup und Topf für Control Manifest, Epics und Stories in `production/hours.md` festlegen (Producer 2).
4. Fristen von OQ-PJ-1 und der 100-ms-Sonde auf B oder C legen oder in die Messliste A aufnehmen (Producer 3).
5. `/create-control-manifest` nach den ersten Accepted-ADRs, vor `/create-stories` (TD 3, Producer 4).
6. `/create-epics` zuerst nur für Foundation und Core; UX-Fragen (EI-UX-OQ-13, -15 bis -17, HB-OQ-12, BP-OQ-12, OQ-PJ-2 bis -5) vor den Presentation-Epics (Producer 5).
7. Offene Fragen aus „Was vor Accepted noch fehlt“ (Review) schließen, acht Zeilen in `architecture.md` nachtragen (TD 4).
8. Web-Plattform-Bündel als ADR vor den Presentation-Epics (TD 5); Schätzung um diesen Posten ergänzen (Producer 6).
9. `draw_call_limit` und `memory_ceiling_mb` aus dem ersten Bau-Profil setzen (TD 6).
10. ADR-0001 Befund E1 (Packed-Array-Setter 4.5+ gegen 4.7) beim nächsten Bearbeiten berichtigen (TD 8).
11. Widerspruch Workflow-Katalog (Control Manifest Pflicht in Technical Setup) gegen Gate-Datei in der Studio-Pflege bereinigen (TD 3).
12. Untracked `design/gdd/production/` löschen oder ignorieren (Producer 8).

### Verdict: FAIL
Ein Director meldet NOT READY; nach Abschnitt 4b ist das Verdikt mindestens FAIL. Die Artefakte und Qualitätsprüfungen der Gate-Datei sind erfüllt; der Blocker ist der fehlende Weg vom Proposed-Status zur ersten Story. Die Stage bleibt **Technical Setup**.

### Entscheidung des Nutzers zu B1 (2026-12-10)
Weg „Accepted mit Revisionsklausel“: Zuerst läuft ein neuer `/architecture-review full`. Danach werden alle acht ADRs dem Nutzer zur Freigabe vorgelegt. ADR-0001, ADR-0003 und ADR-0006 tragen die Klausel „Messung an Prüfpunkt A“, ADR-0002 die Klausel „WebKit-Rollback-Test“; liegt ein Messwert außerhalb des Rahmens, wird die ADR per Superseded ersetzt. Danach `/create-control-manifest` und erneuter Gate-Check.
