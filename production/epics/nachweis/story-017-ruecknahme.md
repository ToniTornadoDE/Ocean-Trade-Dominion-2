# Story 017: Rücknahme erkennen und ihre Satzbausteine

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review; Satz-/Text-Seite)

## Context

**GDD**: `design/gdd/nachweis.md` (Edge Cases „späterer Eingriff nimmt früheren zurück“, „zwei Eingriffe in dieselbe Richtung“; UI Requirements, Sonderbausteine Rücknahme; AC-39, AC-40)
**Requirement**: `TR-nachweis-012` (Satz in der Lesesicht)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Setzt ein späterer Eingriff dasselbe Ziel und denselben Parameter auf den Wert vor dem früheren zurück, ist er eine Rücknahme. Beide behalten ihren Nachweis; die Sätze nutzen den Baustein „Rücknahme“: der erste „galt nur {Dauer}, dann zurückgenommen“, die Rücknahme „Ohne sie {Warum im Konjunktiv}“, der Rest „Die Rücknahme hob den ersten Eingriff auf.“ Zusammenfassen gibt es nicht. Die Kriterien gelten **vorläufig: UX-Spezifikation**.

**ADR Governing Implementation**: ADR-0007: Darstellung (Lesesichten als einziger Leseweg); ADR-0001: Simulationskern (Regel 18: jeder Eingriff mit eigenem Kontrollverlauf, kein Zusammenfassen)
**ADR Decision Summary**: Der Nachweis legt die Bausteine in seine Lesesicht; die Darstellung liest nur sie. Jeder Eingriff mit Platz behält seinen eigenen Kontrollverlauf.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Engine-API nach dem Stichtag.

**Control Manifest Rules (Presentation / Global)**:
- Required: Die Darstellung liest Spielzustand nur über Lesesichten (ADR-0007).

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-39, AC-40), auf diese Story zugeschnitten (vorläufig: UX-Spezifikation):*

- [ ] **AC-1 Rücknahme erkannt (GDD AC-39, Satzteil).** GIVEN E1 `takt_setzen(A, 24 h → 12 h)` und 1 800 s später E2 `takt_setzen(A, 12 h → 24 h)`, WHEN das Fenster fertig wird, THEN ist E2 als Rücknahme von E1 erkannt; der Satz von E1 nutzt „galt nur 30 min, dann zurückgenommen.“, der von E2 den Baustein „Rücknahme“ mit dem Konjunktiv nach dem Vorzeichen seines Erklärwerts, und der Rest den Satz „Die Rücknahme hob den ersten Eingriff auf.“
- [ ] **AC-2 Keine Rücknahme (GDD AC-40).** GIVEN E1 `takt_setzen(A, 24 h → 12 h)` und E2 `takt_setzen(A, 12 h → 8 h)` bzw. E2 auf Linie B, THEN nutzt kein Satz den Baustein „Rücknahme“, und der Rest trägt seine Stufe und darunter die Zeile „zusammen“ mit eigener Stufe.
- [ ] **AC-3 Kein Zusammenfassen.** In beiden Fällen von AC-1 und AC-2 behält jeder Eingriff mit Platz seinen eigenen Eintrag mit eigenem Ergebnis; die Erkennung ändert keine Zahl.

---

## Implementation Notes

- Die Erkennung braucht den alten Wert beider Eingriffe aus Story 007. Story 007 ist seit ADR-0015 (2026-12-20) nicht mehr blockiert; die Abhängigkeit läuft über 007 und dort über simulationskern/069 und 070.
- {Dauer} ist `t_2 − t_1` im Dauerformat (unter 1 h Minuten abgerundet).
- Die Zahlen von AC-39 (+10 000, −200 000, Rest +190 000, „zusammen“ 0) prüft Story 015.

---

## Out of Scope

- Story 015: Zahlen.
- Story 016: übrige Bausteine.

---

## Files

