# Story 006: Eintrag bei Annahme eines Eingriffs und Kontrollaufträge

> **Epic**: Nachweis
> **Status**: Complete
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
- Persistenz der Einträge und der Kontingentzähler je Fenster (heute nur im Speicher, `zuruecksetzen` leert sie): Story 008 (Fensterlebenslauf) bzw. 007 klären; bis dahin Folgearbeit.
- Verdrahtung im Host (`Nachweis.planer_quelle_setzen`, `zieltabellen_setzen` in `Host.nachweis_anmelden`): erledigt in `Host._nachweis_zieltabellen_binden`.

---

## Files

- `src/systeme/nachweis/nachweis.gd`
- `src/systeme/nachweis/nachweis_eintrag.gd` (neu)
- `tests/unit/nachweis/nachweis_eintrag_test.gd` (neu)
- `tests/integration/nachweis/nachweis_kontingente_kern_test.gd` (neu)
- `src/host/host.gd` (`nachweis_anmelden` bindet Planer und Zieltabellen)
- `tests/integration/host/host_nachweis_kontingente_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_eintrag_test.gd` — must exist and pass

**Status**: [x] `tests/unit/nachweis/nachweis_eintrag_test.gd`, 15 Fälle grün

---

## Dependencies

- Depends on: `production/epics/nachweis/story-002-testgeruest-nw1-und-doubles.md`, `production/epics/nachweis/story-003-modulhuelle-port-und-anmeldung.md`, `production/epics/simulationskern/story-035-kontingente-ergebnis-und-rest.md`
- Unlocks: `production/epics/nachweis/story-007-alter-wert-und-erl-ti.md`, `production/epics/nachweis/story-008-fensterlebenslauf-und-hauptwert.md`

---

## Completion Notes

- Nutzdaten-Schlüssel: `linie_kaufen` liest das Ziel aus `neue_quellen[0]` (vom Kern vorgemerkt, `kommando_dienst.gd`). `hafen` und `zahl` von `kai_kaufen` sind VORLÄUFIG (GDD nennt nur „Hafen, Zahl, Kaufpreis“); mit investitionen/009 abgleichen. Die Tests schreiben für `kai_kaufen` keinen Schlüssel fest.
- Planer: `Nachweis.planer_quelle_setzen` liest den Planer des Kerns je Aufruf; Test `nachweis_kontingente_kern_test` vergleicht die Plätze im Eintrag mit den Aufträgen, die der Kern ablegt (Grenzen 2/1 statt 3/2). Ohne gebundenen Planer: einmalig `push_warning`, es gelten die Vorgaben.
- Auftrag ohne alle: nur `t_z` und ID 0 (ADR-0001: ID 0 = Verlauf ohne alle; keine Art, kein Ziel, kein Wert, kein Betrag).
- `t_z` unbekannt (-1) bei einer Meldung: `push_warning`, der Eintrag entsteht trotzdem (das GDD nennt keinen Verwurf).
- Frage: `ZwischenstandAblauf` leert `_eingriffe` und `_ohne_alle` nie (auch nicht für abgelaufene Fenster); nicht geändert, zur Klärung beim Kern.
- Frage: `KontrollVerwaltung.auftrag_ablegen` hängt nur an und führt (t_z, eingriff_id) nicht zusammen (ADR-0001 „Zusammenführen“). Nach dem Laden kann eine erneute Meldung derselben ID einen zweiten Auftrag anlegen, wenn die Aufträge aus dem Platz zurückkehren; der Nachweis dedupliziert nur seine eigenen Einträge. Folgearbeit.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (linie_kaufen las den nicht geschriebenen Schlüssel quelle, Host baute den Nachweis ohne Kern-Planer, stille Vorgaben, Persistenz-Scope, Auftrag ohne alle, t_z = -1); behoben: neue_quellen aus KommandoDienst, Host bindet planer_quelle_setzen und zieltabellen_setzen, Integrationstests gegen die Kern-Aufträge und über den Produktionsstart. Volle Suite (suite-11): 4392 Fälle, einziger Fehler im Scan von nachweis/010, behoben in 6282feed. Folgearbeit: kai_kaufen-Schlüssel mit investitionen/009 abgleichen; Persistenz der Einträge (Story 008); Kern führt gleiche Aufträge nach dem Laden nicht zusammen; ZwischenstandAblauf leert _eingriffe/_ohne_alle nie.
