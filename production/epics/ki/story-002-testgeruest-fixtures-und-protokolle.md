# Story 002: Testgerüst: Fixture `KI-Welt`, Regeldaten `KI0`, `KI-Double`, Protokolle und Szenarien

> **Epic**: KI-Reederei
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/ki-reederei.md` (Acceptance Criteria, „Testvoraussetzungen“, Z.439–451)
**Requirement**: `TR-ki-008` (Leseprotokoll), `TR-ki-004` (Aufrufprotokoll), `TR-ki-005` (Zufallsprotokoll)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Alle späteren Stories dieses Epics prüfen gegen dieselbe Welt, dieselben Regeldaten und dieselben Protokolle. Diese Story baut sie einmal, nach dem Muster von `investitionen/story-004`. Sie hat keine eigene GDD-AC-Nummer: Ihre Kriterien kommen aus den Testvoraussetzungen des GDD.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Fakes, Test-Seams, Protokolle); ADR-0005 (§7 Lesewege)
**ADR Decision Summary**: Tests laufen headless mit gdUnit4 gegen Fakes und Seams, die nur in Testbauten existieren; Produktionscode importiert nie aus `tests/support/`.
**ADR Version**: ADR-0008 2026-12-07; ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: gdUnit4 headless (ADR-0008); typisierte Überschreibungen mit explizitem `return` in allen Pfaden (4.7); Lesesichten-Doubles liefern tiefe Kopien (`duplicate(true)` bzw. `duplicate_deep()`, ADR-0005 §3).

**Control Manifest Rules (Core Layer, gilt für Fachsysteme)**:
- Required: Leserechte je Leser nach ADR-0005 §7 (KI liest nur `heimatregion` aus `identitaet_lesen()`) — Z.338.
- Required: `kauf_vorpruefen` nur von EO und KI, KI höchstens viermal je Zug — Z.353.
- Forbidden: kein Import aus `tests/support/` in `src/` (Architektur-Scan simulationskern/059).

---

## Acceptance Criteria

*Aus den Testvoraussetzungen (Z.439–451), ohne eigene GDD-AC-Nummer:*

- [x] **TV-1** Fixture `KI-Welt` unter `tests/fixtures/ki-reederei/`: 6 Regionen, Häfen 1 bis 12 (Region r hat 2r − 1 und 2r), Distanzen genau nach Z.441 (d(5, 6) 100, d(1, 2) 65, d(5, 1) 150 … d(5, 12) 1000, sonst 300); Regeldaten `KI0` (Z.442) und `IN0` mit `rahmen_pm` 500 und den Weltdaten aus Z.443; ein Test liest jeden dieser Werte zurück.
- [x] **TV-2** `KI-Double` gibt zu vorgegebenen Sekunden Kommandos als Besitzer 2 neben der echten KI; Aufrufprotokoll (`kommando_pruefen`, `kauf_vorpruefen` je Zug), Leseprotokoll (jeder Lesesicht-Zugriff der KI mit Besitzer-Parameter) und Zufallsprotokoll (jeder `zufall_wert` mit Quelle und Ereignisart) zeichnen auf; je ein Test zeigt, dass ein bekannter Aufruf genau einmal erscheint.
- [x] **TV-3** Szenarien `KI-Kette` (Z.450: `region_erschliessen(4)` bei +100, `takt_setzen(20 971 520, 2)` bei +200, Seam bei +300 mit `kasse` 30 000 000 und Welt-Ladung 70 TEU 7 → 5 und 50 TEU 5 → 7) und `KI-Lauf` (8 Tage, fester `welt_seed`, ohne Kommandos von Besitzer 1) sind als Fabrikfunktionen abrufbar; zwei Aufbauten mit gleichen Parametern ergeben dieselbe Prüfsumme P.

---

## Implementation Notes

- Seams wiederverwenden: `kasse_setzen` (Wirtschaft), `ladung_anlegen`/`ladung_entfernen` (Fracht), `engpass_erzwingen`/`kais_setzen` (Engpass), `SR-Double` (Liniennetz/024).
- Der GDD-Seam `wartend_setzen(linie, richtung, teu)` (Open Question 3) gibt es noch nicht; der vorhandene `tests/fixtures/engpass_und_grundsaetze/fn_double.gd` hat die Signatur `wartend_setzen(besitzer, hafen, teu)`. Der neue Seam gehört zu story-010 (S5), nicht hierher.
- Das Szenario `IN` (Investitionen mit echter KI) baut story-013, weil es die vollständige Leiter braucht.
- Testpfade nach Projektvorgabe `tests/unit/ki/` und `tests/integration/ki/`; das GDD nennt `tests/unit/ki-reederei/`, nach ADR-0005 §14 (Testwurzel plus Epic-Name) gilt dieser GDD-Pfad als veraltet. Die Fixture bleibt unter `tests/fixtures/ki-reederei/` wie im GDD und wie die vorhandenen Ordner `tests/fixtures/investitionen-und-netzstile/` und `tests/fixtures/liniennetz-und-takt/`; ADR-0005 §14 verlangt `tests/fixtures/ki/` (Widerspruch an `technical-director` gemeldet, 2026-12-20).

---

## Out of Scope

- Jede Zuglogik (story-004 ff.); Seam `wartend_setzen` (story-010); Szenario `IN` (story-013).

---

## Files

- `tests/fixtures/ki-reederei/ki_welt.gd` (neu), `tests/fixtures/ki-reederei/regeldaten_ki0.json` (neu)
- `tests/support/ki/ki_double.gd`, `tests/support/ki/aufruf_protokoll.gd`, `tests/support/ki/lese_protokoll.gd`, `tests/support/ki/zufall_protokoll.gd` (neu)
- `tests/fixtures/ki-reederei/ki_szenarien.gd` (neu)
- `tests/unit/ki/ki_testgeruest_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ki/ki_testgeruest_test.gd` — must exist and pass

**Status**: [x] Erstellt, grün: `tests/unit/ki/ki_testgeruest_test.gd` (9 Fälle), `tests/integration/ki/ki_testgeruest_kern_test.gd` (5 Fälle)

---

## Dependencies

- Depends on: `production/epics/ki/story-001-modulhuelle-abschnitt-und-startzustand.md`, `production/epics/investitionen/story-004-doubles-fixtures-und-aufrufprotokoll.md`, `production/epics/fracht/story-005-testgeruest-fixtures-und-doubles.md`, `production/epics/engpass/story-004-testgeruest-fixtures-und-doubles.md`, `production/epics/liniennetz/story-024-sr-double-und-szenario-lt.md`
- Unlocks: alle Stories 003 bis 018 dieses Epics

---

## Completion Notes

- Belege: TV-1 `test_tv1_*` (Unit: Konstanten; Integration: Datei lädt gültig, 66 Distanzen und Häfen/Regionen aus der Datei gegen `KiWelt`, KI0/IN0-Werte aus der Datei). TV-2 `test_tv2_*` (Aufruf-, Lese-, Zufallsprotokoll, KI-Double je Zugriff genau einmal). TV-3 `test_tv3_*` (Form beider Szenarien; Integration: zweimal gleiche Prüfsumme P für `KI-Kette` 400 s und `KI-Lauf` 1 Tag).
- Abweichungen: `KiDouble` ist ein Treiber ohne Fachsystem (belegt nicht die Stelle `ki`; Kommandos über den KommandoDienst). Rücklesen und P-Vergleich liegen in `tests/integration/ki/ki_testgeruest_kern_test.gd` (Dateizugriff, echter Kern). Fixture bleibt unter `tests/fixtures/ki-reederei/` (Story gegen ADR-0005 §14).
- `regeldaten_ki0.json`: Basis `regeldaten_in_welt.json` (gleich `IN0` bis auf `welt`), Distanzen und Abschnitt `ki` ergänzt, Abdrücke neu gerechnet. Der Abschnitt `ki` (Form von `ki_heimathaefen` als Liste von {besitzer, hafen}) ist eine eigene Festlegung; der Lader liest ihn noch nicht.
- Offen: voller 8-Tage-Lauf von `KI-Lauf` nur 1 Tag geprüft; Zufallsprotokoll hat keine Einhängestelle in der Zuglogik (ab Story 004); Konto von Besitzer 2 für `kasse_setzen` im Kern ist bestätigt (Seam gelang).
- Abschluss (Koordinator, 2026-12-20): ohne unabhängiges Review (Limit des Nutzers, Story nur Testgerüst). Fixture-Pfad tests/fixtures/ki-reederei/ wie in der Story (ADR-0005 §14 nennt tests/fixtures/ki/). Form von ki_heimathaefen in regeldaten_ki0.json ist vorläufig, ki/003 bestätigt sie. KI-Lauf nur über 1 Tag auf gleiche Prüfsumme geprüft. Eigene Läufe grün: tests/unit/ki, tests/integration/ki.
