# Story 012: Grenzen, abgelehnte Prüfungen und „Was die KI nie tut“

> **Epic**: KI-Reederei
> **Status**: Complete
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
- [x] **AC-27** (Z.508) GIVEN `KI-Kette` mit `SR-Double`, das für `schiff_anlegen` `flotte_max` liefert, WHEN der Zug +3600 läuft, THEN wird S4 abgelehnt und S6 gibt `linie_kaufen([5, 7], 0)` mit `quelle` 20 971 522; das Log enthält kein `schiff_kaufen` von Besitzer 2; E bleibt unverändert.
- [x] **AC-37** (Z.521) GIVEN Besitzer 2 hat Laufnummer 2^23 − 1 seines Bereichs 1 vergeben (letzte `quelle` 25 165 823) und S4 möchte kaufen, WHEN der Zug läuft, THEN lehnt `kommando_pruefen` mit `quelle_erschoepft` ab, es entsteht kein Stammobjekt, die Leiter läuft weiter (etwa S7), E bleibt unverändert.
- [x] **AC-29** (Z.510) GIVEN die Läufe aus `KI-Lauf`, `KI-Kette` und AC-18 bis AC-26, WHEN das Log von Besitzer 2 gelesen wird, THEN enthält es kein `linie_aufloesen`, kein `kredit_tilgen`, kein `grundsatz_setzen(am_kai, …)` und kein `schiffszahl_setzen` mit einem Soll unter dem aktuellen `schiffe_zugeteilt`.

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
- `tests/integration/ki/ki_grenzen_kern_test.gd` (neu: AC-27 und AC-37 im echten Kern)
- `tests/support/ki/pruef_protokoll_port.gd` (neu), `tests/fixtures/ki-reederei/regeldaten_ki0_flotte1.json` (neu, `flotte_max` 1, Abdruck des Abschnitts `schiffe` neu gerechnet), `tests/fixtures/ki-reederei/ki_szenarien.gd` (Seam `laufnummern_erschoepfen`)
- `src/systeme/ki/ki_pruefleiter.gd` blieb unverändert: das Weitergehen nach Ablehnung war schon richtig.

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ki/ki_grenzen_und_ablehnung_test.gd`, `tests/integration/ki/ki_regel_8_log_test.gd` — must exist and pass

**Status**: [x] Erstellt, grün (siehe Completion Notes)

---

## Dependencies

- Depends on: `production/epics/ki/story-011-konto-dispo-stichtag-und-wiederholte-pruefung.md`, `production/epics/investitionen/story-013-ablehnungsgruende-und-dispo.md`, `production/epics/simulationskern/story-034-kennungen-im-kontrollverlauf.md`
- Unlocks: `production/epics/ki/story-013-kommandoweg-ohne-journal-und-log-reihenfolge.md`

---

## Completion Notes

- **AC-27** `ki_grenzen_kern_test.gd` (`flotte_max` 1 im echten Kern: S4 abgelehnt mit Grund `flotte_max`, `linie_kaufen([5, 7], 0)` mit `quelle` 20 971 522, kein `schiff_kaufen` im Log, E unverändert; Gegenlauf `flotte_max` 150 gibt `schiff_kaufen`) und Unit `ki_grenzen_und_ablehnung_test.gd`.
- **AC-37** `ki_grenzen_kern_test.gd` (Seam setzt Zähler Bereich 1 von Besitzer 2 auf `LAUFNUMMER_MAX`, Kern lehnt `schiff_kaufen` mit `quelle_erschoepft` ab, Zähler und E unverändert, S7 gibt `region_erschliessen(5)`; Gegenlauf ohne Seam kauft, Zähler rückt). Die Kernregel (letzte vergebbare Laufnummer 2^23 − 2, Konto 2^23 − 1) wurde nicht neu festgelegt; der Seam nutzt `Besitz.zaehler_laden`.
- **AC-29** `ki_regel_8_log_test.gd`: KI-Lauf 8 Tage, KI-Kette, Engpass/Kredit-Lauf, Kredit mit Stichtag und Erlösen; Gegenlauf mit KI-Double, das alle vier verbotenen Kommandos sendet und gefunden wird. Das Soll wird gegen `schiffe_zugeteilt` der Lage vor jedem Zug geprüft.
- **AC-26 bleibt offen.** Belegt nur auf Leiter-Ebene (Unit, 12 Linien, 150 Schiffe, kais 4, alle Regionen, offen 500, 24 Züge, Gegenlauf je Grenze). Es fehlt ein Lauf im echten Kern mit E unverändert: 11 Linien, 149 Schiffe, Kais und 5 Regionen per Double aufzubauen ist unverhältnismäßig, und der Stichtag bei +21 600 würde 150 Schiffe belasten (Dispo).
- **Hinweis für systems-designer (nicht geändert):** Im GDD-AC-26 liegt `kasse` 100 000 000 unter `ki_reserve` der 150 Schiffe (150 · 2 · 800 000 = 240 000 000). Käufe würden dort schon an der Reserve scheitern, nicht nur an den Grenzen. Der Unit-Test belegt die Grenzen deshalb zusätzlich mit `kasse` 1 000 000 000.
- **Beobachtung AC-37:** Hat S6 ein Ziel und wird abgelehnt, folgt S7 nicht (GDD Regel 6, kein Rückfall); Test `test_ac37_s6_mit_ziel_abgelehnt_kein_rueckfall_auf_s7`. Der Kern-Test nimmt die Welt-Ladung weg, damit S7 greift.
- Abschluss (Koordinator, 2026-12-20): kein src-Code geändert, nur Tests; Review entfallen. AC-27, AC-37, AC-29 im echten Kern mit Gegenlauf belegt. AC-26 nur auf Leiter-Ebene belegt und offen: der Kern-Lauf mit allen Grenzen gleichzeitig fehlt. GDD-Widerspruch an AC-26 (Kasse 100 000 000 unter ki_reserve 240 000 000 der 150 Schiffe) liegt beim Nutzer zur Entscheidung. Eigene Läufe grün: 14 Ordner.
