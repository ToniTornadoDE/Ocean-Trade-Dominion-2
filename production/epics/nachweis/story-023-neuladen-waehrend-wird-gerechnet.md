# Story 023: Neuladen während „Wird gerechnet“ und Versuche erschöpft

> **Epic**: Nachweis
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean; am selben Tag nach ADR-0015 angepasst)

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

- [ ] **AC-1 Zustand übersteht Neuladen (GDD AC-53, erster Teil).** GIVEN ein Fenster im Zustand „Wird gerechnet“, WHEN der Tab geschlossen und die App neu geladen wird, THEN steht der Eintrag weiter auf „Wird gerechnet“, und der Verlauf startet neu ab seinem Zwischenstand.
- [ ] **AC-2 Versuche erschöpft (GDD AC-53, zweiter Teil).** GIVEN der Verlauf bricht in jedem von 3 Versuchen ab, THEN lautet der Eintrag „nicht ermittelt“ mit Grund „Versuche erschöpft“, und das Fenster wird nach Regel 7 freigegeben.
- [ ] **AC-3 „Zwischenstand fehlt“ nur in den Fällen aus ADR-0015 Regel 4 und 7.** Ein Eintrag lautet nach dem Laden „nicht ermittelt“ mit Grund „Zwischenstand fehlt“ nur, wenn der Datensatz fehlt, beschädigt ist oder sein Abdruck abweicht, wenn `log_beginn` größer ist als `eingriff_log_index`, wenn der Platz die Version 2 hat, wenn der Zwischenstand verdrängt war oder wenn der Stand aus einem Import kommt. Ein Neuladen mit gültigem Datensatz lässt den Eintrag auf „Wird gerechnet“, und das Ergebnis ist dasselbe wie ohne Neuladen.

---

## Implementation Notes

- Die Nachweis-Seite braucht außer dem Grund aus Story 009 den Zustand „Wird gerechnet“ und das Feld „gestartet“ in den Fensterdaten (Story 022) und die idempotente Behandlung von `kontrolle_gestartet` (Story 018). Weil die Fensterdaten erst mit dem nächsten Platz auf die Platte kommen, stellt der erneute Aufruf von `kontrolle_gestartet` nach dem Laden (simulationskern/071 AC-8) den Zustand auch dann her, wenn der Tab vor dem nächsten Platz geschlossen wurde; AC-1 prüft beide Fälle.

---

## Out of Scope

- Kern AC-37: Versuchszähler im Kern.

---

## Files

- `tests/integration/nachweis/nachweis_neuladen_test.gd` (neu)
- `src/systeme/nachweis/nachweis.gd`, `src/systeme/nachweis/nachweis_zustand.gd` (Behandlung von `kontrolle_gestartet` nach dem Laden)
- Kern-Seite in simulationskern/071 und 072, Speicher-Seite in spielstand/049 (dort gebaut, hier nur genutzt)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_neuladen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-022-fensterdaten-im-spielstand.md`, `production/epics/nachweis/story-018-zustandsautomat-und-fenster-halten.md`, `production/epics/simulationskern/story-071-verwaltung-im-platz-und-zwischenstand-datensaetze.md`, `production/epics/simulationskern/story-072-versuch-bestaetigt-zaehlen.md`
- Unlocks: None
