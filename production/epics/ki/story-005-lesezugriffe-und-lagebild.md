# Story 005: Lesezugriffe und Lagebild des Zugs

> **Epic**: KI-Reederei
> **Status**: Blocked — BLOCKED: Fracht hat keine Lesemethode „Welt-Ladung je Hafen und Ziel“ (Besitzer 0 an a mit Ziel b); `FrachtLesesicht.wartend_je_ziel` zählt alle Besitzer, `wartend_welt` hat kein Ziel. Braucht eine Story im Epic Fracht und Nachfrage. Lösung angelegt: `production/epics/fracht/story-032-lesesicht-welt-ladung-je-hafen-und-ziel.md`.
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/ki-reederei.md` (Regel 8; Interactions with Other Systems Z.84–97; Edge Case „Heimatregion des Spielers leer“; AC-42 Z.529; Regel 11 Z.71)
**Requirement**: `TR-ki-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Zug liest jedes Mal neu und hält nichts außer `grundsatz_seit`. Diese Story baut das Lagebild, das die Prüfleiter liest: eigene Linien (`haefen`, `takt_s`, `lage`, `schiffe_bedarf`, Länge), freie und zugeteilte Schiffe, Welt-Ladung je Hafenpaar, eigene wartende TEU je Linie und Richtung, eigene Engpassliste mit Grund, Schwere und `kais`, `kasse`/Zustand/freier Rahmen, erschlossene Regionen und Preise, und aus `identitaet_lesen()` nur `heimatregion` von Besitzer 1. Nichts aus Brennpunkten, Prognose, Nachweis, Ereignis-Lesesicht, Besuchen oder Anwesenheit.

**ADR Governing Implementation**: ADR-0005 (§3 Lesesichten, §7 Lesewege); ADR-0008 (Leseprotokoll als Test-Seam)
**ADR Decision Summary**: Fachsysteme lesen fremde Zustände nur über Lesesichten am `LesesichtPort`; die Tabelle „Lesewege“ legt je Leser fest, was er lesen darf. Die KI liest aus der Identität nur `heimatregion`.
**ADR Version**: ADR-0005 2026-12-11; ADR-0008 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Lesesichten als tiefe Kopien (`duplicate(true)`/`duplicate_deep()`), nie über den Aufruf hinaus halten; Packed-Array-Element schreiben ruft keinen Setter (4.7).

**Control Manifest Rules (Core Layer)**:
- Required: Leserechte je Leser nach ADR-0005 §7; KI liest nur `heimatregion` aus `identitaet_lesen()` — Z.338.
- Forbidden: Die KI liest nicht die Brennpunkt-Lesesicht (sie liest Engpass und Grundsätze direkt).

---

## Acceptance Criteria

*Aus `design/gdd/ki-reederei.md`, auf diese Story zugeschnitten:*

- [ ] **AC-42** (Z.529) GIVEN `KI-Lauf` und das Leseprotokoll, WHEN die 24 Züge des ersten Tages laufen, THEN nennt jeder Lesezugriff der KI Besitzer 2 oder 0 (Welt-Ladung), einzige Ausnahme ist die Heimatregion von Besitzer 1; es gibt keinen Zugriff auf Prognose, Nachweis, Besuche oder Anwesenheit; die Brennpunkt-Liste von Besitzer 1 ist vor und nach jedem Zug gleich.
- [ ] **L-1** (aus Regel 11, Z.71: „alles andere liest die KI jedes Mal neu“; ohne eigene GDD-AC-Nummer) GIVEN `KI-Welt` und zwei aufeinanderfolgende Züge, WHEN zwischen ihnen ein Seam die Welt-Ladung an Hafen 7 und die `kasse` von Besitzer 2 ändert, THEN zeigt das Lagebild des zweiten Zugs die neuen Werte; zwischen zwei Zügen hält `KiReederei` außer `grundsatz_seit` keinen Zustand (Abschnitt `ki` und Prüfsumme P vor und nach einem Ruhe-Zug gleich).

---

## Implementation Notes

- Neue Klasse `KiLage` (reiner Wertträger), gebaut am Zuganfang aus dem `LesesichtRegister`; die Stufen lesen nur `KiLage`.
- Eigene wartende TEU je Linie und Richtung: `FrachtLesesicht.linie_wartend(linie, richtung, hafen)` gibt es.
- **Offener Punkt Welt-Ladung je Hafenpaar:** `offen(z)` braucht Welt-Ladung (Besitzer 0) an a mit Ziel b. `FrachtLesesicht` bietet `wartend_je_ziel(hafen)` nur über alle Besitzer und `wartend_welt(hafen)` nur ohne Ziel. AC-11 verlangt, dass Ladung von Besitzer 1 nicht zählt. Nötig ist eine Lesemethode „Welt-Ladung je Hafen und Ziel“ in Fracht (Epic Fracht und Nachfrage, nicht in `src/systeme/ki/`); bis dahin ist diese Story und story-008 auf diese Ergänzung angewiesen.

---

## Out of Scope

- Jede Entscheidung (story-006 ff.); Änderungen in `src/systeme/fracht/` außer über eine eigene Fracht-Story.

---

## Files

- `src/systeme/ki/ki_lage.gd` (neu)
- `src/systeme/ki/ki_reederei.gd` (ändern: Lagebild am Zuganfang)
- `tests/unit/ki/ki_lesezugriffe_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ki/ki_lesezugriffe_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/ki/story-004-ereignis-ki-zug-und-takt.md`, `production/epics/fracht/story-022-lesesicht-mengen-und-ablieferungen.md`, `production/epics/fracht/story-023-lesesicht-wegplan-und-linien.md`, `production/epics/liniennetz/story-022-lesesicht-je-linie.md`, `production/epics/schiffe/story-030-lesesicht.md`, `production/epics/engpass/story-021-lesesicht-engpassliste.md`, `production/epics/investitionen/story-010-lesesicht-und-kauf-vorpruefen.md`, `production/epics/identitaet/story-004-lesesicht-hausfarbe-hex-und-heimathafen-text.md`; Fracht-Ergänzung „Welt-Ladung je Hafen und Ziel“ (noch ohne Story)
- Unlocks: `production/epics/ki/story-006-pruefleiter-s7-region-und-reserve.md`
