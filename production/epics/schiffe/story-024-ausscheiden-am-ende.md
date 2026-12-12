# Story 024: Ausscheiden am Ende von Abschnitt oder Liegezeit

> **Epic**: Schiffe und Reisen
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 6, 16, 19; Edge Cases „Fahrt und Kai“; AC-21, AC-22, AC-35 Zeilen 6, 9, 16)
**Requirement**: `TR-schiffe-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein ausscheidendes Schiff ist nach dem Ende seiner Liegezeit oder am Ende seines Abschnitts unzugeteilt. Eine Überführung endet am Ziel. Kommt ein ausscheidendes Schiff mit Ladung an, legt es nicht an; alle Posten gehen über `ladung_zurueck` an den Ankunftshafen. Am Kai bleiben Löschen und Laden seit Beginn der Liegezeit fest, und die geladene Ladung geht am Ende der Liegezeit zurück.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Fachaufrufe, Wirkungen im selben Schritt)
**ADR Decision Summary**: Zustandsänderung und Meldung an andere Systeme erfolgen im selben Schritt; Fachaufrufe laufen synchron in der Richtung der Matrix.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs.

**Control Manifest Rules (this layer)**:
- Required: `kai_freigeben` genau einmal am Ende der Liegezeit
- Forbidden: `abfahrt_reservieren` oder `abfahrt` für ein ausscheidendes Schiff
- Guardrail: Keine Methode länger als 40 Zeilen

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [ ] **AC-21 (Teil 1)** GIVEN ein ausscheidendes Schiff in Überführung von Hafen 6 zu Hafen 1 mit H, WHEN es bei T + 6000 ankommt, THEN ist es an Hafen 1 unzugeteilt, ohne `kai_anfragen`.
- [ ] **AC-21 (Teil 2)** GIVEN ein ausscheidendes Schiff in Fahrt mit Posten 60 TEU (Ausstieg 3) und 40 TEU (Ausstieg 1), WHEN es an Hafen 2 ankommt, THEN gehen beide Posten mit 100 TEU über `ladung_zurueck` an Hafen 2, es gibt weder `ladung_abgeben` noch `kai_anfragen` noch `abfahrt_reservieren`, und das Schiff ist mit `ladung_teu` 0 unzugeteilt.
- [ ] **AC-22** GIVEN das Schiff aus AC-25 (Story 017) mit Liegezeitende t + 1980, WHEN es während der Liegezeit `ausscheidend` wird, THEN bleibt das Liegezeitende t + 1980, bei t + 1980 kommt `kai_freigeben` genau einmal, alle 110 TEU gehen über `ladung_zurueck` an Hafen 2 zurück, es gibt kein `abfahrt_reservieren` und kein `abfahrt`-Ereignis, und das Schiff ist unzugeteilt.

---

## Implementation Notes

- Ein Schiff ohne Zuordnung zu einer Linie hat `linie` 0; das Feld wird beim Unzugeteiltwerden gesetzt, die Richtung bleibt unbeachtet.
- Wird die Zahl der zugeteilten Schiffe durch das Ende des Ausscheidens nicht verändert (ausscheidende zählen schon nicht mit), ruft das Ende kein `linie_bedient`.
- Posten, die zurückgehen, behalten ihren Platz in der Reihenfolge bei Fracht (Fracht und Nachfrage Regel 11); das ist Sache des Epics `fracht`.

---

## Out of Scope

- Story 023: Markieren und Zurückholen
- Story 026: Auflösung der Linie

---

## Files

- `src/systeme/schiffe/schiffe_ankunft.gd` (Erweiterung aus Story 016)
- `src/systeme/schiffe/schiffe_liegezeit_ende.gd` (Erweiterung aus Story 019)
- `tests/integration/schiffe/schiffe_ausscheiden_ende_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_ausscheiden_ende_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-016-ankunft-und-kai-anfrage.md`, `story-017-kai-zugewiesen-loeschen-und-laden.md`, `story-019-liegezeit-ende-und-abfahrt-reservieren.md`, `story-023-ausscheiden-und-zurueckholen.md`
- Unlocks: `story-028-zustandsuebergaenge-gesamt.md`
