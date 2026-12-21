# Story 021: Beleg Bahnen: Prognose-Strichelung und Nachweislinie

> **Epic**: Karte und Netzdarstellung
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories karte`)

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Ebene 6 „Bahnen“; Edge Case „Bahnen gestapelt“, `bahnenband`); übertragen aus `design/gdd/prognose.md` AC-44 und AC-45 (Prognose-Epic: „Darstellungsteil … zum Presentation-Epic Karte“) und `design/gdd/nachweis.md` AC-61, AC-62 (Nachweis-Epic: UI-Kriterien an die Presentation-Epics)
**Requirement**: `TR-karte-001` (Lesesichten Prognose und Nachweis); die Kriterien haben keine eigene TR der Karte
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Karte zeichnet auf jeder eigenen Route bis zu drei bestätigte und eine gewählte Prognose-Bahn im Bahnenband, den Grundsatz-Bogen am Hafen und nach dem Nachweis die knochenweiße Linie mit V-Kerbe. Diese Story belegt Farbe, Muster, Stärken, Lage und das Springen ohne Tween.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1); ADR-0006 indirekt über die Lesesicht der Prognose (Anforderungsnummer hält nur die EO)
**ADR Decision Summary**: Die Karte liest Bahnen der Prognose und des Nachweises aus dem Snapshot; sie hält keine Referenz auf `PrognosePort` oder den Nachweis.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: gestrichelte Linien (6/4 dp, 6/2/2/2 dp) ohne Antialiasing-Saum (4.7); Muster über eigene Segmentierung entlang der Bogenlänge.

**Control Manifest Rules (this layer)**:
- Forbidden: Referenz auf `PrognosePort` oder den Nachweis.

---

## Acceptance Criteria

*Übertragen, Wortlaut unverändert:*

- [ ] **Prognose AC-44** (Visual, vorläufig bis zu Karte und Netzdarstellung, Sign-off `art-director`) **GIVEN** auf einer Route die bestätigten Prognosen +1, +2 und −2 an `strich_m` und die gewählte Prognose +3, dazu an einem anderen Hafen ein `grundsatz_setzen` aus dem Grundsätze-Blatt, **WHEN** die Karte gezeichnet wird, **THEN** gilt alles Folgende: Plus erscheint als Messing `#D4A848` mit 6/4 dp, Minus mit Strich-Punkt 6/2/2/2 dp. Die Stärken sind 2 / 3 / 4 dp. Die Bahnen liegen im Abstand von 3 dp auf der Seite gegenüber den Stundenmarken, die drei bestätigten innen, die gewählte außen. Der Grundsatz-Bogen sitzt am Heimathafen. Es gibt kein Zinnober, keine Pfeile und keinen Strich bei „kaum Wirkung“. In Graustufen sind Plus und Minus am Rhythmus unterscheidbar. Screenshots in Farbe und in Graustufen liegen in `production/qa/evidence/`.
- [ ] **Prognose AC-45** (Visual und Logic, vorläufig bis zu Karte und Netzdarstellung; Regel 14 und Audio) **GIVEN** ein bestätigter Strich mit +2 an Messpunkt 4 h und −1 an Messpunkt 12 h, **WHEN** die Spielzeit seit der Annahme 12 h erreicht, **THEN** springen Stärke und Muster ohne Tween und ohne Hervorhebung, und die Strichelung bleibt bis zum Nachweis stehen. Der `Audio-Double` registriert während Lauf, Nachreifen und Bestätigen 0 Wiedergaben.
- [ ] **Nachweis AC-61** (UI, Regel 13) **GIVEN** ein Spielstand mit E1 `takt_setzen(A, 24 h → 12 h)` und einem vollständigen Abschluss mit Stufe +2 am Messpunkt 3 600 s, einmal 1 800 s und einmal 7 200 s nach der Annahme im Zustand Offen und einmal im Zustand Bereit, **WHEN** die Karte geöffnet wird, **THEN** zeigt der erste Screenshot auf A keinen Strich, der zweite die Messing-Strichelung in Stufe +2 und der dritte die knochenweiße Linie mit V-Kerbe an derselben Stelle.
- [ ] **Nachweis AC-62** (UI, Regel 13) **GIVEN** E1 lautet „nicht ermittelt“, **WHEN** die Karte geöffnet wird, **THEN** zeigt der Screenshot auf A weder Strichelung noch Kerbe.

---

## Implementation Notes

- Bahnenband aus Story 005 (immer reserviert); Lage je Bahn 3 dp weiter außen.
- Grundsatz-Bogen: die Karte folgt Prognose (Abgleich im GDD, Interactions).
- Prognose AC-45 Logic-Teil (Sprung ohne Tween) als Unit-Test auf der Zeichenliste; Audio-Double: die Karte spielt keine Töne (Interactions „Audio (26)“), der Test zählt 0.
- Sign-off `art-director` in der Evidence-Datei.

---

## Out of Scope

- Story 015: Ablauf der Schließ-Folge (Halten, Schließen)
- Story 022: Grundsatz-Bogen nach dem Nachweis, Graustufen der Liste, Kerbe als Ziel

---

## Files

- `src/anzeige/karte/ebene_bahnen.gd` (neu)
- `tests/unit/karte/karte_bahnen_test.gd` (neu, Prognose AC-45 Logic-Teil)
- `production/qa/evidence/kn-bahnen.png`, `kn-bahnen-grau.png`, `nw-bahn-offen.png`, `nw-bahn-strich.png`, `nw-bahn-kerbe.png`, `nw-nicht-ermittelt.png` (neu)
- `production/qa/evidence/karte-021-evidence.md` (neu, mit Sign-off)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: die Screenshots oben + Sign-off in `production/qa/evidence/karte-021-evidence.md`; `tests/unit/karte/karte_bahnen_test.gd` grün.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-005-platzwahl-sektoren-und-dichte.md`, `production/epics/karte/story-015-rueckkehr-einsetzen-und-nachweis-folge.md`
- Unlocks: `production/epics/karte/story-022-beleg-nachweis-auf-der-karte.md`
