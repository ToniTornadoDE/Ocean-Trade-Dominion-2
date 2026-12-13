# Story 007: Doubles, Fixtures und Test-Seams für Wirtschaft

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Acceptance Criteria, „Testvoraussetzungen“)
**Requirement**: `TR-wirtschaft-005`, `TR-wirtschaft-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut das Testgerüst, auf dem die Stories 009 bis 027 aufsetzen: die Regeldaten `WA0` und `WA-R` als Fixture, die Weltdaten-Fixture `W1` (Häfen 1 bis 6, Distanzen), den `SR-Lesesicht-Double` (Flotte je Besitzer und Klasse einstellbar), den `FA-Double` (plant Ereignisse in Phase 30, die `fracht_abgeliefert` rufen), den `IN-Double` (Testkommando, das `kauf_pruefen` in der Prüfung und `kauf_buchen` in der Wirkung ruft und die Antworten protokolliert) und die Test-Seams (`kasse`, `schuld`, Summe seit Spielbeginn und Kaufmarken direkt setzen, `kauf_buchen` ohne Prüfung rufen, Journal-Bestätigung verzögern oder scheitern lassen, E und P lesen).

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Fixtures, Doubles, `testbau`); ADR-0005: Fachsystem-Modulvertrag (§8 nur `*Api`-Objekte)
**ADR Decision Summary**: Fixtures und Doubles liegen unter `tests/fixtures/<system>/` und `tests/support/`, werden nie von `src/` geladen, und Seams gibt es nur im Testbau.
**ADR Version**: ADR-0008 2026-12-07 · ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Seams hängen am Feature-Tag `testbau`; `testbau` und `messbau` sind nie zugleich gesetzt (Start scheitert sonst).

**Control Manifest Rules (this layer)**:
- Required: Doubles ersetzen nur `*Api`-Objekte; Test-Seams nur im Testbau
- Forbidden: Seams im Produktionsbau; Fixtures, die `src/` lädt
- Guardrail: Fixtures sind Konstanten oder Fabrikfunktionen, keine geteilten veränderlichen Zustände

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`, „Testvoraussetzungen“, auf diese Story zugeschnitten:*

- [x] GIVEN die Fixture `WA0`, WHEN sie geladen wird, THEN besteht die Prüfung aus Story 001; GIVEN `WA-R`, THEN gleicht sie `WA0` bis auf `betriebskosten_tag` 43 200 für K und H.
- [x] GIVEN `W1`, WHEN der Double `distanz` liefert, THEN folgen `erloes_je_teu` 1–2 = 7 000, 1–3 = 17 000 und 2–3 = 12 000; die Kennung 99 ist ein unbekannter Hafen und eine unbekannte Klasse.
- [x] GIVEN `SR-Lesesicht-Double` mit n_K = 2 ab einer Sekunde, WHEN die Flotte gelesen wird, THEN liefert er vor dieser Sekunde 1 und danach 2; `FA-Double` ruft mit (1, 1, 2, 20) zu jeder vollen Stunde `fracht_abgeliefert(1, 1, 2, 20)` und protokolliert Sekunde und Argumente.
- [x] GIVEN `IN-Double` und die Seams, WHEN `kauf_buchen` ohne Prüfung gerufen wird und `kasse`, `schuld`, die Summe seit Spielbeginn und die Kaufmarken gesetzt werden, THEN wirken sie, und E und P sind lesbar; im Produktionsbau (`testbau` aus) fehlen die Seams.

---

## Implementation Notes

- Dateien: `tests/fixtures/wirtschaft/regeldaten_wa0.gd` und `regeldaten_wa_r.gd` (Fabrikfunktionen), `tests/support/wirtschaft/sr_lesesicht_double.gd`, `fa_double.gd`, `in_double.gd`, `wirtschaft_seams.gd`.
- Besitzer: 1 Spieler, 2 KI-Reederei, 3 Besitzer ohne Konto, 0 Welt. Zeitanker `T_W` = 1 794 096 000 (00:00 Weltzeit); „+x“ bedeutet `T_W` + x.
- Der `FA-Double` plant seine Ereignisse über den Fake-Terminkalender des Epics `simulationskern` (Stories 009 und 011); die echte Fracht ersetzt ihn erst in Story 026.
- Der `IN-Double` ist ein echtes Testkommando des Kerns (Testsysteme, Story 011 des Epics `simulationskern`), keine zweite Wirtschafts-Kommandoart.
- Das Gerüst enthält keine Fachlogik von Wirtschaft.

