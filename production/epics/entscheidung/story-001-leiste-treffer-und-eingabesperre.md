# Story 001: Leiste, Kartentreffer und Eingabesperre

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regeln 2, 17; Zustand Einstieg; AC-9, AC-21, AC-42)
**Requirement**: `TR-oberflaeche-001`, `TR-oberflaeche-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Erste Story des Epics: Sie legt den Oberflächen-Knoten unter `src/anzeige/oberflaeche/` an. Er erhält `LesesichtPort`, `KommandoPort` und `PrognosePort` per Injektion vom Host, liest je Bild genau einen Snapshot und zeichnet die Leiste mit drei Pillen (Brennpunkte, Kontor, Nah/Welt). Kartentreffer werden nach Regel 17 auf Oberflächen verteilt; im Zustand Einstieg sperrt `EingabeSperre` alle Eingaben außer dem Ruf „Hervorheben“. Die Sheets selbst sind hier nur Hüllen; Inhalt kommt in späteren Stories.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1, §2, §7); ADR-0005: Fachsystem-Modulvertrag (§7); ADR-0008: Test- und Messinfrastruktur
**ADR Decision Summary**: Die Darstellung liest nur Lesesichten über `LesesichtPort` (ein Bild, ein Snapshot); nur die Oberfläche hält `KommandoPort` und `PrognosePort`. Ein zentraler Knoten `EingabeSperre` regelt den Vorrang der Sperren. Tests laufen headless mit Fakes statt Kern.
**ADR Version**: ADR-0007 2026-12-11; ADR-0005 2026-12-11; ADR-0008 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Eingabe 4.6+: Maus und Tastatur über `DEVICE_ID_MOUSE`/`DEVICE_ID_KEYBOARD`; doppelter Fokus seit 4.6, Wahl und Druckzustand sind eigener Darstellungszustand, kein Godot-Fokus (`grab_focus(true)` für Fokus ohne Anzeige). GDD OQ-9 (Dual-Focus) im ersten UI-Spike prüfen.

**Control Manifest Rules (this layer)**:
- Required: Lesen nur über Snapshots, genau ein `LesesichtPort.snapshot()` je Bild; nur die EO hält `KommandoPort` und `PrognosePort`; zentraler Knoten `EingabeSperre`.
- Forbidden: Kern-Interna, Spielstand-Adapter oder `JavaScriptBridge` direkt; Lesen aus mehr als einem Snapshot je Bild.
- Guardrail: Texte nur über Sprachschlüssel, eigene mit Präfix `eo_` (TR-oberflaeche-012).

---

## Acceptance Criteria

*From GDD `design/gdd/entscheidungs-oberflaeche.md`, scoped to this story:*

- [ ] **AC-9** (Regel 2) **GIVEN** `FAKE_LS` mit 3 gemeldeten Brennpunkten, davon 1 mit gesetzter Maßnahme, **WHEN** die Leiste gezeichnet wird, **THEN** steht links „2 Brennpunkte“ als Knochenweiß-Fläche, in der Mitte „Kontor“, rechts „Nah“. Mit 0 offenen steht „Brennpunkte“ als Umriss. Nach einem Tipp auf „Nah“ erhält `FAKE_KARTE` den Ruf Nah, und der Knopf zeigt „Welt“.
- [ ] **AC-21** (Regel 17) **GIVEN** `FAKE_KARTE`, **WHEN** nacheinander Brennpunkt Rotterdam, Hafen Hamburg, eigene Linie Nord, fremde Linie und leer gemeldet werden, **THEN** öffnen Brennpunkt-Sheet (Ruf Fokus), Hafen-Panel (Ruf Hafenauswahl), Linien-Panel (Ruf Linienfilter), Infokarte ohne Knöpfe (kein Ruf), und zuletzt schließt der Stapel. Kein Treffer öffnet das Schiffs-Panel.
- [ ] **AC-42** (Zustand Einstieg, Cross-Review W15) **GIVEN** `FAKE_19` meldet einen stehenden Schritt, **WHEN** auf Leiste, Hinweisband und ein offenes Sheet getippt wird, **THEN** öffnet 17 nichts, sendet kein Kommando und meldet keinen Treffer an `FAKE_KARTE`; ein Ruf „Hervorheben“ von `FAKE_19` wirkt, und der Querformat-Hinweis erscheint beim Drehen über allem.

---

## Implementation Notes

- Ports per Injektion im Aufbau (Dependency Injection, kein Singleton); `FAKE_LS`, `FAKE_KERN`, `FAKE_KARTE`, `FAKE_19` nach den Fixtures des GDD (Abschnitt Acceptance Criteria).
- Leiste: Zahl der offenen Brennpunkte aus der Lesesicht von Brennpunkte und Maßnahmen (ohne „Maßnahme gesetzt“); Wortlaute über Schlüssel.
- Treffer-Tabelle aus Regel 17; „leer“ schließt den Stapel (Regel 6), außer in der Hafenwahl (Story 011).
- `EingabeSperre` mit Vorrang: Querformat > Einstieg > Warten auf das Journal > Lauf des Zeitraffers. Gesperrte Bereiche setzen `mouse_filter` und `focus_behavior_recursive` rekursiv.
- Der Querformat-Hinweis selbst gehört Story 019; hier nur der Vorrang über der Einstieg-Sperre.
- Architektur-Scan aus ADR-0008: Nur `src/anzeige/oberflaeche/` referenziert `KommandoPort`.

---

## Out of Scope

- Story 002, 003: Maße der Leiste und der Sheets
- Story 004: Stapel, Schließen, Sheet-Oberkante
- Story 018: Inhalt der Infokarte der fremden Linie (KI AC-47)
- Story 019: Querformat-Hinweis

---

## Files

- `src/anzeige/oberflaeche/oberflaeche.gd`, `src/anzeige/oberflaeche/oberflaeche.tscn` (neu)
- `src/anzeige/oberflaeche/leiste.gd` (neu), `src/anzeige/oberflaeche/eingabe_sperre.gd` (neu)
- `tests/integration/entscheidungs_oberflaeche/leiste_treffer_sperre_test.gd` (neu)
- `tests/unit/entscheidungs_oberflaeche/fakes/` (neu: `FAKE_LS`, `FAKE_KERN`, `FAKE_KARTE`, `FAKE_19`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/entscheidungs_oberflaeche/leiste_treffer_sperre_test.gd`, grün.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None (Einstieg-Epic Complete; `FAKE_19` statt echtem Einstieg)
- Unlocks: `production/epics/entscheidung/story-004-stapel-schliessen-oberkante.md`, `production/epics/entscheidung/story-019-querformat-und-systemgeste.md`
