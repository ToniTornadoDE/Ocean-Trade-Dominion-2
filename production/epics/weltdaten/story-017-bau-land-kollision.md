# Story 017: Bauwerkzeug, Land-Kollision der Bögen

> **Epic**: Weltdaten
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Das Werkzeug bricht den Build ab, wenn ein Bogen über Land führt. Jedes Teilstück wird an den Kreisen mit `hafen_freiraum` um die beiden Häfen des Paars abgeschnitten; ein Teilstück ganz im Kreis entfällt. Der Rest verstößt, wenn er eine Kante des Umrisses schneidet oder berührt oder ganz im Umriss liegt.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Headless-Lauf; Kreis-Strecken-Schnitt in Double.

**Control Manifest Rules (this layer)**:
- Required: `hafen_freiraum` und `segmente` aus `werkzeug.json`; Abbruch nennt das Paar.
- Forbidden: Geometrieprüfung auf dem Gerät.
- Guardrail: Die Schätzung M liegt über dem Zielwert von etwa 4 Stunden wegen der Randfälle (Berührung, ganz im Umriss, Abschneiden am Kreis); zeigt sich beim Bau, dass sie nicht in einen Tag passt, ist die Story vor dem Bau zu teilen.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (AC-06), Fixture `K`:*

- [ ] Der Bogen 1–2 mit Kontrollpunkt (160,300) und der gerade Bogen 3–4 brechen den Build mit dem Paar ab; der erste bleibt ganz im Land und schneidet die Küste außerhalb der Kreise nie.
- [ ] Der Bogen 1–2 mit Kontrollpunkt (40,300) und der Bogen 1–3 mit Kontrollpunkt (110,210) lassen den Build weiterlaufen; der zweite berührt Land nur innerhalb von `hafen_freiraum`.
- [ ] Der Bogen 1–3 mit Kontrollpunkt (130,230) bricht den Build ab.

---

## Implementation Notes

*Aus GDD Edge Cases („Wenn ein Bogen über Land führt“):*

`tools/weltdaten/land_pruefung.gd` baut auf `umriss.gd` (Story 016) auf. Reihenfolge je Teilstück: Kreise abschneiden, Rest gegen Kanten prüfen (Schnitt oder Berührung), dann Punkt-im-Umriss für Reste ohne Schnitt. Die Prüfung nimmt Bögen aus Daten, die der Test aus Fixture `K` baut.

---

## Out of Scope

- Story 018: Zahl der Bögen über Wasser und Land (AC-07).

---

## Files

- `tools/weltdaten/land_pruefung.gd`
- `tests/unit/weltdaten_bau/weltdaten_bau_land_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten_bau/weltdaten_bau_land_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-016-bau-umriss-segmentierung.md`
- Unlocks: `production/epics/weltdaten/story-018-bau-bogenzahl-knick-ueberlauf.md`, `production/epics/weltdaten/story-022-bau-werkzeug-lauf.md`
