# Story 019: Bauwerkzeug, Hafenabstand und Referenzraum

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Das Werkzeug prüft Hafenabstand (`sehne_min`) und den Referenzraum 390 × 844 dp offline und bricht bei jedem Verstoß mit Nennung des Punkts ab.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Headless-Lauf; keine post-cutoff APIs.

**Control Manifest Rules (this layer)**:
- Required: `sehne_min` aus `werkzeug.json`; Abbruch nennt Hafen, Paar oder Punkt.
- Forbidden: Prüfung auf dem Gerät.
- Guardrail: Grenzwerte werden exakt geprüft (39 dp fällt durch, 40 dp besteht; x = 390 besteht, x = 391 fällt durch).

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Edge Cases, AC-08, AC-31):*

- [x] Zwei Häfen im Abstand von 39 dp brechen den Build ab; im Abstand von 40 dp läuft er weiter.
- [x] Ein Hafen auf x = 390 lässt den Build weiterlaufen; auf x = 391 bricht er ab und nennt den Punkt; entsprechend für y = 844 und 845.
- [x] Ein Verbindungspunkt außerhalb des Referenzraums bricht ebenfalls ab und nennt den Punkt; ein Kontrollpunkt darf außerhalb des Bildes liegen (x −250 bis 650, y −200 bis 1100).

---

## Implementation Notes

*Aus GDD Formeln (Kartenlänge, Variablen A, B, K):*

`tools/weltdaten/lage_pruefung.gd` mit `hafenabstand_pruefen` und `referenzraum_pruefen`. Die Abstandsprüfung rechnet im Quadrat ohne Wurzel für ganzzahlige Punkte, damit die Grenze 40 exakt ist.

---

## Out of Scope

- Story 022: Ausgabe der Verstöße im Lauf.

---

## Files

- `tools/weltdaten/lage_pruefung.gd`
- `tests/unit/weltdaten_bau/weltdaten_bau_lage_test.gd`
- `tools/weltdaten/werkzeug.json` und `tools/weltdaten/werkzeug_konstanten.gd` (Feld `sehne_min` ergänzt)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten_bau/weltdaten_bau_lage_test.gd` — must exist and pass

**Status**: [x] Created, 13 Tests, alle bestanden (Suite 830 Tests, Exit 0)

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-014-bau-kartenlaenge-startwert.md`
- Unlocks: `production/epics/weltdaten/story-022-bau-werkzeug-lauf.md`

---

## Completion Notes

**Completed**: 2026-12-13

- AC 1: `test_abstand_39_faellt_durch_und_nennt_paar`, `test_abstand_40_besteht`, `test_abstand_diagonal_exakt_im_quadrat`, `test_alle_zu_nahen_paare_werden_gemeldet`.
- AC 2: `test_hafen_x_390_besteht_x_391_faellt_und_nennt_punkt`, `test_hafen_y_844_besteht_y_845_faellt`, `test_hafen_null_besteht_minus_eins_faellt`.
- AC 3: `test_verbindungspunkt_ausserhalb_faellt_und_nennt_paar_und_punkt`, `test_kontrollpunkt_darf_ausserhalb_des_bildes_liegen`, `test_kontrollpunkt_jenseits_des_bereichs_faellt`.
- Entscheidungen: `sehne_min` (40) neu in `werkzeug.json` und `WerkzeugKonstanten` (fehlte). Namen `LagePruefung`, `LageVerstoss`, `LageErgebnis` nach dem Muster von `PruefungDistanz` (`DistanzVerstoss`, `DistanzErgebnis`). `referenzraum_pruefen(haefen, boegen)`: `boegen` = Paar -> Array aus 1 oder 2 Bögen [A, K, B]; Verbindungspunkt = B des ersten Bogens. Kontrollpunkt jenseits von x −250..650 / y −200..1100 bricht ab (GDD Variable K), obwohl das AC nur die Innengrenze nennt.
- Offen: Verdrahtung und Ausgabe im Lauf gehört Story 022.

**Review 2026-12-13 (unabhängig)**: Urteil APPROVED WITH SUGGESTIONS, story-done COMPLETE WITH NOTES, Status bleibt Complete. Der Abbruch bei Kontrollpunkt jenseits des K-Bereichs deckt sich mit ADR-0004 Zeile 116 und dem GDD (Variable K); kein Widerspruch. Behoben: `verstoesse` jetzt `Array[LageVerstoss]`; `referenzraum_pruefen` hatte Zyklomatik 11, die Bereichsprüfung steht nun in `_im_k_bereich`. Offen: (1) `referenzraum_pruefen` setzt Bögen mit genau drei Punkten voraus (`bogen[1]` stürzt sonst ab); die Form prüft `Umriss`/Darstellungsprüfung, Story 022 muss sie vorher aufrufen. (2) Verbindungspunkt ist B des ersten Bogens; ein abweichendes A des zweiten Bogens bleibt hier ungeprüft und gehört zur Knickprüfung. (3) Kein Test, dass `gueltig()` bei fehlendem `sehne_min` scheitert.