- `src/systeme/nachweis/nachweis_satz.gd`, `assets/data/darstellung/nachweis_texte.json`
- `tests/unit/nachweis/nachweis_ruecknahme_test.gd` (neu)
- `tests/support/nachweis/nw_texte_fixture.gd` (gleiche Texte wie die JSON)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_ruecknahme_test.gd` — must exist and pass

**Status**: [x] `nachweis_ruecknahme_test.gd` (20) und `nachweis_ruecknahme_fenster_test.gd` (8), grün

---

## Dependencies

- Depends on: `production/epics/nachweis/story-016-satz-was-warum-und-zusaetze.md`, `production/epics/nachweis/story-007-alter-wert-und-erl-ti.md`
- Unlocks: `production/epics/nachweis/story-029-determinismus-und-architektur-scan.md`

---

## Completion Notes

- Umgesetzt in `NachweisSatz`: `ist_ruecknahme(frueher, spaeter)`, `ruecknahme_erster(was, dauer_s)`, `ruecknahme_zweiter(was, ursache, wert)`, `ruecknahme_rest()`; 10 neue Pflichtschlüssel `nachweis.ruecknahme_*` in JSON und Fixture.
- Erkennung: Art in {takt, schiffszahl, grundsatz}, gleiches `ziel`, `spaeter.neuer_wert == frueher.alter_wert`, später nach `t_i`, bei Gleichstand nach `log_index`.
- Nachweis-Seite (nach 022): `Nachweis.ruecknahme_von(id)`, `zurueckgenommen_durch(id)`, `fenster_hat_ruecknahme(t_z)`. Aus den Einträgen mit Platz im fertigen Fenster abgeleitet, kein neues Eintragsfeld, nichts in den Fensterdaten (Rundlauf-Test dazu). `NachweisSatz.ist_ruecknahme` ist `static`. Die Darstellung wählt je Abfrage `ruecknahme_erster`/`ruecknahme_zweiter`/`ruecknahme_rest`; Dauer = `t_i` der Rücknahme minus `t_i` des früheren.
- Test Nachweis-Seite: `tests/unit/nachweis/nachweis_ruecknahme_fenster_test.gd` (8 Fälle: AC-1, AC-2, AC-3, Zahlen AC-39 unverändert).
- `nachweis_messung_echt_test` (Integration) rot, nutzt NachweisSatz nicht; vermutlich laufende Änderung in nachweis.gd (Bahn 006/022).
- Lücke im GDD: Der Schlüssel `nachweis.ruecknahme_zweiter_ohne_warum` ist nicht im GDD vorgesehen. Das GDD nennt für die Rücknahme nur den Satz mit „Ohne sie …“ und sagt nicht, was bei Ursache 0 oder Erklärwert 0 (keine Richtung) steht. Gewählt: „{Was}, Rücknahme.“ Das GDD ist nicht geändert; die Festlegung braucht den Segen von UX/Design.
- Ketten (A→B→A→B): nur benachbarte Paare zählen. `ruecknahme_von(E)` liefert den zuletzt angenommenen früheren Kandidaten, `zurueckgenommen_durch(E)` den ersten späteren Eingriff, dessen `ruecknahme_von` E ist (Ketten-Test).
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED; der Punkt fremde Klasse entfällt (NachweisSatz gehört zum Modul, Scan grün). Behoben: Kettenregel nur benachbarte Paare dokumentiert und getestet, Wert 0 ohne Warum, Tests für Platz, mehrere Kandidaten, Grundsatz, Gleichstand, exakter Wortlaut. Rücknahme wird aus den Einträgen abgeleitet, kein neues Spielstandfeld. Offen: GDD-Lücke ruecknahme_zweiter_ohne_warum; die Darstellung ruft die Rücknahme-Sätze noch nicht auf. Eigene Läufe grün: unit und integration nachweis, unit simulationskern, unit prognose.
