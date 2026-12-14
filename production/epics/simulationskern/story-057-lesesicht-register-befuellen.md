# Story 057: LesesichtRegister befüllen

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14 (angelegt durch producer, Planung Sprint 18; Entscheidung TD 2026-12-14, Commit 2123b44b)

## Context

**GDD**: `design/gdd/simulationskern.md`
**ADR Governing Implementation**: ADR-0005 §3 und §8 (Nachtrag 2026-12-14: optionaler Hook `lesesicht()`, ein Register je Verlauf und je Fork). **Freigabe durch den Nutzer offen.**

Befund aus dem Review von Sprint 17: Das `LesesichtRegister` (`src/kern/modul/lesesicht_register.gd`) bekommt heute keine Lesesicht angemeldet. Damit können Fachsysteme die Lesesichten anderer Systeme nicht lesen. Die Story füllt das Register über den Kern.

## Acceptance Criteria

Die genauen Kriterien leitet der technical-director aus dem freigegebenen Nachtrag ab. Rahmen nach ADR-0005 §3/§8:

- [ ] Ein Modul mit dem optionalen Hook `lesesicht()` meldet seine Lesesicht im Register des Verlaufs an. Ein Modul ohne den Hook läuft unverändert.
- [ ] Jeder Verlauf und jeder Fork hat ein eigenes Register. Eine Lesesicht aus dem Fork ist im Hauptverlauf nicht sichtbar und umgekehrt.
- [ ] Ein Test über den echten Kern zeigt, dass ein Fachsystem die Lesesicht eines anderen über das Register liest (Beispiel: Engpass liest „Schiff am Kai“ aus Schiffe).

## Dependencies

- Freigabe des ADR-0005-Nachtrags §3/§8 vom 2026-12-14 durch den Nutzer.
- Blockiert: `production/epics/engpass/story-022-invariante-belegt.md` (AC-B1) und die echte Wirkung von `schiffe/011` und `schiffe/012`.

## Files

- `src/kern/modul/lesesicht_register.gd`, `src/kern/kern.gd`, Fork-Erzeugung (Bahn K; genaue Liste durch den technical-director)
