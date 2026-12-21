# Story 002: Zeichenliste mit fester Ebenenfolge, nur Positionen skalieren

> **Epic**: Karte und Netzdarstellung
> **Status**: Done with Notes
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regeln 6 und 8; Formel `stauchung_x`; AC-10, AC-15, AC-18)
**Requirement**: `TR-karte-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Karte baut je Bild eine Zeichenliste: Einträge mit Ebene 1 bis 14, `quelle`, `snapshot_id`, Bildlage, Strichstärke und Zeichengröße. `_draw` zeichnet nur aus dieser Liste; Tests lesen sie über einen Test-Seam. Die Liste ist die gemeinsame Prüfgrundlage fast aller Logic- und Integration-Stories dieses Epics.

**ADR Governing Implementation**: N/A — stabile Zeichenordnung und der Test-Seam „Zeichenliste“ sind in keiner ADR festgelegt (ADR-0007 §5, ADR-0005 §6 und ADR-0008 §6 berühren es nur; Epic „Untraced Requirements“, keine Sperre bei Stufe standard).
**ADR Decision Summary**: Angrenzend: ADR-0007 §1 (ein Bild aus einem Snapshot) und ADR-0005 (`quelle` als Sortierschlüssel innerhalb einer Ebene); ADR-0008 §6 (Seams getrennt vom fachlichen Code).
**ADR Version**: N/A (angrenzend 2026-12-11 ADR-0007, 2026-12-11 ADR-0005, 2026-12-07 ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: 2D-Linien ohne Antialiasing-Saum (4.7, Verhaltensänderung); `draw_*`-Aufrufe nur in `_draw`.

**Control Manifest Rules (this layer)**:
- Required: Seams liegen getrennt vom fachlichen Code (Muster `KarteSeams`).
- Forbidden: Lesen aus mehr als einem Snapshot in einem Bild.
- Guardrail: keine Allokation großer Arrays je Bild ohne Not (Bildbudget 16,6 ms, ADR-0003).

---

## Acceptance Criteria

*From GDD `design/gdd/karte-und-netzdarstellung.md`, scoped to this story:*

- [x] **AC-15** (Regel 8) **GIVEN** `KN_M` mit allen Zeichenarten, **WHEN** die Zeichenliste eines Bildes gelesen wird, **THEN** folgen die Ebenen der Ordnung 1 bis 14, und innerhalb einer Ebene steigt `quelle`.
- [x] **AC-18** (Regel 6) **GIVEN** `KN_M`, **WHEN** von der Übersicht in die Nahsicht gewechselt wird, **THEN** sind Rumpflängen (14 und 22 dp), Ringstärke 1,5 dp, Routenstärke und Schriftgröße in der Zeichenliste gleich, nur die Positionen sind mit `nah_faktor` skaliert.
- [x] **AC-10** (`stauchung_x`) **GIVEN** 390 dp Breite im Lauf, **WHEN** gestaucht wird, **THEN** ist der Faktor 0,856, Bild-x 0 der Übersicht liegt bei 56 dp, Referenz-x 0 bei 91,0 dp, und Strichstärken und Zeichengrößen der Zeichenliste sind unverändert.

---

## Implementation Notes

- Ebenen nach der Tabelle in Regel 8 (1 Meer bis 14 Führungsring); innerhalb einer Ebene stabile Sortierung nach `quelle` (Schiffe und Reisen).
- Eine einzige Transformation Referenz → Bild (Maßstab, Versatz, Stauchung) wirkt nur auf Positionen; Strichstärke, Zeichengröße und Schrift bleiben in dp (Art Bible: „Die Schriftgröße schrumpft nicht“).
- `stauchung_x = (B − streifen_b) / B`, Bild-x im Lauf = `streifen_b + x_ue · stauchung_x`; `streifen_b` 56 gehört System 16 (Konstante, nicht Datenwert der Karte).
- Test-Seam „Zeichenliste lesen“ in `KarteSeams` oder als lesbare Eigenschaft; wirkt im Testbau, ändert nichts am Zeichnen.
- Für AC-15 reicht eine Fixture mit je einem Eintrag jeder Art; das Zeichnen selbst prüfen die Visual-Stories.

---

## Out of Scope

- Story 003: Maßstab und Versatz (die Werte, die hier nur angewendet werden)
- Story 014: Wann die Stauchung gilt (Lauf)

---

## Files

- `src/anzeige/karte/zeichenliste.gd`, `src/anzeige/karte/karte_transform.gd` (neu)
- `src/anzeige/karte/karte.gd` (Zeichenliste je Bild, `_draw`), `src/anzeige/karte/karte_bild.gd` (`transform`, `zeichenliste`), `src/anzeige/karte/karte_werte.gd` (`petrol`, `nah_faktor`); `karte_seams.gd` unverändert (Seam ist die lesbare Eigenschaft `Karte.bild().zeichenliste`)
- `assets/data/darstellung/karte.json` (`petrol`, `nah_faktor`)
- `tests/unit/karte/karte_zeichenliste_test.gd`, `tests/fixtures/karte/kn_m_zeichenarten.gd` (neu), `tests/support/karte/karte_fakes.gd` (`KarteMitElementen`)
- Beleg: `tests/web/karte_zeichenliste_szene.gd/.tscn` (neu), Route in `tests/web/testgeruest_web.gd`, `karte.json` im Testbau-Filter von `export_presets.cfg`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/karte/karte_zeichenliste_test.gd` — must exist and pass.

