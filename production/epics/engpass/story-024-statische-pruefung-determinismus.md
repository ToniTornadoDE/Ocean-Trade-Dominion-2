# Story 024: Statische Prüfung: ohne Zufall, Ereignisse und Fließkomma

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 16; AC-29 Teil statisch)
**Requirement**: `TR-engpass-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das System zieht keinen Zufall, plant keine Ereignisse, rechnet ohne Fließkomma und mit `rund_div`; jede Ordnung endet mit `quelle` oder Kennung. Diese Story baut die statischen Prüfungen und den Aufrufprotokoll-Test dafür. Der allgemeine Architektur-Scan liegt im Epic `simulationskern`; hier steht die Sicht auf Engpass.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Constraints); ADR-0005 (§8 Erzwingung)
**ADR Decision Summary**: Ganzzahl-Pflicht und feste Ordnung im Kern; ein Scan-Test prüft, dass kein Fachsystem eine konkrete Klasse eines anderen nennt, ein Aufrufprotokoll-Test prüft die Matrix.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Scan unter `tests/unit/kern/` für konkrete Klassen anderer Systeme; hier der Scan für Engpass
- Forbidden: `randi`, `randf`, `RandomNumberGenerator`, `float`, `OS`, `Time`, `Engine`, `Node`, Signale in `src/systeme/engpass/`
- Guardrail: `ab_div` nur in `kais_noetig`

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [x] **AC-29 (Teil statisch)** GIVEN den Quelltext unter `src/systeme/engpass/`, WHEN der Scan läuft, THEN findet er keine Fließkomma-Typen oder -Literale, keinen Zufall, kein `OS`, `Time`, `Engine`, keinen `Node`, kein Signal und kein `call_deferred`; `ab_div` steht nur in `kais_noetig`.
- [x] GIVEN `ereignisarten()` und die Zufallsindizes, WHEN `EG-Netz` mit `EG` läuft, THEN plant das System 0 Ereignisse und zieht 0 Zufallswerte.
- [ ] GIVEN das Aufrufprotokoll in `SZ`, WHEN Engpass Aufrufe macht oder erhält, THEN stehen nur Paare der Matrix darin (Schiffe → Engpass, Engpass → Schiffe, Fracht → Engpass, Investitionen → Engpass, Engpass → Wirtschaft, Engpass → Liniennetz).

---

## Implementation Notes

- Die Scans suchen im Quelltext nach verbotenen Token, nicht nach Wörtern, die in Kommentaren vorkommen können: Kommentarzeilen werden vorher entfernt. Ein Probelauf mit einem absichtlich eingebauten `randi()` muss den Scan rot machen (Gate sichtbar scheitern lassen).
- Ergänzt, aber ersetzt nicht: `production/epics/simulationskern/story-021-architektur-scan.md`.

---

## Out of Scope

- Story 032: bitgleiche Doppelläufe

---

## Files

- `tests/unit/engpass/engpass_statische_pruefung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_statische_pruefung_test.gd` — must exist and pass

**Status**: [x] `tests/unit/engpass/engpass_statische_pruefung_test.gd` besteht (8 Tests)

---

## Dependencies

- Depends on: `production/epics/engpass/story-003-modulhuelle-api-und-anmeldung.md`, `production/epics/simulationskern/story-021-architektur-scan.md`
- Unlocks: `production/epics/engpass/story-032-integration-determinismus.md`


---

## Completion Notes

**Stand 2026-12-14: In Progress.** Verdikt story-done: COMPLETE WITH NOTES (AC 3 nur statisch belegt, Laufzeitteil DEFERRED).

- AC-29 statisch: `test_ac29_quelltext_ohne_verbotene_token`, `test_ac29_ab_div_nur_in_kais_noetig`. Probelauf mit `randi()` in `engpass_formeln.gd` machte den Scan rot (Exit 100), danach zurückgesetzt.
- AC 2 (0 Ereignisse, 0 Zufall): `test_ac29_ereignisarten_leer_und_kein_zufall_im_vertrag`; Zufall ist zusätzlich als Token (`ZufallZustand`, `randi` usw.) gesperrt.
- AC 3 (Matrix): `test_ac29_nur_matrix_klassen` prüft statisch: keine konkrete Klasse eines anderen Systems, nur `EngpassApi`, `SchiffeApi`, `WirtschaftApi`, keine Ladepfade außerhalb von Engpass. Das Aufrufprotokoll in `SZ` (ADR-0005 §8, zweiter Test) fehlt als Testinfrastruktur; es gehört zu einer Story mit Protokoll-Double. OFFEN.
- Gegenproben: `test_gegenprobe_*` (eingebaute Verletzungen, je Regel).
- Suite gesamt: 1736 Tests, 1 Fehlschlag in fremder Datei (`simulationskern_ports_hinaus_test`, Bahn K ändert `kommando.gd`). Eigene Datei: 8/8 grün.

**Umschnitt 2026-12-14 (Koordinator nach Empfehlung):** Der Laufzeitteil von AC 3 (Aufrufprotokoll in `SZ`) geht als AC-B1 an engpass/story-026, deren Test `EG-Netz` mit Aufrufprotokoll baut. Der statische Teil ist hier belegt. Damit Complete.
