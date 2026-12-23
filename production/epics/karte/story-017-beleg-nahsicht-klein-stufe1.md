# Story 017: Beleg Nahsicht, kleines Gerät, Stufe-1-Dichte und Treffer auf KI-Linie

> **Epic**: Karte und Netzdarstellung
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regeln 6, 10; Edge Cases „Platz“; AC-30, AC-31, AC-32); übertragen aus `design/gdd/ki-reederei.md` AC-47 (KI-Epic, „An dieses Epic verwiesen“)
**Requirement**: `TR-karte-006` (Ergebnis der Platzwahl), `TR-karte-008` (Treffer „fremde Linie“)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bildbelege für Nahsicht, ein kleines Gerät und dichte Netze. KI-Reederei AC-47 prüft die Infokarte „Südkreuz“; die zeigt System 17 (EO). Der Anteil der Karte ist der Treffer „fremde Linie“ (Story 008) und dass in der Karte kein Element mit der Rolle `button` liegt. Den vollen Beleg nimmt diese Story auf, sobald die Infokarte der EO steht.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1, §6)
**ADR Decision Summary**: Ergebnis der Platzwahl gleicht dem Lauf am Stück; Treffer liest aus dem Snapshot des Bildes und meldet nur das Ziel.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Web-Build; Rolle `button` über den Accessibility-Baum (AccessKit, 4.5) — ob Playwright ihn im Web sieht, beim Bau prüfen (ADR-0009 §10).

**Control Manifest Rules (this layer)**:
- Forbidden: Referenz auf `KommandoPort`.

---

## Acceptance Criteria

- [x] **AC-30** `kn-nah.png` **GIVEN** Nahsicht Europa, **WHEN** aufgenommen, **THEN** sind Zeichen und Schrift gleich groß wie in `kn-ruhe.png`.
- [x] **AC-31** `kn-klein.png` **GIVEN** `KN_M` auf 320 × 568, **WHEN** aufgenommen, **THEN** zeigen Hamburg und Rotterdam je einen Ring und die Ziffer.
- [x] **AC-32** `kn-stufe1.png` **GIVEN** `KN_S1` mit 3 Engpässen, **WHEN** aufgenommen, **THEN** steht jede Marke, kein Name überdeckt eine Route, einen Ring oder eine Marke, und gekürzte Namen sind im Protokoll aufgelistet.
- [x] **KI-Reederei AC-47** (UI) **GIVEN** denselben Zustand, **WHEN** eine KI-Linie angetippt wird, **THEN** zeigt die Infokarte „Südkreuz“, die Hafenfolge „Santos – Dakar“, Takt und Schiffszahl und wörtlich „Fremde Linie. Keine Maßnahmen, keine Prognose. Welt-Ladung lädt, wer zuerst kommt.“; Playwright zählt in der Karte 0 Elemente mit der Rolle `button`. Nachweis: `production/qa/evidence/ki-reederei-infokarte-[datum].png`.

---

## Implementation Notes

- AC-30 vergleicht Strichstärken und Schriftgröße mit `kn-ruhe.png` aus Story 016.
- Protokoll der gekürzten Namen aus der Platzwahl (Story 005) in die Evidence-Datei übernehmen.
- AC-47: Karte meldet Treffer „fremde Linie“ mit `quelle`; Infokarte und Text liefert die EO. Ohne EO-Infokarte bleibt AC-47 offen; die Karten-Hälfte (Treffer, 0 Buttons in der Karte) wird vorab belegt.
- Sign-off `art-director` in der Evidence-Datei.

---

## Out of Scope

- Entscheidungs-Oberfläche: Infokarte der fremden Linie

---

## Files

- `production/qa/evidence/kn-nah.png`, `kn-klein.png`, `kn-stufe1.png`, `karte-017/ki-reederei-infokarte-santos-dakar-2026-12-23.png` (neu)
- `production/qa/evidence/karte-017-evidence.md` (neu, mit Sign-off und Namensprotokoll)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: die Screenshots oben in `production/qa/evidence/` + Sign-off in `production/qa/evidence/karte-017-evidence.md`.

