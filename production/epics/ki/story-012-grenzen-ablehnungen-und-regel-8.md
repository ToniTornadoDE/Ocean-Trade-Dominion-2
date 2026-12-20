# Story 012: Grenzen, abgelehnte Prüfungen und „Was die KI nie tut“

> **Epic**: KI-Reederei
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/ki-reederei.md` (Regeln 5, 8; Edge Cases „Grenzen“ und „Kern“; AC-26 Z.507, AC-27 Z.508, AC-29 Z.510, AC-37 Z.521)
**Requirement**: `TR-ki-004`, `TR-ki-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Lehnt `kommando_pruefen` oder `kauf_vorpruefen` ab, geht die Leiter zur nächsten Stufe; abgelehnte KI-Kommandos stehen nicht im Log und erhöhen E nicht. Sind alle Grenzen erreicht, bleiben nur S1, S2 und S5. Die KI löst nie eine Linie auf, senkt nie ein Soll, tilgt nie selbst und ändert nie das Fach Am Kai.

**ADR Governing Implementation**: ADR-0005 (§4, §6 `quelle_erschoepft`, §7); ADR-0001 (Prüfung ohne Zähler)
**ADR Decision Summary**: `kommando_pruefen` ändert keine Zähler; ein Kommando, das ein Stammobjekt anlegen würde, wird bei erschöpftem Laufnummernbereich mit `quelle_erschoepft` abgelehnt.
**ADR Version**: ADR-0005 2026-12-11; ADR-0001 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Besonderheiten über die Basis hinaus.

**Control Manifest Rules (Core Layer)**:
- Required: KI ohne E bei Ablehnung — Z.348; Sender-Regeln — Z.351.
- Required: `quelle = besitzer · 2^23 + laufnummer`, letzte Laufnummer reserviert — Z.362.

---

## Acceptance Criteria

*Aus `design/gdd/ki-reederei.md`, auf diese Story zugeschnitten:*

- [ ] **AC-26** (Z.507) GIVEN `KI-Welt` mit 12 Linien von Besitzer 2, `kais` 4 an allen ihren Häfen, 150 Schiffen, allen Regionen erschlossen, `offen` 500 an einem freien Ziel und `kasse` 100 000 000, WHEN 24 Züge laufen, THEN gibt kein Zug `linie_kaufen`, `kai_kaufen`, `schiff_kaufen`, `region_erschliessen` oder `kredit_aufnehmen`; jedes Kommando stammt aus S1, S2 oder S5; E bleibt unverändert.
- [ ] **AC-27** (Z.508) GIVEN `KI-Kette` mit `SR-Double`, das für `schiff_anlegen` `flotte_max` liefert, WHEN der Zug +3600 läuft, THEN wird S4 abgelehnt und S6 gibt `linie_kaufen([5, 7], 0)` mit `quelle` 20 971 522; das Log enthält kein `schiff_kaufen` von Besitzer 2; E bleibt unverändert.
- [ ] **AC-37** (Z.521) GIVEN Besitzer 2 hat Laufnummer 2^23 − 1 seines Bereichs 1 vergeben (letzte `quelle` 25 165 823) und S4 möchte kaufen, WHEN der Zug läuft, THEN lehnt `kommando_pruefen` mit `quelle_erschoepft` ab, es entsteht kein Stammobjekt, die Leiter läuft weiter (etwa S7), E bleibt unverändert.
- [ ] **AC-29** (Z.510) GIVEN die Läufe aus `KI-Lauf`, `KI-Kette` und AC-18 bis AC-26, WHEN das Log von Besitzer 2 gelesen wird, THEN enthält es kein `linie_aufloesen`, kein `kredit_tilgen`, kein `grundsatz_setzen(am_kai, …)` und kein `schiffszahl_setzen` mit einem Soll unter dem aktuellen `schiffe_zugeteilt`.

---

## Implementation Notes

- AC-37: Der Text nennt 25 165 823 als „letzte `quelle`“ nach Laufnummer 2^23 − 1; das ist zugleich die reservierte Konto-`quelle` (`q(K2)`). Gemeint ist, dass keine freie Laufnummer mehr bleibt. Den Zustand per Seam des Laufnummernzählers setzen; ob der Zähler bei 2^23 − 2 oder 2^23 − 1 erschöpft ist, entscheidet der Kern (simulationskern/034, ADR-0005 §6) — nicht hier neu festlegen.
- AC-29 liest die Logs der Läufe aus den Stories 008 bis 011 über die Log-Lesesicht.

---

## Out of Scope

- Determinismus der Läufe (story-014).

---

## Open Points

- **AC-37 Laufnummer:** siehe Implementation Notes; bei Widerspruch zur Kernregel an `systems-designer` melden statt den Test anzupassen.

---

## Files

- `src/systeme/ki/ki_pruefleiter.gd` (ändern, falls nötig: Weitergehen nach Ablehnung)
- `tests/unit/ki/ki_grenzen_und_ablehnung_test.gd` (neu), `tests/integration/ki/ki_regel_8_log_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ki/ki_grenzen_und_ablehnung_test.gd`, `tests/integration/ki/ki_regel_8_log_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/ki/story-011-konto-dispo-stichtag-und-wiederholte-pruefung.md`, `production/epics/investitionen/story-013-ablehnungsgruende-und-dispo.md`, `production/epics/simulationskern/story-034-kennungen-im-kontrollverlauf.md`
- Unlocks: `production/epics/ki/story-013-kommandoweg-ohne-journal-und-log-reihenfolge.md`
