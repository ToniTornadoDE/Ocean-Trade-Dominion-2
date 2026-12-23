# Story 025: Beleg Engpass-Marke: Gründe, Auswahl der drei und fremder Stau

> **Epic**: Karte und Netzdarstellung
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Ebene 12 „Engpass-Marke“; Regel 1: Engpass nur für den Besitzer des Spielers); übertragen aus `design/gdd/engpass-und-grundsaetze.md` AC-33 bis AC-35 (Engpass-Epic, Definition of Done: „the presentation criteria AC-33 to AC-43 … which the Presentation epic verifies“)
**Requirement**: `TR-karte-001` (Lesesicht Engpass); die Kriterien haben keine eigene TR der Karte
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Karte zeichnet die Engpass-Marke (Rhombus mit Kerbe) aus der Engpassliste des Spielers (höchstens `engpass_max` 3). Diese Story belegt die Marke je Grund, dass ein Frachtberg allein keine Marke trägt und dass fremder Stau und Engpässe jenseits der drei keine Marke bekommen.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1); ADR-0005 (Lesesicht Engpass)
**ADR Decision Summary**: Die Karte liest die Engpassliste aus dem Snapshot und zeichnet sie; die Auswahl der drei trifft Engpass und Grundsätze, nicht die Karte.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Compatibility-Renderer im Web.

**Control Manifest Rules (this layer)**:
- Required: Lesen nur über `LesesichtPort`.

---

## Acceptance Criteria

*Übertragen aus `design/gdd/engpass-und-grundsaetze.md`, Wortlaut unverändert:*

- [x] **Engpass AC-33** **GIVEN** Hafen 3 mit Stau seit 21599 s, seit 21600 s und mit Kai 1500 plus w 780, **WHEN** `eg-stau-ohne-marke.png`, `eg-kai-engpass.png`, `eg-beide-gruende.png` entstehen, **THEN** zeigt das erste die Kette ohne Marke, die anderen genau einen gefüllten Rhombus von 16 dp mit 2 dp Rand in Knochenweiß und Kerbe an der abgewandten Spitze, das dritte mit Kette, Punkten und Panel „Kai und Umstieg“. Kein Pulsieren, Glühen oder roter Text.
- [x] **Engpass AC-34** **GIVEN** w(3) 600 beziehungsweise 600 TEU Welt-Ladung am Deckel bei w 0, **WHEN** `eg-umstieg-engpass.png` und `eg-frachtberg-ohne-marke.png` entstehen, **THEN** zeigt das erste Rhombus, 5 Punkte und „Umstieg“, das zweite 5 Punkte ohne Marke.
- [x] **Engpass AC-35** **GIVEN** die Lage aus AC-6, **WHEN** `eg-drei-von-fuenf.png` und `eg-fremder-stau.png` entstehen, **THEN** tragen nur die Häfen 4, 2, 3 eine Marke, die Liste nennt „und 2 weitere“ in Knochen-Zwei ohne Marke, Hafen 5 mit F1 hat keine Marke.

---

## Implementation Notes

- Form und Farben: `design/gdd/engpass-und-grundsaetze.md` (Visual/Audio) per Abschnitt lesen.
- Panel „Kai und Umstieg“ und die Liste „und 2 weitere“ gehören EO; die Karte belegt Marke, Kette und Punkte.
- Sign-off `art-director` in der Evidence-Datei.

---

## Out of Scope

- Story 026: Einsetzen, Abstände der Platzwahl, Farbsehen
- Entscheidungs-Oberfläche: Engpass AC-39 bis AC-43 (Blatt, Panel, Ablehnungen)

---

## Files

- `src/anzeige/karte/ebene_engpass.gd` (neu)
- `production/qa/evidence/eg-stau-ohne-marke.png`, `eg-kai-engpass.png`, `eg-beide-gruende.png`, `eg-umstieg-engpass.png`, `eg-frachtberg-ohne-marke.png`, `eg-drei-von-fuenf.png`, `eg-fremder-stau.png` (neu)
- `production/qa/evidence/karte-025-evidence.md` (neu, mit Sign-off)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: die Screenshots oben + Sign-off in `production/qa/evidence/karte-025-evidence.md`.

**Status**: [~] `production/qa/evidence/karte-025-evidence.md`; nur Bildabnahme offen

---

## Dependencies

- Depends on: `production/epics/karte/story-005-platzwahl-sektoren-und-dichte.md`, `production/epics/karte/story-019-beleg-frachtpunkte-stufen.md`
- Depends on (anderes Epic): Panel und Liste der Entscheidungs-Oberfläche (für die Panel-Teile von AC-33 und AC-35)
- Unlocks: `production/epics/karte/story-026-beleg-engpass-einsetzen-und-abstaende.md`

---

## Completion Notes

**Stand**: 2026-12-22
**Verdict**: BLOCKED (bleibt In Progress). ACs 0/3 voll, alle drei im Karten-Anteil belegt; offen sind nur EO-Anteile.
- Ebene 12 gebaut: `src/anzeige/karte/ebene_engpass.gd` (`EbeneEngpass`, Form `Zeichenliste.FORM_MARKE`): gefüllter Rhombus
  16 dp in Zinnober, 2 dp Rand Knochenweiß, Einschnitt `marke_kerbe` an der abgewandten Spitze.
- Karte: neue Sicht `SICHT_ENGPASS = &"engpass"` in `benoetigte_sichten()`, liest nur `besitzer_sicht(spieler)`; die Häfen mit
  Marke stehen je Besuch fest (`Karte.marken()`), speisen `Eingabe.engpass` der Platzwahl und den Geometrie-Schlüssel.
- AC-33: 21 599 s ohne Marke, 21 600 s mit Marke, Kai 1500 plus w 780 mit Gründen `[KAI, UMSTIEG]` (echtes `eintrag_bauen`,
  Regeldaten E0). AC-34: w 600 mit Marke, 600 TEU Ladung bei w 0 ohne. AC-35: Marken nur an 4, 2, 3; F1-Stau ohne Marke.
- Offen (EO): Panel „Kai und Umstieg“/„Umstieg“, Liste mit „und 2 weitere“. Sign-off `art-director` offen.
- Tests: `tests/unit/karte/karte_engpass_test.gd`; `karte_verdrahtung_test.gd` um `&"engpass"` ergänzt. Code gemeinsam mit
  Story 026 committet (gleiche Dateien).

**Nachtrag 2026-12-23** (gilt vor dem älteren Verdict oben): AC-33 bis AC-35 mit Hafen-Panel und Liste belegt. Status „In Review“.