---

## Out of Scope

- Story 026 und 027: echte Systeme statt Doubles
- Fixture `SZ` des Kerns (Epic `simulationskern`, Story 012)

---

## Files

- `tests/fixtures/wirtschaft/regeldaten_wa0.gd`
- `tests/fixtures/wirtschaft/regeldaten_wa_r.gd`
- `tests/fixtures/wirtschaft/weltdaten_w1.gd`
- `tests/support/wirtschaft/sr_lesesicht_double.gd`
- `tests/support/wirtschaft/fa_double.gd`
- `tests/support/wirtschaft/in_double.gd`
- `tests/support/wirtschaft/wirtschaft_seams.gd`
- `tests/unit/wirtschaft/wirtschaft_testgeruest_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_testgeruest_test.gd` — must exist and pass

**Status**: [x] `tests/unit/wirtschaft/wirtschaft_testgeruest_test.gd` besteht (10 Tests, volle Suite Exit 0, 1227 Testfälle)

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-001-regeldaten-wirtschaft-pruefen.md`, `production/epics/wirtschaft/story-006-datenmodell-konto-und-hauptbuch.md`, `production/epics/simulationskern/story-009-fakes-uhr-scheibe-sichtbarkeit.md`, `production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md`
- Unlocks: `production/epics/wirtschaft/story-008-modulhuelle-api-und-startzustand.md`, Stories 009 bis 027 dieses Epics

---

## Completion Notes

- AC-1: `test_wa0_besteht_die_pruefung_aus_story_001`, `test_wa_r_gleicht_wa0_bis_auf_betriebskosten`. AC-2: `test_w1_distanzen_ergeben_erloes_je_teu`, `test_w1_kennung_99_ist_unbekannt`. AC-3: `test_sr_double_liefert_vor_der_sekunde_1_danach_2`, `test_fa_double_plant_stuendlich_und_protokolliert`. AC-4: `test_in_double_*`, `test_seams_*`, `test_seam_journal_modus_und_e_p_lesbar`.
- Entscheidungen: Klassen K = 1 und H = 2 (Kaufmarken führen `&"K"`/`&"H"`); Distanzen 1-2 = 100, 1-3 = 300, 2-3 = 200 sm aus `erloes_je_teu` rückgerechnet (Fixture `schiffe-und-reisen` fehlt); Seams als Instanz `WirtschaftSeams.new(testbau)` mit Standard `OS.has_feature("testbau")`, im Produktionsbau lehnen sie ab; Journal verzögern/scheitern läuft über die Modi des `FakeSpeicher`.
- Offen: `kauf_pruefen`/`kauf_buchen`/`fracht_abgeliefert` gibt es erst mit Story 008; `InDouble.pruefer`/`buchen`, `FaDouble.empfaenger` und `kauf_buchen_ohne_pruefung` nehmen bis dahin Callables und sind dann an die `*Api`-Objekte zu binden. Der FA-Double läuft hier ohne echten Kern (Terminkalender-Einreihung und Phase 30 aus den Regeldaten nicht in Story 007 geprüft). P liest `pruefsumme_lesen` nur über den Kern ohne Wirtschaftsabschnitt.


Unabhängiger Review 2026-12-13: APPROVED MIT ANMERKUNGEN. E/P-Test geschärft, Doc-Kommentare der Doubles ergänzt. Offen (ADVISORY): FaDouble.stuendlich prüft nicht, dass anfang_s auf einer vollen Stunde liegt; WeltdatenW1-Schlüssel herkunft*100+ziel kollidiert bei Kennungen ab 100. story-done: COMPLETE.
