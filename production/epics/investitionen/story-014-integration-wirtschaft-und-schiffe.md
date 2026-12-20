# Story 014: Integration mit echtem Wirtschaft und Abrechnung und echtem Schiffe und Reisen

> **Epic**: Investitionen und Netzstile
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Regeln 3, 8, 12; Edge Case „Schiff nie zugeteilt“; AC-28, AC-30)
**Requirement**: `TR-investitionen-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story ersetzt die Doubles durch das echte Wirtschaft und Abrechnung und das echte Schiffe und Reisen. Sie zeigt, dass ein gekauftes Schiff sofort die Kasse senkt, ab dem nächsten Stichtag Betriebskosten trägt und unzugeteilt liegt, bis eine Maßnahme `schiffszahl_setzen` es zuteilt. AC-28 ersetzt in Wirtschaft AC-45 das `IN-Double`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4 Anwendung, §8 Investitionen → Wirtschaft und → Schiffe)
**ADR Decision Summary**: Buchung und Teilwirkung laufen im selben Kommando als synchrone Fachaufrufe; die Wirkung liefert den gezahlten Betrag.
**ADR Version**: ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Besonderheiten.

**Control Manifest Rules (this layer)**:
- Required: Fachaufrufe direkt und synchron, nur in den Richtungen der Matrix.
- Forbidden: Kein Fachsystem sendet ein Kommando; ein Kaufkommando erzeugt nie `schiffszahl_setzen`.
- Guardrail: E und jeder System-Zähler werden einzeln geprüft.

---

## Acceptance Criteria

*Aus `design/gdd/investitionen-und-netzstile.md`, auf diese Story zugeschnitten:*

- [x] **AC-28** GIVEN das echte Wirtschaft und Abrechnung und das echte Schiffe und Reisen, den Startzustand von Besitzer 1 bei +0 und `aufkommen` 0, WHEN er bei +32 400 `schiff_kaufen(1, K)` gibt, THEN ist `kasse` nach dem Stichtag +21 600 9 800 000 und nach dem Kauf 2 600 000, mit der Kaufmarke (K, +32 400). Der Stichtag +64 800 liest n_K = 2 und bucht `betrieb` 400 000 + 300 000 = 700 000; danach ist `kasse` 1 900 000. E bleibt 0.
- [x] **AC-30** GIVEN das echte Schiffe und Reisen, WHEN `schiff_kaufen(3, H)` nach `region_erschliessen(2)` angenommen ist, THEN liegt das Schiff unzugeteilt an Hafen 3 und fährt nicht. Erst ein `schiffszahl_setzen` aus Brennpunkte und Maßnahmen teilt es einer Linie zu. Kein Kaufkommando erzeugt ein `schiffszahl_setzen` im Log.

---

## Implementation Notes

*Aus ADR-0005 §4, §8:*

- Aufbau mit echtem Kern, Fake-Speicher und den echten Systemen; die Kassen-Seams aus wirtschaft/007 nur, wo das AC sie nennt.
- wirtschaft/027 hat die Gegenrichtung (Betriebskosten aus Kaufmarken) mit Double gebaut; nach dieser Story verweist Wirtschaft AC-45 auf diesen Test.

---

## Out of Scope

- Story 015: Integration mit echtem Liniennetz und Engpass.

---

## Files

- `tests/integration/investitionen/investitionen_wirtschaft_schiffe_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/investitionen/investitionen_wirtschaft_schiffe_test.gd`

**Status**: [x] Created

## Completion Notes

- AC-28 und AC-30 in `investitionen_wirtschaft_schiffe_test.gd` (2 Tests). Aufbau: echte Systeme aus `HostSysteme` (ohne Identität, KI, Ereignisse), APIs über `ApiRegister`, echter `KommandoDienst` und `EreignisLauf`; nur Stichtage laufen, `aufkommen` ist 0. AC-30 sendet `schiffszahl_setzen` direkt (Brennpunkte und Maßnahmen fehlen), `kasse` per `WirtschaftSeams` auf 60 000 000 gesetzt.
- Keine `linie_kaufen`-Teile; keine Befunde im Produktcode.

---

## Dependencies

- Depends on: `production/epics/investitionen/story-005-schiff-kaufen-und-kaufrahmen.md`, `production/epics/investitionen/story-006-startzustand-nach-regel-15.md`, `production/epics/investitionen/story-007-region-erschliessen.md`, `production/epics/wirtschaft/story-014-stichtag-betrieb-saldo-zinsen-tilgung.md`, `production/epics/wirtschaft/story-027-integration-schiffe-kauf-und-betrieb.md`, `production/epics/schiffe/story-015-zuteilen-ueberfuehrung-und-wendehafen.md`
- Unlocks: None

- Koordinator-Entscheidung 2026-12-20: Kassen-Seam zulässig, weil AC-30 die Zuteilung prüft, nicht die Kasse; H-Kassenprüfung belegt der Unit-Test. (AC-30 verlangt ausdrücklich H; Region 6 000 000 plus H 24 000 000 übersteigen die Startkasse.)
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED; behoben: Fahrprüfung über den Stichtag +64 800, PERIODE-Konstanten mit Herleitung, Signal getrennt, aufkommen 0 über die Hauptbuchzeilen, Zahlenherleitung kommentiert. Kassen-Seam in AC-30 bleibt als Koordinator-Entscheidung (AC-30 prüft die Zuteilung, die H-Kassenprüfung belegt der Unit-Test). Eigener Lauf grün: investitionen_wirtschaft_schiffe_test (2 Fälle).
