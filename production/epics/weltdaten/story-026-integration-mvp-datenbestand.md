# Story 026: Integration, MVP-Datenbestand in der realen Datendatei

> **Epic**: Weltdaten
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-011`, `TR-weltdaten-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Die realen Dateien unter `assets/data/regeldaten/` und `assets/data/darstellung/` entstehen durch das Bauwerkzeug und bestehen die Ladeprüfung. Der MVP-Umfang beträgt 6 Regionen, 12 Häfen, 66 Distanzen, 2 Klassen mit den Kennungen aus dem GDD.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Liest die reale Datei im Integrationstest über `FileAccess`; der Lader selbst bekommt weiter Text.

**Control Manifest Rules (this layer)**:
- Required: `regeldaten.json` nur vom Bauwerkzeug geschrieben; Regeldaten-Version erhöht sich bei jeder Inhaltsänderung.
- Forbidden: Handschrift an `regeldaten.json` oder `abdruecke.json`.
- Guardrail: Alle Zahlen als Strings; Namen als Schlüssel (`hafen.hamburg` und so weiter).

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (AC-28, Abschnitt „Inhalt des MVP“):*

- [ ] Die reale Datendatei besteht die Ladeprüfung und enthält 6 Regionen, 12 Häfen, 66 Distanzen und 2 Schiffsklassen mit den Kennungen aus „Inhalt des MVP“ (Hamburg 1, Rotterdam 2, New York 3, Savannah 4, Santos 5, Buenos Aires 6, Dakar 7, Durban 8, Singapur 9, Schanghai 10, Sydney 11, Perth 12; Küstenfrachter 1, Hochseefrachter 2).
- [ ] Das Bauwerkzeug baut die Daten ohne Abbruch, `dreiecke_geprueft` nennt 660, und die Distanzen liegen im Band zwischen 65 und etwa 670.
- [ ] `kennungen.json` enthält alle 6 + 12 + 2 Kennungen.

---

## Implementation Notes

*Aus GDD „Inhalt des MVP“ und Wertebereiche:*

Entsperrt wird die Story, wenn Hafenlagen, Küstenlinien und Bögen (Darstellungsdaten) und die Geld-Werte der Klassen vorliegen. Der Probelauf vom 2026-11-08 nennt zwei Paare (Savannah–Schanghai, Rotterdam–Singapur), bei denen die Dreiecksregel und das Band zwei Bögen verlangen; ob das genügt, zeigt erst der Lauf des Bauwerkzeugs.

---

## Out of Scope

- Gestaltung der Karte (Karte und Netzdarstellung).
- Werte der Geld-Felder (Wirtschaft und Abrechnung).

---

## Files

- `assets/data/regeldaten/regeldaten.json` (vom Werkzeug erzeugt)
- `assets/data/regeldaten/abdruecke.json`
- `assets/data/regeldaten/kennungen.json`
- `assets/data/darstellung/weltkarte.json`
- `tests/integration/weltdaten/weltdaten_mvp_bestand_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/weltdaten/weltdaten_mvp_bestand_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-022-bau-werkzeug-lauf.md`, `production/epics/weltdaten/story-027-vorlaeufiger-mvp-quelldatenbestand.md` (Quelldaten: Hafenlagen, Küsten, Bögen, Klassenwerte)
- Unlocks: None
- Vermerk 2026-12-14 (producer, Sprint-15-Planung, Entscheidung des Nutzers vom 2026-12-14): Status von Blocked auf Ready. Hafenlagen, Küsten und Bögen liefert `weltdaten/story-027` als vorläufigen Bestand; die Freigabe durch den Nutzer anhand des Kartenbilds bleibt offen und ist kein Abschlusskriterium dieser Story. Die Geld-Felder der Klassen stehen vorläufig in GDD Weltdaten, Abschnitt `Wertebereiche` (K 7 200 000 / 800 000, H 24 000 000 / 2 600 000, roh, `skala_geld` 100); damit ist auch der zweite Teil des Blockers erledigt. Offen bleibt nur die Kante auf Story 027.
