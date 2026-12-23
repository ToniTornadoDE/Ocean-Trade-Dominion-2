# Story 018: Schiffs-Panel, Ablehnungen und Infokarte der fremden Linie

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-21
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

**Status**: [x] Vorhanden, 2026-12-23: alle Bilder vorhanden. Die Hafenaufteilung „Schiffe je Zustand“ (AC-57) steht seit `9cd780fc` im Hafen-Panel; Bilder `sr-hafen-zustaende-spiel-2026-12-23.png` (Spiel) und `sr-hafen-zustaende-2026-12-23.png` (Testszene, drei Zustände). Die Wortlaute „{Zustand}: {n}“ und „davon {Klasse}: {n}“ sind ein Vorschlag. Die Infokarte nennt „Südkreuz“ seit 4484bc4b (KI AC-47). Protokoll: `production/qa/evidence/eo-belege-2026-12-23.md`.

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-017-linien-panel.md`
- Unlocks: `production/epics/karte/story-016-beleg-ruhebild-und-fokus.md` (KI AC-47, Teil Infokarte)


## Stand 2026-12-21 (vor `/story-done`)
- Umgesetzt: `src/anzeige/oberflaeche/schiffs_panel.gd`, `infokarte_fremde_linie.gd`, `assets/data/darstellung/schiffs_panel.json`, `tests/unit/entscheidungs_oberflaeche/schiffs_panel_test.gd` (14 Tests grün); EO-Gesamtlauf 298 grün.
- **Offen, blockiert:** Screenshots `sr-ablehnung-[grund].png`, `sr-schiffs-panel-[fall].png`, `ki-reederei-infokarte-[datum].png` (Rendern hängt, siehe Story 016); Playwright-Zählung der Rolle `button` (KI AC-47) mit karte/016.
- Offen: Einhängen (Schiffs-Panel als Ebene 2 aus Linien-Panel und Hafen-Panel; Infokarte bei Treffer `fremde_linie`; Gründe-Quelle über `grund_texte_setzen`); Leser auf Schiffe/Reisen, KI-Reederei, Liniennetz; Schiffsliste im Hafen-Panel braucht ein Signal (Story 016); Knochenweiß am „Setzen“-Knopf kommt nur aus dem Theme.
- AC-56 „Karte/P unverändert“ auf Unit-Ebene schwach (Panel kennt die Karte nicht); Beleg über Screenshots.
- Eigene Entscheidungen: „Ankunft in unter 1 h“; zwei Vorschau-Fälle ergänzt; `ANKUNFT_KEINE = -1` lokal; Trenner „ – “; Infokarte „Takt {h} h“/„{n} Schiffe“; unzugeteiltes Schiff ohne Ladungszeile.


## Wortlaut-Prüfung 2026-12-21
- schiffs_panel.json: Zustände, Ablehnungen, Vorschau GDD-fest (schiffe-und-reisen.md:427–446); `aufteilung`, Infokarte-Format vorläufig; Einzahl für Vorschau und Infokarte ergänzt. Vorläufige Wortlaute sind Vorschläge, bis GDD oder UX sie festlegen (Prüfung durch writer-Subagent, kein Widerspruch zum GDD).
