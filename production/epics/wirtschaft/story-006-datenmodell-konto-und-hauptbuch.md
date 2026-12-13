# Story 006: Datenmodell Konto, Periode, Kaufmarke und Hauptbuch

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Core Rules 1 bis 4 und 11; States and Transitions)
**Requirement**: `TR-wirtschaft-001`, `TR-wirtschaft-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut die Zustandsklassen: `Konto` (Stammobjekt mit `quelle`, `besitzer`, `kasse`, `schuld`), die laufende `Periode` (Erlöse, TEU, Käufe, Kredite, Tilgungen, Beginn `t_s`), `Kaufmarke` (Klasse, Kaufsekunde), die Hauptbuch-Zeile als Bewegungsobjekt und die Summe seit Spielbeginn je Art. Eine Buchungsmethode legt je Periode und Art höchstens eine Zeile an und summiert in sie. Der Zustand „Gedeckt“ oder „Im Dispo“ wird aus `kasse` abgeleitet, nicht gespeichert. Die Klassen enthalten kein Tag-Feld und kein `tags_gekappt`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§6 reservierte `quelle`, §10 keine Tags); ADR-0001: Simulationskern (Entscheidung 5, Eingriffs-IDs nur in Kommando und Log)
**ADR Decision Summary**: Das Konto jedes Besitzers ≥ 1 hat die reservierte letzte Laufnummer `besitzer · 2^23 + (2^23 − 1)`; kein Zähler vergibt sie. Kein Fachsystem trägt, kopiert oder gibt Tags zurück.
**ADR Version**: ADR-0005 2026-12-11 · ADR-0001 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zustandsobjekte sind `RefCounted`. Zustand wird nie über Setter von Packed-Arrays beobachtet (4.7: der Setter läuft beim Schreiben eines Elements nicht mehr).

**Control Manifest Rules (this layer)**:
- Required: Listen von Stammobjekten aufsteigend nach `quelle`
- Forbidden: Tags in Fachsystemen; Fließkomma; Setter-Beobachtung von Packed-Arrays
- Guardrail: Zustand bis `perioden_max`·6 Zeilen + 6 Summen je Konto

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`, Regeln 1, 3 und 11 (die GDD hat keine eigene AC-Nummer dafür; Gesamtverhalten prüfen AC-8 und AC-36):*

- [x] GIVEN die Besitzer 1 und 2, WHEN `konto_quelle(besitzer)` rechnet, THEN sind die Ergebnisse 16 777 215 und 25 165 823; die `quelle` von Konto 1 ist kleiner als die von Konto 2, und für Besitzer 0 liefert die Funktion keine Quelle (kein Konto).
- [x] GIVEN eine leere Periode, WHEN zweimal `erloes` (70 000, 10 TEU und 85 000, 5 TEU) und einmal `kauf` gebucht werden, THEN gibt es genau eine `erloes`-Zeile (155 000, 15 TEU) und eine `kauf`-Zeile; Arten ohne Betrag haben keine Zeile, und jeder Zeilenbetrag ist größer als 0.
- [x] GIVEN die sechs Arten `erloes`, `betrieb`, `zins`, `kauf`, `kredit` und `tilgung`, WHEN gebucht wird, THEN erhöhen `erloes` und `kredit` und senken die übrigen die Kasse bei der Anwendung (Richtung bestimmt die Art, der Betrag ist immer positiv); eine siebte Art wird abgelehnt.
- [x] GIVEN `kasse` −1, 0 und 1, WHEN der Zustand gelesen wird, THEN ist er „Im Dispo“, „Gedeckt“ und „Gedeckt“.
- [x] Die Zeilenklasse hat kein Feld für Tags und kein `tags_gekappt` (Prüfung der Klassenfelder im Test).

---

## Implementation Notes

