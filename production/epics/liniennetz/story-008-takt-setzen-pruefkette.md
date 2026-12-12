# Story 008: Prüfkette von `takt_setzen`

> **Epic**: Liniennetz und Takt
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Kommandos, Tabelle `takt_setzen`; AC-37 Zeilen `takt_setzen`)
**Requirement**: `TR-liniennetz-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`takt_setzen` (Kommandoart-Nummer 1 in den Regeldaten, im Journal und Log als Name) ist ein eigenes Kommando des Systems. Diese Story baut die wirkungsfreie Prüfkette mit den Gründen `linie_unbekannt`, `nicht_besitzer`, `linie_aufgeloest`, `takt_ungueltig`, `takt_unveraendert` in dieser Reihenfolge.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4)
**ADR Decision Summary**: Prüfreihenfolge und Wirkungsfreiheit gelten je Kommandoart; jede Kette hat einen Test mit je einem Fall pro Grund und einem Fall mit zwei Verstößen. Journal und Log kodieren die Kommandoart als Namen.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Gründe als `StringName`-Konstanten in einer geordneten Liste. Typisierte Rückgaben mit explizitem `return` in jedem Pfad (4.7).

**Control Manifest Rules (this layer)**:
- Required: Prüfreihenfolge Kern-Zustand, System in GDD-Reihenfolge, `quelle_erschoepft`
- Forbidden: Prüfung ändert nie Zustand, Zähler, Zufallsindex oder Fehlerzähler
- Guardrail: Nachträgliche Umnummerierung bricht keinen Spielstand, weil nur Namen gespeichert werden

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [ ] **AC-37 (Zeilen `takt_setzen`)** GIVEN je genau ein Fehler und sonst gültige Eingaben, WHEN die Prüfung läuft, THEN lautet der Grund: nie vergebene Kennung `linie_unbekannt`; Linie von Besitzer 1, Kommando von Besitzer 2 `nicht_besitzer`; aufgelöste Linie `linie_aufgeloest`; Stufe 4 `takt_ungueltig`; Stufe gleich der aktuellen `takt_unveraendert`. Log-Länge, Zähler, Prüfsumme und E bleiben unverändert.
- [ ] Bei mehreren Fehlern gilt der zuerst genannte Grund (ein Fall mit zwei Verstößen je benachbartem Paar).
- [ ] **AC-54 (Prüfteil)** GIVEN ein Zustand ohne die Linie, WHEN `takt_setzen` geprüft wird, THEN lautet der Grund `linie_unbekannt` und E bleibt unverändert.
- [ ] Eine Stufe, die die Schiffe der Linie nicht erreichen können, wird nicht abgelehnt (Edge Case „Stufe nicht erreichbar“).

---

## Implementation Notes

*Aus ADR-0005 §4 und der GDD-Tabelle:*

- Eine Klasse `TaktSetzenPruefung` mit der Kette; die Reihenfolge steht als geordnete Konstantenliste, auf die der Test zugreift.
- Der Besitzer des Kommandos kommt aus dem Kommando-Objekt des Kerns, die Linie wird über `quelle` gefunden.
- Gültigkeit der Stufe über `Taktstufen` (Story 002); Stufenzahl aus den Regeldaten.
- Die Erlaubnis (Brennpunkte und Maßnahmen) entscheidet der Sender, nicht dieses System.

---

## Out of Scope

- Story 014: Wirkung von `takt_setzen`
- Story 010: Aufruf über `kommando_pruefen` des Kerns und Prüfsummen-Vergleich

---

## Files

- `src/systeme/liniennetz/pruefung/takt_setzen_pruefung.gd`
- `tests/unit/liniennetz/liniennetz_takt_setzen_pruefung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/liniennetz/liniennetz_takt_setzen_pruefung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-002-taktstufen-und-planungsformeln.md`, `production/epics/liniennetz/story-005-modulhuelle-api-und-anmeldung.md`
- Unlocks: `production/epics/liniennetz/story-010-pruefketten-wirkungsfrei-am-kern.md`, `production/epics/liniennetz/story-014-takt-setzen-wirkung.md`
