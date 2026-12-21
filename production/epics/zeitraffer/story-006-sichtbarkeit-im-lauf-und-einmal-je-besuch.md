# Story 006: Sichtbarkeit im Lauf und Rückkehr einmal je Besuch

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regel 15, Regel 18a, Edge Cases „Tab im Lauf versteckt“ vor und nach `besuch_pause_s`)
**Requirement**: `TR-zeitraffer-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Wird der Tab im Lauf kurz versteckt, ruhen Lauf-Uhr und Rechnen (Kern Pausiert), und der Lauf läuft an derselben Stelle weiter. Länger versteckt: Das neue „Öffnen“ beendet den alten Lauf ohne Einsetz-Folge und startet einen neuen ab `t_lauf`; die Besuchsgrenze rückt nicht vor. Eine kurze Pause nach geschlossener Rückkehr-Ansicht zeigt kein zweites Halbblatt.

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform (§6 Sichtbarkeit); ADR-0007 (§3, `kern_status()`)
**ADR Decision Summary**: Versteckt ruft der Host im Callback `Kern.sichtbarkeit_setzen(false)`, der Kern geht nach Pausiert; sichtbar `sichtbarkeit_setzen(true)`, Nachholen mit neuer Zielzeit. Headless gibt es kein Sichtbarkeitssignal; Tests speisen es ein. Der Zeitraffer erfährt Pause und neues „Öffnen“ nur über `kern_status()`.
**ADR Version**: ADR-0003 2026-12-14; ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Sichtbarkeit kommt im Web über `JavaScriptBridge` im Host, nie im Zeitraffer. Die Lauf-Uhr zählt nur sichtbare Bildzeit.

**Control Manifest Rules (this layer)**:
- Required: Kern-Status über `LesesichtPort.kern_status()`.
- Forbidden: Darstellung nutzt `JavaScriptBridge` nie direkt.

---

## Acceptance Criteria

*From GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`, scoped to this story:*

- [ ] **AC-22** (Regel 15) GIVEN eine geschlossene Rückkehr-Ansicht, WHEN der Tab für `besuch_pause_s` − 1 Sekunden versteckt wird, THEN erscheint kein Halbblatt.
- [ ] **AC-28** GIVEN der Tab wird im Lauf für `besuch_pause_s` + 1 Sekunden versteckt, WHEN er wieder sichtbar wird, THEN beginnt ein neuer Lauf mit `t0` = letztes `t_lauf`, `gesehen_bis_s`, `neu_ab_s` und `kasse_neu_ab` stehen auf dem Wert vor dem abgebrochenen Besuch, und die Lesung `neu_ab_s`, aus der Kopf „Seit …“ und Block VERLAUF lesen, steht auf diesem Wert. *(Teil Anzeige von Kopf und VERLAUF → Story 014.)*

---

## Implementation Notes

*Derived from ADR-0003 §6 and ADR-0007 §3:*

- Pausiert (aus `kern_status()`): Lauf-Uhr ruht; `t_lauf` wird weiter gemeldet, ändert sich aber nicht.
- Neues „Öffnen“ im Lauf: alten Lauf ohne Einsetz-Folge beenden (Abmelden, dann neu abonnieren), neuer Lauf mit `t0` = zuletzt gerechneter Stand, wegen der Rechengrenze gleich `t_lauf`.
- `gesehen_bis_s` und `kasse_gesehen` rücken im Lauf nicht vor (Story 008); `neu_ab_s` := `gesehen_bis_s` beim neuen Öffnen ergibt deshalb den alten Wert.
- AC-28, Teil Kopf und VERLAUF: Der Test prüft die Lesung `neu_ab_s`, aus der Kopf und Block lesen (Story 014). Der Screenshot des Kopfs gehört zu Story 014.
- Integrationstest mit echtem Kern, Sichtbarkeit über das Testgerüst eingespeist, Fake-Uhr.

---

## Out of Scope

- Story 008: Regeln der Besuchsgrenze selbst.
- Story 014: Darstellung von Kopf und VERLAUF.

---

## Files

- `src/anzeige/zeitraffer/zeitraffer_zustand.gd` (geändert)
- `tests/integration/zeitraffer/zeitraffer_sichtbarkeit_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/zeitraffer/zeitraffer_sichtbarkeit_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/zeitraffer/story-005-abnehmer-am-ereignisstrom-und-tipp.md`, `production/epics/zeitraffer/story-008-besuchsgrenze-gesehen-bis-und-neu-ab.md`
- Unlocks: None
