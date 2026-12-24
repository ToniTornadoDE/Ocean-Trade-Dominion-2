# Story 029: Zier-Uhr mit Takt, Wellen und Brandung

> **Epic**: Karte und Netzdarstellung
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: L
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-24

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 16 bis 18; Formel `bildrate`; Edge Cases „Zeit“); Formen und Töne in `design/art/art-bible.md`, Abschnitt 3 „Belebung“
**Requirement**: `TR-karte-003`, `TR-karte-010`, `TR-karte-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Sichtbar überall: Das Meer bewegt sich leise, und an den Küsten läuft Brandung. Die Story legt zugleich Zier-Uhr, Takt und das Verhalten je Darstellung an, das alle folgenden Zierelemente nutzen.

**ADR Governing Implementation**: ADR-0007: Darstellung (§5 Render-on-Demand, Nachtrag nötig); ADR-0003: Host (§5 `low_processor_mode`); ADR-0009: Web-Plattform-Bündel (§7 reduzierte Bewegung)
**ADR Decision Summary**: `queue_redraw()` nur in den Fällen von §5; die Karte meldet ein Bild im Bild davor mit `Host.zeichnen_angekuendigt(true)`.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-14 (ADR-0003, ADR-0009)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Bilder und Zeitstempel über das Playwright-Plugin im Web-Build, mit fester Phase der Zier-Uhr.

**Control Manifest Rules (this layer)**:
- Required: Render-on-Demand nach ADR-0007 §5; reduzierte Bewegung nur über den wirksamen Wert.
- Forbidden: Kommandos senden oder den Kern direkt lesen; ein Bild erzwingen, um den Kern rechnen zu lassen.

---

## Acceptance Criteria

- [x] **AC-8, Anteil Belebung** (`bildrate`): Bewegt sich Belebung im Bild und ist `zier_fps` 10, ist die Bildrate 10 mit und ohne fahrende Rümpfe, nie 11 oder 20. Bei stehender Belebung gelten die Werte aus Story 009 unverändert.
- [x] **AC-49** (Regel 17, Zustände) **GIVEN** laufende Belebung, **WHEN** nacheinander Ruhe, offenes Sheet, Fokus, Nachweis-Folge, Lauf und wieder Ruhe gelten, **THEN** bewegt sie sich, steht, steht mit 30 % Deckkraft, steht, fehlt und läuft von derselben Phase weiter. Nach 60 s im Hintergrund ist die Phase dieselbe wie davor.
- [x] **AC-50** (Regel 17, reduzierte Bewegung) **GIVEN** laufende Belebung, **WHEN** reduzierte Bewegung eingeschaltet wird, **THEN** sind zwei Bilder im Abstand von 2 s ohne fahrende Rümpfe gleich; Möwen, Lichtkegel und Kielwasser fehlen, der Punkt des Leuchtfeuers steht.
- [x] **Wellen und Brandung** (Regel 18): Kein Wellenstrich berührt Land; jeder hält 12 dp Abstand nach Regel 17. Die Brandung überschreitet 34 % Deckkraft in keiner Phase und fehlt näher als 12 dp an einer Route.

---

## Implementation Notes

- Zier-Uhr läuft nur mit `delta` und gibt die Phase als Wert an Zeichnung oder Shader; keine Shader-Zeit `TIME`.
- HB-18 (`design/ux/hauptbildschirm.md`) belegt AC-49 im Web-Build: Unter einem offenen Sheet sind zwei Bilder der freien Kartenfläche im Abstand von 2 s gleich.
- Eine Stelle entscheidet je Darstellung über bewegt, stehend, 30 % oder unsichtbar; jedes Element fragt nur sie.
- `zier_fps` 10 ist ein vorsichtiger Startwert, am iPhone nicht gemessen (OQ-11). Vorarbeit zur Bauart (Neuzeichnen oder Phase im Shader) liefert Paket D.
- AC-50 nennt Möwen, Lichtkegel und Kielwasser; geprüft wird, was beim Bau vorhanden ist. Die Stories 031 und 032 ergänzen ihren Teil im selben Test.
- Alle Werte liegen in `assets/data/darstellung/karte.json`; alle Formen werden selbst gezeichnet, ohne fremde Assets.

---

## Out of Scope

- Stories 030 bis 033: weitere Elemente
- Story 036: Messung am iPhone

---

## Files

- `src/anzeige/karte/zier/zier_uhr.gd`, `src/anzeige/karte/zier/meer_zier.gd` (neu), `src/anzeige/karte/karte_takt.gd`, `src/anzeige/karte/karte.gd`, `assets/data/darstellung/karte.json`
- `tests/unit/karte/karte_zier_takt_test.gd`, `tests/unit/karte/karte_zier_meer_test.gd` (neu), `tests/unit/karte/karte_bildrate_test.gd`
- `production/qa/evidence/kn-meer.png` (neu)
- `production/qa/evidence/karte-029-evidence.md` mit Sign-off `art-director` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: beide neuen Testdateien bestehen; `production/qa/evidence/kn-meer.png` + Sign-off in `production/qa/evidence/karte-029-evidence.md`.

**Status**: [~] In Review: `tests/unit/karte/karte_zier_takt_test.gd` (12 Fälle) und `tests/unit/karte/karte_zier_meer_test.gd` (10 Fälle) bestehen; Bilder und Bildraten in `production/qa/evidence/karte-029-evidence.md`; Sign-off `art-director` offen

---

## Dependencies

- Depends on: Schnitt des Untergrunds aus Paket D (`Karte.zier_ueber_meer()`, `Karte.zier_ueber_land()`; beim Anlegen dieser Story noch nicht committet), Freigabe von `adr-vorschlag-b.md`, `production/epics/karte/story-038-kontur-der-kartentexte.md`, `production/epics/karte/story-009-bildrate-und-render-on-demand.md`
- Unlocks: Stories 030 bis 033, 036, 040 bis 042
