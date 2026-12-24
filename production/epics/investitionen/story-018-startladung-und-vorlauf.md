# Story 018: Startladung im Startzustand und Ableitung von `vorlauf_s`

> **Epic**: Investitionen und Netzstile
> **Status**: Blocked — BLOCKED: Nachtrag zu ADR-0005 §1 und §8 und ADR-0003 §2 steht aus; ADR-Vorschlag A (Vorlauf der Gründung und Startladung) ist vom Nutzer noch nicht freigegeben
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (angelegt; Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Regel 15; Formel `vorlauf_s`; Edge Cases; AC-4, AC-23, AC-35, AC-38, AC-39)
**Requirement**: `TR-investitionen-010`, `TR-investitionen-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Diese Story verbindet die Teile: neuer Regeldatenwert, Startladung für jedes Startschiff, reine Funktion für den Vorlauf und der Host, der ihn in die Gründung schreibt.

**ADR Governing Implementation**: ADR-0005: §1 und §8; ADR-0003: §2 (mit Nachträgen aus ADR-Vorschlag A)
**ADR Decision Summary**: Der Host setzt `vorlauf_s` aus der reinen Funktion von Investitionen; Investitionen ruft im Startzustand `startladung` und übergibt den Posten an Schiffe.
**ADR Version**: nach Annahme des Nachtrags eintragen

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

**Control Manifest Rules (this layer)**:
- Required: Gameplay-Werte stehen in den Regeldaten (Klasse A).
- Forbidden: Kein fester Wert 9 750 im Code.
- Guardrail: Die Regeldaten-Version steigt mit dem neuen Wert.

---

## Acceptance Criteria

*From GDD, scoped to this story:*

- [ ] **AC-4, AC-35** `startladung_teu` lädt mit 0 und mit 120, wird mit −1 und 121 abgelehnt und steht in der ausgelieferten Fassung auf 120.
- [ ] **AC-38** Mit `IN0-Start` hat jedes Startschiff genau einen Posten über 120 TEU zum zweiten Hafen und ist Fährt mit `t_start` +0; `kasse` ist 10 000 000 ohne Hauptbuch-Zeile, `quelle`-Werte wie in AC-22, E ist 0.
- [ ] **AC-39** Am echten Kern gilt nach Live die Tabelle des GDD für 21:38:00, 06:20:00 und 06:00:00 Weltzeit; `vorlauf_s` ist 9 750, das Startschiff liegt Am Kai an Hafen 2.
- [ ] **AC-23 (letzter Fall)** Hat die Heimatregion nur einen Hafen, ist `vorlauf_s` 0 und das Schiff ohne Ladung.

---

## Implementation Notes

- Stellen: `Investitionen._besitzer_anlegen`, `Host.gruendung_bestaetigen`, `investitionen_regeldaten.gd`, `regeldaten_quelle.json` und das daraus gebaute `regeldaten.json`.
- Fixtures, die den Wert nicht nennen, setzen `startladung_teu` 0. Betroffen sind auch Tests, die mit den ausgelieferten Regeldaten gründen, sowie Golden-Run-Referenzen. Die Referenzen nur mit Begründung im Commit neu setzen.
- `tests/integration/host/host_gruendungszeit_test.gd` erwartet heute die Gründungszeit gleich der Uhr und braucht den Vorlauf.

---

## Out of Scope

- Bilder und Texte der Eröffnung (Epic Einstieg)
- Erster Zug der KI: `production/epics/ki/story-019-erster-zug-nach-dem-vorlauf.md`

---

## Files

- `src/systeme/investitionen/investitionen.gd`
- `src/systeme/investitionen/investitionen_regeldaten.gd`
- `src/host/host.gd`
- `assets/data/regeldaten/quelle/regeldaten_quelle.json`
- `assets/data/regeldaten/regeldaten.json`
- `tests/integration/investitionen/investitionen_startladung_test.gd`
- `tests/integration/host/host_gruendungszeit_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: automatisierter Test unter `tests/integration/investitionen/`, muss grün sein

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-079-vorlauf-der-gruendung.md`, `production/epics/fracht/story-033-startladung.md`, `production/epics/schiffe/story-037-startschiff-legt-beladen-ab.md`, `production/epics/ki/story-019-erster-zug-nach-dem-vorlauf.md`; Freigabe von ADR-Vorschlag A
- Unlocks: Eröffnung im Epic Einstieg
