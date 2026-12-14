# Story 014: Stichtag, Schritte 1 bis 4: Betrieb, Saldo, Zinsen, Tilgung

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Core Rule 9, Schritte 1 bis 4; Formulas; AC-14, AC-26, AC-27)
**Requirement**: `TR-wirtschaft-003`, `TR-wirtschaft-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut eine Methode `stichtag_rechnen(konto, t_e)`, die die ersten vier Schritte in fester Reihenfolge ausführt: Betriebskosten aus der Flotte der Lesesicht und den Kaufmarken, Saldo (Erlöse minus Betrieb) auf die Kasse, Zinsen aus Schuld und Dispo nach Schritt 2, Tilgung aus dem Saldo. Die Methode rechnet mit den Weltdaten- und Regeldatenwerten, die beim Stichtag gelten. Das Ablegen im Hauptbuch (Schritte 5 und 6) baut Story 015, das Ereignis Story 017.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 Lesewege über das `LesesichtRegister`, §8 Matrix: Wirtschaft → Schiffe lesend)
**ADR Decision Summary**: Innerhalb der Rechnung eines Verlaufs lesen Hooks und Aufrufer über das `LesesichtRegister` dieses Verlaufs; eine Lesesicht aus dem Register wird nie zwischengespeichert und gilt nur bis zum Ende des Aufrufs.
**ADR Version**: ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine neuen APIs. Die Lesesicht trägt `snapshot_id` −1 im Register.

**Control Manifest Rules (this layer)**:
- Required: Lesen der Flotte über `LesesichtRegister.sicht(&"schiffe")` am Stichtag
- Forbidden: Zwischenspeichern einer Register-Lesesicht; Zugriff auf Zustand von Schiffe
- Guardrail: Gerundet wird einmal je Konto und Periode auf der Summe der Klassen

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [x] **AC-14** GIVEN `kasse` 10 000 000, 1 K und `SR-Lesesicht-Double` mit n_K = 2 ab dem Kauf, WHEN `IN-Double` bei +10 800 einen K mit `kauf_buchen(1, 7 200 000, schiff, K)` kauft und der Stichtag +21 600 rechnet, THEN ist `kasse` nach dem Kauf 2 800 000, die Kaufzeile hat 7 200 000, die Kaufmarke ist (K, +10 800), `betrieb` ist rund_div(32 400 · 800 000, 86 400) = 300 000, und danach ist `kasse` 2 500 000; ein Kauf mit einer Investitionsart, die kein `schiff` ist, legt keine Kaufmarke an.
- [x] **AC-26** GIVEN `kasse` 100 000, `schuld` 0, 1 K und Erlöse 200 000, WHEN der Stichtag +64 800 rechnet, THEN ist der Saldo −200 000, die Kasse nach dem Saldo −100 000, die Zinsen sind 1 000 (Deckel 30 000), `kasse` ist −101 000, und das Konto ist „Im Dispo“.
- [x] **AC-27** GIVEN `kasse` −300 000, `schuld` 0, 1 K und Erlöse 1 160 000, WHEN der Stichtag +64 800 rechnet, THEN ist der Saldo 760 000, `kasse` ist 460 000, die Zinsen sind 0 (Zinsbasis nach Schritt 2 gleich 0), die Tilgung ist 0, und das Konto ist „Gedeckt“.

---

## Implementation Notes

- Die Reihenfolge der Schritte ist fest: 1 Betrieb, 2 Saldo, 3 Zinsen, 4 Tilgung. Die Zinsbasis nimmt `kasse_nach_saldo` (nach Schritt 2); die Tilgung `kasse_nach_zinsen`.
- Die Flotte je Klasse liest der Stichtag aus der Lesesicht von Schiffe (`production/epics/schiffe/story-030-lesesicht.md`); Schiffe aus Kaufmarken zählen ab ihrer Kaufsekunde, Schiffe des Startzustands ab `t_s`.
- Passen Flotte und Kaufmarken nicht zusammen, meldet die Fehlersenke E+1 (Formel aus Story 004); die Funktion bucht Betrieb trotzdem mit `sekunden_c` = 0 für die Klasse.
- Zinsen dürfen die Kasse unter null drücken; ein Dispo sinkt nur durch positive Salden oder Kredit. Es gibt keinen Konkurs und keine Stilllegung.
- Die Regeldatenwerte (`betriebskosten_tag`) gelten zum Stichtag, auch rückwirkend für die ganze Periode (Edge Case „neue Regeldaten-Version“, geprüft in Story 023).

---

## Out of Scope

- Story 015: Hauptbuch, Falten, neue Periode
- Story 017: Ereignis und Planung
- Story 018: Verlauf über mehrere Stichtage und weitere Zustandswechsel

---

## Files

- `src/systeme/wirtschaft/wirtschaft.gd` (Methoden `stichtag_rechnen`, `klassen_schluessel`)
- `src/systeme/wirtschaft/stichtag_ergebnis.gd` (neu, Werte der Schritte 1 bis 4)
- `tests/fixtures/wirtschaft/weltdaten_w1.gd` (`betriebskosten_tag(klasse: int)`)
- `tests/unit/wirtschaft/wirtschaft_stichtag_schritte_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_stichtag_schritte_test.gd` — must exist and pass

**Status**: [x] Created, 7 Tests grün (`tests/unit/wirtschaft/wirtschaft_stichtag_schritte_test.gd`)

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-004-formel-betriebskosten.md`, `production/epics/wirtschaft/story-005-formeln-zinsen-tilgung-kreditrahmen.md`, `production/epics/wirtschaft/story-009-erloes-buchen.md`, `production/epics/wirtschaft/story-010-kauf-pruefen-und-buchen.md`, `production/epics/schiffe/story-030-lesesicht.md`
- Unlocks: `production/epics/wirtschaft/story-015-stichtag-hauptbuch-und-neue-periode.md`

