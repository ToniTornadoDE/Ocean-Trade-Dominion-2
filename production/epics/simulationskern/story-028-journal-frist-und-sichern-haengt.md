# Story 028: Journal-Frist und „Sichern hängt“

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 11 und 17; Edge Cases „Bestätigung eines Journal-Eintrags bleibt aus“)
**Requirement**: `TR-kern-003`, `TR-kern-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bleibt die Bestätigung eines Journal-Eintrags länger als `journal_frist_ms` (2000, vorläufig) aus, geht der Kern nach Pausiert, schreibt nicht mehr und meldet „Sichern hängt“. Die Frist misst der Host in sichtbarer Zeit; im Test liefert `FakeSichtbarkeit` und ein Fake-Fristgeber das Ergebnis. Dasselbe gilt für den kleinen Eintrag mit der Zielzeit.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§3, §9); ADR-0003: Host, Hauptschleife und Web-Plattform (§6, Fristmessung)
**ADR Decision Summary**: `journal_frist_ms`, `platz_frist_ms` und `nachhol_sicherung_s` misst der Host nur in sichtbarer Zeit mit `Time.get_ticks_msec()`; der Kern bekommt das Ergebnis, er misst nicht selbst.
**ADR Version**: 2026-12-12 (ADR-0002, ADR-0003)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Kern darf keine Uhr lesen. Der Host meldet je Iteration den Stand der sichtbaren Zeit mit `Kern.sichtbare_zeit_setzen(ms: int)` (ADR-0003 §6, ADR-0001 Port-Tabelle Zeile `UhrPort`, Nachtrag 2026-12-13, V7). Der Kern merkt sich den Stand beim Beginn der Frist und vergleicht selbst mit `journal_frist_ms`. Der Fake-Fristgeber im Test ruft `sichtbare_zeit_setzen` direkt mit festen Werten auf.

**Control Manifest Rules (this layer)**:
- Required: Frist misst nur der Host, in sichtbarer Zeit
- Required: Nach Fristablauf nur Neuladen verlässt Pausiert („Sichern hängt“)
- Forbidden: `Time` im Kern

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-73** GIVEN ein Fake-Speicher, der einen Journal-Eintrag nie beantwortet, WHEN `journal_frist_ms` verstreicht, THEN ist der Kern in Pausiert, schreibt nicht mehr und meldet „Sichern hängt“; beim Neuladen wirkt das Kommando genau dann, wenn sein Eintrag im Journal steht.
- [ ] **AC-77** GIVEN ein Öffnen ab `fenster_min_s` und ein Fake-Speicher, der den kleinen Eintrag mit der Zielzeit nie beantwortet beziehungsweise bestätigt, WHEN die Zielzeit geschrieben wird, THEN rechnet der Kern im ersten Fall 0 Ereignisse und ist nach `journal_frist_ms` in Pausiert mit „Sichern hängt“; im zweiten endet das Fenster nach Schließen und Neuladen ohne neuen Platz an derselben Zielzeit, und der gesicherte Hauptwert ist gleich.
- [ ] **AC-78** GIVEN ein offener Journal-Eintrag, WHEN der Tab versteckt wird und der Speicher erst nach dem Wiedersichtbarwerden bestätigt, THEN rechnet der Kern dazwischen 0 Ereignisse, die Frist zählt nur sichtbare Zeit, das Kommando wirkt zuerst, und erst danach wechselt der Kern nach Nachholen, wenn der Rückstand `live_rueckstand_max_s` übersteigt; bestätigt der Speicher noch im versteckten Tab, wirkt das Kommando, und der Kern geht danach nach Pausiert.

---

## Implementation Notes

- AC-77 berührt das Fenster (Story 037, 038) nur über die bestätigte Zielzeit; die Fensterlogik testen jene Stories. Hier gilt: Schreiben der Zielzeit, Warten, Frist, Pausiert.
- Der Gegenprobe-Fall (Speicher antwortet) steht in jedem Test.
- Die Frist ruht, solange der Tab versteckt ist; das Warten darf dann beliebig lange dauern.

---

## Out of Scope

- Story 027: Journal vor Wirkung
- Story 037, 038: Fenster und Hauptwert
- Host-Epic: echte Fristmessung

---

## Files

- `src/kern/journal_frist.gd`
- `tests/integration/simulationskern/simulationskern_journal_frist_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_journal_frist_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-009-fakes-uhr-scheibe-sichtbarkeit.md`, `story-027-journal-vor-wirkung.md`
- Unlocks: None
