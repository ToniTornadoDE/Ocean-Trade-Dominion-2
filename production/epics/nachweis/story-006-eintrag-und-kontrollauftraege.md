# Story 006: Eintrag bei Annahme eines Eingriffs und Kontrollaufträge

> **Epic**: Nachweis
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/nachweis.md` (Regeln 1, 2 und 6; Edge Cases „mehr als `eingriffe_nachweis_max` Maßnahmen“; AC-29, AC-30, AC-31, AC-75)
**Requirement**: `TR-nachweis-001` (Eintrag je angenommenem Spielerkommando mit ID ≠ 0); Nachweis-Seite von `TR-nachweis-002` (Aufträge je Fenster in zwei Kontingenten)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Nimmt der Kern ein Spielerkommando an, ruft er nach der Wirkung `kommando_angenommen(kommando, log_index, zeit, wirkung)`. Der Nachweis legt dann für jeden Eingriff (ID ≠ 0) einen Eintrag an und gibt die Kontrollaufträge zurück. Das Kontingent wendet der Kern an (`ZwischenstandAblauf._auftraege_ablegen` mit `KontrollPlaner.plaene`, simulationskern/035); der Nachweis führt im Eintrag, ob der Eingriff einen Platz hat oder „nicht ermittelt (Grenze erreicht)“ lautet. Alter Wert und `erl_ti` folgen in Story 007.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3 „Auftrag“); ADR-0005: Fachsystem-Modulvertrag (§4 `Wirkung` mit gezahltem Betrag, §7 Zeile Nachweis); ADR-0001: Simulationskern (Entscheidung 3, Key Interfaces `KontrollAuftrag`)
**ADR Decision Summary**: Je Fenster gibt es eine Auftragsliste: je Maßnahme mit Platz ein Kontrollverlauf ohne sie, je Investition mit Platz einer ohne sie, ab zwei Plätzen einer ohne alle. Je Auftrag stehen Eingriffs-ID, Kommando-Art, Ziel, alter und neuer Wert, der gezahlte Betrag aus dem Kommando (nicht aus dem Hauptbuch), Versuche und Status; Versuche und Status führt allein der Kern. Ein verworfenes Kommando löst kein `kommando_angenommen` aus.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-11 (ADR-0005); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Engine-API nach dem Stichtag; `Kommando` wird als Kopie übergeben (`KommandoLog.kopiere_kommando`).

**Control Manifest Rules (Feature)**:
- Required: Kontrollaufträge je Fenster: je Maßnahme mit Platz ein Verlauf ohne sie, je Investition mit Platz einer ohne sie, ab zwei Plätzen ein Verlauf ohne alle; je Auftrag Eingriffs-ID, Kommando-Art, Ziel, alter und neuer Wert, gezahlter Betrag aus dem Kommando, Versuche, Status (ADR-0006 §3).
- Forbidden: Der Nachweis sendet nie Kommandos und prüft keine.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-29, AC-30, AC-31, AC-75), auf diese Story zugeschnitten:*

- [ ] **AC-1 Nur Eingriffe (GDD AC-29).** GIVEN Meldungen für `takt_setzen`, `schiffszahl_setzen`, `grundsatz_setzen`, `linie_kaufen`, `kai_kaufen` und `linie_aufloesen` des Spielers mit IDs ≠ 0 sowie `schiff_kaufen` und `region_erschliessen` mit ID 0, WHEN der Nachweis sie verarbeitet, THEN legt er genau sechs Einträge an und für die Kommandos mit ID 0 weder Eintrag noch Auftrag.
- [ ] **AC-2 Inhalt des Eintrags (GDD AC-31 ohne alten Wert).** GIVEN ein angenommenes `takt_setzen(A, 12 h)` bei Spielzeit t, WHEN der Eintrag angelegt wird, THEN enthält er Eingriffs-ID, Kommando-Art, Ziel A, neuen Wert 12 h, `t_i` = t und Log-Index, aber keine Kopie der Prognose. Bei `linie_kaufen` enthält er den gezahlten Betrag aus `Wirkung.betrag`; ein `WA-Double` ohne Kaufzeile ändert ihn nicht.
- [ ] **AC-3 Aufträge.** GIVEN ein offenes Fenster mit `t_z`, WHEN ein Eingriff angenommen wird, THEN gibt `kommando_angenommen` einen `KontrollAuftrag` mit `t_z`, Eingriffs-ID, Art, Ziel, neuem Wert, Betrag und Status `offen` zurück; sobald zwei Eingriffe des Fensters einen Platz haben, zusätzlich genau einen Auftrag ohne alle (Eingriffs-ID 0). Weitere Meldungen erzeugen keinen zweiten Auftrag ohne alle.
- [ ] **AC-4 Kontingente im Eintrag (GDD AC-30, AC-75, Nachweis-Seite).** GIVEN vier Maßnahmen in einem Fenster, THEN tragen E1 bis E3 einen Platz und E4 den Grund „Grenze erreicht“ (Maßnahmen). GIVEN in Log-Reihenfolge E1 `linie_kaufen`, E2 bis E4 Maßnahmen, E5 `kai_kaufen` und E6 `linie_aufloesen` bei 3 und 2, THEN tragen E1 bis E5 einen Platz und E6 „Grenze erreicht“ (Investitionen). Die Plätze stimmen mit `KontrollPlaner.plaene` überein.

---

## Implementation Notes

- KI-Kommandos meldet der Kern gar nicht (`kommando.besitzer != BESITZER_SPIELER`); AC-1 prüft trotzdem, dass der Nachweis eine Meldung mit ID 0 ignoriert.
- Der Nachweis braucht dieselben Kontingentwerte wie der `KontrollPlaner` des Kerns (Klasse B in `kern_klasse_b.json`). Ob der Host den Planer oder die beiden Werte übergibt, legt `/dev-story` fest; der Nachweis darf die Plätze nicht anders zählen als der Kern.
- „Ziel“ ist je Art Linie, Grundsatz, Hafen (Kai) oder Investition; die Felder kommen aus `Kommando.nutzdaten` der jeweiligen Art.
- `KontrollAuftrag.alter_wert` bleibt bis Story 007 ungesetzt (0).

---

## Out of Scope

- Story 007: alter Wert und `erl_ti` im Eintrag.
- Story 009: Ergebnis „nicht ermittelt“ mit den Gründen des Kerns.
- Kern AC-39: Wirkung der Grenze im Kern.

---

## Files

- `src/systeme/nachweis/nachweis.gd`
- `src/systeme/nachweis/nachweis_eintrag.gd` (neu)
- `tests/unit/nachweis/nachweis_eintrag_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_eintrag_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-002-testgeruest-nw1-und-doubles.md`, `production/epics/nachweis/story-003-modulhuelle-port-und-anmeldung.md`, `production/epics/simulationskern/story-035-kontingente-ergebnis-und-rest.md`
- Unlocks: `production/epics/nachweis/story-007-alter-wert-und-erl-ti.md`, `production/epics/nachweis/story-008-fensterlebenslauf-und-hauptwert.md`