- Dateien in `src/systeme/wirtschaft/`: `konto.gd`, `periode.gd`, `kaufmarke.gd`, `hauptbuch_zeile.gd`, `summe_seit_beginn.gd`. Alle Zahlen sind `int`; Summen laufen über `GeldRechnung` aus Story 002.
- Das Hauptbuch hält Zeilen je Periodennummer und Art; die Faltung in die Summe seit Spielbeginn baut Story 015, die Feldreihenfolge des Abschnitts Story 019.
- Die Listen der Konten liegen aufsteigend nach `quelle` (Manifest, Zustandsabschnitt).
- Beträge sind immer positiv; das Konto bucht `betrag ≤ 0` nicht, der Fehlerzähler wird an den Aufrufstellen erhöht (Stories 009 und 010).
- `kopieren()` ist tief (`duplicate(true)` bei Array und Dictionary); die Kopie baut Story 019 für den Abschnitt, hier nur `Konto.kopie()`.

---

## Out of Scope

- Story 008: Anlage der Konten im Startzustand
- Story 015: Falten und Löschen alter Perioden
- Story 019: Abschnitt schreiben und lesen

---

## Files

- `src/systeme/wirtschaft/konto.gd`
- `src/systeme/wirtschaft/periode.gd`
- `src/systeme/wirtschaft/kaufmarke.gd`
- `src/systeme/wirtschaft/hauptbuch_zeile.gd`
- `src/systeme/wirtschaft/summe_seit_beginn.gd`
- `tests/unit/wirtschaft/wirtschaft_datenmodell_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_datenmodell_test.gd` — must exist and pass

**Status**: [x] `tests/unit/wirtschaft/wirtschaft_datenmodell_test.gd`, 11 Tests, grün

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-002-saettigende-geldrechnung.md`, `production/epics/simulationskern/story-015-besitzer-quelle-und-eingriffs-id.md`
- Unlocks: `production/epics/wirtschaft/story-007-doubles-fixtures-und-seams.md`, `production/epics/wirtschaft/story-008-modulhuelle-api-und-startzustand.md`, `production/epics/wirtschaft/story-009-erloes-buchen.md`

---

## Completion Notes

**Abgeschlossen**: 2026-12-13 | **Suite**: 616 Tests, 0 Fehler (`tools/ci/run-tests.sh`, Exit 0)

Alle 5 AC belegt durch `wirtschaft_datenmodell_test.gd` (AC-1 `test_konto_quelle_besitzer_1_und_2`, `test_besitzer_0_hat_kein_konto`; AC-2 `test_zwei_erloese_und_ein_kauf_ergeben_zwei_zeilen`; AC-3 `test_richtung_bestimmt_die_art`, `test_siebte_art_wird_abgelehnt`; AC-4 `test_zustand_aus_kasse`; AC-5 `test_zeile_hat_keine_tag_felder`).

Eigene Entscheidungen:
- `Konto.buchen(art, betrag, teu, senke)` schreibt nur Zeile und Periodenzähler; `Konto.kasse_anwenden(art, betrag, senke)` ändert die Kasse (AC-3 „bei der Anwendung“). `schuld` ändert keine der beiden; das ist Aufgabe von Kredit-Story 010.
- `HauptbuchZeile.Art` ist ein Enum (ERLOES..TILGUNG, Werte 0..5); Index der `SummeSeitBeginn.betraege`.
- `Konto.konto_quelle` delegiert an `Kennungen.konto_quelle`; „keine Quelle“ ist `Kennungen.KEINE_QUELLE` (−1).
- `Konto.neu(besitzer, startkasse, beginn_s)` liefert null ohne Konto; Anlage im Startzustand bleibt Story 008.
- `Kaufmarke.klasse` ist `StringName`.
- Zeile trägt `konto_quelle` als Stammobjekt-Verweis; kein Feld mit „tag“ im Namen.
- V10 (Besitz in der Prüfsumme): nur vermerkt, der `kern`-Abschnitt wird hier nicht geschrieben.

Offen: Falten alter Perioden (015), Abschnitt schreiben/lesen (019) unverändert in ihren Stories.
