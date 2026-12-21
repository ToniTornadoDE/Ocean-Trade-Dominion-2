# Story 005: Abnehmer am Ereignisstrom, Rechengrenze und Tipp

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regeln 3, 4 und 7, Zustand Aufholen)
**Requirement**: `TR-zeitraffer-002`, `TR-zeitraffer-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Zeitraffer meldet sich beim Lauf-Beginn mit `abonnieren(zeitraffer_us)` am echten `EreignisstromPort` an, meldet je Bild `t_lauf_melden(t_lauf)` und entnimmt mit `entnehmen(max_n)`. Ein Tipp meldet ihn ab; der Kern leert den Puffer und hebt die Grenze auf. Ist der Kern dann nicht Live, folgt Aufholen mit der Pille „Netz holt auf · {gerechnete Zeit} von {Zielzeit}“. Der Kern-Teil (Port, Puffer, Grenze) ist fertig (simulationskern/story-024, AC-80); diese Story bindet den Abnehmer an.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§3)
**ADR Decision Summary**: Abnehmer meldet sich mit `abonnieren(zeitraffer_us)` an, meldet je Bild `t_lauf`, entnimmt im Pull-Verfahren `entnehmen(max_n)` als `PackedInt64Array` mit 6 Werten je Eintrag. Tipp, Überspringen oder reduzierte Bewegung führen zu `abmelden()`; der Kern leert den Puffer und hebt die Grenze auf. Der Kern hängt nicht vom Zeitraffer ab.
**ADR Version**: ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `PackedInt64Array` als Rückgabe; Elemente lesen ohne Kopie je Eintrag. Kein Signal je Ereignis.

**Control Manifest Rules (this layer)**:
- Required: Zeitraffer über `EreignisstromPort`: `abonnieren(zeitraffer_us)`, je Bild `t_lauf_melden(t_lauf)`, `entnehmen(max_n)`; Tipp, Überspringen oder reduzierte Bewegung führen zu `abmelden()`.
- Forbidden: Der Zeitraffer entnimmt nie über ein Signal je Ereignis.
- Forbidden: Zeitraffer erhält nie eine Referenz auf `KommandoPort`.
- Guardrail: Ereignispuffer höchstens 3,1 MB.

---

## Acceptance Criteria

*From GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`, scoped to this story:*

- [ ] **AC-6** (Regel 4; Simulationskern AC-80) GIVEN `SZ` mit angemeldetem Abnehmer, WHEN der Lauf läuft, THEN liegt die Spielzeit des Kerns in jedem Bild höchstens eine Scheibe über `t_lauf`, und Prüfsumme und Zusammenfassungen am Ende gleichen dem Lauf ohne Abnehmer (Simulationskern AC-31).
- [ ] **AC-12** (Regel 7) GIVEN ein Lauf und der Kern nicht in Live, WHEN getippt wird, THEN ist der Abnehmer abgemeldet, der Puffer leer, der Zustand Aufholen, die Pille zeigt beide Weltzeiten, und bei Live folgt Einsetzen. GIVEN der Kern in Live, WHEN getippt wird, THEN folgt direkt Einsetzen.

---

## Implementation Notes

*Derived from ADR-0007 §3:*

- Reihenfolge je Bild: Snapshot holen, `t_lauf` aus der Lauf-Uhr (Story 002), `t_lauf_melden(t_lauf)`, `entnehmen(max_n)` und die Einträge bis `t_lauf` an den Streifen geben (Story 011). Nur Einträge mit Wert 3 = 1 werden Zeichen.
- `max_n` ist offen (EPIC.md). Als Wert der Regeldatei (Story 001) anlegen, Startwert in `/dev-story` begründen und als VORLÄUFIG markieren; nicht als Konstante.
- Tipp: `abmelden()`, eigener Rest-Puffer verwerfen, Zustand Aufholen (Kern nicht Live) oder Einsetzen (Live). Die Pille liest gerechnete Zeit und Zielzeit aus `kern_status()`.
- AC-6, Teil „Zusammenfassungen gleich“: Solange Story 010 die Zusammenfassungen nicht gebaut hat, prüft dieser Test nur Spielzeit-Grenze und Prüfsumme und vermerkt den Rest als offen bei Story 010 (AC-B1). Nichts erfinden.
- Integrationstest mit echtem Kern und `SZ`, Fake-Uhr, headless.

---

## Out of Scope

- Story 010: Logbuch-Zusammenfassungen und AC-B1.
- Story 012: Tipp-Eingabe an Karte und Streifen, Tasten, Live-Ansage.

---

## Files

- `src/anzeige/zeitraffer/zeitraffer_abnehmer.gd` (neu)
- `tests/integration/zeitraffer/zeitraffer_abnehmer_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/zeitraffer/zeitraffer_abnehmer_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/zeitraffer/story-002-gezeigte-zeit-halt-und-warte-hinweis.md`, `production/epics/zeitraffer/story-004-besuchsbeginn-und-zustaende.md`, `production/epics/simulationskern/story-024-ereignisstrom-puffer-und-ueberspringen.md`
- Unlocks: `production/epics/zeitraffer/story-011-lauf-streifen-und-karte-im-lauf.md`, `production/epics/zeitraffer/story-012-eingabe-im-lauf-tasten-ansage-und-reduzierte-bewegung.md`, `production/epics/zeitraffer/story-013-ende-und-einsetz-folge.md`
