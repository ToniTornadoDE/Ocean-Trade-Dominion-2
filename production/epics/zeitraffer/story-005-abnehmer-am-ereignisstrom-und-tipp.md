# Story 005: Abnehmer am Ereignisstrom, Rechengrenze und Tipp

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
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

- [ ] **AC-6** (Regel 4; Simulationskern AC-80) GIVEN `SZ` mit angemeldetem Abnehmer, WHEN der Lauf läuft, THEN liegt die Spielzeit des Kerns in jedem Bild höchstens eine Scheibe über `t_lauf`, und die Prüfsumme am Ende gleicht dem Lauf ohne Abnehmer (Simulationskern AC-31). *(Teil „Zusammenfassungen gleich“ → Story 010, AC-B1.)*
- [ ] **AC-12** (Regel 7) GIVEN ein Lauf und der Kern nicht in Live, WHEN getippt wird, THEN ist der Abnehmer abgemeldet, der Puffer leer, der Zustand Aufholen, beide Weltzeiten für die Pille liegen vor (Darstellung der Pille: Story 011), und bei Live folgt Einsetzen. GIVEN der Kern in Live, WHEN getippt wird, THEN folgt direkt Einsetzen.

---

## Implementation Notes

*Derived from ADR-0007 §3:*

- Reihenfolge je Bild: Snapshot holen, `t_lauf` aus der Lauf-Uhr (Story 002), `t_lauf_melden(t_lauf)`, `entnehmen(max_n)` und die Einträge bis `t_lauf` an den Streifen geben (Story 011). Nur Einträge mit Wert 3 = 1 werden Zeichen.
- `max_n` ist offen (EPIC.md). Als Wert der Regeldatei (Story 001) anlegen, Startwert in `/dev-story` begründen und als VORLÄUFIG markieren; nicht als Konstante.
- Tipp: `abmelden()`, eigener Rest-Puffer verwerfen, Zustand Aufholen (Kern nicht Live) oder Einsetzen (Live). Die Pille liest gerechnete Zeit und Zielzeit aus `kern_status()`.
- AC-6, Teil „Zusammenfassungen gleich“: gehört zu Story 018 (AC-B1). Dieser Test prüft Spielzeit-Grenze und Prüfsumme. Nichts erfinden.
- Integrationstest mit echtem Kern und `SZ`, Fake-Uhr, headless.

---

## Out of Scope

- Story 018: Logbuch-Zusammenfassungen im Kern und AC-B1; Story 010: Übernahme ins Logbuch.
- Story 012: Tipp-Eingabe an Karte und Streifen, Tasten, Live-Ansage.

---

## Files

- `src/anzeige/zeitraffer/zeitraffer_abnehmer.gd`
- `src/anzeige/zeitraffer/zeitraffer_regeln.gd`
- `src/anzeige/zeitraffer/lauf_uhr.gd`
- `assets/data/darstellung/zeitraffer_regeln.json`
- `tests/integration/zeitraffer/zeitraffer_abnehmer_test.gd`
- `tests/unit/zeitraffer/zeitraffer_regeln_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/zeitraffer/zeitraffer_abnehmer_test.gd` — must exist and pass

**Status**: [x] Created and passing (2026-12-21)

---

## Dependencies

- Depends on: `production/epics/zeitraffer/story-002-gezeigte-zeit-halt-und-warte-hinweis.md`, `production/epics/zeitraffer/story-004-besuchsbeginn-und-zustaende.md`, `production/epics/simulationskern/story-024-ereignisstrom-puffer-und-ueberspringen.md`
- Unlocks: `production/epics/zeitraffer/story-011-lauf-streifen-und-karte-im-lauf.md`, `production/epics/zeitraffer/story-012-eingabe-im-lauf-tasten-ansage-und-reduzierte-bewegung.md`, `production/epics/zeitraffer/story-013-ende-und-einsetz-folge.md`

## Completion Notes
**Completed**: 2026-12-21
**Criteria**: 2/2 passing (AC-6, AC-12; Darstellung der Pille aus AC-12 an Story 011 übergeben)
**Deviations**: /dev-story und /story-done von Hand in der Zeitraffer-Session (autonomer Auftrag des Nutzers vom 2026-12-21); kein separater /code-review-Lauf; Checkpoint `active.md` nicht ersetzt, weil mehrere Sessions ihn teilen
**Test Evidence**: tests/integration/zeitraffer/zeitraffer_abnehmer_test.gd (6 Fälle, grün, gegen den echten Kern; Gegenprobe mit gekapptem t_lauf rot); 3 neue Fälle in tests/unit/zeitraffer/zeitraffer_regeln_test.gd; Zeitraffer-Suiten 86 Fälle grün
**Run result**: N/A — Abnehmer ohne eigenen Bildschirm; Streifen und Pille zeichnet Story 011
**Reviewed by**: lean (QL-Gates übersprungen)

## Calls beyond the design
- An den Kern geht der ungekappte F2-Wert (LaufUhr.t_ungekappt()), nicht das auf t_fertig gekappte gezeigte t_lauf: sonst beginnt der Kern im Halt keine Scheibe mehr (Ereignisstrom.t_lauf_erreicht prüft spielzeit_s >= t_lauf) und der Lauf hängt in Warten. Der Wortlaut von GDD Regel 3 („gemeldet wird das gezeigte t_lauf“) braucht dafür eine Anpassung, an den Koordinator gemeldet · kept 2026-12-21
- max_n heißt strom_max_n, Wert 512, Bereich 64 bis 4096, VORLÄUFIG (Rechnung: ~67 600 Einträge in 5 s bei ereignisse_pro_tag 26 000, ~446 je Bild bei 30 fps); gehört in die Tuning Knobs der GDD · kept 2026-12-21
- Pille liest gerechnete Zeit aus snapshot.spielzeit_s und Zielzeit aus ZeitrafferZustand.zielzeit_s, weil KernStatus beide Felder nicht hat · kept 2026-12-21
- ZeitrafferAbnehmer.bild() ruft ZeitrafferZustand.bild(); An- und Abmelden hängen am Signal zustand_geaendert · kept 2026-12-21
- Filter Wert 3 = 1 als statische Funktion nur_zeichen() für Story 011; eigene Konstante WERTE_JE_EINTRAG = 6 · kept 2026-12-21
- Im Host läuft Kern.bild() vor dem _process der Darstellung; im Bild des Öffnens rechnet der Kern eine Scheibe ohne Abnehmer. Die Lösung im Host ist offen (Story 006/013) · kept 2026-12-21
- 2026-12-22: Der Lauf geht auch ohne Tipp nach Aufholen, wenn der Kern am Ziel in Nachholen steht (GDD Regel 10, AC-12 in der Fassung vom 2026-12-22). Umsetzung und Tests in Story 013.
