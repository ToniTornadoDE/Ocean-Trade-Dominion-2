# Story 021: Lesesicht je Besitzer: Engpassliste und Gesamtzahl

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regeln 13 und 14; Edge Cases „mehr als `engpass_max`“, „Zeitraffer“; AC-6, AC-25 Gründe)
**Requirement**: `TR-engpass-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Je Besitzer meldet die Lesesicht die drei Grundsätze, die Engpassliste mit Gründen und Schwere und die Gesamtzahl, höchstens `engpass_max` (3) Engpässe geordnet nach `schwere_pm` absteigend, dann nach kleinerer Hafenkennung. Ein Hafen mit beiden Gründen ist ein Engpass mit zwei Gründen; der schwerere steht zuerst, bei gleicher Schwere Kai. Fremde Warteschlangen zählen nicht für Besitzer 1. Im Zeitraffer liefert die Lesesicht den Stand zur gelesenen Zeit; ob Marken erscheinen, entscheidet die Darstellung.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3); ADR-0007 (§1)
**ADR Decision Summary**: Lesesichten sind der einzige Leseweg der Darstellung, auch im Zeitraffer, mit dem Stand zur gelesenen Zeit.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Ordnung endet mit Hafenkennung; ganzzahlig
- Forbidden: gespeicherter Engpass
- Guardrail: keine Rückwirkung beim Lesen

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [x] **AC-6** GIVEN Kai-Staus von Besitzer 1 seit 38880, 32400, 32400, 25920, 21600 s an den Häfen 4, 3, 2, 6, 1 (Schweren 1800, 1500, 1500, 1200, 1000) und F1 seit 50000 s wartend an Hafen 5, WHEN die Engpassliste von Besitzer 1 gelesen wird, THEN nennt sie die Häfen 4, 2, 3 in dieser Folge und die Gesamtzahl 5; Hafen 5 fehlt.
- [x] **AC-25 (Teil Gründe)** GIVEN Hafen 3 bei 32400 s Stau und w 780, WHEN gelesen wird, THEN stehen die Gründe Kai (1500) vor Umstieg (1300), Schwere 1500. Bei 28080 s und w 780 (beide 1300) steht Kai zuerst.
- [x] GIVEN die Lesesicht im Zeitraffer (Nachholen), WHEN gelesen wird, THEN liefert sie den Stand zur gelesenen Zeit (Quelle: TR-engpass-008, Edge Case Zeitraffer).

---

## Implementation Notes

- Die Gesamtzahl ist die Zahl aller Engpässe; die Oberfläche rechnet „und N weitere“ als Gesamtzahl minus gemeldete.
- Die Hafenliste kommt aus den Paaren mit Einträgen des Besitzers und aus Fracht-Lesesicht (Umstieg-Grund kann ohne Eintrag im Zustand bestehen, denn `w` ≥ Grenze braucht keine Schiffe). Den Hafenbereich liefert die Weltdaten-API.
- Marken und Darstellung gehören nicht hierher.

---

## Out of Scope

- Visual-Kriterien AC-33 bis AC-38 (Presentation-Epic Karte und Netzdarstellung)

---

## Files

- `src/systeme/engpass/engpass_besitzer_sicht.gd` (statt `engpass_lesesicht.gd`: eine `class_name` je Datei)
- `src/systeme/engpass/engpass.gd` (`besitzer_sicht`)
- `tests/unit/engpass/engpass_lesesicht_liste_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_lesesicht_liste_test.gd` — must exist and pass

**Status**: [x] Created, passes

---

## Dependencies

- Depends on: `production/epics/engpass/story-019-lesesicht-paar-und-lage.md`, `production/epics/engpass/story-002-formeln-schwere-last-liegezeit.md`
- Unlocks: `production/epics/engpass/story-031-integration-stabilitaet-60-tage.md`

---

## Completion Notes
**Completed**: 2026-12-14
**Criteria**: 3/3 passing (alle durch `tests/unit/engpass/engpass_lesesicht_liste_test.gd`: AC-6, AC-25 Gründe, Zeitraffer)
**Deviations**: ADVISORY: neue Datei `engpass_besitzer_sicht.gd` und Änderung an `engpass.gd` statt nur `engpass_lesesicht.gd` (Files-Liste angepasst).
**Test Evidence**: `tests/unit/engpass/engpass_lesesicht_liste_test.gd` (7 Tests grün)
**Reviewed by**: self, no independent review (Selbstprüfung nach code-review-Phasen)

## Calls beyond the design
- `EngpassBesitzerSicht` ist eine eigene Klasse (`Eintrag` mit `hafen`, `schwere_pm`, `gruende`, `schweren`); `ENGPASS_MAX` 3 als Konstante, weil die GDD sie als constant (Art Bible) führt, nicht als Regeldatum. · kept 2026-12-14
- Die Hafenliste kommt aus `WeltLeser.haefen()`; wartende Ladung je Hafen aus `Quelle.wartend_b` (echte Anbindung offen, ADR-0005 §7). · kept 2026-12-14
- Bei gleicher Schwere beider Gründe steht Kai zuerst (GDD AC-25). · kept 2026-12-14
