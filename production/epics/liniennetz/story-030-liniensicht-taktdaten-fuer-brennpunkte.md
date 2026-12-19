# Story 030: `LinienSicht`-Taktdaten für die Takt-Teile der Brennpunkte (B29)

> **Epic**: Liniennetz und Takt
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19 (angelegt durch den Koordinator; ausgegliedert aus einstieg/006 AC-3, Befund B29)

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md`, `design/gdd/brennpunkte.md`
**ADR Governing Implementation**: ADR-0005 §8 (Register-Adapter lesen das `LesesichtRegister` des Verlaufs)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Befund B29, bestätigt in einstieg/006: `BrennpunkteQuellenRegister.takt_teile` bleibt leer. Der Grund: `LinienSicht` trägt nur `takt_h` (Stunden, gerundet), die mittleren Abstände in Stunden und `frei_ab_*`. Für `teil_mittel`, `teil_frueh` und `teil_still` fehlen je Richtung Summe, Anzahl und Fenster der Abstände, der kleinste Abstand, die letzte Abfahrt (in Sekunden) sowie `takt_s`.

---

## Acceptance Criteria

- [ ] **AC-1 Taktdaten in der Lesesicht.** `LinienSicht` stellt je Richtung die Werte bereit, die `teil_mittel`, `teil_frueh` und `teil_still` brauchen: Summe, Anzahl und Fenster der Abstände, den kleinsten Abstand, die letzte Abfahrt in Sekunden und `takt_s`. Die bestehenden Felder bleiben unverändert.
- [ ] **AC-2 Takt-Teile.** Bei einer Linie mit Taktproblem ist `BrennpunkteQuellenRegister.takt_teile` nicht leer, und der Takt-Brennpunkt hat Schwere größer 0. Belegt durch einen Integrationstest mit echten Systemen über den im Host verdrahteten Adapter (einstieg/006).
- [ ] **AC-3** Der Liniennetz-Scan (liniennetz/027) und der Determinismus-Lauf bleiben grün.

---

## Implementation Notes

- Werte in Sekunden als Ganzzahl, wie im Kern üblich; keine Gleitkommawerte in die Lesesicht.
- Die Brennpunkte-Seite (`takt_teile` im Adapter) liest nur die neuen Felder; Formeln bleiben in Brennpunkte.

## Out of Scope

- Änderungen an `design/` und `docs/`; Verdrahtung im Host (einstieg/006).

## Files

- `src/systeme/liniennetz/**` (Lesesicht)
- `src/systeme/brennpunkte/**` (nur `takt_teile` im Register-Adapter, falls nötig)
- `tests/integration/einstieg/` oder `tests/integration/liniennetz/` (neuer Test)

## Test Evidence

**Story Type**: Integration
**Status**: [ ] Not yet created

## Dependencies

- Depends on: `production/epics/einstieg/story-006-brennpunkte-adapter-im-host.md`, `production/epics/liniennetz/story-029-linie-enums-in-api-und-lesesicht.md`
- Unlocks: None
