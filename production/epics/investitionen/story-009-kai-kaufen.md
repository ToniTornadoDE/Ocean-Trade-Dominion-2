# Story 009: Kommando `kai_kaufen` mit Zielzahl, Kaufpreis und ohne Rückbau

> **Epic**: Investitionen und Netzstile
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit `/create-stories investitionen`)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Regeln 2, 7, 13; Kommandotabelle Zeile `kai_kaufen`; Edge Cases „Ziel und Grenzen“; AC-20, Zeilen `kai_kaufen` in AC-27)
**Requirement**: `TR-investitionen-001`, `TR-investitionen-002`, `TR-investitionen-003`, `TR-investitionen-006`, `TR-investitionen-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`kai_kaufen(hafen, zahl)` nennt die neue, absolute Zahl der Kais des Käufers am Hafen. Seine Prüfung weicht von der Grundreihenfolge ab: zuerst `hafen_unbekannt` (Engpass), dann `kein_rueckbau` gegen die aktuelle Zahl, dann die übrigen Gründe von `kais_setzen`, dann `preis_abweichend`, zuletzt `kauf_pruefen`. Der Preis ist `kai_preis · (zahl − aktuell)`. Das Kommando trägt eine Eingriffs-ID und vergibt keine `quelle`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4 Prüfung und Kaufpreis, §8 Investitionen → Engpass)
**ADR Decision Summary**: Investitionen verkettet die Teilprüfung `kais_setzen_pruefen` von Engpass in seine eigene Prüfkette und ruft in der Wirkung `kais_setzen` nach `kauf_buchen` im selben Schritt.
**ADR Version**: ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Explizites `return` in allen Pfaden typisierter Überschreibungen (4.7).

**Control Manifest Rules (this layer)**:
- Required: Fremde APIs nur über `apis_verdrahten(register)` (Matrix `investitionen>engpass>EngpassApi`).
- Forbidden: Kein Aufruf außerhalb der Matrix; keine konkrete Engpass-Klasse nennen.
- Guardrail: Prüfkette mit je einem Fall pro Grund und einem Fall mit zwei Verstößen.

---

## Acceptance Criteria

*Aus `design/gdd/investitionen-und-netzstile.md`, auf diese Story zugeschnitten:*

- [ ] **AC-20** GIVEN Hafen 3 mit 1 Kai von Besitzer 1, ohne eigene Linie dort, Region 2 erschlossen, `kasse` 10 000 000, WHEN `kai_kaufen(3, 3)` gegeben wird, THEN zahlt er 6 000 000, hat 3 Kais, und `kasse` ist 4 000 000. Danach lauten `(3, 3)`, `(3, 2)` und `(3, 0)` `kein_rueckbau`, `(3, 5)` lautet `kais_ungueltig`. `(3, 4)` lautet bei `kasse` 2 999 999 `kasse_reicht_nicht`; bei 3 000 000 wird es angenommen, `kasse` ist danach 0. Senkt eine Regeldaten-Version `kais_max` auf 3, bleiben die 4 Kais, und `(3, 5)` lautet `kais_ungueltig`.
- [ ] **AC-27** (Zeilen `kai_kaufen`) GIVEN den Startzustand mit 1 Kai je Hafen, WHEN `kai_kaufen` läuft, THEN gilt: (99, 2) mit `kasse` 0 ergibt `hafen_unbekannt`; (1, 1) mit `kasse` 0 ergibt `kein_rueckbau`; (1, 5) ergibt `kais_ungueltig`; (1, 2) mit `kasse` 2 999 999 ergibt `kasse_reicht_nicht`; (1, 2) mit Kaufpreis 2 999 999 statt 3 000 000 und `kasse` 0 ergibt `preis_abweichend`. Jede Ablehnung lässt Log, P, E, Kasse und Zähler unverändert.

---

## Implementation Notes

*Aus ADR-0005 §4, §8:*

- `aktuell` kommt aus Engpass. `EngpassApi` bietet nur `kais_setzen_pruefen` und `kais_setzen`; die aktuelle Zahl liest das System über die Engpass-Lesesicht im `LesesichtRegister` (Lesewege ADR-0005 §7). Reicht das nicht, ist eine Lese-Methode an `EngpassApi` nötig; das vor dem Bau mit `/story-readiness` klären.
- `hafen_unbekannt` kommt vor `kein_rueckbau`, weil `kein_rueckbau` die aktuelle Zahl am Hafen braucht. `kais_unveraendert` von Engpass ist durch `kein_rueckbau` verdeckt und über dieses Kommando unerreichbar.
- `kais_max` gehört nach Story 002 diesem System; die Grenze prüft weiterhin `kais_setzen_pruefen` von Engpass (`kais_ungueltig`).
- Ab dieser Story meldet `kommandoarten()` zusätzlich `kai_kaufen` an (Nummer 41).

---

## Out of Scope

- Story 015: Integration mit echtem Engpass und Kai-Zuweisung wartender Schiffe (AC-31).
- Story 010: Preis eines zusätzlichen Kais in der Lesesicht.

---

## Files

- `src/systeme/investitionen/investitionen.gd` (Kommandoart, Prüfung, Anwendung)
- `tests/unit/investitionen/investitionen_kai_kaufen_test.gd` (neu)
- `tests/unit/investitionen/investitionen_modulhuelle_test.gd` (erwartete Liste von `kommandoarten()` um `kai_kaufen` erweitern)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/investitionen/investitionen_kai_kaufen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/investitionen/story-002-regeldaten-investitionen-laden-und-pruefen.md`, `production/epics/investitionen/story-005-schiff-kaufen-und-kaufrahmen.md`, `production/epics/engpass/story-007-kaikapazitaet-und-belegung-lesen.md`, `production/epics/engpass/story-011-kais-setzen-pruefkette.md`, `production/epics/engpass/story-012-kais-setzen-wirkung.md`
- Unlocks: `production/epics/investitionen/story-011-kommandoregistrierung-und-eingriffs-ids.md`, `production/epics/investitionen/story-015-integration-liniennetz-und-engpass.md`
