# Story 028: Integration: Umladen, Konkurrenz und Audio-Stille

> **Epic**: Fracht und Nachfrage
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regeln 7 bis 11; AC-50, AC-52, AC-54)
**Requirement**: `TR-fracht-007`, `TR-fracht-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story prüft mit dem echten System Schiffe und Reisen den Weg einer Ladung über einen Umstieg, die Erhaltung der TEU-Summe, die Konkurrenz zweier Besitzer um dieselbe Welt-Ladung in einer Sekunde und dass Fracht und Nachfrage keinen Ton spielt.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5 Phasen und Ereignisreihenfolge, §8 Matrix); ADR-0008: Test- und Messinfrastruktur
**ADR Decision Summary**: Innerhalb einer Sekunde ordnet der Kern Ereignisse nach Zeit, Phase, Quelle und Nummer; Fachaufrufe sind synchron. Integrationstests nutzen echte Systeme mit Fakes an den Rändern.
**ADR Version**: ADR-0005 2026-12-11 · ADR-0008 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Audio-Bus wird über das Protokoll des Fakes geprüft; Fracht besitzt keine Audio-Abhängigkeit.

**Control Manifest Rules (this layer)**:
- Required: Ereignisreihenfolge des Kerns bestimmt, wer zuerst lädt
- Forbidden: Audio, `Node` in Fracht
- Guardrail: Summe aller wartenden, fahrenden und abgelieferten TEU gleich der Summe aller erzeugten TEU

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [ ] **AC-50** GIVEN Netz `WP`, je ein K von Besitzer 1 auf L und auf M, an Hafen 2 eine Welt-Ladung nach 5 mit 40 TEU, WHEN die Simulation läuft, bis die Ladung abgeliefert ist, THEN fährt sie auf L bis 3, wartet dort mit `besitzer` 1, fährt auf M bis 5, und `WA-Double` protokolliert genau einmal `fracht_abgeliefert(1, 2, 5, 40)`; die Summe aller wartenden, fahrenden und abgelieferten TEU ist an jedem Zeitpunkt gleich der Summe aller erzeugten TEU.
- [ ] **AC-52** GIVEN Netz `WP`, an Hafen 5 Welt-Ladung nach 6 (A 90 TEU, `warten_seit` T − 1000; B 60 TEU, T − 500), ein K von Besitzer 2 auf N und ein K von Besitzer 1 auf Q `rueck`, beide laden in T, das Schiff von Besitzer 2 nach Ereignisreihenfolge zuerst, WHEN beide `ladung_holen` mit `frei` 120 rufen, THEN bekommt Besitzer 2 A ganz und 30 TEU von B, Besitzer 1 die übrigen 30 TEU von B; an Hafen 5 wartet nichts nach 6.
- [ ] **AC-54** GIVEN einen Verlauf über 2 Spieltage mit Entstehung, Laden, Umladen und Ablieferung, WHEN der Audio-Bus protokolliert wird, THEN spielt Fracht und Nachfrage keinen einzigen Ton.

---

## Implementation Notes

- Die Erhaltungssumme wird nach jedem Ereignis des Verlaufs geprüft, nicht nur am Ende; dafür dient eine `invarianten()`-Prüfung des Moduls im Testbau.

---

## Out of Scope

- Story 027: Laden, Teilen und Rückgabe
- Story 029: Wegplan bei Linienänderungen

---

## Files

- `tests/integration/fracht/fracht_umladen_test.gd`
- `tests/integration/fracht/fracht_konkurrenz_test.gd`
- `tests/integration/fracht/fracht_audio_stille_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/fracht/fracht_umladen_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fracht/story-020-ladung-abgeben-und-ablieferung.md`, `production/epics/fracht/story-027-integration-laden-teilen-rueckgabe.md`; `production/epics/schiffe/story-031-determinismus-standardszenario.md` (echtes Schiffe und Reisen; Story 031 setzt alle fachlichen Schiffe-Stories voraus), `production/epics/liniennetz/story-025-determinismus-live-nachholen-fork.md`, `production/epics/liniennetz/story-027-architektur-scan.md` (echtes Liniennetz)
- Unlocks: None
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Der Test braucht die echten Systeme. Stellvertreter wie bei liniennetz/028: schiffe/031 für Schiffe, liniennetz/025 und 027 für Liniennetz. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.
