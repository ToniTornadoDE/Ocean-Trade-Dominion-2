# Story 029: Ergebniskarte des Nachweises, Inhalt, Pille und Rest

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Ready
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (angelegt; Besitz der Nachweis-ACs zur Kartenoptik an dieses Epic, Entscheidung des Koordinators im Auftrag des Nutzers)

## Context

**GDD**: `design/gdd/nachweis.md` (Regeln 8 bis 12; UI Requirements, Tabelle der Ergebniskarte; AC-63, AC-63b, AC-64); `design/gdd/entscheidungs-oberflaeche.md` (Regel 17, Zeile „Kerbe (Nachweis)“)
**Requirement**: `TR-oberflaeche-006`; übernommen aus dem Nachweis-Epic: Anzeige-Teil von `TR-nachweis-012` (Lesesicht: Stufe, Satz, Betrag, Vergleich)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Ergebniskarte ist ein eigenes Bauteil der Oberfläche. Sie zeigt einen Eintrag der Nachweis-Lesesicht: Stufenwort als Pille, Vergleich mit der Prognose, Satz, Zusatz und darunter klein den Betrag. Ab zwei Eingriffen steht die Karte „Zusammenspiel/Markt“ mit der Zeile „zusammen“ darunter. Ein Eintrag „nicht ermittelt“ zeigt nur den Grund. Dasselbe Bauteil nutzen das Kerbe-Sheet (Story 028) sowie die Liste in Rückkehr-Ansicht und Logbuch (Epic Zeitraffer, Stories 014 und 016).

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (Lesesicht des Nachweises); ADR-0007: Darstellung (§2 Lesesichten)
**ADR Decision Summary**: Die Darstellung liest den Nachweis nur über seine Lesesicht und rechnet keine Werte nach. Texte und Stufen kommen fertig aus der Lesesicht; die Karte formatiert nur.
**ADR Version**: ADR-0006 2026-12-11; ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Pille als `PanelContainer` mit `StyleBoxFlat` (gefüllt oder nur Rand); keine neue API nach 4.3 nötig.

**Control Manifest Rules (this layer)**:
- Required: Lesen nur über `LesesichtPort`; Farben und Größen aus der Theme-Ressource, nicht als Konstante im Code.
- Forbidden: Referenz auf den Nachweis selbst; eigene Stufen-Schwellen; Beträge nachrechnen.
- Guardrail: Knochenweiß-Fläche nur für die positive gefüllte Pille (Nachweis, UI Requirements).

---

## Acceptance Criteria

- [ ] **Nachweis AC-63** (UI, Regeln 8 bis 10) **GIVEN** E1 aus Nachweis AC-6 mit `sp` = +2, **WHEN** die Liste geöffnet wird, **THEN** zeigt die Karte das Stufenwort „Plus · groß“ als gefüllte Pille (Knochenweiß, Text Petrol), „stärker als prognostiziert“, den Satz mit „120 TEU“, den Zusatz „Das Fenster war kürzer als ein Umlauf (8 h von 12 h); spätere Wirkung fehlt.“ und darunter klein „+6 300,00 Geld in 8 h“.
- [ ] **Nachweis AC-63b** (UI, Pille) **GIVEN** ein Ergebnis mit Stufe −2 und eines mit Stufe 0, **WHEN** die Liste geöffnet wird, **THEN** zeigt die negative Karte die Pille als Umriss in Knochenweiß und die Karte mit Stufe 0 als Umriss in Knochen-Zwei; keine der beiden ist gefüllt.
- [ ] **Nachweis AC-64** (UI, Regeln 11 und 12) **GIVEN** das Fenster aus Nachweis AC-39 und ein weiteres mit E4 „nicht ermittelt (Grenze erreicht)“, **WHEN** die Liste geöffnet wird, **THEN** steht die Karte „Zusammenspiel/Markt“ unter den Eingriffen, ihre Pille zeigt den Rest, darunter steht die Zeile „zusammen“ mit kleiner Pille und Betrag, und die Karte von E4 zeigt den Grund ohne Stufe und ohne Betrag.

---

## Implementation Notes

- „Die Liste“ heißt hier: das Kerbe-Sheet aus Story 028 und, im Test, eine Prüfliste mit mehreren Ergebniskarten. Die Liste von Rückkehr-Ansicht und Logbuch baut das Zeitraffer-Epic mit diesem Bauteil.
- Bauteil `ergebniskarte.gd` nimmt einen Eintrag der Lesesicht (Wertobjekt) und baut daraus seine Knoten; es kennt weder Nachweis noch Kern.
- Betrag im Format von Wirtschaft (Geldwerte mit zwei Nachkommastellen, Tausenderpunkt mit schmalem Leerzeichen wie im Hinweisband); vorhandene Formatierer in `src/anzeige/` nutzen, nicht neu bauen.
- Testdaten aus einer Factory für Lesesicht-Einträge (E1 aus AC-6, Fenster aus AC-39, E4), nicht inline.

---

## Out of Scope

- Story 030: Zusätze „aufgelöst“ und Fensterlänge, kein Hochzählen, kein Ton
- Story 028: Sheet auf den Treffer Kerbe und Tipp-Verhalten der Karten
- Epic Zeitraffer: Liste in Rückkehr-Ansicht und Logbuch
- Epic Karte: Bahn, Kerbe und Bogen auf der Karte (Nachweis AC-65, AC-70 bis AC-72)

---

## Files

- `src/anzeige/oberflaeche/ergebniskarte.gd` (neu)
- `tests/unit/entscheidungs_oberflaeche/ergebniskarte_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: `tests/unit/entscheidungs_oberflaeche/ergebniskarte_test.gd` (Texte, Pillenart, Reihenfolge), grün; Screenshot `nw-ergebniskarten.png` mit AC-63, AC-63b und AC-64 in `production/qa/evidence/` (Playwright).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: keine Story dieses Epics (Bauteil mit Fake-Einträgen)
- Unlocks: `production/epics/entscheidung/story-028-sheet-ergebniskarten-auf-kerbe.md`, `production/epics/entscheidung/story-030-ergebniskarte-zusaetze-und-ruhe.md`; andere Epics: `production/epics/zeitraffer/story-014-rueckkehr-halbblatt-inhalt-und-groesse.md`, `production/epics/zeitraffer/story-016-logbuch-filter-eintragsarten-und-nur-lesen.md` (Bauteil Ergebniskarte)
