# Story 028: Zustandsübergänge im Gesamtszenario

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (States and Transitions; AC-35, AC-36)
**Requirement**: `TR-schiffe-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Zustandsmaschine hat sechs Zustände und 19 benannte Übergänge. Diese Story prüft jeden Übergang einzeln gegen die Tabelle des GDD (AC-35) und prüft im Standardszenario `SR`, dass jeder beobachtete Wechsel eines der erlaubten Paare ist und die Zahl der Schiffe Am Kai je Hafen der Kaibelegung im `EG-Double` gleicht (AC-36). Sie fügt in der Regel keinen Produktionscode hinzu.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§9 Invarianten-Prüfung)
**ADR Decision Summary**: Invarianten über Systemgrenzen lesen nur Lesesichten; in Testbauten laufen sie nach jedem Ereignis und Kommando. Die Prüfung „Engpass `belegt` gleich Zahl der Schiffe Am Kai“ gehört zu den benannten Invarianten.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Der Test hängt sich an die Zustandsänderungen über das Aufrufprotokoll der Seams (`SchiffeSeams`), nicht über Signale.

**Control Manifest Rules (this layer)**:
- Required: Seams nur im Testbau, in der Seam-Klasse `SchiffeSeams`
- Forbidden: Seam-Methoden außerhalb der Seam-Klasse in `src/`
- Guardrail: Ein Seam ohne Test, der ihn nutzt, wird entfernt

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-35** GIVEN ein Schiff im Ausgangszustand je Zeile der Tabelle (19 Übergänge: Zuteilung mit Überführung, Am Kai, Wartet auf Kai; Ankunft mit freiem oder belegtem Kai; Ankunft `ausscheidend`; Kai-Zuweisung; Regel 6 und 16; Liegezeitende am Zwischen- und Wendehafen; `t_abfahrt` erreicht), WHEN der Auslöser eintritt, THEN erreicht es den Zielzustand, und `kai_freigeben` und `kai_anfragen` passen zur Kai-Spalte des GDD.
- [x] **AC-36** GIVEN das Szenario `SR`, WHEN nach jedem Ereignis und Kommando jedes Schiff gelesen wird, THEN ist jeder Zustandswechsel eines der Paare aus AC-35, und die Zahl der Schiffe Am Kai je Hafen gleicht der Kaibelegung im `EG-Double`.

---

## Implementation Notes

- Der Test ordnet jede Zeile der Tabelle einer Fixture-Funktion zu und prüft sie parametrisiert; ein fehlender Übergang fällt mit dem Namen der Zeile durch.
- Die Seam-Klasse `SchiffeSeams` setzt einen Zustand und protokolliert Wechsel; außerhalb des Testbaus liefert sie sofort ohne Wirkung zurück (ADR-0008 §6). Neue Seams brauchen eine Zeile in der Seam-Tabelle des ADR oder des Systems.
- Der Teil von AC-36 mit `SR` setzt Story 031 voraus; bis dahin läuft er mit dem Szenario aus Story 021.

---

## Out of Scope

- Story 031: Gesamtszenario `SR` und Determinismus

---

## Files

- `tests/integration/schiffe/schiffe_zustandsuebergaenge_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_zustandsuebergaenge_test.gd` — must exist and pass

**Status**: [x] Created, passing (Gesamtsuite 3068 Tests, Exit 0)

---

## Dependencies

- Depends on: `story-024-ausscheiden-am-ende.md`, `story-026-linie-aufgeloest.md`, `story-027-phasen-und-kommandosekunde.md`, `story-030-lesesicht.md`
- Unlocks: `story-031-determinismus-standardszenario.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 2/2 passing (AC-35: 18 Zeilen einzeln, siehe Abweichung; AC-36 mit eigenem Lauf statt `SR`)
**Deviations**: ADVISORY: (1) Kein `SchiffeSeams` angelegt (existiert nicht, Story rechnet ohne Produktionscode): Zustand wird nach jedem Schritt aus dem Abschnitt gelesen; die Files-Zeile für `schiffe_seams.gd` entfällt. (2) Die Tabelle hat 18 beobachtbare Zeilen, nicht 19: Am Kai -> Fährt direkt gibt es nach der Koordinator-Entscheidung 2026-12-15 (`SchiffeLiegezeitEnde`) nicht mehr; die Abfahrt läuft immer über `abfahrt` aus Wartet auf Abfahrt. Das GDD-Tabellenfeld nennt den Weg noch. (3) AC-36 läuft mit eigenem Lauf (4 Schiffe, Linie [1,2,3], Kommando auf 4, später auf 1, 400 Schritte), da `SR` erst mit Story 031 kommt.
**Test Evidence**: `tests/integration/schiffe/schiffe_zustandsuebergaenge_test.gd` (4 Tests). Rot-Gegenprobe: geänderte Erwartung nennt Zeile `AmKai->U ausscheidend`; entferntes Paar Am Kai -> Wartet auf Abfahrt lässt AC-36 fehlschlagen.
**Reviewed by**: self, no independent review (kein Engine-Helper in dieser Bahn)

## Calls beyond the design
- Dedupe-Schlüssel im Lauf enthält die Zeit (`art|quelle|nummer|zeit`), weil `planungsnummer` über Reisen gleich bleibt; Kern-Verhalten dazu für Story 031 prüfen · kept 2026-12-15
- AC-36 prüft zusätzlich Hafen 4 und 1 bis 3 gegen `EngpassDouble.belegt` · kept 2026-12-15
