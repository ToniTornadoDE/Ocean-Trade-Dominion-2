# Story 006: Lesesicht je Besitzer: vier Befundarten, kein Zustand

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Regeln 3, 5, 13; Interactions; Edge Cases „keine eigene Linie“, „Linie aufgelöst“; AC-8 Teil Registrierung, AC-10, AC-30)
**Requirement**: `TR-brennpunkte-003`, `TR-brennpunkte-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Brennpunkte ist kein `Fachsystem`: Es hat keinen Zustandsabschnitt, keine Ereignisse und keine Kommandoarten und steht nicht in der Systemordnung (ADR-0005, Risks und Neutral). Diese Story baut die berechnete Lesesicht `BrennpunkteLesesicht` je Besitzer. Sie liest die Lesesichten von Engpass, Liniennetz, Schiffe, Fracht und Weltdaten und erkennt die vier Arten Engpass, Frachtberg (je Hafen und Linie), Linie aus dem Takt (`hinkt`, `unterbesetzt`) und leere Linie. Verdeckung und Ordnung folgen in den Stories 007 und 008.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3, §7); ADR-0007 (§1)
**ADR Decision Summary**: Berechnete Lesesichten ohne Zustand (ausdrücklich Brennpunkte) sind reine Funktionen des Snapshots. Brennpunkte liest nur die Lesesichten von Engpass, Liniennetz, Schiffe und Fracht sowie die Log-Lesesicht, nie Zustandsabschnitte. Systeme ohne Zustand fallen aus dem `Fachsystem`-Vertrag.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `Lesesicht`-Unterklasse mit `snapshot_id` und `gueltig_ab_s`; Rückgaben als Werte oder tiefe Kopien (`duplicate(true)`, `duplicate_deep()` ab 4.5).

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht; es gelten die Core-Regeln zu Lesesichten und die Lesewege-Tabelle ADR-0005 §7.
- Required: Lesesicht als reine Funktion ohne Wirkung auf Zähler, Zufallsindex oder Fehlerzähler; Ordnung endet mit Hafenkennung oder `quelle`
- Forbidden: eigener Zustandsschlüssel, Zufallsziehung, Ereignisarten; Nennung konkreter Klassen anderer Systeme (nur `*Api`, `Lesesicht`, Ports); Signale, Autoloads, `Node`

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md`, auf diese Story zugeschnitten:*

- [x] **AC-10** GIVEN BM-1 mit je einem Befund, WHEN die Liste von Besitzer 1 gelesen wird, THEN gilt: Kai-Engpass an Hafen 3 ergibt Engpass(3); `wartend_hl`(2, D) = 180 ergibt FB(2, D); Lage `hinkt` auf B ergibt Takt(B); Lage `unterbesetzt` auf B ergibt Takt(B); `fuellung_pm` 208 auf C ergibt Leer(C); Lage `wird_gemessen` und `im_takt` ergeben keinen Brennpunkt.
- [x] **AC-30** GIVEN BM-1 mit Befunden bei beiden Besitzern, WHEN die Lesesicht für Besitzer 2 gelesen wird, THEN enthält sie nur Brennpunkte von N, und die Liste von Besitzer 1 ist unverändert.
- [x] **AC-8 (Teil Registrierung)** GIVEN der Kern mit allen Fachsystemen, WHEN die Kommandoregistrierung und die Systemordnung gelesen werden, THEN meldet Brennpunkte 0 Kommandos an und besetzt keine Stelle; es gibt keinen Abschnitt `brennpunkte` im Spielstand.
- [x] GIVEN keine eigene Linie oder eine aufgelöste Linie, WHEN gelesen wird, THEN ist die Liste leer beziehungsweise trägt die aufgelöste Linie keinen Brennpunkt (Edge Cases).

---

## Implementation Notes

