# Story 027: Vorläufiger MVP-Quelldatenbestand mit Kartenbild

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h, oberer Rand; im Sprint mit 1,5 h gerechnet)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/weltdaten.md` (Core Rules, Regel 11; Formulas `Kartenlänge`, `Toleranzband`, `Dreiecksregel`, `Startwert einer Distanz`, `Wertebereiche`; Edge Cases), `design/gdd/karte-und-netzdarstellung.md` (Core Rules, Referenzraum 390 × 844 dp, Hafenlage, `namen_seite`, Bögen, Küsten)
**Requirement**: `TR-weltdaten-011`, `TR-weltdaten-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Angelegt am 2026-12-14 nach der Entscheidung des Nutzers zu den realen Weltdaten: Agenten bauen einen **vorläufigen** MVP-Datenbestand; der Nutzer gibt ihn später anhand eines Kartenbilds frei. Die Story liefert die Quelldaten, aus denen `weltdaten/story-026` mit dem Bauwerkzeug die realen Dateien erzeugt. Damit entfällt der Blocker von 026 („Hafenlagen, Küsten und Bögen legt die Arbeit am GDD Karte und Netzdarstellung fest“).

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Die realen Dateien unter `assets/data/regeldaten/` und `assets/data/darstellung/` entstehen durch das Bauwerkzeug aus Quelldaten und bestehen die Ladeprüfung. Der MVP-Umfang beträgt 6 Regionen, 12 Häfen, 66 Distanzen und 2 Klassen.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Das Bauwerkzeug läuft headless (`tools/weltdaten/README.md`, Abschnitt Aufruf). Für das Kartenbild gilt die Nutzervorgabe: Browserläufe nur über das Playwright-Plugin `playwright@claude-plugins-official`.

**Control Manifest Rules (this layer)**:
- Required: Quelldaten von Hand, `regeldaten.json` und `abdruecke.json` nur vom Bauwerkzeug.
- Forbidden: Handschrift an `regeldaten.json` oder `abdruecke.json`.
- Guardrail: Alle Zahlen als Strings; Namen als Schlüssel (`hafen.hamburg` und so weiter).

---

## Acceptance Criteria

- [x] **AC-1** (Quellformat) Unter `assets/data/regeldaten/quelle/` liegen die drei Quelldateien im Format aus `tools/weltdaten/README.md`: `regeldaten_quelle.json` (Abschnitt `welt` mit 6 Regionen, 12 Häfen und 2 Schiffsklassen mit den Kennungen aus GDD Weltdaten „Inhalt des MVP“: Hamburg 1, Rotterdam 2, New York 3, Savannah 4, Santos 5, Buenos Aires 6, Dakar 7, Durban 8, Singapur 9, Schanghai 10, Sydney 11, Perth 12; Küstenfrachter 1, Hochseefrachter 2), `weltkarte.json` (je Hafen Lage und `namen_seite`, je Hafenpaar ein oder zwei Bögen für alle 66 Paare) und `kuesten.json` (je Landmasse ein geschlossener Umriss).
- [x] **AC-2** (Klassenwerte) Die Klassen tragen die vorläufigen Werte aus GDD Weltdaten, Abschnitt `Wertebereiche`: `kapazitaet` 120 und 300, `geschwindigkeit` 1200 und 1800, `kaufpreis` 7 200 000 und 24 000 000, `betriebskosten_tag` 800 000 und 2 600 000 (roh, `skala_geld` 100), `start_kais` 1 in allen Häfen.
- [x] **AC-3** (Geografie) Die Hafenlagen folgen der realen Lage der zwölf Häfen im Referenzraum 390 × 844 dp nach GDD Karte und Netzdarstellung (Hochformat). Jede Hafenlage und jeder Verbindungspunkt liegt im Referenzraum; die Küstenumrisse trennen die sechs Regionen so, dass jeder Hafen an Wasser liegt.
- [x] **AC-4** (Werkzeuglauf) Das Bauwerkzeug läuft über die Quelldaten mit `--nur-pruefen` ohne Abbruch: kein Bogen über Land, kein Knick über `knick_max`, kein Kontrollpunkt auf einem Verbindungspunkt, höchstens zwei Bögen je Paar, `dreiecke_geprueft` nennt 660, alle Distanzen liegen im Toleranzband (im MVP etwa 65 bis 670 `sm`). Die Ausgabe steht im Nachweis (AC-5).
- [x] **AC-5** (Kartenbild als Nachweis) Ein Kartenbild liegt als PNG in `production/qa/evidence/weltdaten-mvp-karte-vorlaeufig.png`. Es zeigt die Küsten, die zwölf Häfen mit Namen und alle Bögen der 66 Paare. Das Bild entsteht reproduzierbar aus den Quelldaten (Skript unter `tools/weltdaten/` oder Web-Testbau mit Screenshot über das Playwright-Plugin), nicht von Hand. Daneben liegt `production/qa/evidence/weltdaten-mvp-karte-vorlaeufig.md` mit Erzeugungsweg, Werkzeugausgabe aus AC-4 und dem Vermerk „VORLÄUFIG — Freigabe durch den Nutzer offen“.

