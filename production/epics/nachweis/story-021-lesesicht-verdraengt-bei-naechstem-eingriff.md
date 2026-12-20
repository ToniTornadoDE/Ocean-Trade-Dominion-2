# Story 021: Lesesicht `verdraengt_bei_naechstem_eingriff` und Hinweistext

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/nachweis.md` (UI Requirements, Sonderbaustein „Hinweis vor dem Bestätigen“; AC-77)
**Requirement**: `TR-nachweis-017` (Kern bietet `verdraengt_bei_naechstem_eingriff` mit dem betroffenen Fenster; bei nur einem offenen Fenster nichts)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Rechnung steht im Kern: `KontrollVerwaltung.verdraengt_bei_naechstem_eingriff()` liefert `t_z` des Fensters, das der nächste Eingriff verdrängen würde, sonst −1 (simulationskern/036). Sie ist aber noch nicht über den `LesesichtPort` lesbar, und der Hinweistext des Nachweises fehlt. Diese Story macht beides lesbar; das Zeigen im Sheet bzw. Bestätigungsstreifen gehört der Entscheidungs-Oberfläche.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3 „Verdrängung (S2-a)“); ADR-0001: Simulationskern (Entscheidung 3); ADR-0007: Darstellung (Lesesichten als einziger Leseweg)
**ADR Decision Summary**: Die Lesesicht `verdraengt_bei_naechstem_eingriff` meldet der Entscheidungs-Oberfläche vor dem Bestätigen das betroffene Fenster; die Oberfläche zeigt den Hinweis des Nachweises „Damit bleibt der Nachweis ab {Wochentag} {Uhrzeit} ohne Ergebnis.“ Der Hinweis sperrt nichts und kostet keinen Tipp.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-13 (ADR-0001); 2026-12-11 (ADR-0007)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Engine-API nach dem Stichtag.

**Control Manifest Rules (Feature / Presentation)**:
- Required: Rückmeldung an die Oberfläche nur über Lesesichten im Snapshot (ADR-0007).

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-77), auf diese Story zugeschnitten:*

- [ ] **AC-1 (Teilbeleg) Meldung mit zwei Fenstern (GDD AC-77).** GIVEN zwei Fenster mit offenen Kontrollaufträgen (Lage aus GDD AC-76 vor dem Bestätigen von E5), WHEN die Lesesicht gelesen wird, THEN meldet sie `verdraengt_bei_naechstem_eingriff` mit dem Fenster F1, und der Hinweistext nennt dessen Beginn als Wochentag und Uhrzeit.
- [x] **AC-2 Keine Meldung mit einem Fenster.** GIVEN nur ein offenes Fenster, THEN meldet die Lesesicht nichts, und es gibt keinen Hinweistext.
- [x] **AC-3 Ohne Wirkung.** Lesen der Meldung ändert weder Prüfsumme noch Fehlerzähler noch die Zahl der Zwischenstände; der Hinweis sperrt kein Kommando.

---

## Implementation Notes

- Kern-Seite: die vorhandene Methode der `KontrollVerwaltung` über den `KernLesesichtPort` lesbar machen (Datei des Kerns; siehe Hinweis in Story 020).
- Nachweis-Seite: der Text steht in `assets/data/darstellung/nachweis_texte.json` (Story 016); Wochentag und Uhrzeit folgen aus der Spielzeit `t_z` mit der Spieluhr der Darstellung.

---

## Out of Scope

- Zeigen des Hinweises in der Entscheidungs-Oberfläche (deren Epic).
- Story 026: Verdrängung selbst mit echtem Kern.

---

## Files

- `src/kern/kern_lesesicht_port.gd`, `src/kern/ports/lesesicht_port.gd`
- `src/systeme/nachweis/nachweis_lesesicht.gd`
- `tests/integration/nachweis/nachweis_verdraengt_hinweis_test.gd` (neu)
- zusätzlich (Abweichung, klein): `src/systeme/nachweis/nachweis_satz.gd` (Pflichtschlüssel und `hinweis_verdraengt`), `assets/data/darstellung/nachweis_texte.json` und `tests/support/nachweis/nw_texte_fixture.gd` (Schlüssel `nachweis.hinweis_verdraengt`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_verdraengt_hinweis_test.gd` — must exist and pass

**Status**: [x] `tests/integration/nachweis/nachweis_verdraengt_hinweis_test.gd` (6 Fälle grün)

---

## Dependencies

- Depends on: `production/epics/nachweis/story-020-lesesicht-des-nachweises.md`, `production/epics/simulationskern/story-036-zwischenstaende-und-versuche.md`
- Unlocks: None

---

## Completion Notes

- `LesesichtPort.verdraengt_bei_naechstem_eingriff()` (Standard -1), `KernLesesichtPort` liest `kern.kontroll_verwaltung()`; `nachweis_lesen` stempelt den Wert über `NachweisLesesicht.verdraengung_setzen` (Duck-Typing wie beim Hook `lesesicht`; der Kern kennt die Sicht nicht).
- `NachweisLesesicht.verdraengt_beginn_s`, `meldet_verdraengung()`, `hinweis(satz, zeit_text: Callable)`. Die Spieluhr der Darstellung (Wochentag/Uhrzeit aus `t_z`) gibt es noch nicht; der Aufrufer reicht sie als Callable. Offen für die Entscheidungs-Oberfläche.
- Text `nachweis.hinweis_verdraengt` fehlte in der Textdatei (Story 016) und wurde ergänzt.
- Die Reflexion auf `_nachweis` in `nachweis_lesen` bleibt (Schuld, nicht Teil dieser Story).
- Review-Änderungen: AC-1 nur als Teilbeleg. Belegt ist, dass die Sicht F1 meldet, der Beginn von F1 an die Uhr-Callable geht und der Satz deren Text trägt. Die Formatierung „Wochentag und Uhrzeit“ folgt mit der Spieluhr der Darstellung.
- `nachweis_satz.gd`: freie Divisionen durch `Festkomma.ab_div` ersetzt (Befund aus 029). Fehlende Uhr, leerer Uhrtext und fehlender Setzer melden per `push_error`.
- Abweichung von GDD AC-76: Die Lage ist zwei Fenster mit je einem offenen Auftrag (zwei Eingriffe, je ein Besuch), nicht F1 mit E1 fertig und E2 offen und F2 mit E3. Der Aufbau mit fertigem E1 braucht eine Nachweis-Rechnung im echten Kern und ist Story 026 (Verdrängung mit echtem Kern).
- Fixture-Grenzen: `kern_regeln.json` nennt `zwischenstand_max` 2. Die Produktions-Regeldaten unter `assets/data` enthalten `zwischenstand_max` und `kontroll_versuche_max` bisher nicht (kein Leser, `kontroll_grenzen_setzen` ist VORLÄUFIG); ein Abgleich ist nicht möglich. ADR-0006 §3 nennt 2.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED; behoben: AC-1 als Teilbeleg (Beginn an die Uhr, Satz trägt deren Text; Wochentag und Uhrzeit folgen mit der Spieluhr der Darstellung), leerer Uhrtext und fehlender Setter melden per push_error, Test verschärft, freie Divisionen in nachweis_satz.gd über Festkomma.ab_div (Befund aus nachweis/029). Offen: Lage nach GDD AC-76 nicht im Test (deckt nachweis/026), zwischenstand_max fehlt in den Produktions-Regeldaten (Host-Bindung in Arbeit), Darstellung zeigt den Hinweis noch nicht. Eigene Läufe grün: nachweis_verdraengt_hinweis_test, nachweis_architektur_scan_test, unit nachweis, unit simulationskern.
