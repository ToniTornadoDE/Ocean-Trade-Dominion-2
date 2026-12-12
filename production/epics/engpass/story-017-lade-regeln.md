# Story 017: `lade_regeln` für Fracht

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regeln 10 bis 12, Tabelle Beim Laden und Bei Stau; Formulas `kurz_teu`; AC-20 Teil Engpass)
**Requirement**: `TR-engpass-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`lade_regeln(besitzer, hafen)` ist der lesende Aufruf von Fracht in `ladung_holen`. Er liefert genau drei Felder: die Wahl Beim Laden (`aelteste`, `direkt`, `wertvoll`), die Höchstmenge (`kurz_teu` oder `KEINE`) und `umstieg_grenze_teu`. Die Höchstmenge ist `kurz_teu`, wenn die Wahl Bei Stau `kurz_laden` ist und zu Beginn der Liegezeit mindestens ein Schiff desselben Besitzers in der Warteschlange dieses Hafens wartet; sonst `KEINE`. Die Bremse prüft Fracht bei jedem Aufruf gegen die aktuelle Kette; Engpass hält keinen Bremszustand. Das Streichen von Welt-Ladung, die Ordnung und das Füllen bis `min(frei, Höchstmenge)` macht Fracht.

**Schnittstelle zum Fracht-Double.** Fracht Story 019 (`production/epics/fracht/story-019-ladung-holen-regeln-und-teilen.md`) baut ein `EngpassApi`-Double mit „Streichen, Ladefolge und Höchstmenge“. Dieses Epic liefert Wahl, Höchstmenge und Grenze; „Streichen“ ist dort die Anwendung von `umstieg_grenze_teu` durch Fracht. Das Double von Fracht muss dieselben drei Felder zurückgeben (siehe offene Punkte im Bericht).

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Matrix Fracht → Engpass)
**ADR Decision Summary**: Fracht darf `lade_regeln` über die `EngpassApi` lesend rufen; mehr als die Matrix erlaubt ist verboten. Lesende Aufrufe ändern weder Zustand noch Zähler.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen. Der Rückgabewert ist ein Wertobjekt (`RefCounted`) mit `int` und `StringName`, kein Dictionary.

**Control Manifest Rules (this layer)**:
- Required: lesend und wirkungsfrei; ein Aufruf je `ladung_holen`
- Forbidden: gespeicherter Bremszustand; konkrete Klasse von Engpass in Fracht
- Guardrail: Rückgabe enthält nur Werte, keine Referenzen auf Zustandsobjekte

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-20 (Teil `lade_regeln`)** GIVEN `kurz_laden` und S9 wartet an Hafen 2, WHEN `lade_regeln(1, 2)` gelesen wird, THEN ist die Höchstmenge 60; bei `voll_laden` oder ohne Wartenden desselben Besitzers `KEINE`.
- [ ] GIVEN Wahl `wertvoll` oder `direkt` des Besitzers, WHEN `lade_regeln` gelesen wird, THEN steht sie im Feld Wahl, und `umstieg_grenze_teu` ist der Wert der Regeldaten.
- [ ] GIVEN ein Aufruf, WHEN `lade_regeln` läuft, THEN sind P, E und die Protokolle vor und nach dem Aufruf gleich; ein zweiter Aufruf nach geänderter Warteschlange liefert den neuen Wert.
- [ ] GIVEN ein Wartender von Besitzer 2 an Hafen 2, WHEN `lade_regeln(1, 2)` gelesen wird, THEN zählt er nicht für Besitzer 1.

---

## Implementation Notes

- Wertobjekt `LadeRegeln` mit `wahl: StringName`, `hoechstmenge_teu: int` (`KEINE` als benannte Konstante), `umstieg_grenze_teu: int`. Datei neben der API (`api/lade_regeln.gd`), damit Fracht und das Fracht-Double sie ohne Engpass-Klasse nennen.
- „Zu Beginn der Liegezeit“ heißt: im Aufruf von `ladung_holen`; das zugewiesene Schiff sieht die noch Wartenden (Story 009).

---

## Out of Scope

- Epic `fracht`: Bremse, Ordnung und Füllen (Fracht Story 018 und 019)
- Story 018: `wert_ersatz`
- Story 027 bis 029: Integration mit echtem Fracht

---

## Files

- `src/systeme/engpass/api/lade_regeln.gd`
- `src/systeme/engpass/engpass.gd`
- `tests/unit/engpass/engpass_lade_regeln_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_lade_regeln_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-016-grundsatz-setzen-wirkung.md`, `production/epics/engpass/story-008-kai-anfragen.md`
- Unlocks: `production/epics/engpass/story-027-integration-beim-laden-wahlen.md`, `production/epics/engpass/story-028-integration-kurz-laden.md`, `production/epics/engpass/story-029-integration-bremse-und-rueckgabe.md`
