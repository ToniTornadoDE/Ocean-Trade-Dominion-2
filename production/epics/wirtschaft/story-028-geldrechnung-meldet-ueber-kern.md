# Story 028: Geldrechnung meldet Sättigung über `Kern.fehler_melden`

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Formulas, Absatz „Geld“: Summen sättigen bei ±(2^63−1) und erhöhen den Fehlerzähler; Edge Cases „If eine Summe 2^63−1 erreicht“)
**Requirement**: kein eigener TR-Eintrag; ADR-0005 §8
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`GeldRechnung.geld_addieren` (Story 002) ruft bei Sättigung `senke.erhoehen()` direkt auf einem `Fehlerzaehler`; das war laut Completion Notes von Story 002 ein vorläufiger Weg, bis `Kern.fehler_melden` besteht. Seit Commit ef27fbd4 gibt es den `FehlerPort` (simulationskern/046, headless umgesetzt). Der Architektur-Scan von 046 nimmt `wirtschaft/geld_rechnung.gd` heute über `BEKANNT` aus. Diese Story stellt die Senke um. Sie ist die Wirtschaft-Hälfte der Lücke L3 aus `production/sprints/sprint-009.md`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 letzter Absatz, §13)
**ADR Decision Summary**: Fehler erhöhen E nur über `Kern.fehler_melden(art, schluessel)`; kein Fachsystem ruft `Fehlerzaehler.erhoehen()` selbst.
**ADR Version**: 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: E sättigt bei 2^63−1; keine JS-Zahl im Web-Build.

**Control Manifest Rules (this layer)**:
- Required: Fehler über `Kern.fehler_melden`
- Forbidden: `Fehlerzaehler.erhoehen()` in einem Fachsystem

---

## Acceptance Criteria

*Aus ADR-0005 §8, simulationskern/046 AC-7 und den ACs von Story 002:*

- [x] **AC-1** GIVEN der Quelltext unter `src/systeme/wirtschaft/`, WHEN gesucht wird, THEN ruft keine Datei `.erhoehen(`; `GeldRechnung`, `Konto` und `SummeSeitBeginn` nehmen als Senke den `FehlerPort` des Verlaufs statt eines `Fehlerzaehler`.
- [x] **AC-2** GIVEN ein `FehlerPort` mit E = 0, WHEN `geld_addieren(MAX − 100, 1000, port)` gerechnet wird, THEN ist das Ergebnis MAX, E = 1, und der erste Fehler trägt eine Art für Geld-Sättigung; ebenso für die Untergrenze −MAX.
- [x] **AC-3** GIVEN `geld_addieren(MAX − 100, 100, port)` beziehungsweise eine gewöhnliche Summe, WHEN gerechnet wird, THEN bleibt E = 0 (Grenzwert gültig, keine Meldung).
- [x] **AC-4** GIVEN die sieben Tests aus `tests/unit/wirtschaft/wirtschaft_geld_rechnung_test.gd` und die Datenmodell-Tests aus Story 006, WHEN sie auf den Port umgestellt sind, THEN liefern sie dieselben Ergebnisse und denselben E-Wert wie vorher.
- [x] **AC-5** GIVEN die Liste `BEKANNT` in `tests/unit/simulationskern/simulationskern_fehler_melden_test.gd`, WHEN der Eintrag `wirtschaft/geld_rechnung.gd` gestrichen ist, THEN besteht der Architektur-Scan.

---

## Implementation Notes

- Die Senke war in Story 002 bewusst so gewählt, dass bei der Umstellung nur die Signatur wechselt (Completion Notes Story 002). Betroffen sind die Aufrufer in `src/systeme/wirtschaft/konto.gd` und `summe_seit_beginn.gd`.
- Der Name der `art` für Geld-Sättigung (Vorschlag `&"geld_saettigung"`) ist nirgends festgelegt; die Umsetzung trägt den gewählten Namen und den Schlüssel (zum Beispiel Besitzer) in die Completion Notes ein.
- `Festkomma` in `src/kern/` behält den `Fehlerzaehler`-Parameter; der Scan prüft nur `src/systeme/`.
- Formale Abhängigkeit nur auf Complete-Stories; simulationskern/046 kann erst nach dieser Story Complete werden.

---

## Out of Scope

- `wirtschaft/story-008`: Modulhülle `Wirtschaft` (reicht später den eigenen Port durch)
- `fracht/story-030`: Fracht-Hälfte von L3
- Weitere Meldestellen der Wirtschaft (Kauf, Ablieferung) in ihren Stories

---

## Files

- `src/systeme/wirtschaft/geld_rechnung.gd`, `konto.gd`, `summe_seit_beginn.gd`
- `tests/unit/wirtschaft/wirtschaft_geld_rechnung_test.gd`, `tests/unit/wirtschaft/wirtschaft_datenmodell_test.gd` (umgestellt)
- `tests/unit/simulationskern/simulationskern_fehler_melden_test.gd` (nur `BEKANNT`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_geld_rechnung_test.gd` — must exist and pass (umgestellt)

**Status**: [x] Vorhanden und grün

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-002-saettigende-geldrechnung.md`, `production/epics/wirtschaft/story-006-datenmodell-konto-und-hauptbuch.md`, `production/epics/simulationskern/story-021-architektur-scan.md`
- Unlocks: `production/epics/simulationskern/story-046-kern-fehler-melden.md` (AC-7, zusammen mit `production/epics/fracht/story-030-fehler-ueber-kern-melden.md`)

---

## Completion Notes

**Completed**: 2026-12-13 | Suite 1281/1281, Exit 0

- `GeldRechnung`, `Konto.buchen/kasse_anwenden`, `SummeSeitBeginn.addieren` nehmen `senke: FehlerPort`. `GeldRechnung` ist statisch, daher Port als Parameter statt `fehler_port_setzen`; `Wirtschaft` (story-008) reicht den Port durch.
- Art: `GeldRechnung.ART_SAETTIGUNG = &"geld_saettigung"`, Schlüssel 0 (kein Besitzer an der Rechenstelle bekannt; Besitzer-Schlüssel erst, wenn Aufrufer ihn liefern).
- AC-1: kein `.erhoehen(` unter `src/systeme/wirtschaft/` (grep). AC-2/AC-3: `wirtschaft_geld_rechnung_test.gd` (Art geprüft, `test_grenzwert_meldet_nicht`). AC-4: beide Testdateien auf `FehlerPort` umgestellt, gleiche Werte. AC-5: `BEKANNT` leer, Architektur-Scan grün.
- Bewusst unverändert: `WirtschaftFormeln` (`Fehlerzaehler`-Parameter, Festkomma-Muster, ruft `erhoehen` nicht selbst).
- simulationskern/046 AC-7: erfüllt (BEKANNT leer, Scan grün); 046 schließt der Koordinator.
