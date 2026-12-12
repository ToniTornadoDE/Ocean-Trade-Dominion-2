# Story 006: Zustandsabschnitt `engpass` schreiben und lesen

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 17; Edge Cases „Spielstand geladen“; AC-31)
**Requirement**: `TR-engpass-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story füllt `abschnitt_schreiben` und `abschnitt_lesen` der Hülle: Schlüssel `engpass`, Version 1, Paare nach (Besitzer, Hafenkennung), Warteschlangen nach `quelle`, mit `anfrage_t`, `stau_seit`, abweichenden `kais` und Grundsätzen je Besitzer. Beim Laden wird nichts neu berechnet.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§8 Abschnitte); ADR-0005 (§2)
**ADR Decision Summary**: Jedes System schreibt seinen Abschnitt in fester Feldreihenfolge über `AbschnittSchreiber`; derselbe Code schreibt in Prüfsumme und Wertbaum; `abschnitt_lesen` läuft auf einer Kopie und gibt bei Scheitern `false` zurück.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen; Zustand nie über Packed-Array-Setter beobachten (4.7).

**Control Manifest Rules (this layer)**:
- Required: feste, im Code dokumentierte Feldreihenfolge; Tabellen mit aufsteigenden Schlüsseln; `abschnitt_lesen` migriert Version für Version
- Forbidden: Abgeleitetes im Abschnitt
- Guardrail: Ein scheiternder Abschnitt lässt das ganze Laden scheitern

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-31** GIVEN zwei Zustände mit denselben Wartenden, eingereiht als S3, S1, S2 beziehungsweise S1, S2, S3, und Abweichungen an (2, 3) und (1, 5), WHEN gespeichert wird, THEN sind beide Schlüssel bitgleich: Version 1, Paare nach (Besitzer, Hafen), Warteschlangen nach `quelle`, mit `anfrage_t`, `stau_seit` und Grundsätzen.
- [ ] GIVEN einen geschriebenen Abschnitt, WHEN er gelesen und erneut geschrieben wird, THEN ist das Ergebnis bitgleich; `stau_seit` und `belegt` haben die gespeicherten Werte, nichts wird neu berechnet.
- [ ] GIVEN einen Abschnitt mit unbekannter Version oder abgeschnittenen Daten, WHEN `abschnitt_lesen` ruft, THEN gibt es `false` zurück und lässt den Zustand unverändert.

---

## Implementation Notes

- Muster: `production/epics/liniennetz/story-004-zustandsabschnitt-schreiben-lesen.md`.
- Feldreihenfolge im Code dokumentiert: Zahl der Besitzer-Grundsätze, je Besitzer (aufsteigend) drei Namen; Zahl der Paare, je Paar (aufsteigend nach Besitzer, Hafen) `kais`-Abweichung (oder `KEINE`), `belegt`, `stau_seit`, Warteschlange mit Länge (aufsteigend nach `quelle`: `quelle`, Schiff, `anfrage_t`).
- Eine Abweichung, die gleich `start_kais` ist, wird nie geschrieben (Story 012 löscht sie).
- Grundsatznamen werden als Text geschrieben, nie als Nummer.

---

## Out of Scope

- Story 025 und 033: Laden im Gesamtablauf und Journal
- Story 022: Invariante `belegt` gegen Schiffe

---

## Files

- `src/systeme/engpass/engpass.gd`
- `src/systeme/engpass/engpass_zustand.gd`
- `tests/unit/engpass/engpass_abschnitt_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_abschnitt_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-005-datenmodell-kai-paar-und-grundsaetze.md`, `production/epics/simulationskern/story-014-pruefsumme.md`
- Unlocks: `production/epics/engpass/story-033-integration-speichern-laden-nachholen.md`
