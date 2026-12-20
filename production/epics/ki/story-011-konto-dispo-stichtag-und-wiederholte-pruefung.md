# Story 011: Konto: Dispo, Stichtagssekunde und wiederholte Prüfung

> **Epic**: KI-Reederei
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/ki-reederei.md` (Regel 10; States „Gedeckt/Im Dispo“; Edge Cases „Geld“; AC-24 Z.505, AC-25 Z.506, AC-28 Z.509)
**Requirement**: `TR-ki-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Im Dispo greifen nur S1, S2 und S5; Kauf und Kredit sind gesperrt. Der Zug liegt in Phase 60 nach dem Stichtag (Phase 50) und sieht die neue Kasse. Ein angenommenes KI-Kommando wirkt am Sekundenende; scheitert die wiederholte Prüfung, bleibt es ohne Wirkung und ohne Fehlerzähler.

**ADR Governing Implementation**: ADR-0005 (§4 Anwendung in Phase 255, §7 Sender); ADR-0001 (Rechenrangfolge)
**ADR Decision Summary**: `kommando_anwenden` wiederholt die vollständige Prüfung; scheitert sie, gilt für die KI: keine Wirkung, kein E.
**ADR Version**: ADR-0005 2026-12-11; ADR-0001 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Besonderheiten über die Basis hinaus (nur `int`, explizites `return` in typisierten Überschreibungen, 4.7).

**Control Manifest Rules (Core Layer)**:
- Required: `kommando_anwenden` wiederholt die Prüfung; scheitert sie: Spieler im Hauptverlauf E+1, KI ohne E — Z.348.
- Required: Phase 255 für Kommandos, `ki_zug` in Phase 60 — Z.361.

---

## Acceptance Criteria

*Aus `design/gdd/ki-reederei.md`, auf diese Story zugeschnitten:*

- [ ] **AC-24** (Z.505; vorläufig: Betriebskosten-Formel der Wirtschaft, Open Question 5) GIVEN `KI-Welt` mit `ki_reserve_tage` 0, Kai-Engpass an 5 (kais 1) und Bei Stau schon auf `kurz_laden` (`KI-Double` bei +100), WHEN der Zug +3600 läuft, THEN: bei `kasse` −1 Ruhe, 0 `kauf_vorpruefen`, kein `kredit_aufnehmen`; bei 0 `kredit_aufnehmen(3 000 000)`. GIVEN Szenario `IN`, THEN ist `kasse` bei +3600 4 000 000, nach +21 600 3 800 000, nach +410 400 200 000, nach +453 600 −200 000; die 43 Züge von +453 600 bis +604 800 geben nur Kommandos aus S1, S2 oder S5 oder Ruhe.
- [x] **AC-25** (Z.506) GIVEN `KI-Welt` nach AC-8 und einen Seam bei +20 000, WHEN Stichtag +21 600 (−200 000) und Zug +21 600 laufen, THEN sieht der Zug bei gesetzten 12 600 000 die Kasse 12 400 000 und gibt `region_erschliessen(5)`, `kasse` danach 1 600 000; bei 12 599 999 sieht er 12 399 999 und gibt `kredit_aufnehmen(1)`, +25 200 gibt dann `region_erschliessen(5)`. Kein KI-Kauf scheitert in der wiederholten Prüfung.
- [x] **AC-28** (Z.509) GIVEN `KI-Kette` und einen Seam, der in +3600 nach Phase 60 und vor dem Sekundenende `kasse` 7 199 999 setzt, WHEN die Sekunde endet, THEN entsteht kein Schiff und keine Kaufzeile; `kasse` bleibt 7 199 999, E bleibt unverändert.

---

## Implementation Notes

- Dispo-Erkennung aus der Lesesicht Wirtschaft (`kasse < 0` bzw. Zustand); S8 nur bei `kasse ≥ 0`.
- Szenario `IN` mit echter KI kommt aus story-013; der `IN`-Teil von AC-24 läuft nach story-013.
- AC-28 braucht einen Seam zwischen Phase 60 und 255 derselben Sekunde (Muster `investitionen/story-012`).

---

## Out of Scope

- Grenzen erreicht und Ablehnungen (story-012).

---

## Files

- `src/systeme/ki/ki_pruefleiter.gd` (ändern: Dispo-Sperre)
- `tests/unit/ki/ki_konto_dispo_test.gd` (neu), `tests/integration/ki/ki_stichtag_und_wiederholte_pruefung_test.gd` (neu)
- `tests/support/ki/nach_senden_port.gd` (neu, Seam nach Phase 60), `tests/fixtures/ki-reederei/regeldaten_ki0_reserve0.json` (neu, `ki_reserve_tage` 0, neuer Abdruck)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ki/ki_konto_dispo_test.gd`, `tests/integration/ki/ki_stichtag_und_wiederholte_pruefung_test.gd` — must exist and pass

**Status**: [x] Erstellt, grün (`ki_konto_dispo_test` 8 Fälle, `ki_stichtag_und_wiederholte_pruefung_test` 5 Fälle)

---

## Dependencies

- Depends on: `production/epics/ki/story-010-s5-takt-s2-grundsaetze-s3-kai.md`, `production/epics/wirtschaft/story-018-stichtagssekunde-und-dispo-verlauf.md`, `production/epics/investitionen/story-012-ki-kaeufe-und-kaufzeitpunkt.md`; für den `IN`-Teil von AC-24 `production/epics/ki/story-013-kommandoweg-ohne-journal-und-log-reihenfolge.md`
- Unlocks: `production/epics/ki/story-012-grenzen-ablehnungen-und-regel-8.md`

---

## Completion Notes

- Dispo-Sperre in `KiPruefleiter.laufen`: bei `lage.im_dispo` nach S2 nur noch S5, sonst Ruhe (S3, S4, S6, S7, S8 gesperrt, 0 `kauf_vorpruefen`).
- AC-24 ist nur zum Teil belegt und bleibt offen (`[ ]`): der Teil ohne `IN` (kasse -1 Ruhe, kasse 0 `kredit_aufnehmen(3 000 000)`) ist im echten Kern grün; der `IN`-Teil (Kassenverlauf, 43 Züge) wartet auf story-013.
- AC-25 und AC-28 im echten Kern belegt; AC-28 über eine Port-Hülle, die nach dem ersten angenommenen `kommando_senden` (Phase 60) die Kasse auf 7 199 999 setzt.
- AC-43 (Speichern und Laden mit `grundsatz_seit`) gehört laut Story-Zuordnung zu ki/017, nicht hierher.
- Abschluss (Koordinator, 2026-12-20): Review (cavecrew-reviewer): 0 blocker, 0 major, 3 minor; zwei Test-Lücken (AC-28 Gegenlauf und Kaufart, AC-25 Kaufzeile) behoben, Editor-Cache nicht im Commit. AC-24 ohne IN belegt (Unit und echter Kern); der IN-Teil (Kassenverlauf, 43 Züge) wandert nach ki/013 und bleibt dort offen. Eigene Läufe grün: 14 Ordner, KI-Integration nach dem Test-Fix erneut grün.
