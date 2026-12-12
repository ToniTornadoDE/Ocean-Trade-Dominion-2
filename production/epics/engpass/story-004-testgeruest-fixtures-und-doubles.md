# Story 004: Testgerüst: Fixture `EG-Netz`, `SR-Double`, `FN-Double` und Wirtschaft-Double

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Config/Data
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Acceptance Criteria, Testvoraussetzungen)
**Requirement**: `TR-engpass-002`, `TR-engpass-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Logic-ACs des Epics brauchen gemeinsame Testdaten und Doubles. Die Story liefert die Fixture `EG-Netz` und die Regeldaten `E0` als Dateien, `SR-Double` (ersetzt Schiffe und Reisen), `FN-Double` (ersetzt Fracht und Nachfrage als Lesesicht der wartenden Ladung) und ein Wirtschaft-Double für `erloes_je_teu`. Das `WA-Double` aus Fracht protokolliert nur `fracht_abgeliefert` und deckt `erloes_je_teu` nicht ab; darum braucht dieses Epic ein eigenes.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur
**ADR Decision Summary**: Tests laufen headless mit gdUnit4; Fakes ersetzen Ports und Nachbarsysteme als konkrete Unterklassen, Fixtures liegen als Dateien im Testbaum.
**ADR Version**: 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen. Doubles sind konkrete Unterklassen der abstrakten APIs, kein `mock()` auf der abstrakten Klasse.

**Control Manifest Rules (this layer)**:
- Required: Testfixtures als Dateien oder Fabrikfunktionen, keine Inline-Magiezahlen (Ausnahme: Grenzwerttests)
- Forbidden: Fachsysteme nennen konkrete Klassen anderer Systeme; Doubles liegen nur im Testbaum
- Guardrail: Doubles sind deterministisch, ohne Zufall und Zeit

---

## Acceptance Criteria

*Aus den Testvoraussetzungen der GDD:*

- [ ] GIVEN `EG-Netz` und `E0`, WHEN sie geladen werden, THEN bestehen sie die Prüfung aus Story 001, und die Fixture hält Häfen 1 bis 6, Distanzen `W1`, Kennung 99 unbekannt, Klassen K (`kapazitaet` 120) und H (300), Besitzer 1 mit X = [1, 2], Y = [2, 3], Z = [3, 4] (`takt_s` 21600), Besitzer 2 mit N = [5, 6] und `start_kais` 1, an Hafen 5 2.
- [ ] GIVEN `SR-Double`, WHEN ein Test eine Folge von `kai_anfragen`, `kai_freigeben` und `kai_verlassen` vorgibt, THEN ruft es sie in dieser Folge und liefert je Schiff `quelle`, Besitzer, Linie, `takt_h` und Lösch-Menge; es protokolliert jedes `kai_zugewiesen` mit Sekunde.
- [ ] GIVEN `FN-Double`, WHEN eine wartende Ladung je (Besitzer, Hafen) eingestellt wird (Standard 0), THEN liefert es sie als Lesesicht und protokolliert jede Antwort auf `lade_regeln`.
- [ ] GIVEN das Wirtschaft-Double mit `erloes_grund` 2000 und `erloes_je_sm` 50, WHEN `erloes_je_teu(herkunft, ziel)` gerufen wird, THEN liefert es `erloes_grund + erloes_je_sm · sm` aus den Distanzen von `W1`.

---

## Implementation Notes

- `SR-Double` ist eine konkrete Unterklasse von `SchiffeApi` (Epic `schiffe`) und ruft `EngpassApi` (Story 003). Fixtures und Regeldaten `S1` der Schiffe stammen aus `tests/fixtures/schiffe-und-reisen/`; dieses Epic verweist auf sie und kopiert sie nicht.
- `FN-Double` ersetzt die Fracht-Lesesicht (wartende Ladung von b je Hafen). Wie Engpass diese Lesesicht erreicht, ist ein offener Punkt (Lesewege ADR-0005 §7, `LesesichtRegister`); das Double hängt an derselben Klasse wie die echte Lesesicht.
- Die Fixtures liegen unter `tests/fixtures/engpass_und_grundsaetze/`, Tests unter `tests/unit/engpass/` und `tests/integration/engpass/`. Die GDD nennt die Test-Ordner `engpass_und_grundsaetze/`; der Epic-DoD und die anderen Epics nutzen die kurze Form (siehe Bericht).
- Die Prüfsumme `P` und der Fehlerzähler `E` stehen den Tests über den Kern des Testgerüsts bereit (`production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md`).

---

## Out of Scope

- Story 003: die API selbst
- Fracht Story 019: eigenes `EngpassApi`-Double von Fracht
- `production/epics/schiffe/story-006-doubles-und-fixtures-fuer-integration.md`: `EG-Double` (Engpass-Double für Schiffe) und `FN-Double` von Schiffe; dort entstehen auch die Fixtures `W1` und `S1`. Beide Doubles müssen dieselben Signaturen wie die echte `EngpassApi` aus Story 003 haben (`kai_anfragen(schiff, hafen)` mit Antwort `am_kai` oder `warten`, `kai_freigeben`, `kai_verlassen`, Rückruf `kai_zugewiesen(schiff)`)

---

## Files

- `tests/fixtures/engpass_und_grundsaetze/eg_netz.json`
- `tests/fixtures/engpass_und_grundsaetze/sr_double.gd`
- `tests/fixtures/engpass_und_grundsaetze/fn_double.gd`
- `tests/fixtures/engpass_und_grundsaetze/wa_erloes_double.gd`
- `tests/unit/engpass/engpass_testgeruest_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**:
- Config/Data: smoke check pass (`production/qa/smoke-*.md`)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-001-regeldaten-pruefen.md`, `production/epics/engpass/story-003-modulhuelle-api-und-anmeldung.md`, `production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md`; `production/epics/schiffe/story-007-modulhuelle-api-und-anmeldung.md` und `production/epics/schiffe/story-006-doubles-und-fixtures-fuer-integration.md` (`SchiffeApi`, Fixtures `W1`, `S1`), `production/epics/fracht/story-002-modulgeruest-und-api.md` (Fracht-Lesesicht)
- Unlocks: alle Logic- und Integrationsstories dieses Epics ab Story 008