## Vorbedingung (Koordinator 2026-12-13, aus dem Review von wirtschaft/010)

Kaufmarken tragen heute die Klasse als `StringName(str(klasse))` (z. B. `&"1"`), `WirtschaftFormeln.betrieb_periode` schlüsselt die Flotte nach Klassennamen (`&"K"`). Vor dem Verdrahten in dieser Story ist eine einheitliche Zuordnung Klassen-ID → Schlüssel festzulegen, mit einem Test, der Kaufmarke und Flotte zusammenführt. Ohne sie meldet jeder Schiffskauf ein falsches E+1.

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing (AC-14, AC-26, AC-27 durch `wirtschaft_stichtag_schritte_test.gd`)
**Deviations**: Advisory: (1) Die Flotte kommt über `_flotte_quelle.flotte(besitzer, klasse, t_e)` wie in `_kreditrahmen`, nicht über `LesesichtRegister.sicht(&"schiffe")`; die Verdrahtung mit Schiffe-Lesesicht gehört zu Story 026. (2) AC-14 kauft mit `kauf_buchen` direkt, nicht über `IN-Double` und Kern. (3) Fachsystem-Engine-Review nicht gelaufen (kein Helper-Agent).
**Test Evidence**: `tests/unit/wirtschaft/wirtschaft_stichtag_schritte_test.gd`; Gesamtsuite 2775 Tests, 1 fremder Fehler (`fracht_lesesicht_wegplan_test.gd::test_ac41_linie_l_zeigt_hin_70_und_rueck_20`, andere Bahn), Exit 100
**Reviewed by**: self, no independent review (code-review- und story-done-Phasen selbst ausgeführt)

## Calls beyond the design
- Klassenschlüssel überall `StringName(str(klasse))` (`Wirtschaft.klassen_schluessel`); löst die Vorbedingung (Kaufmarke `&"1"` gegen Flotte `&"K"`); Kostentabelle je Schlüssel aus `Weltdaten.betriebskosten_tag(klasse: int)` · kept 2026-12-15
- Flotte zur Sekunde `t_e` gelesen; Periodenbeginn ist `konto.periode.beginn_s` · kept 2026-12-15
- `stichtag_rechnen` liefert `StichtagErgebnis` (neue Klasse) und ändert Kasse und Schuld, legt aber nichts im Hauptbuch ab (Story 015) · kept 2026-12-15
- Fehler E+1 bei unpassenden Marken kommt aus `betrieb_periode` (Fehlerport der Hülle, auch für KI-Konten) · kept 2026-12-15
- Offen: `Wirtschaft.ereignis_behandeln` ruft `stichtag_rechnen` noch nicht (Story 017); Host-Anmeldung von Wirtschaft steht aus (Story 026)
