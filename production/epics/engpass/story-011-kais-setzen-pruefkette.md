# Story 011: `kais_setzen`: Teilprüfung

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 6, Tabelle Kommandos; AC-28)
**Requirement**: `TR-engpass-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`kais_setzen(hafen, zahl)` ist kein eigenes Kommando, sondern Teilprüfung und Teilwirkung von `kai_kaufen` aus Investitionen und Netzstile; nur dieses Kommando ruft es. Diese Story baut die wirkungsfreie Teilprüfung mit den Ablehnungsgründen in der Reihenfolge der GDD: `hafen_unbekannt`, `kais_ungueltig` (unter 1 oder über `kais_max`), `kais_unveraendert`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4, §8 Matrix Investitionen → Engpass)
**ADR Decision Summary**: Prüfungen sind wirkungsfrei, auch Teilprüfungen anderer Systeme; bei mehreren Fehlern gilt der zuerst genannte Grund; jede Prüfkette hat je einen Test pro Grund und einen mit zwei Verstößen.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: ein Test mit je einem Fall pro Grund und einem Fall mit zwei Verstößen; Prüfsumme samt Zählern vor und nach jedem Aufruf gleich
- Forbidden: `kommando_pruefen` ändert Zustand, Zähler, Zufallsindex oder Fehlerzähler
- Guardrail: Ablehnungsgründe nur als Namen

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-28 (Teil `kais_setzen`)** GIVEN Hafen 5 mit 2 Kais, WHEN `kais_setzen` mit (99, 2), (99, 0), (5, 0), (5, 5), (5, 2), (5, 4) geprüft wird, THEN folgen `hafen_unbekannt`, `hafen_unbekannt`, `kais_ungueltig`, `kais_ungueltig`, `kais_unveraendert`, angenommen. Mit 4 Kais und `kais_max` 3 ergibt (5, 4) `kais_ungueltig`.
- [ ] GIVEN jede Prüfung, WHEN sie läuft, THEN sind Prüfsumme P, Fehlerzähler E und Zufallsindex vor und nach dem Aufruf gleich.
- [ ] **AC-B1** (Koordinator 2026-12-14 nach Empfehlung, aus dem Review von engpass/003) `EngpassApi.kais_setzen_pruefen` und `kais_setzen` erhalten den Parameter `besitzer`, weil GDD Engpass Regel 6 und Investitionen die Kais je Besitzer und Hafen führen; die Signatur im GDD wird mit nachgezogen (game-designer).

---

## Implementation Notes

- `kais_max` kommt aus den Regeldaten (Besitz: Investitionen und Netzstile). Die Prüfung der Regeldaten gegen `start_kais` (AC-5) gehört in jenes Epic.
- Die Teilprüfung steht in `EngpassApi` als wirkungsfreie Methode; die Wirkung ist eine zweite Methode (Story 012). Beide laufen als Fachaufruf aus Investitionen, nicht über den Kommando-Eingang des Kerns.
- Hafenkennung prüft die Weltdaten-API (`hat_kennung`).

---

## Out of Scope

- Story 012: Wirkung
- Epic `investitionen`: Preis, Erlaubnis, `kein_rueckbau`, AC-5

---

## Files

- `src/systeme/engpass/engpass.gd`
- `tests/unit/engpass/engpass_kais_setzen_pruefung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_kais_setzen_pruefung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-007-kaikapazitaet-und-belegung-lesen.md`, `production/epics/engpass/story-001-regeldaten-pruefen.md`
- Unlocks: `production/epics/engpass/story-012-kais-setzen-wirkung.md`
