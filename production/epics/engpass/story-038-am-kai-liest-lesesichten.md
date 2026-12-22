# Story 038: Grundsatz Am Kai liest Takt und Lösch-Menge aus den Lesesichten

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-22

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regeln 7 und 8, Edge Cases „Takt wechselt“ und „leeres Schiff“, AC-16)
**Requirement**: `TR-engpass-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Befund: Story 013 baute die Ordnungen mit einer Quelle, die nur Tests setzten; die Anbindung an die Lesesichten blieb offen. Im Spiel lieferten Takt und Lösch-Menge deshalb für jedes Schiff 0. `dichter_takt` und `wenig_arbeit` ordneten wie `zuerst_da`, die Wahl des Spielers blieb ohne Wirkung.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§1 „Keine Setzmethode des Hosts“, §3 `LesesichtRegister`, §8 Zeile Engpass → Liniennetz)
**ADR Decision Summary**: Mitten in der Rechnung liest ein System über das `LesesichtRegister` seines Verlaufs; jede Fork-Kopie hat ihr eigenes. Eine Sicht gilt nur für den Aufruf und wird nicht aufbewahrt.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

---

## Acceptance Criteria

- [x] **AC-1** GIVEN der echte Host nach der Gründung und die Lage aus GDD AC-16, WHEN der Spieler `zuerst_da`, `dichter_takt` oder `wenig_arbeit` wählt, THEN folgen Lesesicht und Zuweisung S1, S3, S2 beziehungsweise S3, S2, S1 beziehungsweise S2, S3, S1, im Hauptverlauf und in der Prognose-Kopie. Der Test ist vorher rot.
- [x] **AC-2** GIVEN eine Kopie für Prognose oder Kontrollverlauf, WHEN sich nur in ihr Takt oder Posten ändern, THEN ändert sich nur ihre Folge; Hauptverlauf und Vorlage behalten ihre.
- [x] **AC-3** GIVEN eine fehlende Lesesicht, WHEN `dichter_takt` oder `wenig_arbeit` wählt, THEN ordnen `anfrage_t` und `quelle`, und E steigt je Wahl um 1. `zuerst_da` und eine Reede mit einem Schiff lesen keine Lesesicht.
- [x] **AC-4** Bei `zuerst_da` ändert sich nichts: Die Prüfsumme nach 48 Stunden mit den Produktionsdaten ist dieselbe wie vor der Änderung.

---

## Implementation Notes

- `Engpass.RegisterOrdnung` nach dem Muster von `Engpass.RegisterQuelle` (Story 036). Sie lebt nur für eine Wahl und liest jede Sicht höchstens einmal.
- `SchiffeLesesicht.loesch_menge(schiff, hafen)` ist neu: Summe der Posten mit Ausstieg am Hafen.
- `Engpass.ordnung_quelle_setzen` bleibt als Test-Naht.

---

## Out of Scope

- Neue Regeln oder Texte zum Grundsatz Am Kai

---

## Files

- `src/systeme/engpass/engpass.gd`, `src/systeme/engpass/engpass_ordnung.gd`, `src/systeme/schiffe/schiffe_lesesicht.gd`
- `tests/integration/host/host_grundsatz_am_kai_test.gd`, `tests/unit/engpass/engpass_ordnung_register_test.gd`

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/host/host_grundsatz_am_kai_test.gd` — must exist and pass

**Status**: [x] Created, 5 Fälle grün; dazu 4 Fälle in `engpass_ordnung_register_test.gd`

---

## Dependencies

- Depends on: `production/epics/engpass/story-013-grundsatz-am-kai-ordnung.md`, `production/epics/engpass/story-036-quelle-wartend-b-an-fracht-lesesicht.md`, `production/epics/simulationskern/story-075-kontrollverlauf-eigene-systeme.md`
- Unlocks: None

---

## Completion Notes

**Completed**: 2026-12-22
**Criteria**: 4/4 passing

- Vor der Änderung: `dichter_takt` und `wenig_arbeit` lieferten im Host S1, S3, S2, die Folge von `zuerst_da`; 4 von 5 Fällen rot.
- Danach: 1768 Fälle grün (Engpass, Schiffe, Simulationskern, KI, Prognose, Web, Einstieg, sechs weitere Host-Dateien, Fracht-Determinismus), gerechnet in einer sauberen Kopie von `1d420138`.
- AC-4: Prüfsumme nach 48 Stunden 2769134977164628046, gleich wie auf `0645c938`. Die KI lässt Am Kai immer auf `zuerst_da`.
- Laufzeit je Wahl bei 4 Linien, 6 Schiffen und 3 Wartenden, headless auf einem ausgelasteten Rechner: `zuerst_da` 43 µs, `wenig_arbeit` 505 µs, `dichter_takt` 3748 µs. Der Bau der Liniennetz-Sicht macht den Unterschied; dieselbe Sicht baut Schiffe im Rückruf `kai_zugewiesen` ohnehin. Auf einem Telefon nicht gemessen.
- Eine Linie ohne bekannten Takt ordnet bei `dichter_takt` hinten (Regel aus Story 013).
