# Story 033: Zeitzeile oben auf der Karte

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regel 26, AC-49); `design/gdd/schiffe-und-reisen.md` (Lesesicht, AC-46)
**UX**: `design/ux/hauptbildschirm.md` (Zeitzeile, HB-14 bis HB-17)
**ADR Governing Implementation**: ADR-0007 §1 und §5, ADR-0005 §7. Keine ADR-Änderung: Kein ADR nennt die Felder der Schiffssicht, und §5 regelt nur das Neuzeichnen der Karte; die Zeile ist ein eigener Knoten von 17.

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [x] Schiffe AC-46: Die Lesesicht liefert `t_abfahrt` als voraussichtliche nächste Abfahrt.
- [x] HB-14: Inhalt der Zeile, frühestes Ereignis der eigenen Flotte.
- [x] HB-15: Lage in Safe Area und Rand, deckende Fläche, `kf_oben` unverändert, keine Eingabe.
- [x] HB-16: Höchstens ein Textwechsel je Spielminute.
- [x] HB-17: Kein Text mit Band, im Lauf, unter der Sperre und ohne Welt.
- [x] Die Zeiten kommen in Ortszeit aus `ZeitrafferBildWerte.zeit_text` und `uhr_text`.

---

## Out of Scope

- Umrechnung in Ortszeit: `production/epics/zeitraffer/story-019-ortszeit-der-anzeige.md`
- Sofortiges Ablegen des Startschiffs: Epic Nachweis

---

## Test Evidence

**Required evidence**: `tests/unit/entscheidungs_oberflaeche/zeitzeile_test.gd`, `tests/unit/schiffe/schiffe_lesesicht_test.gd`, `tests/integration/entscheidungs_oberflaeche/zeitzeile_eingehaengt_test.gd`; Bilder bei 390 × 844 und 320 × 568 in `production/qa/evidence/`.

**Status**: [x] Vorhanden, 2026-12-22. Bilder aus dem Web-Bau „Spieler“ im nachgestellten App-Modus, frisch gegründete Welt: `eo-zeitzeile-390-2026-12-22.png`, `eo-zeitzeile-320-2026-12-22.png`; mit Band im Tab `eo-zeitzeile-band-2026-12-22.png`. Wiederholbar mit `node tools/web/tipplauf/lauf.cjs <Bau> --teil zeitzeile`. Nicht am Telefon geprüft.

**Nachtrag 2026-12-23**: Bei fahrenden Schiffen fehlte der Hafenname („Küstenfrachter in  um 04:00“), weil die Schiffe-Sicht des Kerns `ziel_hafen` als 0 liefert. Der Host ergänzt ihn aus der Linie, auch für „Ziel“ im Schiffs-Panel. Tests: `tests/integration/host/host_oberflaeche_leser_test.gd`. Bilder: `eo-zeitzeile-ankunft-390-2026-12-23.png`, `eo-zeitzeile-ankunft-320-2026-12-23.png`. Seit `be25e202` liefert die Schiffe-Sicht `ziel_hafen` selbst; die Ergänzung im Host ist entfernt, ein Test am echten Kern belegt den Hafennamen.

## Offen

- Im Browser-Tab steht das Band „Probe im Browser“ dauerhaft, dort ist die Zeile deshalb nie zu sehen. Ob es dabei bleibt, entscheidet der Nutzer.

---

## Dependencies

- Depends on: `production/epics/zeitraffer/story-019-ortszeit-der-anzeige.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-23
**Criteria**: 6/6 erfüllt
**Deviations**: Nur Hinweise. Dass die Zeile unter der Sperre des Spielstands verschwindet (HB-17), prüft seit dem 2026-12-23 `test_unter_der_sperre_des_spielstands_steht_die_zeile_nicht`. Zeitraffer-Story 019 steht noch auf „In Review“. Die Frage unter „Offen“ (Zeile auch im Browser-Tab) ist weiter unbeantwortet. Am iPhone nicht gemessen.
**Test Evidence**: `tests/unit/entscheidungs_oberflaeche/zeitzeile_test.gd` (12 Fälle), `tests/unit/schiffe/schiffe_lesesicht_test.gd` (13) und `tests/integration/entscheidungs_oberflaeche/zeitzeile_eingehaengt_test.gd` (5), am 2026-12-23 grün; Bilder `production/qa/evidence/eo-zeitzeile-*.png`
**Reviewed by**: self, no independent review

## Calls beyond the design
- none beyond the design
