# Story 046: Log-Abschnitt am Kern und Regel 9 für Live-Kommandos

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/spielstand.md` (AC-26, Regel 9, K1)
**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port; ADR-0001: Simulationskern
**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

**Herkunft**: Koordinator 2026-12-14 nach Empfehlung. Die Teile aus spielstand/033, die eine Änderung an `src/kern/kern.gd` brauchen, sind hierher verschoben (versteckter Zyklus mit der Kern-Bahn).

---

## Acceptance Criteria

- [ ] **AC-1** (aus spielstand/033 AC-B2) Ein Platz mit gekürztem Log (`log_beginn` > 0) lädt: `Kern._stand_pruefen` verlangt `stand.log.size() == log_ende` und lehnt sonst mit `log_ende_unstimmig` ab. Außerdem schreibt nichts den Abschnitt `log` in den Platz; K1 für das Log ist erst damit prüfbar.
- [ ] **AC-2** (aus spielstand/033 AC-B3) `Kern._nachhol_sichern` nimmt `log_ende` nur aus dem geladenen Stand, nicht aus dem laufenden Log: In Live angenommene Kommandos zählen nicht für Regel 9.
- [ ] **AC-3** (aus spielstand/033, K1 für das Log) Ein Platz-Abschnitt `log` mit Kommandos trägt die Kommandoart als Namen: Ein Test liest den gespeicherten Wertbaum und prüft Text; eine Nummer gilt nicht.
- [ ] **AC-4** (Koordinator 2026-12-14 nach Empfehlung, aus spielstand/034) GIVEN ein Ersetzen wartet auf einen offenen Journal-Eintrag, WHEN die Journal-Frist des Kerns abläuft (`JournalFrist.haengt_gemeldet`), THEN ruft der Kern `SpielstandErsetzen.frist_abgelaufen()` und das Ersetzen beginnt; belegt über den echten Kern statt über einen direkten Aufruf.
- [ ] **AC-5** (Koordinator 2026-12-14 nach Empfehlung, aus dem Review von spielstand/032) GIVEN ein Platzauftrag scheitert, WHEN danach eine Journal- oder zuletzt_aktiv-Antwort mit ok eintrifft, THEN bleibt `t_platz_ok` unverändert und „nicht gesichert“ bleibt bestehen (Regressionstest zu `Laden.platz_beantwortet`).
- [ ] **AC-6** (Koordinator 2026-12-14 nach Empfehlung, aus dem Review von spielstand/044) GIVEN ein Platz mit Zustandsabschnitten, aber ohne Abschnitt `kern`, WHEN geladen wird, THEN scheitert das Laden mit L5 statt eines Frischstarts.
- [ ] **AC-7** (Koordinator 2026-12-14 nach Empfehlung, aus dem Review von spielstand/045) GIVEN Ladecode L3, WHEN der Einstieg ausgewertet wird, THEN führt er nach GDD Einstieg Regel 2 zur Anleitung und nicht zur Gründung; `ohne_platz()` und `neue_welt_bestaetigen()` unterscheiden L3 entsprechend.

---

## Files

- `src/kern/kern.gd` (`_stand_pruefen`, `_nachhol_sichern`, Schreiben des Abschnitts `log`)
- `tests/integration/spielstand/spielstand_kern_log_abschnitt_test.gd`

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_kern_log_abschnitt_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-033-kern-journal-log.md`, `production/epics/spielstand/story-044-abschnitt-kern-speichern-und-laden.md`
- Unlocks: Live-Freigabe
