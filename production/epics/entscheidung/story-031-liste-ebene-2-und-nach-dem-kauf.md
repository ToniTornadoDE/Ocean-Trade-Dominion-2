# Story 031: Brennpunkt-Sheet als Ebene 2 der Liste und Rückmeldung nach dem Kauf

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (angelegt; offene Punkte aus den abgeschlossenen Storys 008 und 011)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regeln 5, 8, 10, 19)
**UX**: `design/ux/brennpunkt.md` (Navigation), `design/ux/investieren.md` (Linien-Vorschau, Gekauft, Nachweis-Warnung, IV-4, IV-4a, IV-6)
**Requirement**: `TR-oberflaeche-006`, `TR-oberflaeche-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Review vor dem Push (2026-12-22) fand in den abgeschlossenen Storys 008 und 011 Teile der UX-Specs, die nicht gebaut oder nicht verbunden sind. Diese Story nimmt sie auf.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1 Ruf-Schnittstellen, §2); ADR-0005: Kommandos und Lesesichten (§4 Eingriffs-ID)
**ADR Decision Summary**: Die Oberfläche liest Lesesichten und sendet Kommandos über den `KommandoPort`; die Karte zeichnet, was die Oberfläche ruft.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: keine besonderen.

---

## Acceptance Criteria

- [ ] **Liste → Sheet (aus 008):** Ein Tipp auf einen Listeneintrag öffnet das Brennpunkt-Sheet als Ebene 2. „‹ Zurück“ führt zur Liste; eine Wahl ist dann verworfen. Öffnet das Sheet ein Investieren-Blatt oder Hafen-Panel, rückt der Stapel nach und die Liste schließt.
- [ ] **Liste liest neu (aus 008):** Nach einer angenommenen Maßnahme und nach dem Schließen des Sheets laufen `EoBrennpunktliste.massnahme_angenommen` und `sheet_geschlossen`; die Liste zeigt den neuen Stand.
- [ ] **Ziel auf der Karte (aus 008):** `EoBrennpunktSheet.geloest_gemeldet` und `Oberflaeche.hervorhebung_gewechselt` haben einen Empfänger; die Karte hebt das Ziel des offenen Sheets hervor und löst es beim Schließen.
- [ ] **Gekauft (aus 011, IV-4, IZ1 A):** Nach der Annahme von Kai, Linie oder Region steht „Gekauft: …“ als erste Kopfzeile, bei Kai und Linie mit Kerbe in Knochen-Zwei am Eintrag; beides bis zur nächsten Wahl.
- [ ] **Linien-Vorschau (aus 011):** Der Takt-Schritt zeigt die Vorschau der künftigen Linie (etwa 94 dp auf REF, nur lesen) und die Ringe an den Stufen-Chips.
- [ ] **Nachweis im Streifen (aus 011, IV-4a, N18):** Der Streifen von `linie_kaufen` und `kai_kaufen` zeigt die Nachweis-Zeile und bei `verdraengt_bei_naechstem_eingriff` die Nachweis-Warnung darüber. Der Host liefert dafür eine Quelle.
- [ ] **Preis geändert (aus 011, IV-6):** Nach `preis_abweichend` steht „Der Preis hat sich geändert.“, Preis und Kasse danach sind neu, „Kaufen“ sendet den neuen Preis.

---

## Implementation Notes

- Die Quelle der Nachweis-Zeile und die Verbindung zur Karte berühren `src/host` und `src/anzeige/karte`: vorher mit den Epics Nachweis und Karte abstimmen.
- Die Preise sind heute fest; `preis_abweichend` lässt sich nur mit `FAKE_KERN` prüfen.

---

## Out of Scope

- Eingriffs-ID der Kommandos: erledigt am 2026-12-22 in `KommandoWeg` (`ARTEN_EINGRIFF`)
- Zwischenstand und `t_z` der Eingriffe: Kern und Host
- Story 021: Menü Spielstand

---

## Files

- `src/anzeige/oberflaeche/oberflaeche.gd`, `brennpunktliste.gd`, `brennpunkt_sheet.gd`, `investieren_blatt.gd`, `investieren_blatt_knoten.gd`
- `tests/integration/entscheidungs_oberflaeche/liste_ebene_2_und_nach_dem_kauf_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/entscheidungs_oberflaeche/liste_ebene_2_und_nach_dem_kauf_test.gd`, grün; Bilder der geänderten Screens in `production/qa/evidence/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-008-brennpunktliste-und-sonderlagen.md`, `production/epics/entscheidung/story-011-hafenwahl-linie-anlegen-schiffskauf.md`
- Unlocks: `production/epics/entscheidung/story-025-beleg-brennpunkte-und-prognose.md`
