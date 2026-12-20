# Story 013: Abschluss beim Bestätigen

> **Epic**: Prognose
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/prognose.md` (Regel 12; States and Transitions „Abschluss“; Edge Cases „Bestätigen und Abschluss“; AC-31 bis AC-34)
**Requirement**: `TR-prognose-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Nimmt der Kern einen bestätigten Kandidaten an und hat die Maßnahme einen eigenen Nachweis, rechnen dessen Kandidaten-Fork und der Basis-Fork als Abschluss bis zum Horizont weiter, unter der Eingriffs-ID der Annahme. Die übrigen Forks fallen weg. Abgelehnte, `nicht_gesichert` oder `*_unveraendert` beantwortete Bestätigungen ergeben keinen Abschluss; eine Maßnahme ohne eigenen Nachweis bekommt keinen Abschluss, ihr Ablage-Eintrag endet beim Bestätigen.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§2, Abschluss-Rechner; §4)
**ADR Decision Summary**: Beim Bestätigen werden Kandidaten- und Basis-Fork zum Abschluss-Rechner; die übrigen Forks fallen weg. Abschluss-Rechner rechnen vor dem sichtbaren Lauf.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: keine Engine-API über GDScript hinaus; Integrationstest mit echtem Kern.

**Control Manifest Rules (Feature)**:
- Required: Beim Bestätigen werden Kandidaten- und Basis-Fork zum Abschluss-Rechner. Bestätigen läuft über `KommandoPort`.
- Guardrail: höchstens 6 Abschluss-Forks (ADR-0006 §4).

---

## Acceptance Criteria

- [ ] **AC-1 Abschluss (GDD AC-31).** Bei 3 Kandidaten wird Kandidat 2 mit eigenem Nachweis angenommen (Eingriffs-ID 9). Genau sein Kandidaten-Fork und der Basis-Fork rechnen als Abschluss 9 bis zum Horizont weiter, die Forks der Kandidaten 1 und 3 sind freigegeben, und der Abschluss endet mit „Abgelegt vollständig“ und allen 5 Messpunkten. Integrationstest mit echtem Kern.
- [ ] **AC-2 Keine Annahme (GDD AC-32).** Lehnt der Kern eine Bestätigung ab oder antwortet er mit `nicht_gesichert`, `takt_unveraendert`, `soll_unveraendert` oder `wahl_unveraendert`, gibt es keinen Abschluss und keinen Ablage-Eintrag.
- [ ] **AC-3 Ohne eigenen Nachweis (GDD AC-33).** Hat das Fenster schon `eingriffe_nachweis_max` = 3 Maßnahmen und wird eine Maßnahme bei r = 2 angenommen, entsteht kein Abschluss. Der Ablage-Eintrag enthält 2 Messpunkte, ist als „ohne eigenen Nachweis“ und „unvollständig“ markiert.
- [ ] **AC-4 Früh bestätigt (GDD AC-34).** Wird eine Maßnahme mit eigenem Nachweis bei r = 0 bestätigt, startet der Abschluss sofort; vor Messpunkt 1 h liegt kein Messpunkt in der Ablage. (Der Strichteil von GDD AC-33 und AC-34 liegt in Story 017.)

---

## Implementation Notes

- Das Flag „eigener Nachweis“ kommt mit der Annahme aus Brennpunkte und Maßnahmen (Hinweis „Ohne eigenen Nachweis“; `BM-Double`). Das Nachweis-Epic hat noch keine Stories; bis dahin liefert der Test das Flag über den Double.
- Für AC-3 und AC-4 genügt ein Ablage-Eintrag im Speicher; Größe, Überlauf und Kodierung kommen in Story 015, die Strichelung in Story 017.

---

## Out of Scope

- Story 014: `abschluesse_max` und Verwerfen von Abschlüssen
- Story 015: Ablage-Kodierung und Überlauf

---

## Files

- `src/systeme/prognose/prognose_abschluss.gd` (neu)
- `src/systeme/prognose/prognose.gd`
- `tests/integration/prognose/prognose_abschluss_test.gd` (neu)
- `tests/unit/prognose/prognose_abschluss_regeln_test.gd` (neu)
- `tests/integration/prognose/prognose_lauf_reihum_test.gd` (eine Zeile: `lauf_rechner()` statt Cast von `rechner()`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/prognose/prognose_abschluss_test.gd` — must exist and pass

**Status**: [x] Erstellt, grün: `tests/integration/prognose/prognose_abschluss_test.gd` (7 Fälle), `tests/unit/prognose/prognose_abschluss_regeln_test.gd` (6 Fälle)

---

## Dependencies

- Depends on: `production/epics/prognose/story-011-neustart-verwerfen-nummer.md`
- Wartet auf (ohne Story, nicht blockierend): Flag „eigener Nachweis“ aus dem Nachweis-Epic (bis dahin `BM-Double`)
- Unlocks: `production/epics/prognose/story-014-abschluesse-begrenzen-verwerfen.md`, `production/epics/prognose/story-019-determinismus-keine-wirkung.md`

---

## Completion Notes

- `Prognose.rechner()` liefert jetzt den `PrognoseRechnerVerbund` (Story 012 verdrahtet); der Lauf-Rechner allein über `lauf_rechner()`.
- `PrognoseAbschluss` rechnet Basis- und Kandidaten-Fork weiter, hängt Messpunkte an den Ablage-Eintrag; Ende vollständig/unvollständig, meldet sich ab.
- Das Flag „eigener Nachweis“ kommt über `Prognose.nachweis_verdrahten(Callable, art_nummern)`; ohne Verdrahtung gilt „kein eigener Nachweis“ (kein Abschluss). Der Host verdrahtet es noch nicht (wartet auf Nachweis-Epic / BM).
- `pausiert()` und `rueckfall()` beenden laufende Abschlüsse unvollständig (Eintrag bleibt). `abschluesse_max` und Überlauf: Story 014.
- Die Ablage lebt im Speicher von `Prognose` (`ablage()`), angelegt in `einstellungen_setzen`; Spielstand-Anbindung ist Story 016.
- Eingriffs-ID 9 aus GDD AC-31 ist ein Beispiel; der Test nutzt die ID des Kerns.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Fork-Freigabe nicht belegt, Zyklus Abschluss↔Prognose, stille Art-Nummer 0, triviale Unit-Tests); behoben bis auf die echte Speicherfreigabe der Forks: KernFork wird nie freigegeben (Kern-Befund), Folgestory simulationskern/068. Volle Suite vor dem Commit: 4150 Fälle, 1 Failure (Architektur-Scan: floor in prognose_ablage_quelle.gd), vom Koordinator behoben; Scan und Ablage-Tests danach grün.
