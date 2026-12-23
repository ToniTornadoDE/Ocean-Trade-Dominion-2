# Story 022: Beleg Nachweis auf der Karte: Grundsatz-Bogen, Graustufen, Drei-Sekunden-Blick, Kerbe

> **Epic**: Karte und Netzdarstellung
> **Status**: In Review
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Ebene 6; Regel 15 Treffer; KN OQ-2 Drei-Sekunden-Blick); übertragen aus `design/gdd/nachweis.md` AC-65, AC-70, AC-71, AC-72 (Nachweis-Epic: UI-Kriterien an die Presentation-Epics Karte sowie Zeitraffer, Rückkehr, Logbuch)
**Requirement**: `TR-karte-001`, `TR-karte-008` (Treffer); `TR-nachweis-013` liegt in Story 015 (AC-71: Nachweislinie spätestens 3 000 ms nach Ende des Zeitraffers)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Karten-Anteile der Nachweis-UI. Jedes dieser Kriterien hat auch einen Anteil von EO (Liste, Ergebniskarte, Sheet) oder System 16 (Rückkehr-Ansicht); diese Story belegt die Karte und schließt erst, wenn die Gegenstücke stehen.

**Abgleich erledigt (2026-12-21):** KN Regel 15 und die Formel `treffer` kennen jetzt das Ziel Kerbe (Rang 0, Radius `r_hafen`, im Hafenkreis gewinnt der Hafen, mehrere Kerben in einer Meldung; KN AC-45, Entscheidung des Nutzers). Die Treffer-Logik baut Story 008; diese Story belegt AC-72 am Bild mit Sheet.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1, §7)
**ADR Decision Summary**: Treffer liest aus dem Snapshot des Bildes; die Karte meldet nur das Ziel, das Sheet öffnet 17.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Web-Build; Graustufen per Bildumrechnung.

**Control Manifest Rules (this layer)**:
- Forbidden: Referenz auf den Nachweis oder `KommandoPort`.

---

## Acceptance Criteria

*Übertragen aus `design/gdd/nachweis.md`, Wortlaut unverändert:*

- [x] **Nachweis AC-65** (UI, Regeln 13 und 14) **GIVEN** ein `grundsatz_setzen` aus dem Grundsätze-Blatt und ein `kai_kaufen` über 3 000 000 (`kai_preis`), **WHEN** Karte und Liste nach dem Nachweis geöffnet werden, **THEN** zeigt die Karte um den Heimathafen einen knochenweißen Bogen mit Kerbe, der Kaikauf hat keine Bahn, und die Kaikauf-Karte zeigt unter dem Betrag klein „Einmalig gezahlt: 30 000,00 Geld“.
- [x] **Nachweis AC-70** (UI, Graustufen) **GIVEN** eine Liste mit je einer Karte Plus, Minus, „kaum Wirkung“, Rest und „nicht ermittelt“ sowie eine Karte mit Strichelung und Nachweislinie, **WHEN** Screenshots in Graustufen umgerechnet werden, **THEN** unterscheiden sich alle fünf Karten über Text und Form (gefüllt, Umriss, gestrichelter Rand, Wort), und Strichelung und Nachweislinie über gestrichelt gegen durchgezogen mit V-Kerbe.
- [x] **Nachweis AC-71** (UI, Drei-Sekunden-Blick) **GIVEN** ein Spielstand mit einem bereiten Fenster, **WHEN** die App geöffnet wird und ein Screenshot 3 000 ms nach Ende des Zeitraffers entsteht, **THEN** zeigt er die Nachweislinie mit Kerbe im Schlussbild und den Eintrag des Fensters in der Rückkehr-Ansicht.
- [x] **Nachweis AC-72** (UI, Trefferfläche) **GIVEN** eine Kerbe auf der Karte, **WHEN** Tipps 21 dp und 23 dp neben die Mitte der Kerbe gesetzt werden, auch über einem Rumpf, **THEN** öffnet der erste das Sheet mit der Ergebniskarte und der zweite nicht; über dem Rumpf gewinnt die Kerbe.

