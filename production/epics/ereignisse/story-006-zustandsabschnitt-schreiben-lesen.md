# Story 006: Zustandsabschnitt `ereignisse` v1 schreiben, lesen und kopieren

> **Epic**: Ereignisse (klein)
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/ereignisse.md` (Core Rule 12; Edge Case „Spielstand laden“; AC-19)
**Requirement**: `TR-ereignisse-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Abschnitt `ereignisse`, Version 1, enthält `quelle` des Weltplans, k, die nächste Planung, die Ereignisliste (Kennung, Hafen, Anlass, Faktor, Beginn, Dauer, Zustand) nach Kennung aufsteigend und F. Derselbe Code schreibt in Prüfsumme und Spielstand. `kopieren()` liefert eine tiefe Kopie für den Fork.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§2, §13)
**ADR Decision Summary**: Feste, dokumentierte Feldreihenfolge über `AbschnittSchreiber`; `abschnitt_lesen` auf einer Kopie, migriert Version für Version, gibt bei Scheitern `false` zurück.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zustand nicht in Packed-Arrays über Setter beobachten (seit 4.7 läuft der Setter beim Elementschreiben nicht); tiefe Kopie mit `duplicate(true)`.

**Control Manifest Rules (this layer)**:
- Required: feste Feldreihenfolge; Abgeleitetes nicht im Abschnitt
- Forbidden: Referenzen auf Zustandsobjekte in Kopien; Tags
- Guardrail: `kopieren()` in der Größenordnung des Spike-Forks (442 KB, 0,56 ms)

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [x] **AC-19** GIVEN den Zustand nach AC-10 (hier über `ereignisse_setzen` hergestellt: k 6, nächste Planung S + 103 550, Ereignisse an den Häfen 1, 2, 3 und (W, 5)), WHEN der Abschnitt `ereignisse` serialisiert wird, THEN enthält er Version 1, `quelle` W, k 6, die nächste Planung S + 103 550, die 4 Ereignisse nach Kennung aufsteigend mit Kennung, Hafen, Anlass, Faktor, Beginn, Dauer und Zustand, und F.

---

## Implementation Notes

- Zusätzlicher Rundlauftest: schreiben, in frische Instanz lesen, erneut schreiben ergibt dieselben Bytes; eine unbekannte Version liefert `false`.
- Der Anlass wird als Schlüssel gespeichert, nicht als Listenindex (Edge Case „Anlass fehlt“, Story 013).
- Nach Story 007 prüft der Test AC-19 zusätzlich mit dem echten Zustand nach AC-10.
- **Entscheidung TD 2026-12-14 (Sprint 17 V2): Ja, der Zähler F reicht. Der Abschnitt `ereignisse` v1 führt F als eine ganze Zahl, ohne Art und Kennung des Fehlers.**
  - Grund: Art und Kennung sind Diagnose, kein Spielzustand. Der Kern hält es bei E genauso: `FehlerPort` merkt die erste Meldung als Verwaltungsdatum, weder im Zustand noch in der Prüfsumme. Stünden Art und Kennung im Abschnitt, wären sie in Prüfsumme und Spielstand und unterschieden zwei Läufe, die sich nur in der Diagnose unterscheiden. ADR-0005 §13 und GDD Regel 12 nennen nur F; AC-19 bleibt wörtlich.
  - Folge für die Bytes: Eine spätere Meldung von Art und Kennung, falls je nötig, ist ein flüchtiges Feld in `Ereignisse` (nicht geschrieben, nicht kopiert-relevant für die Prüfsumme). Sie ändert den Abschnitt nie; Version 1 bleibt.
  - Tests: unverändert AC-19 mit F; zusätzlich (Rundlauf) F = 2 nach zwei Fehlaufrufen übersteht Schreiben, Lesen und `kopieren()`.
  - Verworfen: Art und Kennung der ersten Meldung im Abschnitt, aus dem Grund oben. Kein ADR-Nachtrag.

---

## Out of Scope

- Story 015: Laden in frische Instanz über den Spielstand (AC-28)

---

## Files

- `src/systeme/ereignisse/zustand/ereignis_eintrag.gd`
- `src/systeme/ereignisse/zustand/ereignisse_zustand.gd`
- `tests/unit/ereignisse/ereignisse_abschnitt_test.gd`
- `src/systeme/ereignisse/ereignisse.gd` (Nachtrag: Abschnitt schreiben und lesen, `zustand()`, `kopieren()`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ereignisse/ereignisse_abschnitt_test.gd` — must exist and pass

**Status**: [x] `tests/unit/ereignisse/ereignisse_abschnitt_test.gd`, 7 Tests, grün

---

## Dependencies

- Depends on: `production/epics/ereignisse/story-002-modulhuelle-api-und-anmeldung.md`, `production/epics/ereignisse/story-003-testgeruest-fixtures-und-doubles.md`
- Unlocks: `production/epics/ereignisse/story-007-weltplan-und-planen.md`, `production/epics/ereignisse/story-015-integration-nachholen-und-laden.md`

---

## Completion Notes

**Abgeschlossen**: 2026-12-14 | **Kriterien**: 1/1 (AC-19) plus Rundlauf und V2

- Abschnitt v1, Reihenfolge: `quelle`, k, nächste Planung, Zahl N, je Ereignis (Kennung, Hafen, Anlass als Text, Faktor, Beginn, Dauer, Zustand), F. Kennung im Eintrag ist die Planungsnummer k; der Weltplan steht einmal als `quelle`. Zustand als Ganzzahl 0 Angekündigt, 1 Aktiv, 2 Beendet.
- Lesen prüft Version, Art und Zahl der Werte, Vorzeichen, Zustand, aufsteigende Kennungen, Ende; bei Fehler `false` und Zustand unverändert.
- V2: F ist eine Zahl; Test `test_f_zwei_uebersteht_schreiben_lesen_und_kopieren`.
- `EreignisseZustand.aus_seams(seams, quelle_w)` liest die Seam-Liste mit den Schlüsseln `kennung, hafen, anlass, faktor, beginn, dauer, zustand`; der Fixture-Test von Story 003 nutzt nur `hafen`.
- Offen: AC-19 mit dem echten Zustand nach AC-10 (Hinweis in den Implementation Notes) folgt nach Story 007. Review ADVISORY: `eintraege()` gibt die innere Liste frei (Konvention: nicht ändern).
- Gesamtsuite: 4 fremde Fehlschläge in `tests/integration/simulationskern/simulationskern_journal_frist_test.gd` (Bahn K), Ereignisse-Tests grün.

### Unabhängiges Review Sprint 17, Teil A (2026-12-14)
- Der Vermerk "AC-19 mit dem echten Zustand folgt nach 007" ist erledigt: `ereignisse_planen_test.gd::test_ac19_abschnitt_nach_echtem_ac10`. Keine Befunde.
