# Story 021: Lesesicht `verdraengt_bei_naechstem_eingriff` und Hinweistext

> **Epic**: Nachweis
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean)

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

- [ ] **AC-1 Meldung mit zwei Fenstern (GDD AC-77).** GIVEN zwei Fenster mit offenen Kontrollaufträgen (Lage aus GDD AC-76 vor dem Bestätigen von E5), WHEN die Lesesicht gelesen wird, THEN meldet sie `verdraengt_bei_naechstem_eingriff` mit dem Fenster F1, und der Hinweistext nennt dessen Beginn als Wochentag und Uhrzeit.
- [ ] **AC-2 Keine Meldung mit einem Fenster.** GIVEN nur ein offenes Fenster, THEN meldet die Lesesicht nichts, und es gibt keinen Hinweistext.
- [ ] **AC-3 Ohne Wirkung.** Lesen der Meldung ändert weder Prüfsumme noch Fehlerzähler noch die Zahl der Zwischenstände; der Hinweis sperrt kein Kommando.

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

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_verdraengt_hinweis_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-020-lesesicht-des-nachweises.md`, `production/epics/simulationskern/story-036-zwischenstaende-und-versuche.md`
- Unlocks: None