---

## Implementation Notes

- Karten-Anteile: Bogen mit Kerbe am Heimathafen (AC-65), Strichelung gegen Linie mit Kerbe in Graustufen (AC-70), Schlussbild nach der Folge aus Story 015 (AC-71), Treffer auf die Kerbe öffnet das Sheet (AC-72; Logik in Story 008).
- Liste, Ergebniskarte und Sheet gehören EO; die Rückkehr-Ansicht gehört System 16. Die Ergebniskarte samt Nachweis AC-63, AC-63b, AC-64, AC-67 bis AC-69 belegen `production/epics/entscheidung/story-029-ergebniskarte-inhalt-und-pille.md` und `story-030-ergebniskarte-zusaetze-und-ruhe.md`; das Sheet auf den Treffer Kerbe `story-028-sheet-ergebniskarten-auf-kerbe.md` (Stand 2026-12-21).

---

## Out of Scope

- Entscheidungs-Oberfläche: Liste und Ergebniskarten des Nachweises
- Zeitraffer-Epic: Rückkehr-Ansicht

---

## Files

- `src/anzeige/karte/ebene_bahnen.gd`, `src/anzeige/karte/treffer.gd` (aus Story 008, nur lesen)
- `production/qa/evidence/nw-grundsatz-bogen.png`, `nw-graustufen.png`, `nw-drei-sekunden.png`, `nw-kerbe-treffer.png` (neu)
- `production/qa/evidence/karte-022-evidence.md` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: ein Retained Screenshot je Fall in `production/qa/evidence/`.

**Status**: [~] `production/qa/evidence/karte-022-evidence.md`; nur Bildabnahme offen

---

## Dependencies

- Depends on: `production/epics/karte/story-021-beleg-bahnen-prognose-und-nachweis.md`, `production/epics/karte/story-008-treffer.md`
- Depends on (andere Epics): Liste und Sheet des Nachweises (Entscheidungs-Oberfläche: `production/epics/entscheidung/story-028-sheet-ergebniskarten-auf-kerbe.md`, `story-029-ergebniskarte-inhalt-und-pille.md`), Rückkehr-Ansicht (Zeitraffer, Rückkehr, Logbuch); Story 008 (Ziel Kerbe, KN AC-45)
- Unlocks: None

---

## Completion Notes

**Stand**: 2026-12-22
**Verdict**: BLOCKED (bleibt In Progress, wie in der Story vorgesehen: schließt erst mit den Gegenstücken). ACs 0/4 voll,
alle vier im Karten-Anteil belegt.
- Kerben-Lieferant: Die Karte setzt in `einrichten` die Vorgabe der Kerben-Quelle auf die Kerben, die sie selbst aus der
  Nachweis-Sicht zeichnet (`Karte.kerben()`, Bild-dp; Kennung = Log-Position aus dem Kommando-Log). `kerben_quelle_setzen`
  ersetzt sie, ein ungültiges Callable stellt sie wieder her. Code mit Story 021 committet (gemeinsame Datei).
- AC-65: knochenweißer Bogen mit Kerbe um den Heimathafen, Kaikauf ohne Bahn (`nw-grundsatz-bogen.png`); offen
  Kaikauf-Karte (EO).
- AC-70: Strichelung gegen Linie mit Kerbe in Graustufen (`nw-graustufen.png`); offen Liste mit fünf Karten (EO).
- AC-71: Schlussbild mit Kerbe 3 019 ms nach `ende()` (`nw-drei-sekunden.png`); offen Rückkehr-Ansicht (System 16).
- AC-72: 21 dp → Kerbe über dem Rumpf, 23 dp → Linie (`nw-kerbe-treffer.png`, Unit-Test in `karte_bahnen_test.gd`);
  offen Sheet (EO Story 028).

**Nachtrag 2026-12-23** (gilt vor dem älteren Verdict oben): AC-65, AC-70, AC-71 und AC-72 mit den Gegenstücken aus Oberfläche und Rückkehr-Ansicht belegt. Status „In Review“.
