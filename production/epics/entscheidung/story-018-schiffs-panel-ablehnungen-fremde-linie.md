# Story 018: Schiffs-Panel, Ablehnungen und Infokarte der fremden Linie

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Ready
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regel 8 Schiffs-Panel, Fremde Linie); übernommen aus `design/gdd/schiffe-und-reisen.md` AC-56, AC-57 und `design/gdd/ki-reederei.md` AC-47 (Infokarte; Epic Karte hält den Treffer)
**Requirement**: `TR-oberflaeche-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Schiffs-Panel (Ebene 2, keine Kommandos, nur „Zur Linie“), die Ablehnungen von Schiffe und Reisen am Panel und die Infokarte einer fremden Linie (KI-Reederei) ohne Knöpfe.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1, §2)
**ADR Decision Summary**: Inhalte und Ablehnungstexte nur aus Lesesichten und Antworten des Kerns; fremde Linien bieten keine Kommandos.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: AccessKit-Rollen: die Infokarte darf kein Element mit der Rolle `button` tragen (KI AC-47 zählt sie mit Playwright).

**Control Manifest Rules (this layer)**:
- Required: Lesen nur über `LesesichtPort`.
- Forbidden: Knöpfe oder Kommandos auf der Infokarte der fremden Linie; Zinnober bei Ablehnungen.
- Guardrail: Texte über Sprachschlüssel der besitzenden Systeme.

---

## Acceptance Criteria

- [ ] **Schiffe AC-56** (UI) **GIVEN** die Fälle der Tabelle, **WHEN** das Kommando abgelehnt wird, **THEN** steht der Text im Knochenweiß des Panels, die Karte gleicht dem Bild davor, kein Zinnober erscheint, P bleibt unverändert. Unerreichbare Gründe werden per Test-Hook ausgelöst. Beleg: `sr-ablehnung-[grund].png` (Tabelle in `design/gdd/schiffe-und-reisen.md`).
- [ ] **Schiffe AC-57** (UI) **GIVEN** das Schiffs-Panel, **WHEN** die Fälle je Screenshot belegt werden, **THEN** gilt: Fährt zeigt „Fährt auf Linie X“ und „hin“ oder „zurück“. Unzugeteilt zeigt „Frei auf Reede in Hafen X“ ohne Richtungszeile. `ausscheidend` mit Ladung zeigt „Scheidet aus der Linie X aus“, „Danach frei auf Reede in Hafen X“ und „Ladung geht bei Ankunft zurück an den Hafen.“ Bei 21600 s Restzeit steht „Ankunft in 6 h“, bei 3599 s „unter 1 h“. Bei Ladung steht „180 von 300 TEU“, bei Überführung „leer“ ohne Richtungszeile. In der Hafenaufteilung entfallen Zeilen mit Wert 0. Bei Vorschau 2 und früheste Ankunft in 21600 s steht „2 Schiffe kommen dazu. Erstes am Wendehafen in etwa 6 h.“, beim Senken um 2 „2 Schiffe scheiden aus.“
- [ ] **KI-Reederei AC-47** (UI) **GIVEN** denselben Zustand, **WHEN** eine KI-Linie angetippt wird, **THEN** zeigt die Infokarte „Südkreuz“, die Hafenfolge „Santos – Dakar“, Takt und Schiffszahl und wörtlich „Fremde Linie. Keine Maßnahmen, keine Prognose. Welt-Ladung lädt, wer zuerst kommt.“; Playwright zählt in der Karte 0 Elemente mit der Rolle `button`. Nachweis: `production/qa/evidence/ki-reederei-infokarte-[datum].png`.

---

## Implementation Notes

- Die Vorschau-Sätze („2 Schiffe kommen dazu …“) stehen im Linien-Panel unter der Wahl; Wortlaut aus Schiffe und Reisen.
- Infokarte öffnet auf Treffer „fremde Linie“ ohne Ruf an die Karte (AC-21, Story 001).
- KI AC-47 schließt zusammen mit karte/story-016 (Treffer auf die KI-Linie).

---

## Out of Scope

- Story 017: Linien-Panel und Schiffszahl
- Epic Karte: Treffer auf die KI-Linie, Zeichnen der KI-Linie

---

## Files

- `src/anzeige/oberflaeche/schiffs_panel.gd` (neu), `src/anzeige/oberflaeche/infokarte_fremde_linie.gd` (neu)
- `tests/unit/entscheidungs_oberflaeche/schiffs_panel_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: Screenshots `sr-ablehnung-[grund].png`, `sr-schiffs-panel-[fall].png`, `ki-reederei-infokarte-[datum].png` in `production/qa/evidence/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-017-linien-panel.md`
- Unlocks: `production/epics/karte/story-016-beleg-ruhebild-und-fokus.md` (KI AC-47, Teil Infokarte)
