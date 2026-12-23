# Story 024: Der Host liefert die Quelle der stehenden Strichelung

> **Epic**: Prognose
> **Status**: In Review
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S (wenige Stunden)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/prognose.md` (Regel 14, Formel `strich_m`, AC-51), `design/gdd/nachweis.md` (Regel 13, Zustand Bereit)
**Requirement**: TR-prognose-013

Story 017 hat die Strichelung gebaut, aber der Host rief `Prognose.strich_quelle_verdrahten` nie auf. Im Spiel stand deshalb nach dem Bestätigen nie ein Strich.

**ADR Governing Implementation**: ADR-0006 (§3), ADR-0005
**ADR Decision Summary**: Annahmezeit und Fensterende gehören dem Nachweis, Stufen und Ablage der Prognose. Der Host verbindet beide.

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [x] **AC-1** Nach dem Bestätigen einer Maßnahme mit eigenem Nachweis steht im echten Produktionsstart ein Strich mit der Stufe des Messpunkts `strich_m`, höchstens so lang wie die Spielzeit seit der Annahme.
- [x] **AC-2** Der Strich entfällt, sobald das Ergebnis Bereit ist. Ab da zeichnet der Nachweis.
- [x] **AC-3** Die Quelle hält Kern und Nachweis nur schwach; es entsteht kein Referenzzyklus.

---

## Implementation Notes

- `HostStrichQuelle` liest Spielzeit, Einträge und Fenster. Ohne festes Fensterende gilt der Zwischenstand plus `fenster_max_s`.
- Gebunden wird in `Host._prognose_nachweis_binden`, nur am Nachweis des Hauptverlaufs.

## Test Evidence

| AC | Test |
|---|---|
| AC-1, AC-2 | `tests/integration/host/host_prognose_nachweis_test.gd`: Strichelung bis zum Nachweis |
| AC-3 | `tests/integration/host/host_prognose_nachweis_test.gd`: Quelle hält nichts am Leben |

Ohne die Bindung schlägt der Test zu AC-1 fehl. Web-Bau: Rückkehr nach 26 h, Chromium mit Software-Grafik, Bilder von 450 ms, ein Lauf. Während „Nachweis wird gerechnet“ steht die Messing-Strichelung neben der Linie, im Zeitraffer davor nicht: [Bild](../../qa/evidence/prognose-024-strichelung.png).

Regression: `host`, `prognose`, `nachweis` und `spielstand` (unit) vollständig, dazu 14 Dateien aus `tests/integration/host`, darunter `host_prognose_nachweis_test.gd`: 1261 Fälle bestanden, keiner nicht bestanden. Der Lauf wurde dann abgebrochen; die übrigen Integrationsordner sind nicht gelaufen. Er lief auf Basis 2d502e08, der Stand mit c841c909 und ac6a3209 zusammen ist nicht getestet.

Regression am 2026-12-23 auf 779c51e3 plus Nachweis-Story 023: `nachweis`, `prognose`, `host`, `simulationskern`, `spielstand` (unit und integration), 2967 Fälle, 0 nicht bestanden. Keine volle Suite.

## Files

- `src/host/host_strich_quelle.gd` (neu), `src/host/host.gd`
- `src/systeme/prognose/prognose.gd` (nur Kommentar)

## Offen

- Sichtabnahme der Strichelung durch den Art Director (GDD AC-44) und Messung auf dem Telefon: nicht erfolgt.
