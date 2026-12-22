# Story 004: Besuchsbeginn und Zustandsmaschine

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regeln 1, 2 und 9, States and Transitions, Edge Cases „Kern bleibt in Laden“, „Uhr vor der Spielzeit“, „reduzierte Bewegung im Lauf“, „Live → Nachholen im Besuch“)
**Requirement**: `TR-zeitraffer-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut die Zustandsmaschine Ruhe → Lauf / Warten / Aufholen / Einsetzen / Rückkehr / Logbuch als Darstellungszustand. Ein Lauf beginnt nur auf das Kern-Signal „Öffnen“, das 16 über `kern_status().oeffnen_seit` liest. Neue Welt, kurze Abwesenheit, Uhr vor Spielzeit und reduzierte Bewegung führen an Lauf vorbei. Die Übergänge, die andere Stories füllen (Tipp, Ende, Halbblatt), sind hier als Ereignisse der Maschine vorhanden und gegen Doubles getestet.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§3, `kern_status()` mit `oeffnen_seit`)
**ADR Decision Summary**: Das Signal „Öffnen“ und den Nachholfortschritt liest der Zeitraffer aus `kern_status()`. Keine Fassade „Besuchsdienst“ zwischen Kern und Zeitraffer. Reduzierte Bewegung führt wie ein Tipp zu `abmelden()`.
**ADR Version**: ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff API in der Maschine selbst. Den wirksamen Wert „Bewegung reduzieren“ erhält sie injiziert (Quelle: Story 012, ADR-0009 §7).

**Control Manifest Rules (this layer)**:
- Required: Kern-Status über `LesesichtPort.kern_status()`.
- Required: Reduzierte Bewegung: nur den wirksamen Wert lesen.
- Forbidden: Keine Fassade „Besuchsdienst“ zwischen Kern und Zeitraffer; kein Kern-Status über die Spielstand-Lesesicht.

---

## Acceptance Criteria

*From GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`, scoped to this story:*

- [ ] **AC-1** (Regel 1) GIVEN ein Spielstand mit `zuletzt_aktiv` = T, WHEN der Tab bei T + `besuch_pause_s` − 1 sichtbar wird, THEN gibt es weder Lauf noch Halbblatt. WHEN er bei T + 7 200 sichtbar wird, THEN ist der Zustand Lauf.
- [ ] **AC-2** (Regel 1) GIVEN ein leerer Speicher, WHEN eine neue Welt nach Live geht, THEN bleibt der Zustand Ruhe, ohne Lauf und ohne Halbblatt.
- [ ] **AC-32** GIVEN die Uhr steht vor der Spielzeit, THEN gibt es keinen Lauf. WHEN im Lauf reduzierte Bewegung eingeschaltet wird, THEN endet der Lauf wie bei einem Tipp.

---

## Implementation Notes

*Derived from ADR-0007 §3:*

- Ein „Öffnen“ ist ein neuer Wert von `kern_status().oeffnen_seit` gegenüber dem zuletzt gesehenen. Beim Öffnen gilt `abw_s` = Zielzeit − Spielzeit des geladenen Stands; Lauf nur bei `abw_s` ≥ `lauf_min_s` und ohne reduzierte Bewegung, sonst Aufholen (Kern nicht Live) oder Einsetzen (Kern Live).
- `abw_s` ≤ 0: kein Lauf; Rückkehr-Ansicht nur mit Einträgen (Story 015 prüft „kein Halbblatt“).
- Kern bleibt in Laden (Uhr-Rückfrage, ungültiger Stand): kein Lauf, warten auf Nachholen.
- Kern fällt im Besuch aus Live nach Nachholen: kein Lauf, weil kein neues „Öffnen“.
- Neue Welt: kein „Öffnen“, Zustand bleibt Ruhe (AC-2; ADR-0002 §15 liefert dazu `logbuch` leer, Story 007).
- Reduzierte Bewegung im Lauf: derselbe Übergang wie „Tipp“ (Abmelden in Story 005).
- Neues „Öffnen“ bei offenem Halbblatt oder Logbuch: schließt ohne Übergang, startet den Lauf, meldet kein „Ende der Rückkehr“ (die Meldung prüft Story 015, das Schließen des Logbuchs Story 016).
- Die Maschine hält nur Darstellungszustand; Kern und Uhr kommen über injizierte Ports (Fake-Kern im Test).

---

## Out of Scope

- Story 005: An- und Abmelden am Ereignisstrom, Aufholen bis Live.
- Story 006: Sichtbarkeit im Lauf.
- Story 013: Einsetz-Folge und „Ende“ an die Karte.

