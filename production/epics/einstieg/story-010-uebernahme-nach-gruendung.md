# Story 010: Übernahme nach der Gründung

> **Epic**: Einstieg
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-16 (angelegt durch producer, S21-A1, `/create-stories einstieg`)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 4; AC-4)
**Requirement**: `TR-einstieg-002` (Übergang aus dem Zustand Gründung), `TR-einstieg-005` (Schreibfehler nach der Gründung mit demselben Sheet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bestätigt der Spielstand beide Plätze der neuen Welt und geht der Kern nach Live, übernimmt der Einstieg nach dem Abgleiten des Blatts. Ist `teil1_fertig` false, beginnt Teil 1, sonst Ruhe bei 17. Scheitert das Schreiben, bleibt der Einstieg beim Ladebildschirm mit dem Sheet „Speichern nicht möglich“ und danach dem Hinweisband; kein Bedienelement öffnet das Blatt bis zum Neuladen.

**ADR Governing Implementation**: ADR-0002 §16 (neue Welt, `welt_angelegt` mit `ok`, `gescheitert`, `woanders_geoeffnet`, `nicht_verfuegbar`); ADR-0003 §2 (Gründung über `gruendung_bestaetigen`, Seed im Host); ADR-0007 Implementation Guidelines (Gründung nur aus der Bestätigung)
**ADR Decision Summary**: Die Bestätigung ruft `Host.gruendung_bestaetigen`; der Host erzeugt den Seed und ruft im nächsten `_process` `Kern.welt_gruenden`. Der Kern bleibt bis `welt_angelegt` in Laden. Bei `gescheitert` zeigt der Einstieg „Speichern nicht möglich“, und Identität geht in „Schreiben gescheitert“.
**ADR Version**: 2026-12-16 (ADR-0002, Last Verified); 2026-12-14 (ADR-0003); 2026-12-11 (ADR-0007)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Headless mit `FAKE_SPIELSTAND` (verzögerte Bestätigungen) und Fake-Uhr.

---

## Acceptance Criteria

- [ ] **AC-1 Erst nach beiden Plätzen (GDD AC-4).** Bestätigt der Fake-Spielstand die beiden Plätze einer neuen Welt mit 1 s Verzug und ist `teil1_fertig` false, meldet der Einstieg vor der zweiten Bestätigung keinen Beginn von Teil 1 und danach genau einen (Signal an die spätere Führung; Teil 1 selbst ist nicht Teil dieser Story).
- [ ] **AC-2 Ohne Teil 1.** Mit `teil1_fertig` true meldet der Einstieg nach der zweiten Bestätigung „Ruhe“ statt Teil 1.
- [ ] **AC-3 Schreibfehler.** Liefert `welt_angelegt` `gescheitert`, steht der Ladebildschirm mit dem Sheet „Speichern nicht möglich“, danach das Hinweisband, und kein Bedienelement öffnet das Gründungsblatt bis zum Neuladen.

---

## Implementation Notes

- Abbrechen im Gründungsblatt ruft `gruendung_bestaetigen` nie auf (Manifest Presentation, Forbidden).
- `woanders_geoeffnet` führt in die Sperre des Spielstands, nicht in diese Story.

---

## Out of Scope

- Gründungsblatt und „Spielstand importieren“ (Reederei-Identität; GDD AC-14 braucht ADR-0010)
- Teil 1 (spätere Stories nach den Epics Karte und Entscheidungs-Oberfläche)

---

## Files

- `src/anzeige/einstieg/einstieg.gd` (Zustand Gründung, Übergang)
- `tests/integration/einstieg/einstieg_gruendung_uebernahme_test.gd` (neu)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/einstieg/einstieg_gruendung_uebernahme_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-002-eigenabschnitt-und-ladebeginn.md`, `production/epics/einstieg/story-005-speichern-nicht-moeglich-ohne-speicher.md`
- Wartet auf (ohne Story, nicht blockierend): Gründungsblatt aus Reederei-Identität; bis dahin Platzhalter
- Unlocks: Teil 1 (spätere Story)