- `BrennpunkteLesesicht.lesen(besitzer, register: LesesichtRegister) -> BrennpunktListe`; Engpässe kommen fertig aus der Engpassliste (`engpass/story-021`), Brennpunkte zählt sie nicht neu.
- Frachtberg je (Hafen, Linie): Linien je Hafen aus Liniennetz, wartende TEU und erste Linie aus Fracht (`fracht/story-022`, `-023`), Formeln aus Story 003 bis 005.
- Einhängen in die Lesesichten, die der Kern an `LesesichtPort.snapshot()` ausgibt; die Stelle klärt `/dev-story` mit `simulationskern/story-006`.
- Rückgabe als Wertobjekt je Brennpunkt: Art, Hafen (oder keiner), Linie (`quelle` oder keine), Schwere, Gründe.

---

## Out of Scope

- Story 007: Verdeckung
- Story 008: Ordnung, Begrenzung und Gesamtzahl
- Darstellung von Liste und Marken: Presentation-Epics Entscheidungs-Oberfläche und Karte (AC-31, AC-35)

---

## Files

- `src/systeme/brennpunkte/brennpunkte_lesesicht.gd`
- `src/systeme/brennpunkte/brennpunkt.gd`
- `tests/unit/brennpunkte/brennpunkte_lesesicht_befunde_test.gd`
- `src/systeme/brennpunkte/brennpunkt_liste.gd` (zusätzlich)
- `src/systeme/brennpunkte/brennpunkte_quellen.gd` (zusätzlich)
- `tests/unit/brennpunkte/doubles/bm_quellen_double.gd` (zusätzlich)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/brennpunkte/brennpunkte_lesesicht_befunde_test.gd` — must exist and pass

**Status**: [x] Created, passing (11 Tests)

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-005-formeln-schwere.md`, `production/epics/engpass/story-020-lesesicht-warteschlange-und-linien.md`, `production/epics/engpass/story-021-lesesicht-engpassliste.md`, `production/epics/liniennetz/story-022-lesesicht-je-linie.md`, `production/epics/schiffe/story-030-lesesicht.md`, `production/epics/fracht/story-022-lesesicht-mengen-und-ablieferungen.md`, `production/epics/fracht/story-023-lesesicht-wegplan-und-linien.md`, `production/epics/simulationskern/story-006-ports-kommando-lesesicht-strom-nachweis.md`
- Unlocks: `production/epics/brennpunkte/story-007-verdeckung.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 4/4 passing (Tests mit Doubles auf BM-1; kein Gerätenachweis nötig)
**Deviations**: Keine zu GDD/ADR. Abweichung zur Story: `lesen(besitzer, quellen, regeln, fehler)` statt `lesen(besitzer, register)`, weil das `LesesichtRegister` noch leer ist.
**Test Evidence**: tests/unit/brennpunkte/brennpunkte_lesesicht_befunde_test.gd; Gesamtsuite 2792 Tests, 0 Fehler, Exit 0
**Reviewed by**: self, no independent review (code-review-Phasen selbst gelesen und ausgeführt, kein Engine-Helfer)

Eigene Entscheidungen: `BrennpunkteQuellen` (@abstract) als Lesenaht mit Werten statt konkreter Klassen anderer Systeme; Erkennungsreihenfolge Engpässe, dann je Linie aufsteigend Frachtberg/Takt/Leer (Ordnung folgt in 008); Frachtberg-Ziele = alle Weltdaten-Häfen; Takt-Schwere aus `takt_teile` (leer = 0); Kapazität im Double = Bezugsklasse der Linie.

Offen: Bindung von `BrennpunkteQuellen` an echte Lesesichten/`LesesichtRegister` und Einhängen in `LesesichtPort.snapshot()` (ADR-0005 §3/§8 offen); echte Berechnung der `takt_teile` aus Fenster-Lesesicht; Kern-weiter Test von AC-8 (alle Fachsysteme) nur über `SYSTEMORDNUNG` und Nicht-Fachsystem.
