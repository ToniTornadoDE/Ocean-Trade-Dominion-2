# Story 031: Lesesicht Rahmen, Schuld und Zustand je Besitzer

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt vom Koordinator; Befund aus ki/005, Voraussetzung für ki/009)

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Regel 13 Lesesicht je Konto; AC-40); `design/gdd/ki-reederei.md` (Regel 5 S8, Formel „Kreditlücke“: `frei_rahmen = max(0, kreditrahmen − schuld)`)
**Requirement**: `TR-wirtschaft-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`WirtschaftLesesicht` trägt Kasse, Schuld, Rahmen und Zustand als Felder nur für das Konto, für das sie gebaut ist (Besitzer 1). Für alle anderen Konten gibt es heute nur `kasse_von`, `deckt_von` und `deckt_betrag`. Die KI (ki/005, Lagebild) braucht für S8 in ki/009 auch Kreditrahmen, Schuld und Zustand von Besitzer 2. TR-wirtschaft-009 verlangt die Lesesicht „je Konto“; diese Story ergänzt die fehlenden Werte nach dem Muster von `kasse_von`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 Lesesichten, §7 Lesewege: KI liest Werte von Besitzer 2 und 0)
**ADR Decision Summary**: Lesesichten tragen nur Werte oder tiefe Kopien; Lesen ändert P und E nicht.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine int64-Rechnung ohne Fließkomma.

**Control Manifest Rules (this layer)**:
- Required: Lesesicht enthält nur Werte oder tiefe Kopien; Lesen ändert P und E nicht
- Forbidden: Fließkomma; Division außer `rund_div` und `ab_div`

---

## Acceptance Criteria

- [x] **AC-1 Werte je Besitzer.** GIVEN Konten für Besitzer 1 und 2 mit verschiedenen `schuld`, Flotten (also verschiedenem `rahmen`) und Kassen (Besitzer 2 im Dispo), WHEN `rahmen_von(b)`, `schuld_von(b)` und `zustand_von(b)` für b = 1 und 2 gelesen werden, THEN liefern sie dieselben Werte wie das Konto selbst (`Konto`-Rahmen aus dem Flottenwert zur Laufzeit, `schuld`, `zustand()`); für b = 1 gleichen sie den Feldern `rahmen`, `schuld` und `zustand`.
- [x] **AC-2 Ohne Konto.** GIVEN kein Konto für Besitzer 3, WHEN die drei Methoden für 3 gelesen werden, THEN liefern sie 0, 0 und `GEDECKT`, wie `kasse_von` ohne Konto 0 liefert; `hat_konto(3)` bleibt falsch.
- [x] **AC-3 Rein.** GIVEN eine gebaute Sicht, WHEN die Methoden mehrfach gelesen werden und eine Kopie verändert wird, THEN ändern sich weder das Konto noch P noch E, und zwei Lesungen sind gleich.

## Implementation Notes

- Neue Dictionaries `rahmen_je_besitzer`, `schuld_je_besitzer`, `zustand_je_besitzer` beim Bau füllen, dort wo `kassen` und `deckung_je_besitzer` gefüllt werden; Methoden `rahmen_von`, `schuld_von`, `zustand_von` neben `kasse_von`.
- Der Rahmen je Besitzer rechnet mit der Flotte des jeweiligen Besitzers zur Laufzeit, wie für Besitzer 1.

## Files

- `src/systeme/wirtschaft/wirtschaft_lesesicht.gd` (und der Bau der Sicht in `src/systeme/wirtschaft/wirtschaft.gd`, falls dort gefüllt)
- `tests/unit/wirtschaft/wirtschaft_lesesicht_je_besitzer_test.gd`

## Dependencies

- Keine offenen. Blockiert: `production/epics/ki/story-009-s8-kreditluecke.md`.

## Test Evidence

Logic: `tests/unit/wirtschaft/wirtschaft_lesesicht_je_besitzer_test.gd` muss grün sein.

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

## Completion Notes

- `WirtschaftLesesicht`: neue Dictionaries `rahmen_je_besitzer`, `schuld_je_besitzer`, `zustand_je_besitzer` und Methoden `rahmen_von`, `schuld_von`, `zustand_von` (0, 0, GEDECKT ohne Konto). Bau in `Wirtschaft.lesesicht_aufbauen` neben `kassen`; Rahmen über `_kreditrahmen(besitzer)` (Flotte zur Laufzeit).
- Belege: AC-1 `test_werte_je_besitzer_gleichen_dem_konto`, AC-2 `test_ohne_konto_liefern_die_methoden_null_und_gedeckt`, AC-3 `test_lesen_ist_rein_und_wiederholbar` in `tests/unit/wirtschaft/wirtschaft_lesesicht_je_besitzer_test.gd` (3 Fälle; zuerst rot, dann grün).
- Eigene Dateien: `src/systeme/wirtschaft/wirtschaft_lesesicht.gd`, `src/systeme/wirtschaft/wirtschaft.gd`.
- Abschluss (Koordinator, 2026-12-20): ohne unabhängiges Review (Limit des Nutzers). Eigene Läufe grün: unit und integration wirtschaft.
