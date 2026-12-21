# Story 018: Beleg Rümpfe je Zustand, Dichte-Stufen und Heckwelle

> **Epic**: Karte und Netzdarstellung
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories karte`)

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 9; Ebenen 7 bis 9); übertragen aus `design/gdd/schiffe-und-reisen.md` AC-49 bis AC-52 (Schiffe-Epic, Definition of Done: „which the Presentation epic verifies“)
**Requirement**: `TR-karte-002`; Visual-Kriterien von Schiffe und Reisen ohne eigene TR der Karte
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Karte zeichnet Rümpfe nach den Regeln von Schiffe und Reisen (Form je Zustand, Dichte-Tabelle, Heckwelle). Diese Story belegt das Aussehen im Web-Build.

**ADR Governing Implementation**: ADR-0007: Darstellung (§5 Interpolation nur fahrender Rümpfe, Heckwelle im Bewegungstakt)
**ADR Decision Summary**: Fahrende Rümpfe werden interpoliert, die Heckwelle zeichnet die Karte mit `welle_fps`; im Lauf und bei reduzierter Bewegung gibt es keine Heckwelle.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Compatibility-Renderer im Web; 150 Rümpfe in einem `_draw` (Draw-Calls misst Story 023).

**Control Manifest Rules (this layer)**:
- Required: Render-on-Demand nach §5.

---

## Acceptance Criteria

*Übertragen aus `design/gdd/schiffe-und-reisen.md`, Wortlaut unverändert:*

- [ ] **Schiffe AC-49** (Visual) **GIVEN** eine Szene mit je einem eigenen Schiff je Zustand, einem ausscheidenden in Fahrt und einem fremden auf einer Linie, **WHEN** der Screenshot `sr-zustaende.png` entsteht, **THEN** sind Fährt, Wartet auf Kai, Am Kai, Wartet auf Abfahrt und das fremde Schiff gefüllt, Überführung, Unzugeteilt und `ausscheidend` sind Umriss mit Kontur in Knochenweiß. Der Hochseefrachter behält im Umriss seinen Querstrich. Kein Rumpf trägt Hausfarbe, Zinnober, Messing oder Glow.
- [ ] **Schiffe AC-50** (Visual) **GIVEN** per Fixture erzwungene Dichte-Stufen, **WHEN** die Screenshots `sr-dichte-1.png` bis `sr-dichte-3.png` entstehen, **THEN** gilt die Tabelle; die Ziffer nennt immer die Gesamtzahl der Gruppe, am Kai steht höchstens ein Rumpf je Route. Bei 150 fahrenden eigenen Rümpfen sind alle 150 gezeichnet.
- [ ] **Schiffe AC-51** (Visual) **GIVEN** live eigene Rümpfe in Fährt, in Überführung und `ausscheidend` in Fahrt, dazu stehende und fremde fahrende Rümpfe, **WHEN** der Screenshot `sr-heckwelle.png` entsteht, **THEN** tragen die drei eigenen fahrenden Rümpfe je 3 Marken im Abstand von 8 dp, auf der Route Striche von 2 × 4 dp in Petrol, auf der Überführung Punkte von 2 dp in Knochen-Zwei. Stehende und fremde Rümpfe tragen keine.
- [ ] **Schiffe AC-52** (Visual) **GIVEN** dieselbe Szene, **WHEN** bei reduzierter Bewegung (`sr-heckwelle-reduziert.png`) und im Zeitraffer (`sr-heckwelle-zeitraffer.png`) aufgenommen wird, **THEN** ist in beiden Bildern keine Marke zu sehen, die Rümpfe bleiben sichtbar.

---

## Implementation Notes

- Dichte-Tabelle und Formen: `design/gdd/schiffe-und-reisen.md` (Visual/Audio) per Abschnitt lesen.
- Dichte-Stufe kommt aus der Platzwahl (Story 005); für AC-50 per Fixture erzwungen.
- Sign-off `art-director` in der Evidence-Datei.

---

## Out of Scope

- Story 004: Ort und Phase der Rümpfe (Logic)
- Story 023: Schiffe AC-62 (Bildrate mit 150 Rümpfen)

---

## Files

- `production/qa/evidence/sr-zustaende.png`, `sr-dichte-1.png` bis `sr-dichte-3.png`, `sr-heckwelle.png`, `sr-heckwelle-reduziert.png`, `sr-heckwelle-zeitraffer.png` (neu)
- `production/qa/evidence/karte-018-evidence.md` (neu, mit Sign-off)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: die Screenshots oben + Sign-off in `production/qa/evidence/karte-018-evidence.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-004-rumpfort-fremde-linien-heckwelle.md`, `production/epics/karte/story-005-platzwahl-sektoren-und-dichte.md`, `production/epics/karte/story-014-lauf-im-zeitraffer.md`
- Unlocks: None