**Status**: [x] Created; grün (siehe Completion Notes)

---

## Dependencies

- Depends on: `production/epics/karte/story-001-kartenknoten-liest-nur-snapshots.md`
- Unlocks: Stories 004 bis 024 (Prüfgrundlage Zeichenliste)

---

## Completion Notes

**Completed**: 2026-12-21
**Verdict**: COMPLETE WITH NOTES. ACs 3/3: AC-15 `karte_zeichenliste_test::test_ebenen_folgen_der_ordnung_und_quelle_steigt` (plus stabile Folge `test_gleiche_quelle_bleibt_in_einfuegefolge`), AC-18 `test_nahsicht_skaliert_nur_positionen`, AC-10 `test_stauchung_im_lauf`.
**Tests**: Karte-Suiten (unit + integration) 30 Tests, Exit 0. Volllauf `tools/ci/run-tests.sh`: einmal nach Story 003 im Hintergrund gestartet (gilt für beide Stories), Ergebnis offen.
**Test Evidence**: `tests/unit/karte/karte_zeichenliste_test.gd`; Run-and-observe: `production/qa/evidence/karte-002-zeichenliste/` (Übersicht und Nahsicht im Chromium-Testbau, `evidence.md`).
**Deviations**: ADVISORY: TR-karte-012 ohne ADR (Epic „Untraced Requirements“, keine Sperre bei standard). Im Spiel zeichnet die Karte bisher nur das Meer; die übrigen Zeichenarten liefern die Stories 004 ff.
**Reviewed by**: lean (Gates übersprungen)

## Calls beyond the design
- Formen der Zeichenliste: `flaeche`, `linie`, `kreis`, `ring`, `rumpf`, `text`; bei `flaeche` ist der zweite Punkt die Größe, bei `rumpf` die Richtung (nicht transformiert, damit Rumpflänge in dp bleibt) · kept 2026-12-21
- Test-Seam „Zeichenliste lesen“ als lesbare Eigenschaft `KarteBild.zeichenliste`; Test-Doubles ersetzen `Karte._elemente_lesen` · kept 2026-12-21
- Neu gezeichnet wird bis Story 009 bei neuer Snapshot-Kennung oder geänderter Bildgröße · kept 2026-12-21
- `STREIFEN_B` 56 als Konstante in `KarteTransform` (gehört System 16) · kept 2026-12-21
