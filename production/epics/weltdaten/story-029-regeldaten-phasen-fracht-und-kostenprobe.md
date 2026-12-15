# Story 029: Regeldaten: Phasen der Fracht-Ereignisarten und Kostenprobe-Werte

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Config/Data
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (abgeschlossen Sprint 19, S19-09, AC-1 bis AC-4; angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md`; `design/gdd/ereignisse.md`
**ADR Governing Implementation**: ADR-0001 (Phasen je Ereignisart)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Zwei ältere Sprintende-Befunde: (1) Für die Fracht-Ereignisarten fehlen die Phasen in den Regeldaten; ein Start meldet 5× `ereignisphase_fehlt`. (2) Die Kostenprobe-Werte aus ereignisse/011 stehen nicht in den echten Regeldaten.

---

## Acceptance Criteria

- [x] **AC-1** Die fünf Fracht-Ereignisarten stehen mit Kennung und Phase in `assets/data/regeldaten/regeldaten.json`, wie bei Schiffe (schiffe/016 AC-B2).
- [x] **AC-2** Ein Start über den Startweg mit den echten Regeldaten meldet kein `ereignisphase_fehlt` (E bleibt 0).
- [x] **AC-3** Die Kostenprobe-Werte aus ereignisse/011 stehen in den echten Regeldaten; der Test von ereignisse/011 läuft auch gegen sie grün.
- [x] **AC-4** Smoke-Check nach `production/qa/smoke-[date].md`.

---

## Implementation Notes

- Phasenwerte aus dem Fracht-GDD bzw. ADR-0001; fehlt ein Wert dort, als GDD-Aufgabe melden statt raten.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `assets/data/regeldaten/regeldaten.json`
- `assets/data/regeldaten/quelle/regeldaten_quelle.json` (Version 5, Arten 1 und 2)
- `assets/data/regeldaten/abdruecke.json`, `assets/data/regeldaten/regeldaten.json` (vom Bauwerkzeug erzeugt)
- `assets/data/regeldaten/kern_klasse_b.json` (neu: `messschwelle_us`, `c_max_us`)
- `tests/integration/fracht/fracht_regeldaten_phasen_test.gd` (neu, AC-1 bis AC-3)
- `tests/integration/weltdaten/weltdaten_mvp_bestand_test.gd` (Version 5, 5 Einträge in abdruecke.json)
- `production/qa/smoke-2026-12-15.md` (neu, AC-4)

## Test Evidence

**Story Type**: Config/Data
**Status**: [x] AC-1 bis AC-3 belegt durch `fracht_regeldaten_phasen_test.gd`; [x] AC-4 `production/qa/smoke-2026-12-15.md`

## Dependencies

- Depends on: `production/epics/weltdaten/story-027-vorlaeufiger-mvp-quelldatenbestand.md`
- Bezug (keine Kante, sonst Zyklus über die Epic-Kante `fracht/004 -> Epic weltdaten`): `production/epics/ereignisse/story-007-weltplan-und-planen.md`, `production/epics/ereignisse/story-011-kosten-je-spieltag.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`

## Completion Notes

- Regeldaten-Version 4 auf 5: Arten `nachfrage_wandel` (ID 1, Phase 5) und `fracht_entsteht` (ID 2, Phase 10) unter `ereignisse.ereignisarten` (ADR-0005 §5). Gebaut mit `tools/weltdaten/bauen.gd`.
- Abweichung vom Story-Text: Er nennt fünf Fracht-Arten. Fracht kennt vier Namen; `fracht_start` (ID 3) und `nachfrage_phase` (ID 4) sind nur Zufallsquellen ohne Phase (ADR-0005 §5: "–") und werden nicht eingereiht. Sie stehen nicht in der Datei; Phasen zu erfinden wäre geraten. Die "5×" sind nach dieser Zählung `nachfrage_wandel` plus `fracht_entsteht` je Hafen. Zu klären: GDD/ADR-Aufgabe, falls 3 und 4 doch Einträge brauchen.
- Kostenprobe: neue Datei `kern_klasse_b.json` (Klasse B, nicht in der Regeldaten-Version, ADR-0004). Werte 10000 und 2000 aus der Fixture, vorläufig, nicht am Referenzgerät gemessen. Die Datei trägt nur die zwei Werte; `Kern.klasse_b_uebernehmen` verlangt einen vollständigen Block, deshalb ergänzt der Test die übrigen Werte aus `kern_regeln.json`. Offen: Der Host liest die Datei noch nicht und übernimmt sie nicht in den Kern (eigene Aufgabe); ein vollständiger echter Kern-Klasse-B-Block fehlt.
- AC-3: Der Test von ereignisse/011 selbst (`ereignisse_kosten_test`) liest weiter die Fixture; der neue Test belegt, dass die echten Werte den Kern mit Sonde aufbauen.
- AC-4: Smoke-Check `production/qa/smoke-2026-12-15.md` (12 Testfälle grün, Exit 0). Code-Review (Kernphasen 3-7): APPROVED, Config/Data ohne Logik; Review-Befund: keiner. story-done: COMPLETE WITH NOTES (Notizen oben: 3 und 4 ohne Phase; Host liest `kern_klasse_b.json` noch nicht).
- Gesamtsuite (2026-12-15, nach Abschluss 028): 2900 Testfälle, 0 Fehler, Exit 0.
