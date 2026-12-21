# Story 019: Beleg Frachtpunkte: Stufen, Umriss, Besitz und Platzmangel

> **Epic**: Karte und Netzdarstellung
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories karte`)

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 10, Ebene 10; Interactions „Fracht und Nachfrage“: `teu_je_punkt` ist Stellschraube der Karte); übertragen aus `design/gdd/fracht-und-nachfrage.md` AC-57 bis AC-60 (Fracht-Epic: „brauchen ein Presentation-Epic“)
**Requirement**: `TR-karte-001` (Lesesicht Fracht); TR-fracht-011 liegt laut Fracht-Epic ohne Story und wird hier nicht übernommen (eigene TR-Einträge fehlen)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Karte zeichnet wartende Ladung je Hafen als Punkte plus Zahl (`teu_je_punkt` 120). Diese Story belegt Stufen, Umriss für Ladung ohne Weg, Zählung ohne Besitzfarbe und das Ausweichen bei Platzmangel.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1); ADR-0005 (Lesesicht Fracht und Nachfrage)
**ADR Decision Summary**: Die Karte liest wartende TEU je Hafen mit und ohne Weg aus der Lesesicht im Snapshot und rechnet nur die Darstellung (Punkte), keine Spielregel.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Compatibility-Renderer im Web.

**Control Manifest Rules (this layer)**:
- Required: Lesen nur über `LesesichtPort`.

---

## Acceptance Criteria

*Übertragen aus `design/gdd/fracht-und-nachfrage.md`, Wortlaut unverändert:*

- [ ] **Fracht AC-57** (Visual) **GIVEN** per Fixture gesetzte wartende Mengen ohne Umriss (alle mit Weg), **WHEN** der Screenshot `fn-punkte-stufen.png` entsteht, **THEN** zeigen die Häfen Punkte und Zahl nach der Tabelle. Gefüllte Punkte sind Kreise von 5 dp in Knochen-Zwei mit 2 dp Abstand auf dem Bogen, mindestens 3 dp vom äußersten Ring; die Zahl steht hinter dem fünften Punkt.
- [ ] **Fracht AC-58** (Visual) **GIVEN** per Fixture gesetzte Mengen mit und ohne Weg im eigenen Netz, **WHEN** der Screenshot `fn-umriss.png` entsteht, **THEN** gilt die Tabelle. Umriss-Punkte haben eine Kontur von 1,5 dp in Knochen-Zwei und innen Petrol; gefüllte Punkte stehen zuerst. Im Bild kommen weder Zinnober noch Messing noch Hausfarbe vor, und kein Punkt pulsiert oder glüht.
- [ ] **Fracht AC-59** (Visual) **GIVEN** Welt-Ladung, eigene und fremde Ladung an einem Hafen (je 120 TEU), **WHEN** der Screenshot `fn-besitz-gezaehlt.png` entsteht, **THEN** zeigt der Hafen 3 Punkte; kein Punkt trägt eine Besitzfarbe.
- [ ] **Fracht AC-60** (Visual) **GIVEN** einen Hafen mit 720 TEU, einer Engpass-Marke und Namen bei erzwungenem Platzmangel, **WHEN** der Screenshot `fn-platzmangel.png` entsteht, **THEN** zeigt der Hafen die Engpass-Marke, 1 Punkt und die Zahl 720; der Name weicht zuerst.

---

## Implementation Notes

- Tabelle der Stufen: `design/gdd/fracht-und-nachfrage.md` (Visual/Audio) per Abschnitt lesen.
- `teu_je_punkt` 120 in `assets/data/darstellung/karte.json` (Stellschraube der Karte, Registry).
- Platzmangel: Rückfall der Frachtpunkte „1 Punkt plus Zahl“ aus `platz_kosten` (Story 005).
- Sign-off `art-director` in der Evidence-Datei.

---

## Out of Scope

- Story 020: Linienfilter, Schwinden, Zeitraffer
- Entscheidungs-Oberfläche: Hafen- und Linien-Panel (Fracht AC-65 bis AC-68)

---

## Files

- `src/anzeige/karte/ebene_fracht.gd` (neu)
- `production/qa/evidence/fn-punkte-stufen.png`, `fn-umriss.png`, `fn-besitz-gezaehlt.png`, `fn-platzmangel.png` (neu)
- `production/qa/evidence/karte-019-evidence.md` (neu, mit Sign-off)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: die Screenshots oben + Sign-off in `production/qa/evidence/karte-019-evidence.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-005-platzwahl-sektoren-und-dichte.md`
- Unlocks: `production/epics/karte/story-020-beleg-frachtpunkte-filter-und-schwinden.md`
