# Story 027: Messbau lädt Klasse-B-Werte und baut die Kostensonde

> **Epic**: Host
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-16 (angelegt durch producer, Planung Sprint 21; Befunde B18 und B8, Einordnung S20-A3)

## Context

**GDD**: keines; Anforderungen aus `design/gdd/simulationskern.md` und ADR-0003
**Requirement**: `TR-kern-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Befund B18 (`production/sprints/sprint-020-td-befunde.md`): Der Host lädt `assets/data/regeldaten/kern_klasse_b.json` nirgends, die Kostensonde entsteht im Spiel nicht, und das Messbau-Preset schließt `tests/*` aus, sodass Messszenen nur im Testbau laufen. Messwerte aus dem Testbau tragen Invariantenprüfung und Seams mit und sind für Budgets nicht gültig. Dazu B8: 058 AC-8 hat keinen Messwert am echten Fracht, weil der Host `einreihen_messung_setzen` im Messbau nicht einschaltet.

**Entscheidung des technical-director (S20-A3):** `tests/*` kommt nicht ins Messbau-Preset. Die Messszenen, die im Messbau laufen sollen, wandern unter den Code-Root (Vorschlag `src/host/messbau/`), geschützt durch das Feature-Tag `messbau` wie `MessbauSteuerung`.

**ADR Governing Implementation**: ADR-0003 („Messbau an“, Startfehler); ADR-0001 (Nachtrag Klasse-B-Werte); ADR-0008 (Messinfrastruktur)
**ADR Decision Summary**: Der Host liest die Klasse-B-Werte des Kerns beim Start und gibt sie vor dem ersten `zeit_pruefen()` über die vorgesehenen Setter weiter; ein fehlender Wert ist ein Startfehler mit Grund. Messungen gelten nur aus dem Messbau-Export, nicht aus dem Testbau.
**ADR Version**: 2026-12-14 (ADR-0003, Last Verified); 2026-12-13 (ADR-0001, Last Verified); 2026-12-07 (ADR-0008, Last Verified)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Export-Presets und Feature-Tags im Web-Export; vor dem Bau `docs/engine-reference/godot/` prüfen.

---

## Acceptance Criteria

- [ ] **AC-1** Der Host liest `kern_klasse_b.json` beim Start und übergibt die Werte über die vorgesehenen Setter vor dem ersten `zeit_pruefen()`. Fehlt die Datei, scheitert der Start mit Grund.
- [ ] **AC-2** Im Messbau erzeugt der Host die `EreignisKostenSonde` und schaltet `einreihen_messung_setzen(true)`. Im Spieler-Preset gibt es weder Sonde noch Uhrlesung.
- [ ] **AC-3** Die Messszenen laufen aus dem Messbau-Export (ohne `tests/*`), belegt durch einen Chromium-Lauf über das Playwright-Plugin `playwright@claude-plugins-official` mit Nachweis in `production/qa/evidence/`.

---

## Implementation Notes

- AC-1 und AC-2 sind headless testbar; AC-3 braucht einen Web-Export und Chromium, aber kein Gerät.
- Diese Story ist Voraussetzung für das Fracht-Profil (B21) und für `simulationskern/044`.
- `src/host/host_start.gd` wird auch von engpass/037 geändert; nicht parallel bauen.

---

## Out of Scope

- Profil von `fracht_entsteht` (eigene Fracht-Story, nach dieser)
- Messung am iPhone
- Änderungen an `design/` und `docs/`

---

## Files

- `src/host/host_start.gd`, `src/host/messbau_steuerung.gd`, `src/host/messbau/` (neu, Messszenen), `export_presets.cfg` (Messbau-Preset)
- `tests/integration/host/host_klasse_b_test.gd` (neu), `tests/integration/host/host_messbau_steuerung_test.gd`
- Nachweis: `production/qa/evidence/host-messbau-klasse-b-evidence.md`

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/host/host_klasse_b_test.gd` — must exist and pass
- Chromium-Lauf aus dem Messbau-Export: `production/qa/evidence/host-messbau-klasse-b-evidence.md`

**Status**: [ ] Not yet created

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-047-messbau-kosten-je-ereignisart.md` (Complete); seriell nach `production/epics/engpass/story-037-wirtschaftapi-ueber-apis-verdrahten.md` wegen `src/host/host_start.gd` (keine fachliche Abhängigkeit)
- Unlocks: `production/epics/simulationskern/story-044-messung-nachholen-und-scheibe.md` (Messbau als Voraussetzung, keine harte Kante)
