# Story 024: Beleg Abrechnungsbogen, Hafenwahl und gesperrte Käufe

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Visual/Audio Requirements; AC-37, AC-38); übernommen aus `design/gdd/investitionen-und-netzstile.md` AC-36, AC-37 (Epic Investitionen)
**Requirement**: `TR-oberflaeche-004` (Käufe gesperrt außerhalb von Live), `TR-oberflaeche-009` (Häfen über die Karte)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Visuelle Belege des Abrechnungsbogens (Sign-off `art-director`), der Hafenwahl und der gesperrten Käufe.

**ADR Governing Implementation**: ADR-0007: Darstellung (§2)
**ADR Decision Summary**: Außerhalb von Live sind alle Primärknöpfe gesperrt; Hausfarbe nur über `identitaet_lesen().hausfarbe_hex`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Belege im Web-Build.

**Control Manifest Rules (this layer)**:
- Required: Hausfarbe nur über die Identitäts-Lesesicht, Rückfall Minze `#40D0B0`.
- Forbidden: Zinnober bei „nicht gedeckt“.
- Guardrail: Messing nur im Karteneinsatz des Bogens.

---

## Acceptance Criteria

- [ ] **AC-37** `eo-bogen.png` **GIVEN** der Abrechnungsbogen nach dem Zeitraffer, **WHEN** aufgenommen, **THEN** ist er Knochenweiß mit Petrol-Text und Petrol-Kopf mit Hausfarben-Kennung, die Karte ist darüber 160 dp als Einsatz sichtbar, und Messing erscheint nur im Einsatz.
- [ ] **AC-38** `eo-hafenwahl.png` **GIVEN** Linie anlegen mit 3 gewählten Häfen und 2 nicht erschlossenen, **WHEN** aufgenommen, **THEN** sind gewählte Häfen mit Ziffer 1 bis 3, nicht erschlossene hohl, und das Sheet ist 240 dp hoch.
- [ ] **Investitionen AC-36** (UI) **GIVEN** der Kern in Nachholen beziehungsweise Pausiert, **WHEN** `in-kauf-gesperrt-nachholen.png` und `in-kauf-gesperrt-pausiert.png` entstehen, **THEN** sind alle Kaufknöpfe gesperrt, und ein Tipp erreicht den Kern nicht (Log unverändert).
- [ ] **Investitionen AC-37** (UI) **GIVEN** den Startzustand, **WHEN** „Linie anlegen“ geöffnet ist und `in-haefen-hohl.png` entsteht, **THEN** sind die Häfen 3 bis 12 hohl und nicht wählbar, die Häfen 1 und 2 wählbar. Bei `kasse` 2 999 999 zeigt `in-kasse-deckt-nicht.png` die Käufe K, H, Kai und Region als nicht gedeckt, ohne Zinnober.

---

## Implementation Notes

- Ziffern und hohle Häfen zeichnet die Karte (karte/story-012); der Beleg zeigt das Zusammenspiel.
- Sign-off für AC-37 durch `art-director` in `production/qa/evidence/eo-bogen-evidence.md`.

---

## Out of Scope

- Story 014: Inhalt des Bogens
- Story 011: Ablauf der Hafenwahl

---

## Files

- `production/qa/evidence/eo-bogen.png`, `eo-hafenwahl.png`, `in-kauf-gesperrt-nachholen.png`, `in-kauf-gesperrt-pausiert.png`, `in-haefen-hohl.png`, `in-kasse-deckt-nicht.png`, `eo-bogen-evidence.md` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: die Screenshots oben in `production/qa/evidence/` und der Sign-off in `production/qa/evidence/eo-bogen-evidence.md`.

**Status**: [x] `production/qa/evidence/story-024-eo-bogen-kaeufe/evidence.md`; Bildabnahme `production/qa/evidence/eo-bogen-evidence.md`

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-011-hafenwahl-linie-anlegen-schiffskauf.md`, `production/epics/entscheidung/story-014-abrechnungsbogen-und-kontor.md`; anderes Epic: `production/epics/karte/story-012-abdeckung-hafenauswahl-hafenwahl-linienfilter.md`; Web-Belege (anderes Epic): `production/epics/web-plattform/story-005-safe-area.md` (bis dahin headless gegen `FestePlattform`)
- Unlocks: None

---

## Stand 2026-12-23

Alle vier Kriterien sind belegt. Der Bogen hat jetzt den Petrol-Kopf mit Kennung, die feste Oberkante `bogen_oben`, die
Petrol-Pille „Weiter“ und seine Einträge ab `daumen_oben` (04f5455c). `art-director` (Agent) gibt AC-37 nach einer Runde
Nachbesserung frei (2f457cf1: Druckzustand, Flucht neben dem Scrollbalken, Hinweis „scrollt“, Nulllinie in Küstenlinie,
Abstand unter dem Dispo-Band). Offen und nicht sperrend: Schriftgröße des Satzes im Dispo-Band, Druckzustand der Einträge
in voller Fläche Knochen-Zwei statt 25 % (UR7), Bild eines gedrückten Eintrags. AC-38: Das Blatt der Hafenwahl war 201 statt 240 dp hoch, während die Karte mit
240 rechnete; es ist jetzt fest `sheet_min` hoch. Die Freigabe durch den Nutzer steht aus.
