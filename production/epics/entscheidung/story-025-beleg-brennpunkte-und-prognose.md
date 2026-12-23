# Story 025: Beleg Brennpunktliste, Brennpunkt-Sheet, Sonderlagen und Prognose-Zeile

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regel 8 Brennpunktliste und Brennpunkt-Sheet, Regel 16); übernommen aus `design/gdd/brennpunkte-und-massnahmen.md` AC-31, AC-32, AC-33 und `design/gdd/prognose.md` AC-42 (Übertrag aus den Epics Brennpunkte und Prognose)
**Requirement**: `TR-oberflaeche-002`, `TR-oberflaeche-005`; übernommen `TR-brennpunkte-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Retained Screenshots der Brennpunkt-Oberflächen im Web-Build: Liste, Sheet mit gesperrtem Eintrag und Verweis, die drei Sonderlagen und die Prognose-Zeile in Brennpunkt-Sheet, Grundsätze-Blatt und Linien-Panel.

**ADR Governing Implementation**: ADR-0007: Darstellung (§2); ADR-0006: Prognose- und Nachweis-Pipeline (§2)
**ADR Decision Summary**: Prüfen vor dem Zeigen; Prognose nur als Wort aus der aktuellen Anforderungsnummer.
**ADR Version**: ADR-0007 2026-12-11; ADR-0006 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Belege im Web-Build.

**Control Manifest Rules (this layer)**:
- Required: Belege mit `playwright@claude-plugins-official`.
- Forbidden: Zahl, Betrag oder Prozent in der Prognose-Zeile.
- Guardrail: erstes Bild des Sheets ≤ 100 ms nach dem Tipp.

---

## Acceptance Criteria

- [ ] **Brennpunkte AC-31** (UI) **GIVEN** die Lage aus AC-12, **WHEN** `bm-brennpunktliste.png` entsteht, **THEN** zeigt sie genau Engpass(3), FB(1, A) und Leer(C) in dieser Reihenfolge, dazu „und 2 weitere“. Die Liste liegt im unteren Daumenbereich, jede Zeile misst mindestens 44 dp. Ein bearbeiteter Brennpunkt trägt „Maßnahme gesetzt“ (`bm-liste-bearbeitet.png`).
- [ ] **Brennpunkte AC-32** (UI) **GIVEN** FB(1, A) mit gesperrtem „+1 Schiff“ (AC-17) und 3 Maßnahmen im Fenster, **WHEN** das Sheet geöffnet und „Takt dichter“ gewählt wird (`bm-sheet-brennpunkt.png`), **THEN** ist der gesperrte Eintrag nicht wählbar und der Verweis „Schiff kaufen ›“ steht in der Knopfzeile (K6); der gewählte Eintrag trägt einen Umriss von 3 dp in Knochenweiß ohne Füllung (K4) und zeigt in seiner zweiten Zeile die Prognose des Doubles, der Knopf „Maßnahme bestätigen“ ist bedienbar; „Ohne eigenen Nachweis“ steht als unterste Lesezeile des Kopfs (K5); der Verweis auf Investitionen ist sichtbar; das erste Bild des Sheets steht höchstens 100 ms nach dem Tipp, der Messing-Strich im ersten Bild, nachdem das Prognose-Double den ersten Messpunkt geliefert hat, vorher gibt es keinen Strich. Beim gesperrten Eintrag steht der Name mit 40 % Deckkraft und der Grund voll in Knochen-Zwei, ohne Strichmuster (K6).
- [ ] **Brennpunkte AC-33** (UI) **GIVEN** die drei Sonderlagen, **WHEN** `bm-nichts-mehr.png`, `bm-keine-massnahme.png` und `bm-netz-holt-auf.png` entstehen, **THEN** zeigt das erste Sheet „Hier klemmt nichts mehr.“ mit gesperrten Feldern, Verweisen und Primärknopf, und kein Kommando erreicht den Kern (K7); das zweite zeigt nur „Hier hilft gerade keine Maßnahme.“ und den Verweis; das dritte zeigt den gesperrten Knopf mit „Netz holt auf“.
- [ ] **Prognose AC-42** (UI) **GIVEN** der Web-Build mit `PG-1`, und der `Stufen-Double` gibt drei Kandidaten die Endstufen +3 mit lohnt ab 86 400, −2 und 0 vor, **WHEN** das Brennpunkt-Sheet geöffnet und der Lauf fertig ist, **THEN** stehen dort „Plus · groß · lohnt ab morgen“, „Minus · mittel“ und „kaum Wirkung“, ohne Zahl, Betrag oder Prozent. Der Screenshot liegt in `production/qa/evidence/`, ebenso je ein Screenshot vom Grundsätze-Blatt und vom Linien-Panel mit je 1 Zeile.

---

## Implementation Notes

- Lagen „AC-12“ und „AC-17“ aus `design/gdd/brennpunkte-und-massnahmen.md`; `PG-1` aus `design/gdd/prognose.md`.
- Der Beleg `bm-liste-aktualisiert.png` zu Brennpunkte AC-34 (Story 008) entsteht im selben Lauf.

---

## Out of Scope

- Story 008: automatische Tests der Liste und Sonderlagen
- Epic Karte: Freistellung im Fokus (Brennpunkte AC-35)

---

## Files

- `production/qa/evidence/bm-brennpunktliste.png`, `bm-liste-bearbeitet.png`, `bm-liste-aktualisiert.png`, `bm-sheet-brennpunkt.png`, `bm-nichts-mehr.png`, `bm-keine-massnahme.png`, `bm-netz-holt-auf.png`, `pg-zeile-[oberflaeche].png` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: die Screenshots oben in `production/qa/evidence/`.

**Status**: [x] `production/qa/evidence/story-025-eo-brennpunkte/evidence.md`

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-008-brennpunktliste-und-sonderlagen.md`, `production/epics/entscheidung/story-015-grundsaetze-blatt.md`, `production/epics/entscheidung/story-017-linien-panel.md`; Web-Belege (anderes Epic): `production/epics/web-plattform/story-005-safe-area.md` (bis dahin headless gegen `FestePlattform`)
- Unlocks: None

---

## Stand 2026-12-23

Aussehen und Texte: 8a562cd7. Feldname bleibt nach dem Bestätigen stehen: 3ab327d0. Bilder aus Szene und Spiel. Die Grenze
von 100 ms bis zum ersten Bild (AC-32) ist nicht am Bild gemessen.
