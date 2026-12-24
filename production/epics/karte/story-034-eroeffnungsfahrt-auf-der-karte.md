# Story 034: Eröffnungsfahrt auf der Karte

> **Epic**: Karte und Netzdarstellung
> **Status**: Blocked — BLOCKED: wartet auf Story 033, auf den Vorlauf der Gründung (`design/gdd/einstieg.md`, Nachzug N10) und auf den Takt der Belebung in ADR-0007 §5; Wortlaut in `adr-vorschlag-b.md` (Notizordner des Koordinators, 2026-12-24), Freigabe durch den Nutzer
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-24

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 21; Zustand „Eröffnungsfahrt“); Formen und Töne in `design/art/art-bible.md`, Abschnitt 3 „Belebung“
**Requirement**: `TR-karte-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Sichtbar einmal nach der Gründung: Die Karte fährt auf Start- und Zielhafen, das Startschiff lädt, fährt gerafft, löscht, und am Zielhafen steht der Erlös.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1 Lesen über Snapshots, §5 Übergänge)
**ADR Decision Summary**: Ruf-Schnittstellen wie beim Lauf; ein laufender Übergang löst Bilder aus; die Karte liest nur Lesesichten.
**ADR Version**: 2026-12-11 (ADR-0007)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zeichnen auf eigenen CanvasItems; Verhalten im Web-Export nach dem Wissensstand des Modells nicht sicher bekannt.

**Control Manifest Rules (this layer)**:
- Required: Render-on-Demand nach ADR-0007 §5; reduzierte Bewegung nur über den wirksamen Wert.
- Forbidden: Kommandos senden oder den Kern direkt lesen; ein Bild erzwingen, um den Kern rechnen zu lassen.

---

## Acceptance Criteria

- [ ] **AC-55** (Regel 21, Eröffnungsfahrt) **GIVEN** `FAKE_19` ruft die Eröffnungsfahrt Hamburg–Rotterdam mit 120 TEU und einem Erlös von 6 300, **WHEN** er Laden, Fahrt, Löschen, Erlös und Ende ruft, **THEN** liegen beide Häfen im Bild, das Startschiff steht zur Mitte der Reisezeit auf der halben Bogenlänge, der Kran bewegt je Umschlag 4 Kisten, „+ 6 300“ steht einmal neben Rotterdam, kein Tipp meldet einen Treffer, und 800 ms nach dem Ende steht die Übersicht des aktuellen Snapshots. Ohne Betrag fehlt der Text. Bei reduzierter Bewegung steht je Szene ein Bild ohne Bewegung. Ein Ruf ohne Schiff und ohne Linie zeigt dieselbe Fahrt ohne Route.
- [ ] **Abbruch** (Regel 21): Bei „Überspringen“ und nach einer Zeit im Hintergrund steht ohne Zwischenbild das Bild, das 19 ruft (Ankunft); Prüfsumme und Kommando-Log sind unverändert.

---

## Implementation Notes

- Rufe von 19: Beginn mit Schiff und beiden Häfen, gezeigte Zeit je Bild, Umschlag, Erlös, Ende.
- Nur das Startschiff steht zur gezeigten Zeit, alles andere beim Snapshot; Rümpfe über `rumpf_ort` (Story 004).
- Die Menge (TEU) übergibt 19 mit dem Umschlag, nicht `ladung_teu` lesen: Dort steht nach der Ankunft schon die Rückladung.
- Kisten auf dem Rumpf zählen nach der Menge von 19 mal dem Anteil des Umschlags (Regel 23).
- Den Betrag übergibt 19 fertig; die Karte liest Wirtschaft und Abrechnung nicht.
- Alle Werte liegen in `assets/data/darstellung/karte.json`; alle Formen werden selbst gezeichnet, ohne fremde Assets.

---

## Out of Scope

- Textkarten, Ablauf und Dauer (Einstieg, Epic `einstieg`)
- Zurückdatierte erste Reise (Schiffe und Reisen, Paket A)
- Kopfzeile mit Kasse (HB-OQ-13)
- Story 037: Vorschau der ersten Fernlinie

---

## Files

- `src/anzeige/karte/karte_eroeffnung.gd` (neu), `src/anzeige/karte/karte.gd`, `assets/data/darstellung/karte.json`
- `tests/integration/karte/karte_eroeffnungsfahrt_test.gd` (neu)
- `production/qa/evidence/kn-eroeffnung.png` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/karte/karte_eroeffnungsfahrt_test.gd` besteht; `production/qa/evidence/kn-eroeffnung.png` als Beleg des Bildes.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-027-container-und-kran-am-kai.md`, `production/epics/karte/story-028-kielwasser.md`, `production/epics/karte/story-033-kran-arbeitet.md`, `production/epics/karte/story-039-ladung-auf-dem-rumpf.md`
- Unlocks: None (Paket C baut darauf auf)