---

## Files

- `src/anzeige/zeitraffer/zeitraffer_zustand.gd`
- `tests/unit/zeitraffer/zeitraffer_zustand_test.gd`
- `tests/unit/zeitraffer/doubles/zr_zustand_kern_double.gd`
- `src/kern/kern.gd (KernStatus.oeffnen_seit beim Öffnen setzen, beim Verstecken -1)`
- `tests/integration/simulationskern/simulationskern_kern_besuch_fenster_test.gd (Fall test_zeitraffer004_…)`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/zeitraffer/zeitraffer_zustand_test.gd` — must exist and pass

**Status**: [x] Created and passing (2026-12-21)

---

## Dependencies

- Depends on: `production/epics/zeitraffer/story-001-regeldaten-laufdauer-und-zeitraffer-us.md`
- Unlocks: `production/epics/zeitraffer/story-005-abnehmer-am-ereignisstrom-und-tipp.md`, `production/epics/zeitraffer/story-006-sichtbarkeit-im-lauf-und-einmal-je-besuch.md`, `production/epics/zeitraffer/story-008-besuchsgrenze-gesehen-bis-und-neu-ab.md`

## Completion Notes
**Completed**: 2026-12-21
**Criteria**: 3/3 passing (AC-1, AC-2, AC-32)
**Deviations**: Kern-Ergänzung `KernStatus.oeffnen_seit` in `src/kern/kern.gd` außerhalb des Story-Umfangs (Platzhalter war nie gesetzt; Kern laut Koordinator frei, mit Test); /dev-story und /story-done von Hand in der Zeitraffer-Session (autonomer Auftrag des Nutzers vom 2026-12-21); kein separater /code-review-Lauf; Checkpoint `active.md` nicht ersetzt, weil mehrere Sessions ihn teilen
**Test Evidence**: tests/unit/zeitraffer/zeitraffer_zustand_test.gd (25 Fälle, grün); Kern-Fall in tests/integration/simulationskern/simulationskern_kern_besuch_fenster_test.gd (grün, ohne die Kern-Zeile nachweislich rot); Simulationskern-Suiten 920 Fälle grün
**Run result**: N/A — Zustandsmaschine ohne eigenen Bildschirm; sichtbar ab Story 011 und 014
**Reviewed by**: lean (QL-Gates übersprungen)

## Calls beyond the design
- Kern-Ergänzung außerhalb des Story-Umfangs: KernStatus.oeffnen_seit war ein nie gesetzter Platzhalter; der Kern setzt es jetzt beim Öffnen aus Pausiert und nach dem Laden auf die Uhrsekunde und beim Verstecken auf -1 (src/kern/kern.gd), sonst bliebe der Zeitraffer im Spiel immer in Ruhe · kept 2026-12-21
- abw_s = Uhr − snapshot.spielzeit_s im ersten Bild, das das Öffnen sieht; zielzeit_s = max(Spielzeit, Uhr); Uhr als injizierter UhrPort (zeitraffer_zustand.gd _oeffnen_auswerten). Risiko: rechnet der Kern vor diesem Bild schon nach, ist abw_s zu klein — der Kern rechnet bis zur Bestätigung der Zielzeit nicht · kept 2026-12-21
- Öffnen bei Kern in Laden wird aufgeschoben und nach dem Laden ausgewertet (oeffnen_wartet()) · kept 2026-12-21
- Der besitzende Knoten reicht den Snapshot in bild() herein; die Maschine ruft snapshot() nie selbst · kept 2026-12-21
- Neues Öffnen wirkt aus jedem Zustand, erst nach Ruhe, dann Auswertung · kept 2026-12-21
- Tipp bei Kern Live führt aus Lauf und Warten nach Einsetzen; Tipp in Einsetzen führt nach Rückkehr · kept 2026-12-21
- aus_rueckkehr wird erst nach dem Signal zustand_geaendert gelöscht (für Story 016) · kept 2026-12-21
- Reduzierte Bewegung wird bis Story 012 über bewegung_reduziert_setzen von außen gesetzt · kept 2026-12-21
- 2026-12-22: `abw_s` und `t0` zählen ab der Spielzeit vor der Kern-Scheibe des Öffnen-Bilds (`HostZeitraffer.vor_scheibe`, `ZeitrafferZustand.stand_vor_scheibe_setzen`). Vorher rechnete der Kern erst eine Scheibe, und das Blatt zeigte etwa „8 min“ statt „20 min“. Test `host_rueckkehr_zeiten_test.gd`. Beleg `production/qa/evidence/zeitraffer-gesten-zeiten-2026-12-22.md`.
