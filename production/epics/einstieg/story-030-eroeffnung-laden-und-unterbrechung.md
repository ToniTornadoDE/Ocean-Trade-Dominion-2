# Story 030: Eröffnung: Laden und Unterbrechung

> **Epic**: Einstieg
> **Status**: Blocked — BLOCKED: wartet auf Story 029
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (angelegt)

## Context

**GDD**: `design/gdd/einstieg.md` (Edge Cases; AC-15, AC-16, AC-20, AC-21)
**UX**: `design/ux/einstieg.md` (States; EI-UX-AC-17, -19, -26)
**Requirement**: `TR-einstieg-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Neu laden, Tab wechseln, Gerät drehen oder eine Rückfrage des Kerns mitten in der Fahrt. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**ADR Governing Implementation**:
ADR-0007: Darstellung, Lesesichten, Ereignisstrom. Darstellung liest je Bild einen Snapshot über Lesesichten (§2); Einstieg hält nie `KommandoPort`; die Eingabe sperrt die zentrale `EingabeSperre` (§7). (Version 2026-12-11)
ADR-0002: Spielstand und Speicher-Port. Eigene Abschnitte `einstieg` und `logbuch` liegen außerhalb der Simulationsprüfsumme (§15); bei L10 wird nichts geschrieben (§17). (Version 2026-12-23)

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [ ] **AC-1 Neu laden (GDD AC-15, EI-UX-AC-17).** Nach dem Laden läuft nie eine Szene E1 bis E4. Mit `teil1_fertig` false zeigt der Tab nur E5, die App nichts; Bestandswelten verhalten sich gleich.
- [ ] **AC-2 Versteckter Tab (GDD AC-16).** Rückkehr ohne „Öffnen“ zeigt das Schlussbild von E4, in E1 weiter E1; mit „Öffnen“ kommt keine Szene mehr. In der App ist `teil1_fertig` dann true; im Tab mit Speicher folgt in Ruhe E5, und erst danach ist es true.
- [ ] **AC-3 Kern und Sperre (GDD AC-20).** Uhr-Rückfrage und fremder Tab beenden die Szene, beide Werte bleiben unverändert.
- [ ] **AC-4 Drehen und Band (GDD AC-21, EI-UX-AC-19).** Quer hält die Szene an, hoch läuft sie an derselben Stelle weiter. Ein neues Hinweisband schiebt die Kopfzeile nach unten und öffnet nichts.

---

## Implementation Notes

- Ersetzt inhaltlich Teile der abgeschlossenen Story 015; deren Tests anpassen, nicht löschen.

---

## Out of Scope

- Teil 2 (018, 019)

---

## Files

- `src/host/host_teil1.gd`, `src/anzeige/einstieg/eroeffnung.gd`
- `tests/integration/host/host_eroeffnung_unterbrechung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `tests/integration/host/host_eroeffnung_unterbrechung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/einstieg/story-029-eroeffnung-im-spiel.md`
- Unlocks: `production/epics/einstieg/story-036-gleichheit-und-belege-neuer-einstieg.md`
