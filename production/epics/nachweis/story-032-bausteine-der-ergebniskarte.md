# Story 032: Bausteine der Ergebniskarte (Umlauf, ohne Schiff, Warum-Wert, Fensterdaten v2)

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa ein Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/nachweis.md` (Edge Cases „kürzer als ein Umlauf“ und „noch kein Schiff zugeteilt“, Sonderbausteine, Interaktionstabelle; AC-42, AC-46, AC-63)
**Requirement**: `TR-nachweis-012` (Lesesicht mit Stufe, Satz, Betrag, Vergleich), `TR-nachweis-010` (Persistenz, ≤ 1 536 Byte je Fenster)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Ergebniskarte braucht für ihre Felder 3 bis 5 Werte, die die Lesesicht bisher nicht trägt: den Umlauf für den Zusatz „kürzer als ein Umlauf“, den Merker „noch kein Schiff zugeteilt“ und den Wert des dominanten Erklärwerts für das Warum (auch „Dabei …“ im Rest). Der Nachweis schreibt sie als Festwerte in den Eintrag; die Lesesicht reicht sie als Bausteine weiter, den Satz baut die Darstellung.

**ADR Governing Implementation**: ADR-0015, Abschnitt „Nachtrag 2026-12-22: Bausteine der Ergebniskarte“
**ADR Decision Summary**: Bausteine statt fertiger Sätze; Festwerte `umlauf_s` (beim Annehmen gelesen, am Fensterende erneuert, solange die Linie besteht; −1 ohne Umlauf), `ohne_schiff` (nur `linie_kaufen`, am Fensterende) und `ergebnis_v` mit Gültigkeitsbit; Fensterdaten Version 2 (Felder 21 und 22, Bits 32 und 64) mit Migration aus Version 1.
**ADR Version**: 2026-12-22 (ADR-0015)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: —

**Control Manifest Rules (Feature)**:
- Required: nur Ganzzahlen, keine Fließkommazahlen (Architektur-Scan).
- Forbidden: Texte im Simulationszustand.

---

## Acceptance Criteria

- [x] **AC-1 Format v2.** `NachweisEintrag.zu_text` schreibt 22 feste Felder (`umlauf_s` und `ergebnis_v` als Felder 21 und 22) und die Bits `BIT_OHNE_SCHIFF` (32) und `BIT_ERGEBNIS_V_GUELTIG` (64); `aus_text` liest den Text bytegleich zurück.
- [x] **AC-2 Migration v1.** Ein Text der Version 1 (20 feste Felder) liest sich mit `umlauf_s` = −1, `ohne_schiff` falsch und `ergebnis_v` ungültig; alle übrigen Werte und die Beiträge bleiben. `Nachweis.zuruecksetzen` nimmt Fensterdaten der Version 1 und 2 an (auch Rest und „zusammen“ im Fenster), jede andere Version bleibt „unlesbar“; `fensterdaten_lesen` schreibt immer Version 2.
- [x] **AC-3 `ergebnis_v`.** Beim Fertigstellen trägt jeder Eintrag mit `ursache` ≠ 0, auch der Rest, das `ergebnis_v` der Messwertart seines dominanten Erklärwerts (1 teu, 2 wartezeit_kai_s, 3 fracht_wartend_teu) mit gesetztem Gültigkeitsbit; bei `ursache` = 0 oder „nicht ermittelt“ ist das Bit aus.
- [x] **AC-4 `umlauf_s`.** Bei `takt_setzen`, `schiffszahl_setzen` und `linie_kaufen` liest der Nachweis den Umlauf der Linie `ziel` beim Annehmen und am Fensterende des Hauptverlaufs, solange die Linie dort besteht; bei allen anderen Arten bleibt −1.
- [x] **AC-5 `ohne_schiff`.** Bei `linie_kaufen` ist der Merker wahr, wenn die gekaufte Linie am Fensterende besteht und die Lage „ohne Schiffe“ hat; fehlt die Linie, bleibt er falsch.
- [x] **AC-6 Lesesicht.** `NachweisLesesicht.Zeile` trägt `umlauf_s`, `ohne_schiff`, `ergebnis_v` und `ergebnis_v_da`; Werte nur bei ermittelter Zeile, sonst die Grundwerte.
- [x] **AC-7 Budget.** Das größte Fenster der Fixtures bleibt mit Version 2 unter 1 536 Byte.

---

## Implementation Notes

- `aus_text(text, version)`; die Version reichen `Nachweis.zuruecksetzen` und `NachweisFenster.aus_wertbaum` durch.
- Den Umlauf liest der Nachweis aus `LinienSicht` der Liniennetz-Lesesicht (Register-Schlüssel `liniennetz`); die Lage „ohne Schiffe“ ist `LageUrteil.Lage.OHNE_SCHIFFE`.
- `Zeile.satz` ist seit dem 2026-12-23 entfernt: Der Adapter der Ergebniskarte nutzt die Bausteine, niemand las das Feld mehr.

---

## Out of Scope

- Der Adapter `src/anzeige/oberflaeche/ergebniskarte_daten_aus_fenster.gd` (Zeitraffer-Session).

---

## Files

- `src/systeme/nachweis/nachweis_eintrag.gd`, `nachweis.gd`, `nachweis_fenster.gd`, `nachweis_fertigstellen.gd`, `nachweis_lesesicht.gd`, `nachweis_messung.gd`
- `tests/unit/nachweis/nachweis_eintrag_v2_test.gd`, `tests/unit/nachweis/nachweis_bausteine_test.gd`

---

## Dependencies

- `production/epics/nachweis/story-022-*.md` (Fensterdaten), `story-015-*.md` (Fertigstellen), `story-020-*.md` (Lesesicht): Complete

## Completion Notes

**Completed**: 2026-12-23
**Criteria**: 7/7 belegt
**Deviations**: Story nennt Manifest 2026-12-19, aktuell 2026-12-21. Umlauf bei aufgelöster Linie: GDD am 2026-12-23 an ADR-0015 angeglichen.
**Test Evidence**: `tests/unit/nachweis/nachweis_eintrag_v2_test.gd`, `tests/unit/nachweis/nachweis_bausteine_test.gd`; volle Suite 7596/7596 auf `0d9591a9`
**Reviewed by**: self, no independent review (`/code-review` vor dem Sprint-Abschluss)

- Umgesetzt test-first. Tests: `tests/unit/nachweis/nachweis_eintrag_v2_test.gd` (9 Fälle, AC-1, AC-2, AC-7) und `tests/unit/nachweis/nachweis_bausteine_test.gd` (16 Fälle, AC-3 bis AC-6). AC-7 für das volle Fenster belegt der bestehende `tests/integration/nachweis/nachweis_spielstand_test.gd` (AC-3, ≤ 1 536 Byte, 21 Fenster im Rundlauf), jetzt mit Version 2.
- API: `NachweisEintrag.umlauf_s: int` (Grundwert `KEIN_UMLAUF` = −1), `ohne_schiff: bool`, `ergebnis_v: int`, `ergebnis_v_gueltig: bool`; `TEXT_FELDER` 22, `TEXT_FELDER_V1` 20, `BIT_OHNE_SCHIFF` 32, `BIT_ERGEBNIS_V_GUELTIG` 64; `NachweisEintrag.aus_text(text: String, version: int = 2) -> NachweisEintrag`; `NachweisFenster.aus_wertbaum(roh: Variant, version: int = 2)`; `Nachweis.FENSTERDATEN_VERSION` 2, `FENSTERDATEN_VERSION_MIN` 1; `NachweisFertigstellen.ergebnis_v_setzen(eintrag: NachweisEintrag, je_art: Dictionary) -> void`; `NachweisLesesicht.Zeile.umlauf_s: int`, `ohne_schiff: bool`, `ergebnis_v: int`, `ergebnis_v_da: bool`.
- Der Umlauf kommt aus `LiniennetzLesesicht.LinienSicht.umlauf_s` (eigener Commit 0f6b9f15). Der Nachweis liest das Liniennetz nur über die Lesesicht (Architektur-Scan); die Werte `Linie.Status.AKTIV` und `LageUrteil.Lage.OHNE_SCHIFFE` spiegelt er als `Nachweis.LINIE_AKTIV` und `LAGE_OHNE_SCHIFFE`, ein Test hält sie gleich.
- Gegenprobe: ohne Lesen am Fensterende und ohne `ergebnis_v_setzen` 6 Fälle rot.
- Läufe: unit/nachweis 303, integration/nachweis 109 (Scan nach der Spiegelung grün), unit/zeitraffer 176, unit/liniennetz 154, integration/liniennetz 112 grün. integration/simulationskern 430 mit 1 Rot im Zeitbudget `test_ac51_nachholen_48h_echter_kern_unter_budget_mit_tempo_ueber_eins` unter Last (Load ca. 6); einzeln zweimal grün.
- Regression am 2026-12-23 auf 779c51e3 plus Nachweis-Story 023: `nachweis`, `prognose`, `host`, `simulationskern`, `spielstand` (unit und integration), 2967 Fälle, 0 nicht bestanden. Keine volle Suite. Nach dem Entfernen von `Zeile.satz` liefen die Leser der Lesesicht noch einmal: `nachweis`, `zeitraffer`, `entscheidungs_oberflaeche` und `host` (unit und integration), 2001 Fälle, 0 nicht bestanden.

## Calls beyond the design
- none beyond the design
