# Story 010: `kauf_pruefen` und `kauf_buchen`

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Core Rule 7; Edge Cases „Kauf“; AC-13, AC-15, AC-16)
**Requirement**: `TR-wirtschaft-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut die zwei synchronen Aufrufe, die Investitionen und Netzstile in seinen Kommandos nutzt. `kauf_pruefen(besitzer, betrag)` ist eine reine Prüfung mit der Reihenfolge `betrag_ungueltig`, `kein_konto`, `kasse_reicht_nicht`, `ok`. `kauf_buchen(besitzer, betrag, art, klasse)` zieht den Betrag sofort von der Kasse ab, bucht eine Kaufzeile in die laufende Periode und legt bei `schiff` eine Kaufmarke (Klasse, Kaufsekunde) an. Käufe sind keine Wirtschafts-Kommandos; den gezahlten Kaufpreis liefert das Kommando des auslösenden Systems, nicht das Hauptbuch.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4 Teilprüfungen, §8 Matrix: Investitionen → Wirtschaft)
**ADR Decision Summary**: Teilprüfungen anderer Systeme laufen als synchrone Fachaufrufe, sind wirkungsfrei und ändern weder Zähler noch Fehlerzähler; `kauf_buchen` ist die Wirkung ohne Tags.
**ADR Version**: ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Besonderheiten; die Prüfsumme vor und nach `kauf_pruefen` ist im Testbau gleich.

**Control Manifest Rules (this layer)**:
- Required: `kommando_pruefen` und seine Teilprüfungen sind wirkungsfrei
- Forbidden: Tags in Signaturen; eigene Kommandoart für Käufe
- Guardrail: Fehlerzähler E nur über `Kern.fehler_melden`

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [x] **AC-13** GIVEN (besitzer, kasse, betrag) = (1, 10 000 000, 7 200 000), (1, 7 200 000, 7 200 000), (1, 7 199 999, 7 200 000), (1, −1, 1), (1, 10 000 000, 0), (3, –, 0), (3, –, 100), (0, –, 100), WHEN `IN-Double` `kauf_pruefen` ruft, THEN lauten die Antworten `ok`, `ok`, `kasse_reicht_nicht`, `kasse_reicht_nicht` (Dispo), `betrag_ungueltig`, `betrag_ungueltig` (vor `kein_konto`), `kein_konto`, `kein_konto`; P und E bleiben gleich.
- [x] **AC-15** GIVEN `kasse` 1 000 000, WHEN der Seam `kauf_buchen(1, 7 200 000, schiff, K)` ohne Prüfung ruft, THEN wird die Kaufzeile gebucht, `kasse` ist −6 200 000, E steigt um 1, und das Konto wechselt von „Gedeckt“ nach „Im Dispo“.
- [x] **AC-16** GIVEN `kasse` 10 000 000, WHEN `kauf_buchen` mit Betrag 0, Betrag −5, Besitzer 3 und `schiff` mit Klasse 99 gerufen wird, THEN wird jeweils nichts gebucht (Kasse, Periode und Kaufmarken bleiben gleich), und E steigt je Fall um 1.

---

## Implementation Notes

- Die Kaufmarke legt `kauf_buchen` nur bei `art` = `schiff` an: (Klasse, Kaufsekunde = aktuelle Weltzeit). Der Kauf einer anderen Investitionsart legt keine an. Die Prüfung der Kaufmarke gegen Betriebskosten gehört zu Story 014 (AC-14).
- Arten: `schiff` oder eine Investitionsart (`linie`, `kai`, `region`); die Menge der Arten legt Investitionen und Netzstile fest, Wirtschaft kennt nur `schiff` als Sonderfall.
- Bündelt ein Kommando mehrere Käufe, ruft das auslösende System `kauf_pruefen` einmal mit der Summe und `kauf_buchen` je Kauf; Wirtschaft kennt keine Teilkäufe.
- Mit zu kleiner Kasse (Programmfehler im Aufrufer) bucht `kauf_buchen` trotzdem, hebt E um 1 und lässt das Konto im Dispo (Zustandstabelle).
- Ein Kauf in einem Fork rechnet mit der Kasse des Forks; der Hauptverlauf bleibt unberührt (Story 022).

---

## Out of Scope

- Story 014: Betriebskosten aus Kaufmarken (AC-14)
- Story 027: Kauf und `schiff_anlegen` im selben Kommando (AC-45)
- Epic `investitionen`: der aufrufende Teil

---

## Files

- `src/systeme/wirtschaft/wirtschaft.gd` (Methoden `kauf_pruefen`, `kauf_buchen`)
- `tests/unit/wirtschaft/wirtschaft_kauf_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_kauf_test.gd` — must exist and pass

**Status**: [x] `tests/unit/wirtschaft/wirtschaft_kauf_test.gd`, 5 Tests grün

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-007-doubles-fixtures-und-seams.md`, `production/epics/wirtschaft/story-008-modulhuelle-api-und-startzustand.md`
- Unlocks: `production/epics/wirtschaft/story-011-kredit-aufnehmen.md`, `production/epics/wirtschaft/story-014-stichtag-betrieb-saldo-zinsen-tilgung.md`, `production/epics/wirtschaft/story-027-integration-schiffe-kauf-und-betrieb.md`

---

## Completion Notes

- AC-13: `test_kauf_pruefen_antwortet_nach_tabelle_und_aendert_nichts`, `test_api_kauf_pruefen_liefert_bool`. AC-15: `test_kauf_buchen_ohne_pruefung_mit_zu_kleiner_kasse_geht_in_den_dispo`. AC-16: `test_kauf_buchen_ungueltig_bucht_nichts_und_zaehlt_e`. Kaufmarke: `test_schiffskauf_legt_marke_an_andere_art_nicht`.
- Entscheidungen: `Wirtschaft.kauf_pruefen` liefert den Grund als `StringName`, die `WirtschaftApi` (bool) vergleicht mit `ok`. `KAUF_ART_SCHIFF = 0`, andere Arten legen Investitionen fest. Weltsekunde der Kaufmarke aus `LesesichtRegister.laufzeit_s()`, gemerkt in `startzustand_anlegen` (auch in `kopieren`); die Anbindung an die echte Kern-Zeit steht aus (Story kern-Verdrahtung). Klasse der Marke als `StringName(str(klasse))`: Abgleich mit der Flotten-Schlüsselung (`&"K"`) in Story 014/027 offen. Fehlerarten `wirtschaft_kauf_ungueltig`, `wirtschaft_kauf_ungedeckt`.
- Nicht belegt: Fork-Kasse (Story 022); IN-Double-Lauf durch den echten Kern (Story 027).
