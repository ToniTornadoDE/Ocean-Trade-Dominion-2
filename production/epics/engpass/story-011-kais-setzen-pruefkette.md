# Story 011: `kais_setzen`: Teilprüfung

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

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

- [x] **AC-28 (Teil `kais_setzen`)** GIVEN Hafen 5 mit 2 Kais, WHEN `kais_setzen` mit (99, 2), (99, 0), (5, 0), (5, 5), (5, 2), (5, 4) geprüft wird, THEN folgen `hafen_unbekannt`, `hafen_unbekannt`, `kais_ungueltig`, `kais_ungueltig`, `kais_unveraendert`, angenommen. Mit 4 Kais und `kais_max` 3 ergibt (5, 4) `kais_ungueltig`.
- [x] GIVEN jede Prüfung, WHEN sie läuft, THEN sind Prüfsumme P, Fehlerzähler E und Zufallsindex vor und nach dem Aufruf gleich.
- [x] **AC-B1** (Koordinator 2026-12-14 nach Empfehlung, aus dem Review von engpass/003) `EngpassApi.kais_setzen_pruefen` und `kais_setzen` erhalten den Parameter `besitzer`, weil GDD Engpass Regel 6 und Investitionen die Kais je Besitzer und Hafen führen; die Signatur im GDD wird mit nachgezogen (game-designer).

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
- `src/systeme/engpass/api/engpass_api.gd` (Signatur mit `besitzer`)
- `tests/support/fakes/engpass_double.gd`, `tests/integration/engpass/engpass_modulvertrag_test.gd` (Signatur nachgezogen)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_kais_setzen_pruefung_test.gd` — must exist and pass

**Status**: [x] `tests/unit/engpass/engpass_kais_setzen_pruefung_test.gd`, 7 Tests grün

---

## Dependencies

- Depends on: `production/epics/engpass/story-007-kaikapazitaet-und-belegung-lesen.md`, `production/epics/engpass/story-001-regeldaten-pruefen.md`
- Unlocks: `production/epics/engpass/story-012-kais-setzen-wirkung.md`

---

## Completion Notes

**Sprint 17**: in Sprint 17 vorgezogen (Bahn E, außerhalb der Plan-Liste); baut auf 007 bis 010 (zuletzt Commit 4f0df00e).

**Umgesetzt**: `Engpass.kais_setzen_pruefen(besitzer, hafen, zahl)`, wirkungsfrei; Gründe `hafen_unbekannt`, `kais_ungueltig`, `kais_unveraendert` (erster gilt). Die `EngpassApi` führt `besitzer` in `kais_setzen_pruefen` und `kais_setzen` (AC-B1); `kais_setzen` bleibt Rumpf bis Story 012. Test-first: Testdatei rot (Parse-Fehler 3 Argumente), dann grün. Gesamtsuite 2430 Tests, Exit 0.

**Eigene Entscheidungen**: (1) `kais_max` kommt von Investitionen, das System fehlt noch: `Engpass.kais_max_setzen(int)` plus Vorgabe `KAIS_MAX_VORGABE` = 4 (E0/IN0), wird mit kopiert; Investitionen muss beim Verdrahten setzen. (2) Besitzer außerhalb 1 bis 255 ergibt `kais_ungueltig` (er hat keine Kais; das GDD nennt keinen eigenen Grund). (3) Konstante `GRUND_NICHT_UMGESETZT` in engpass.gd entfernt (nur der Rumpf nutzte sie). (4) Fremde Dateien minimal angepasst wegen der Signatur: `tests/support/fakes/engpass_double.gd`, `tests/integration/engpass/engpass_modulvertrag_test.gd` (Argumentzahl 2 auf 3).

**Review**: /code-review als Kernphasen von Hand: keine BLOCKING-Befunde; ADVISORY: Vorgabewert 4 ist hartkodiert bis Investitionen anbindet.

**Offen**: GDD-Signatur `kais_setzen(besitzer, hafen, zahl)` (game-designer, laut AC-B1); Anbindung von `kais_max` aus Investitionen.

**Review Sprint 17, Teil C (2026-12-14)**: AC-28 war in der Datei offen, ist erfüllt (Test `test_ac28_tabelle_gruende_und_annahme`), abgehakt; Testzahl 7 statt 8 berichtigt. ADVISORY: `kais_max` ist hartkodiert 4, bis Investitionen den Wert setzt; der Test erzwingt `kais_max` im Zufallsindex-Teil nicht (Engpass hat keinen Zufall).
