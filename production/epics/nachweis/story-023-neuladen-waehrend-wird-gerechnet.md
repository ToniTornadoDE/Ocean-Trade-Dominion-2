# Story 023: Neuladen während „Wird gerechnet“ und Versuche erschöpft

> **Epic**: Nachweis
> **Status**: In Review
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-23 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/nachweis.md` (States and Transitions, „Wird gerechnet übersteht Neuladen“; Edge Case „Tab während eines Kontrollverlaufs geschlossen“; AC-53)
**Requirement**: `TR-nachweis-008` (Neustart ab Zwischenstand, höchstens `kontroll_versuche_max` Mal; Zwischenstände und Versuchszähler persistiert)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Schließt der Spieler den Tab während eines Kontrollverlaufs, soll der Verlauf beim nächsten Laden neu ab seinem Zwischenstand starten, höchstens dreimal; danach „Versuche erschöpft“. Bis zu ADR-0015 entstand ein Zwischenstand nach dem Laden nur über den Journal-Weg neu (simulationskern/067 AC-2). Nach ADR-0015 Lücke 4 (Option 4a, vom Nutzer am 2026-12-20 bestätigt) persistiert der Kern Zwischenstände, Aufträge und bestätigt gezählte Versuche (simulationskern/071, 072; Speicher-Seite spielstand/049) und ruft nach dem Laden für jeden offenen Auftrag mit `versuche` > 0 erneut `kontrolle_gestartet` (Regel 8). Die Kern-Seite der Versuche prüft Kern AC-37 (simulationskern/036).

**ADR Governing Implementation**: ADR-0015: Schnittstellen des Nachweises (Lücke 4 = 4a, Regeln 4, 7 und 8; Lücke 2); ADR-0006: Prognose- und Nachweis-Pipeline (§3 „Zwischenstand“, „Unterbrechungen“); ADR-0002: Spielstand und Speicher-Port (§7, §9; Kontrollverwaltung beim Laden in der Fassung vom 2026-12-20)
**ADR Decision Summary**: Zwischenstände liegen in den Verwaltungsdaten; nach Neuladen oder Absturz startet der Verlauf ab dem Zwischenstand mit Versuch + 1, nach `kontroll_versuche_max` gilt „Versuche erschöpft“. Zurückstellen wegen Drosselung zählt keinen Versuch. „Zwischenstand fehlt“ gilt nach dem Laden nur noch bei fehlendem, beschädigtem oder abweichendem Datensatz, bei `log_beginn` > `eingriff_log_index`, bei Plätzen der Version 2, für verdrängte Zwischenstände und nach einem Import.
**ADR Version**: 2026-12-20 (ADR-0015); 2026-12-11 (ADR-0006); 2026-12-20 (ADR-0002, Nachtrag nach ADR-0015)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless mit Fake-Speicher; Größe der Zwischenstände (bis 2 × 442 KB, mit vollen Fachsystemen bis 4-mal so viel) ist ein Speicherthema für das Web.

**Control Manifest Rules (Feature)**:
- Required: Kontrollaufträge stehen in den Verwaltungsdaten und gehören nicht zur Prüfsumme.
- Guardrail: Zwischenstände höchstens `zwischenstand_max` 2 × rund 442 KB (ADR-0006 §3).

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-53), auf die Nachweis-Seite zugeschnitten:*

- [x] **AC-1 Zustand übersteht Neuladen (GDD AC-53, erster Teil).** GIVEN ein Fenster im Zustand „Wird gerechnet“, WHEN der Tab geschlossen und die App neu geladen wird, THEN steht der Eintrag weiter auf „Wird gerechnet“, und der Verlauf startet neu ab seinem Zwischenstand.
- [x] **AC-2 Versuche erschöpft (GDD AC-53, zweiter Teil).** GIVEN der Verlauf bricht in jedem von 3 Versuchen ab, THEN lautet der Eintrag „nicht ermittelt“ mit Grund „Versuche erschöpft“, und das Fenster wird nach Regel 7 freigegeben.
- [x] **AC-3 „Zwischenstand fehlt“ nur in den Fällen aus ADR-0015 Regel 4 und 7.** Ein Eintrag lautet nach dem Laden „nicht ermittelt“ mit Grund „Zwischenstand fehlt“ nur, wenn der Datensatz fehlt, beschädigt ist oder sein Abdruck abweicht, wenn `log_beginn` größer ist als `eingriff_log_index`, wenn der Platz die Version 2 hat, wenn der Zwischenstand verdrängt war oder wenn der Stand aus einem Import kommt. Ein Neuladen mit gültigem Datensatz lässt den Eintrag auf „Wird gerechnet“, und das Ergebnis ist dasselbe wie ohne Neuladen.

---

## Implementation Notes

- Die Nachweis-Seite braucht außer dem Grund aus Story 009 den Zustand „Wird gerechnet“ und das Feld „gestartet“ in den Fensterdaten (Story 022) und die idempotente Behandlung von `kontrolle_gestartet` (Story 018). Weil die Fensterdaten erst mit dem nächsten Platz auf die Platte kommen, stellt der erneute Aufruf von `kontrolle_gestartet` nach dem Laden (simulationskern/071 AC-8) den Zustand auch dann her, wenn der Tab vor dem nächsten Platz geschlossen wurde; AC-1 prüft beide Fälle.

---

## Out of Scope

- Kern AC-37: Versuchszähler im Kern.

---

## Files

- `tests/integration/nachweis/nachweis_neuladen_test.gd` (neu)
- `src/systeme/nachweis/nachweis.gd` (`fensterende_erreicht`)
- `tests/unit/nachweis/nachweis_zustand_test.gd` (ein Fall mehr)
- Kern-Seite in simulationskern/071 und 072, Speicher-Seite in spielstand/049 (dort gebaut, hier nur genutzt)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_neuladen_test.gd` — must exist and pass

