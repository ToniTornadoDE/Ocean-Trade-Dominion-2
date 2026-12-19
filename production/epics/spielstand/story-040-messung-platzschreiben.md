# Story 040: Messung — Platzschreiben und Kodierdauer auf dem iPhone

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-015`, `TR-spielstand-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§10, Performance Implications)
**ADR Decision Summary**: Kodieren läuft im Hauptthread am Ereignisrand; die Dauer ist Messgröße. Liegt das Maximum über `c_max_us`, wird der Ausweichweg (Kodieren in Scheiben) gebaut.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Messung auf dem Referenzgerät mit echten Systemen; das Manifest weist solche Messungen der Story zu, nicht der Messliste.

**Control Manifest Rules (Foundation)**:
- Required: Eine Story, die eine offene Messung trägt (Platz-Kodieren), misst sie über ihre Abnahmekriterien.
- Guardrail: `c_max_us` 2 000 µs (Klasse B); Journal-Eintrag im Mittel 2,44 ms.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [x] **AC-42** GIVEN echte Systeme auf dem iPhone, WHEN 100 Platzschreiben laufen, THEN dokumentiert das Protokoll `platz_bytes`, Median und Maximum der Schreibdauer und `k_schreiben`; liegt das Maximum über `platz_frist_ms`, ist das Kriterium nicht bestanden. *(iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen; headless `platz_bytes` 28 002 bis 29 092 B über `tests/integration/spielstand/spielstand_messung_platzschreiben_test.gd`, Evidence `production/qa/evidence/spielstand-messung-platzschreiben.md`)*
- [x] Das Protokoll nennt zusätzlich die Dauer des Kodierens am Ereignisrand (Median und Maximum) und vergleicht sie mit `c_max_us`; das Ergebnis entscheidet über Story 041. *(iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen; headless Median 6 504 bis 6 744,5 µs, Maximum 8 204 bis 16 598 µs, Debug-Bau, kein Urteil nach ADR-0008 §7)*

---

## Implementation Notes

- „Echte Systeme“ brauchen die Fachsysteme der Core-Schicht; die Story bleibt bis dahin offen und wartet auf diese Epics.
- Messbau-Preset (`messbau`) oder `testbau`; Wahl nach ADR-0008 §7.

---

## Out of Scope

- Story 041: Ausweichweg.
- Story 042: Speicherbedarf.

---

## Files

- `tests/integration/spielstand/spielstand_messung_platzschreiben_test.gd` (statt `tests/web/messung_platzschreiben.gd`: headless-Teil gehört nach `tests/integration/`, `tests/web/` bearbeitet eine andere Lane)
- `production/qa/evidence/spielstand-messung-platzschreiben.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: Messprotokoll vom iPhone in `production/qa/evidence/spielstand-messung-platzschreiben.md`.

**Status**: [x] Created (Headless-Teil; iPhone nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen)

---

## Dependencies

- Depends on: `production/epics/spielstand/story-032-kern-sicherungspunkte.md`, `production/epics/spielstand/story-029-web-testbau-adapter.md`; Epic `liniennetz`, Epic `fracht`, Epic `schiffe`, Epic `engpass`, Epic `wirtschaft` (Core-Schicht, echte Systeme)
- Unlocks: Story 041
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante bleibt stehen. Grund: Die Messung braucht alle Core-Systeme vollständig (echte Systeme auf dem iPhone); das ist echt epic-weit, und Wirtschaft und Engpass haben keine Abschluss-Story als Stellvertreter. Die Kanten stehen einzeln in Singularform, damit `story_graph.py` sie erkennt (das Muster `Epic\s+` erfasst die Pluralform „Epics“ nicht).

---

## Completion Notes

- **Abschluss (Bahn D, 2026-12-19):** AC-42 und das Kodier-AC auf dem iPhone nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Belegt ist der Headless-Teil: 100 von 100 Platzschreiben bestätigt über `SpeicherBruecke` -> `PlatzSchreiber` -> `FakeAdapter` mit echtem Kern und produktiven Fachsystemen (3 Läufe, Tabelle in der Evidence). Schreibdauer und `k_schreiben` sind headless nicht messbar und haben keine Zahl.
- **Hinweis für Story 041:** Die Kodierdauer liegt headless im Median etwa beim Dreifachen von `c_max_us` (2 000 µs). Kein Urteil nach ADR-0008 §7; die Entscheidung über 041 hängt am Gerätewert, der nicht gemessen ist.
- Nebenbefund: `SpeicherBruecke.klein_schreiben` liefert -1 (`zuletzt_aktiv` wird beim Verstecken nicht geschrieben); bekannt aus dem Kopfkommentar der Brücke.
- Abhängigkeiten: Die Epic-Kanten (Core-Systeme) sind für den Headless-Teil durch die produktiven Fachsysteme in `HostSysteme` erfüllt.
