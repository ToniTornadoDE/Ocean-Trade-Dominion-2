# Story 024: Lesesicht je Konto

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Core Rule 13; AC-40)
**Requirement**: `TR-wirtschaft-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Lesesicht je Konto liefert `kasse`, `schuld`, Kreditrahmen, Zustand (gedeckt oder im Dispo), Erlöse und TEU der laufenden Periode, die bisher aufgelaufenen Betriebskosten, den Zeitpunkt des nächsten Stichtags, die Hauptbuch-Zeilen der letzten Perioden, die Summen seit Spielbeginn und je Schiffsklasse, ob die Kasse den `kaufpreis` deckt. Prognose, Nachweis, Oberfläche und Zeitraffer lesen sie; das Lesen ändert nichts. Der Stichtag im Ereignisstrom ist Sache des Kerns (Hinweis in Story 017).

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 Lesesichten, §7 Lesewege); ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§3)
**ADR Decision Summary**: Eine Lesesicht ist eine Unterklasse von `Lesesicht` mit schreibgeschützter Schnittstelle, `snapshot_id` und `gueltig_ab_s`; sie enthält nur Werte oder tiefe Kopien, und ein Schreibversuch in eine Rückgabe ändert die Prüfsumme nicht.
**ADR Version**: ADR-0005 2026-12-11 · ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Tiefe Kopie mit `duplicate(true)` bei Array und Dictionary; ein flaches `duplicate()` auf verschachtelten Werten ist verboten.

**Control Manifest Rules (this layer)**:
- Required: Lesesicht enthält nur Werte oder tiefe Kopien; Schreibversuch ändert P nicht
- Forbidden: Referenz auf Zustandsobjekte; Zwischenspeichern einer Register-Lesesicht
- Guardrail: Berechnete Werte (Rahmen, aufgelaufene Betriebskosten) sind reine Funktionen des Snapshots

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [x] **AC-40** GIVEN 1 K bei +10 800, WHEN die Lesesicht gelesen wird, THEN zeigt sie `kasse` 10 000 000, `schuld` 0 und den Rahmen 3 600 000, den Zustand „Gedeckt“, Erlöse 0, TEU 0 und aufgelaufene Betriebskosten 100 000, den nächsten Stichtag +21 600 und die Deckung „K ja“ und „H nein“; das Lesen ändert P nicht.
- [x] GIVEN eine Lesesicht, WHEN ein Aufrufer ihr Hauptbuch oder ihre Summen ändert, THEN bleibt P gleich, und eine zweite Lesesicht zeigt die ursprünglichen Werte (tiefe Kopie).
- [x] GIVEN `kasse` −1, WHEN die Lesesicht gelesen wird, THEN ist der Zustand „Im Dispo“, und die Deckung ist für jede Klasse „nein“.

---

## Implementation Notes

- Klasse `WirtschaftLesesicht` in `src/systeme/wirtschaft/wirtschaft_lesesicht.gd`, abgeleitet von `Lesesicht`; Schlüssel `wirtschaft`; Leser sind Zeitraffer, Entscheidungs-Oberfläche, KI, Prognose und Nachweis (Tabelle „Lesewege“, ADR-0005 §7).
- Aufgelaufene Betriebskosten nutzen die Formel aus Story 004 mit `t_e` = jetzt; der nächste Stichtag liest den gespeicherten Index.
- Der Ereignisstrom enthält den `stichtag` je Konto nach ADR-0007 §3 (Wert 2 = `quelle` des Kontos, Wert 3 = Besitzer); das GDD hat dafür kein eigenes AC, und die Zeichnung gehört dem Epic Zeitraffer. Diese Story liefert nur die Lesesicht.
- Die Kassenänderung seit der Besuchsgrenze (`kasse_neu_ab`) bildet der Zeitraffer aus der Lesesicht; Wirtschaft liefert den Wert `kasse`.

---

## Out of Scope

- Presentation-Epics: alle Anzeigen (AC-48 bis AC-56)
- Story 017: Hinweis zum Ereignisstrom

---

## Files

- `src/systeme/wirtschaft/wirtschaft_lesesicht.gd`
- `tests/unit/wirtschaft/wirtschaft_lesesicht_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_lesesicht_test.gd` — must exist and pass

**Status**: [x] Created, passes (4 Tests)

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-004-formel-betriebskosten.md`, `production/epics/wirtschaft/story-015-stichtag-hauptbuch-und-neue-periode.md`, `production/epics/simulationskern/story-006-ports-kommando-lesesicht-strom-nachweis.md`
- Unlocks: Epics `prognose`, `nachweis`, `ki` und Presentation-Epics (lesen die Lesesicht)

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing (Test `tests/unit/wirtschaft/wirtschaft_lesesicht_test.gd`)
**Deviations**: None. Zusatz: `Wirtschaft.lesesicht(besitzer)` in `wirtschaft.gd` (Bauweise wie `Engpass.paar_sicht`), nicht in `## Files` gelistet.
**Test Evidence**: `tests/unit/wirtschaft/wirtschaft_lesesicht_test.gd`; Ordner `tests/unit/wirtschaft` 107 Tests grün, Exit 0. Gesamtsuite Exit 105 wegen fremdem Parse-Fehler (`tests/unit/brennpunkte/brennpunkte_liste_ordnung_test.gd`: `BrennpunkteLesesicht.ordnen()` fehlt).
**Reviewed by**: self, no independent review (code-review-Phasen selbst gelesen und ausgeführt; Engine-Helferagent nicht gestartet: Engine-Review NOT ASSESSED)

## Calls beyond the design
- "Summen ... je Schiffsklasse" gelesen als Deckung je Klasse (`deckt(klasse)`); keine Summen je Klasse. · kept 2026-12-15
- `hauptbuch` enthält alle noch ungefalteten Zeilen (Kopien); `rahmen` und `betrieb_aufgelaufen` zur Laufzeit des Registers. · kept 2026-12-15
- Ohne Konto liefert `lesesicht` null; unbekannte Klasse in `deckt` ergibt false. · kept 2026-12-15

## Nachtrag 2026-12-23: Schiffe je Aufruf nur einmal lesen

**Befund:** Seit die Schiffe-Sicht das Liniennetz liest (`be25e202`), kostet ihr Bau rund 0,13 ms statt 0,02 ms (Desktop). `Wirtschaft.lesesicht_aufbauen` baute sie viermal (Flotte, eigener Rahmen, Rahmen je Konto), `Fracht.lesesicht_aufbauen` las das Liniennetz und damit die Schiffe zweimal. In der echten Hauptszene entstanden so 12 Schiffe-Sichten je gezeichnetem Bild, davon 8 im Snapshot.

**Behebung:** Beide Methoden lesen die fremde Sicht einmal und reichen sie im selben Aufruf weiter. Es gibt keinen Zwischenspeicher; ADR-0005 §3 verbietet ihn im Register. Übrig sind 6 je Bild, davon 4 im Snapshot (Schiffe, Liniennetz, Fracht, Wirtschaft).

**Messung** (Desktop, Median, Stand nach 48 Spielstunden): Sicht der Wirtschaft 0,68 ms auf 0,27 ms, ganzer Snapshot 2,75 ms auf 2,20 ms. iPhone nicht gemessen.

**Belege:** `wirtschaft_lesesicht_aufbauten_test.gd` (Zahl der Aufbauten, ohne die Behebung rot). Alle sieben Sichten der Darstellung und die Prüfsumme waren über 24 Zeitpunkte in 120 Spielstunden vorher und nachher gleich.