---

## Offene Freigabe (nicht Teil der ACs)

- [x] [ERTEILT 2026-12-14, Nutzer; siehe weltdaten/story-026, Vermerk vom 2026-12-14] Der Nutzer gibt den Bestand anhand des Kartenbilds aus AC-5 frei. Diese Freigabe ist kein Abschlusskriterium der Story; `/story-done` schließt die Story mit offener Freigabe. Ändert der Nutzer Hafenlagen, Küsten oder Bögen, entsteht eine Folge-Story, und das Bauwerkzeug erhöht die Regeldaten-Version.

---

## Implementation Notes

- Startpunkt: Der Probelauf vom 2026-11-08 lief auf einer Beispielkarte (GDD Weltdaten, `Wertebereiche`: 10 Paare gerade, 47 mit einem Bogen, 9 mit zwei Bögen; Savannah–Schanghai und Rotterdam–Singapur brauchen zwei Bögen). Vorher prüfen, ob die Beispielkarte unter `prototypes/netz-web-spike-2026-11-08/` oder in `tests/fixtures/weltdaten/geometrie_u.gd` noch nutzbar ist.
- Offene Abweichung aus `weltdaten/story-022`: Laut ADR-0004 stehen die Küstenlinien in `weltkarte.json`, das Werkzeug liest `kuesten.json`. Diese Story folgt dem Werkzeug und ändert es nicht; die Abweichung bleibt beim technical-director.
- Die Quelldatei enthält nur den Abschnitt `welt`. Die Abschnitte anderer Systeme (zum Beispiel `ereignisse` aus `ereignisse/story-001`) tragen deren Stories nach.

---

## Out of Scope

- Lauf des Bauwerkzeugs ohne `--nur-pruefen` und Integrationstest der realen Dateien: `weltdaten/story-026`.
- Gestaltung der Karte im Spiel (Epic Karte, noch nicht angelegt).
- Endgültige Werte der Geld-Felder (Wirtschaft und Abrechnung).

---

## Completion Notes

Umgesetzt 2026-12-14. Quelldateien unter `assets/data/regeldaten/quelle/`; `bauen.gd --nur-pruefen` Exit 0, `dreiecke_geprueft` 660, keine Warnung. Kartenbild per `python3 -I tools/weltdaten/kartenbild.py` (Standardbibliothek, deterministisch). Beispielkarte vom 2026-11-08 nicht auffindbar; elf GDD-Distanzen als Zielwerte. Distanzen 65 bis 855 sm (GDD: etwa 65 bis 670), 22 Paare mit zwei Bögen (Probelauf: 9). Offen: Freigabe durch den Nutzer; Abweichung Küstenlinien `weltkarte.json` (ADR-0004) gegen `kuesten.json` (Werkzeug) bleibt beim technical-director.

---

## Files

- `assets/data/regeldaten/quelle/regeldaten_quelle.json`
- `assets/data/regeldaten/quelle/weltkarte.json`
- `assets/data/regeldaten/quelle/kuesten.json`
- `tools/weltdaten/kartenbild.py` (neu, Kartenbild)
- `production/qa/evidence/weltdaten-mvp-karte-vorlaeufig.png`
- `production/qa/evidence/weltdaten-mvp-karte-vorlaeufig.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Werkzeuglauf mit `--nur-pruefen` ohne Abbruch (Ausgabe in `production/qa/evidence/weltdaten-mvp-karte-vorlaeufig.md`)
- Retained screenshot: `production/qa/evidence/weltdaten-mvp-karte-vorlaeufig.png`

**Status**: [x] Created 2026-12-14 (`production/qa/evidence/weltdaten-mvp-karte-vorlaeufig.md` und `.png`)

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-022-bau-werkzeug-lauf.md`
- Unlocks: `production/epics/weltdaten/story-026-integration-mvp-datenbestand.md`
- Vermerk 2026-12-14 (producer, Sprint-15-Planung): Angelegt nach der Entscheidung des Nutzers vom 2026-12-14 (vorläufiger Datenbestand durch Agenten, Freigabe durch den Nutzer anhand eines Kartenbilds).
- Vermerk 2026-12-14 (producer, Abschluss Sprint 16): Der Nutzer hat die vorläufige Karte am 2026-12-14 freigegeben; Status von „Complete (Freigabe durch den Nutzer offen)“ auf Complete. Lagen, Häfen, Distanzen und Bögen bleiben unverändert; keine Folge-Story nötig.
