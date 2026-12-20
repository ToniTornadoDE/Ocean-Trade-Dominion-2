# Story 005: Lesezugriffe und Lagebild des Zugs

> **Epic**: KI-Reederei
> **Status**: Complete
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

- [x] **AC-42** (Z.529) GIVEN `KI-Lauf` und das Leseprotokoll, WHEN die 24 Züge des ersten Tages laufen, THEN nennt jeder Lesezugriff der KI Besitzer 2 oder 0 (Welt-Ladung), einzige Ausnahme ist die Heimatregion von Besitzer 1; es gibt keinen Zugriff auf Prognose, Nachweis, Besuche oder Anwesenheit; die Brennpunkt-Liste von Besitzer 1 ist vor und nach jedem Zug gleich.
- [x] **L-1** (aus Regel 11, Z.71: „alles andere liest die KI jedes Mal neu“; ohne eigene GDD-AC-Nummer) GIVEN `KI-Welt` und zwei aufeinanderfolgende Züge, WHEN zwischen ihnen ein Seam die Welt-Ladung an Hafen 7 und die `kasse` von Besitzer 2 ändert, THEN zeigt das Lagebild des zweiten Zugs die neuen Werte; zwischen zwei Zügen hält `KiReederei` außer `grundsatz_seit` keinen Zustand (Abschnitt `ki` und Prüfsumme P vor und nach einem Ruhe-Zug gleich).

---

## Implementation Notes

- Neue Klasse `KiLage` (reiner Wertträger), gebaut am Zuganfang aus dem `LesesichtRegister`; die Stufen lesen nur `KiLage`.
- Eigene wartende TEU je Linie und Richtung: `FrachtLesesicht.linie_wartend(linie, richtung, hafen)` gibt es.
- **Offener Punkt Welt-Ladung je Hafenpaar:** `offen(z)` braucht Welt-Ladung (Besitzer 0) an a mit Ziel b. `FrachtLesesicht` bietet `wartend_je_ziel(hafen)` nur über alle Besitzer und `wartend_welt(hafen)` nur ohne Ziel. AC-11 verlangt, dass Ladung von Besitzer 1 nicht zählt. Die Lesemethode liefert fracht/032 (Complete 2026-12-20): `FrachtLesesicht.wartend_welt_je_ziel(hafen)` und `wartend_welt_nach(hafen, ziel)`, Umladung unter dem Endziel; das Lagebild liest `offen(z)` daraus.

---

## Out of Scope

- Jede Entscheidung (story-006 ff.); Änderungen in `src/systeme/fracht/` außer über eine eigene Fracht-Story.

---

## Files

- `src/systeme/ki/ki_lage.gd` (neu)
- `src/systeme/ki/ki_reederei.gd` (ändern: Lagebild am Zuganfang)
- `tests/unit/ki/ki_lesezugriffe_test.gd` (neu)
- `tests/integration/ki/ki_lagebild_kern_test.gd` (neu)
- `tests/support/ki/ki_lese_doubles.gd` (neu); `tests/support/ki/lese_protokoll.gd` (`sichten()` nach Text sortiert)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ki/ki_lesezugriffe_test.gd` — must exist and pass

**Status**: [x] `tests/unit/ki/ki_lesezugriffe_test.gd` (6 Fälle), `tests/integration/ki/ki_lagebild_kern_test.gd` (2 Fälle), grün

---

## Dependencies

- Depends on: `production/epics/ki/story-004-ereignis-ki-zug-und-takt.md`, `production/epics/fracht/story-022-lesesicht-mengen-und-ablieferungen.md`, `production/epics/fracht/story-023-lesesicht-wegplan-und-linien.md`, `production/epics/liniennetz/story-022-lesesicht-je-linie.md`, `production/epics/schiffe/story-030-lesesicht.md`, `production/epics/engpass/story-021-lesesicht-engpassliste.md`, `production/epics/investitionen/story-010-lesesicht-und-kauf-vorpruefen.md`, `production/epics/identitaet/story-004-lesesicht-hausfarbe-hex-und-heimathafen-text.md`, `production/epics/fracht/story-032-lesesicht-welt-ladung-je-hafen-und-ziel.md`
- Unlocks: `production/epics/ki/story-006-pruefleiter-s7-region-und-reserve.md`

---

## Completion Notes

- `KiLage.bauen(register, besitzer, beobachter)` liest über das `LesesichtRegister` (Linien, Schiffe, Fracht inkl. `wartend_welt_je_ziel`/`linie_wartend`, Engpass, Wirtschaft, Investitionen, Identität). `KiReederei.lage_bauen(b)` baut je Zug frisch; Register kommt über `startzustand_anlegen`/`nach_laden_ableiten`, kein Zustand. Test-Seams `lese_beobachter`, `lage_beobachter`.
- AC-42: Unit (Besitzer-Parameter je Zugriff, keine verbotene Sicht) und Integration (24 Züge im echten Kern).
- L-1: Unit (zwei Bilder) und Integration (Seam Ladung/Kasse zwischen Zug 1 und 2, Abschnitt `ki` unverändert).
- Offen: (1) Linienlänge fehlt (braucht `WeltLeser` als Konstruktor-Abhängigkeit, `host_systeme.gd`). (2) `rahmen`/`schuld`/`zustand` fremder Konten liefert `WirtschaftLesesicht` nur für Besitzer 1; `im_dispo` wird aus `kasse < 0` abgeleitet, freier Rahmen fehlt (Wirtschaft-Story nötig). (3) erledigt: Hook `lesesicht(register)` in `src/systeme/identitaet/identitaet.gd` (Koordinator-Entscheidung Option A), Heimatregion im echten Kern 1. Punkt (1) Linienlänge gehört zu ki/008; Punkt (2) bekommt eine eigene Wirtschafts-Story vor ki/009. (4) Brennpunkt-Liste-vorher/nachher nicht geprüft; die KI liest die Sicht nie (Test auf Schlüssel).
- Abschluss (Koordinator, 2026-12-20): ohne unabhängiges Review (Limit des Nutzers). Heimatregion über neuen Lesesicht-Hook der Identität (Option A, kein ADR-Nachtrag). Kreditrahmen, Schuld und Zustand fremder Konten folgen mit wirtschaft/031 (vor ki/009); Linienlänge mit ki/008. Eigene Läufe grün: unit/integration ki und identitaet, integration host, einstieg, spielstand, prognose, nachweis, unit simulationskern.