**Status**: [~] `production/qa/evidence/karte-017-evidence.md`; alle ACs belegt, Bildabnahme offen

---

## Dependencies

- Depends on: `production/epics/karte/story-016-beleg-ruhebild-und-fokus.md`, `production/epics/karte/story-010-nahsicht-welt-und-bildmass.md`, `production/epics/karte/story-008-treffer.md`
- Depends on (anderes Epic): Infokarte der fremden Linie im Epic Entscheidungs-Oberfläche (für AC-47)
- Unlocks: None

---

## Completion Notes

**Stand**: 2026-12-22
**Nachtrag 2026-12-22 (Auftrag A)**: AC-31 erfüllt. Neu `EbeneHafen` (`src/anzeige/karte/ebene_hafen.gd`): Taktringe an
Wendehäfen eigener Linien (Anzahl = höchste `abfahrten_je_tag`, Rückfall `86400 / takt_s`, sonst 1), Ring plus Ziffer bei
`ring_einzeln`, Stundenmarken nach `max(1, rund_div(schiffe_bedarf, 2))` mit 8-dp-Grenze im Bild. Neue Werte in `karte.json`:
`taktring_strich`, `taktring_luft`, `kern_ring_luft`, `stundenmarke_l`, `stundenmarke_strich`, `stundenmarke_min`.
`EbeneLinien.Route` trägt `abfahrten_je_tag`, `takt_s`, `schiffe_bedarf`. Platzwahl-Eingabe neu `strecken` (fremde
Routenstücke) und Viererstapel benachbarter Wendehäfen als Hindernis. Fixtures `KN_M` und `KN_S1` in
`tests/fixtures/karte/kn_s1.gd`; `FakeLinien.linie_dazu` mit optionalen Abfahrten und Bedarf. Tests
`tests/unit/karte/karte_taktringe_test.gd` (6). Beleg `kn-klein.png`, `karte-017/kn-ringe.png`. AC-32: Test vorbereitet,
rot bis zum Ausweichen der Platzwahl (Auftrag C).

**Nachtrag 2026-12-22 (Auftrag C)**: AC-32 erfüllt. `kn-stufe1.png` mit Protokoll der gekürzten Namen (7 von 25);
Headless-Test grün (Name gegen Route, Ring, Marke und andere Namen). Platzwahl weicht nach Stufen aus (Story 026), Namen
werden in ihrer Form gezeichnet, früher gerechnete Häfen belegen ihre Plätze. Belege in `karte-017-evidence.md`.

**Verdict**: BLOCKED (bleibt In Progress). ACs 3/4: AC-30, AC-31, AC-32 erfüllt; KI-Reederei AC-47 offen (EO-Beleg).
- AC-30: `kn-nah.png` (Route `?szene=karte_zeichenliste&fall=r17_nah`, Fall in `tests/web/karte/karte_ruhebild_beleg.gd`);
  Strich und Größe je Ebene und Form in Übersicht und Nahsicht gleich (Konsolenzeile `KARTE_MASSE`).
- KI AC-47, Karten-Hälfte: 0 Elemente mit Rolle `button` in der Karte (Playwright); Treffer „fremde Linie“ aus Story 008.
  Die Infokarte steht in der EO, ein Web-Beleg mit Karte, EO und KI-Linie fehlt: offen.
- Offen: AC-32 (Namen über Routen und Stapeln in `KN_S1`), Sign-off
  `art-director`. Keine Code-Änderung am Spiel in dieser Story; Karte-Suiten 199 Tests, Exit 0.

**Nachtrag 2026-12-23** (gilt vor dem älteren Verdict oben): Bilder neu aufgenommen. KI AC-47 erfüllt: Die Infokarte nennt seit 4484bc4b die Reederei; Beleg nach einem Tipp auf Santos – Dakar, 0 Elemente mit der Rolle `button`. Alle vier ACs belegt, offen ist nur die Bildabnahme durch einen Menschen. Status „In Review“.
