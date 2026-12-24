# Story 029: Eröffnung im Spiel

> **Epic**: Einstieg
> **Status**: Blocked — BLOCKED: wartet auf Story 028, karte/034 und den Nachzug in 17 Regel 26 (Zeitzeile weicht der Kopfzeile; EI-UX-OQ-19)
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (angelegt)

## Context

**GDD**: `design/gdd/einstieg.md` (Regeln 4 bis 8; AC-4, AC-5, AC-7, AC-8)
**UX**: `design/ux/einstieg.md` (Wireframes 4 und 4b; EI-UX-AC-5, -12, -13, -14)
**Requirement**: `TR-einstieg-007`, `TR-einstieg-008`; Szenenfolge: keine TR-ID; Nachtrag im Register steht aus (EPIC.md, Untraced Requirements)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Nach der Gründung wartet Hamburg: „Leinen los“, Beladen, Fahrt, Ankunft mit Erlös, auf der echten Karte. Die alten Schritte 1 bis 5 entfallen. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**ADR Governing Implementation**:
ADR-0007: Darstellung, Lesesichten, Ereignisstrom. Darstellung liest je Bild einen Snapshot über Lesesichten (§2); Einstieg hält nie `KommandoPort`; die Eingabe sperrt die zentrale `EingabeSperre` (§7). (Version 2026-12-11)
ADR-0001: Simulationskern. Der Host orchestriert die Gründung; der Kern baut den Startzustand, der Spielstand schreibt ihn (Entscheidung 7). (Version 2026-12-13)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

---

## Acceptance Criteria

- [ ] **AC-1 Durchlauf (GDD AC-4, AC-7).** Nach jeder Gründung, auch mit `teil1_fertig` true, läuft die Eröffnung mit den Werten der Lesesichten; die alten Schritte 1 bis 5 erscheinen nirgends mehr.
- [ ] **AC-2 Eingabe (GDD AC-5, EI-UX-AC-12).** Während einer Szene lösen Tipps auf Karte, Leiste und Band nichts aus; nach dem Ende sind alle wieder bedienbar.
- [ ] **AC-3 Antwort und Stand (EI-UX-AC-13, -14).** Die erste Bewegung beginnt höchstens 100 ms nach „Leinen los“; E1 und E4 stehen nach 10 min unverändert.
- [ ] **AC-4 Kopfzeile.** In E1 bis E4 steht die Kopfzeile statt der Zeitzeile von 17, danach wieder die Zeitzeile.

---

## Implementation Notes

- Startschiff, Häfen, `t_g`, Kasse und Erlös genau einmal beim Eintritt lesen (GDD Regel 7).
- Schritt 6 der alten Folge bleibt als E5 erhalten. `einstieg_teil1.gd` und nicht mehr genutzte Texte entfernen.

---

## Out of Scope

- Unterbrechung (030), reduzierte Bewegung (031), ohne Speicher (032), Rückblick (033), Zielkarte nach dem Ende (034)

---

## Files

- `src/host/host_teil1.gd`, `src/anzeige/einstieg/teil1_anschluss.gd`, `src/anzeige/einstieg/einstieg_teil1.gd` (entfällt)
- `tests/integration/host/host_eroeffnung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `tests/integration/host/host_eroeffnung_test.gd` — must exist and pass
- `production/qa/evidence/ei-eroeffnung-1.png` bis `ei-eroeffnung-5.png`, `ei-eroeffnung-klein.png`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/einstieg/story-023-ablauf-der-eroeffnung.md`, `production/epics/einstieg/story-024-kopfzeile-der-eroeffnung.md`, `production/epics/einstieg/story-028-vorlauf-der-gruendung.md`, `production/epics/karte/story-034-eroeffnungsfahrt-auf-der-karte.md`
- Unlocks: `production/epics/einstieg/story-030-eroeffnung-laden-und-unterbrechung.md`, `production/epics/einstieg/story-031-eroeffnung-bewegung-und-textgroesse.md`, `production/epics/einstieg/story-032-eroeffnung-ohne-speicher.md`, `production/epics/einstieg/story-033-rueckblick.md`, `production/epics/einstieg/story-036-gleichheit-und-belege-neuer-einstieg.md`