**Status**: [x] Erstellt, grün: 11 Fälle Integration, 1 Fall Unit

| AC | Test in `nachweis_neuladen_test.gd` |
|---|---|
| AC-1 | `test_ac1_tab_vor_dem_naechsten_platz_geschlossen` (letzter Platz mit und ohne Fensterende), `test_ac1_gestartet_steht_schon_im_platz` |
| AC-2 | `test_ac2_drei_abgebrochene_versuche_ergeben_versuche_erschoepft` |
| AC-3 | `test_ac3_zwischenstand_fehlt_bei_unbrauchbarem_datensatz` (fehlt, beschädigt, Abdruck, `log_beginn`, Platz Version 2), `test_ac3_import_auf_anderem_geraet_ergibt_zwischenstand_fehlt`, `test_ac3_import_auf_demselben_geraet_behaelt_das_ergebnis`; gleiches Ergebnis wie ohne Neuladen in AC-1; Verdrängung in `nachweis_besuch_verdraengung_test.gd` |

Die Tests laufen mit echtem Host, Kern und Platzformat; ersetzt sind Speicher und Uhren. Ein Abbruch heißt: Die Versuchsmarke ist bestätigt, der Host endet vor dem Ergebnis.

Regression am 2026-12-23 auf 779c51e3 plus Nachweis-Story 023: `nachweis`, `prognose`, `host`, `simulationskern`, `spielstand` (unit und integration), 2967 Fälle, 0 nicht bestanden. Keine volle Suite.

## Completion Notes

- Gefundener Fehler: Lag der letzte Platz vor dem Fensterende, meldete der Kern den begonnenen Versuch vor dem wiedergegebenen Fensterende. Der Eintrag stand danach auf „Wartet“. `fensterende_erreicht` rückt ein Fenster mit `gestartet` jetzt bis „Wird gerechnet“ vor. Ohne die Änderung sind der Fall AC-1 „ohne Fensterende“ und der Unit-Fall rot.

## Offen

- Entsteht zwischen Eingriff und Absturz kein Platz, kennt der geladene Platz den Auftrag nicht, und der Kern verwirft die Versuchsmarke (`KontrollVerwaltung.verwaltung_laden`). Der Eintrag steht nach dem Laden auf „Wartet“, und die Zählung beginnt jedes Mal bei 0; „Versuche erschöpft“ tritt nie ein. Am 2026-12-23 mit einem Probelauf über vier Neustarts bestätigt. Die Behebung liegt in `src/kern/` und ist nicht Teil dieser Story.
- ADR-0015 Regel 7 sagt, nach einem Import enden offene Aufträge mit `zwischenstand_fehlt`. Auf demselben Gerät liegt der Datensatz aber noch und passt zum Abdruck; dann entsteht das richtige Ergebnis. Der Text der ADR ist unverändert.
- Im Browser und auf dem iPhone nicht geprüft.

---

## Dependencies

- Depends on: `production/epics/nachweis/story-022-fensterdaten-im-spielstand.md`, `production/epics/nachweis/story-018-zustandsautomat-und-fenster-halten.md`, `production/epics/simulationskern/story-071-verwaltung-im-platz-und-zwischenstand-datensaetze.md`, `production/epics/simulationskern/story-072-versuch-bestaetigt-zaehlen.md`
- Unlocks: None
