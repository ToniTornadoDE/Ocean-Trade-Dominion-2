# Story 035: Beleg belebte Karte: leiser als jedes Zeichen

> **Epic**: Karte und Netzdarstellung
> **Status**: Blocked — BLOCKED: wartet auf die Stories 029 bis 033 und 040 bis 042
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-24

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 17); Formen und Töne in `design/art/art-bible.md`, Abschnitt 3 „Belebung“
**Requirement**: `TR-karte-001`, `TR-karte-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Belegt mit allen Zierelementen zusammen, dass die Belebung nichts verdeckt, nichts ändert und in Graustufen von jedem Zeichen zu unterscheiden ist.

**ADR Governing Implementation**: ADR-0007: Darstellung (§5 Render-on-Demand)
**ADR Decision Summary**: `queue_redraw()` nur in den Fällen von §5; die Karte meldet ein Bild im Bild davor mit `Host.zeichnen_angekuendigt(true)`.
**ADR Version**: 2026-12-11 (ADR-0007)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Bilder und Zeitstempel über das Playwright-Plugin im Web-Build, mit fester Phase der Zier-Uhr.

**Control Manifest Rules (this layer)**:
- Required: Render-on-Demand nach ADR-0007 §5; reduzierte Bewegung nur über den wirksamen Wert.
- Forbidden: Kommandos senden oder den Kern direkt lesen; ein Bild erzwingen, um den Kern rechnen zu lassen.

---

## Acceptance Criteria

- [ ] **AC-48** (Regel 17, leiser als jedes Zeichen) **GIVEN** `KN_M` mit allen Zeichenarten und feste Zier-Phasen, **WHEN** mit und ohne Belebung gezeichnet und an 50 Punkten getippt wird, **THEN** sind Zeichenliste, Platzwahl und Treffer gleich, Kommando-Log und Prüfsumme unverändert, und jedes Zierelement liegt auf Z1, Z2 oder Z3. Die Kisten auf Rümpfen zählen als Teil des Rumpfs und stehen in beiden Zeichenlisten.
- [ ] **AC-51** (Regel 17, Abstand und Kontrast) **GIVEN** `KN_M` und `KN_S1` in Übersicht und Nahsicht, **WHEN** 12 gleichmäßig verteilte Phasen geprüft werden, **THEN** hält jede Welle, jedes Fischerboot, jede Möwe und jeder Strich des Kielwassers 12 dp zu Namen, Zahlen, Frachtpunkten, Marken, Kerben und Bahnenband, kein Boot liegt näher als 12 dp an einer Route, jeder Name hat gegen seine Kontur über dem tatsächlichen Hintergrund mindestens 4,5:1 und jede Route gegen das Meer daneben mindestens 3:1.
- [ ] **AC-56** (Visual) `kn-belebt.png`, `kn-belebt-nah.png` und `kn-belebt-grau.png` **GIVEN** `KN_M` mit einem Engpass, einer Prognose und einem Nachweis, **WHEN** aufgenommen, **THEN** sind Route, Engpass-Marke, Prognose, Nachweis und Rümpfe auch in Graustufen von jeder Zier zu unterscheiden, und keine Zier hat einen spitzen Winkel. Ob der Blick zuerst auf die Marke fällt, beurteilt der Nutzer am Bild.
- [ ] **HB-19** (`design/ux/hauptbildschirm.md`): Ein Tipp auf eine Möwe, eine Wolke, ein Fischerboot oder einen Kran bewirkt dasselbe wie an derselben Stelle ohne Belebung.

---

## Implementation Notes

- Feste Zier-Phasen über die Zier-Uhr; Graustufen per Bildumrechnung.
- Kontrast aus Bildpixeln messen, nicht nur rechnen.
- Alle Werte liegen in `assets/data/darstellung/karte.json`; alle Formen werden selbst gezeichnet, ohne fremde Assets.

---

## Out of Scope

- Story 036: Bildrate und Akku

---

## Files

- `tests/unit/karte/karte_belebung_test.gd` (neu)
- `production/qa/evidence/kn-belebt.png`, `production/qa/evidence/kn-belebt-nah.png`, `production/qa/evidence/kn-belebt-grau.png` (neu)
- `production/qa/evidence/karte-035-evidence.md` mit Sign-off `art-director` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: `tests/unit/karte/karte_belebung_test.gd` besteht; die drei Bilder + Sign-off in `production/qa/evidence/karte-035-evidence.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: Stories 027 bis 033 und 038 bis 042
- Unlocks: Story 036
