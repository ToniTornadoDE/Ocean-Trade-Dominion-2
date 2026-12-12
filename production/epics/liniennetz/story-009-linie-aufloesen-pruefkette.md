# Story 009: Prüfkette von `linie_aufloesen`

> **Epic**: Liniennetz und Takt
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Kommandos, Tabelle `linie_aufloesen`; AC-37 Zeilen `linie_aufloesen`)
**Requirement**: `TR-liniennetz-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`linie_aufloesen` (Nummer 2) ist ein Kommando des Systems, kostenlos und mit Eingriffs-ID. Diese Story baut die wirkungsfreie Prüfkette mit den Gründen `linie_unbekannt`, `nicht_besitzer`, `linie_aufgeloest`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4)
**ADR Decision Summary**: Jede Kommandoart gehört einem System; die Prüfkette folgt der Tabellenreihenfolge der GDD und bleibt wirkungsfrei, auch wenn Investitionen sie als Teilprüfung ruft.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Besonderheiten über die gemeinsamen Regeln hinaus (typisierte Rückgabe mit `return` in allen Pfaden).

**Control Manifest Rules (this layer)**:
- Required: Eigene Kette je Kommandoart mit Test je Grund und einem Doppelverstoß-Fall
- Forbidden: Prüfung ändert nie Zustand, Zähler oder Fehlerzähler
- Guardrail: Eingriffs-IDs stehen nur im Kommando, im Log und im Nachweis-Eintrag

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [ ] **AC-37 (Zeilen `linie_aufloesen`)** GIVEN je genau ein Fehler, WHEN die Prüfung läuft, THEN lautet der Grund: nie vergebene Kennung `linie_unbekannt`; Linie von Besitzer 1, Kommando von Besitzer 2 `nicht_besitzer`; aufgelöste Linie `linie_aufgeloest`. Log-Länge, Zähler, Prüfsumme und E bleiben unverändert.
- [ ] Bei zwei Verstößen (unbekannt und fremder Besitzer ist nicht darstellbar; fremder Besitzer plus aufgelöst) gilt der zuerst genannte Grund, `nicht_besitzer`.
- [ ] Eine aktive Linie mit wartenden Schiffen besteht die Prüfung; die Schiffe sind keine Bedingung.

---

## Implementation Notes

*Aus ADR-0005 §4 und der GDD-Tabelle:*

- Klasse `LinieAufloesenPruefung`; Besitzerprüfung wie in Story 008 über eine gemeinsame kleine Hilfsmethode `LinienSuche` (Linie finden, Besitzer vergleichen), damit beide Ketten dieselbe Logik nutzen.
- Die Prüfung ist zugleich die Teilprüfung, die Investitionen über `LiniennetzApi` ruft.

---

## Out of Scope

- Story 018: Wirkung (Status, Meldungen)
- Story 010: wirkungsfreier Aufruf am Kern

---

## Files

- `src/systeme/liniennetz/pruefung/linie_aufloesen_pruefung.gd`
- `src/systeme/liniennetz/pruefung/linien_suche.gd`
- `tests/unit/liniennetz/liniennetz_linie_aufloesen_pruefung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/liniennetz/liniennetz_linie_aufloesen_pruefung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-005-modulhuelle-api-und-anmeldung.md`
- Unlocks: `production/epics/liniennetz/story-010-pruefketten-wirkungsfrei-am-kern.md`, `production/epics/liniennetz/story-018-linie-aufloesen-wirkung.md`
