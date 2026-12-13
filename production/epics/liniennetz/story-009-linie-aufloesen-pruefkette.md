# Story 009: Prüfkette von `linie_aufloesen`

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Kommandos, Tabelle `linie_aufloesen`; AC-37 Zeilen `linie_aufloesen`)
**Requirement**: `TR-liniennetz-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`linie_aufloesen` (Nummer 2) ist ein Kommando des Systems, kostenlos und mit Eingriffs-ID. Diese Story baut die wirkungsfreie Prüfkette mit den Gründen `linie_unbekannt`, `nicht_besitzer`, `linie_aufgeloest`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4)
**ADR Decision Summary**: Jede Kommandoart gehört einem System; die Prüfkette folgt der Tabellenreihenfolge der GDD und bleibt wirkungsfrei, auch wenn Investitionen sie als Teilprüfung ruft.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Besonderheiten über die gemeinsamen Regeln hinaus (typisierte Rückgabe mit `return` in allen Pfaden).

**Control Manifest Rules (this layer)**:
- Required: Eigene Kette je Kommandoart mit Test je Grund und einem Doppelverstoß-Fall
- Forbidden: Prüfung ändert nie Zustand, Zähler oder Fehlerzähler
- Guardrail: Eingriffs-IDs stehen nur im Kommando, im Log und im Nachweis-Eintrag

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-37 (Zeilen `linie_aufloesen`)** GIVEN je genau ein Fehler, WHEN die Prüfung läuft, THEN lautet der Grund: nie vergebene Kennung `linie_unbekannt`; Linie von Besitzer 1, Kommando von Besitzer 2 `nicht_besitzer`; aufgelöste Linie `linie_aufgeloest`. Log-Länge, Zähler, Prüfsumme und E bleiben unverändert.
- [x] Bei zwei Verstößen (unbekannt und fremder Besitzer ist nicht darstellbar; fremder Besitzer plus aufgelöst) gilt der zuerst genannte Grund, `nicht_besitzer`.
- [x] Eine aktive Linie mit wartenden Schiffen besteht die Prüfung; die Schiffe sind keine Bedingung.

---

## Implementation Notes

*Aus ADR-0005 §4 und der GDD-Tabelle:*

- Klasse `LinieAufloesenPruefung`; Besitzerprüfung wie in Story 008 über eine gemeinsame kleine Hilfsmethode `LinienSuche` (Linie finden, Besitzer vergleichen), damit beide Ketten dieselbe Logik nutzen.
- Die Prüfung ist zugleich die Teilprüfung, die Investitionen über `LiniennetzApi` ruft.

---

## Out of Scope

- Story 018: Wirkung (Status, Meldungen)
- Story 010: wirkungsfreier Aufruf am Kern

---

## Files

- `src/systeme/liniennetz/pruefung/linie_aufloesen_pruefung.gd`
- `src/systeme/liniennetz/pruefung/linien_suche.gd`
- `tests/unit/liniennetz/liniennetz_linie_aufloesen_pruefung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/liniennetz/liniennetz_linie_aufloesen_pruefung_test.gd` — must exist and pass

**Status**: [x] Erstellt, bestanden (Suite 1444 Tests, Exit 0)

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-005-modulhuelle-api-und-anmeldung.md`
- Unlocks: `production/epics/liniennetz/story-010-pruefketten-wirkungsfrei-am-kern.md`, `production/epics/liniennetz/story-018-linie-aufloesen-wirkung.md`

---

## Completion Notes

- Neu: `linien_suche.gd` (statische `LinienSuche.pruefen`: unbekannt, fremder Besitzer, aufgelöst), `linie_aufloesen_pruefung.gd`, Test. Geändert: `takt_setzen_pruefung.gd` nutzt jetzt `LinienSuche` (Verhalten gleich, Test 008 grün).
- Belege: AC-37 -> `test_ac37_*`; Doppelverstoß -> `test_doppelverstoss_*`; wartende Schiffe -> `test_wartende_schiffe_sind_keine_bedingung`; Wirkungsfreiheit -> `test_pruefung_aendert_zustand_nicht`, `test_pruefung_ruft_fehler_melden_nicht`.
- Offen: Log-Länge, Zähler, Prüfsumme und E am Kern prüft Story 010.

**Unabhängiges Review 2026-12-13 (lead-programmer): CHANGES REQUIRED, danach behoben, COMPLETE WITH NOTES.**
- Befund (behoben): `Liniennetz.Aufrufe.linie_aufloesen_pruefen` blieb ein Rumpf mit `nicht_umgesetzt`, obwohl der Kopfkommentar von `linie_aufloesen_pruefung.gd` und die Implementation Notes sagen, Investitionen rufe die Kette über `LiniennetzApi`. Jetzt verdrahtet (`liniennetz.gd`, `_aufloesen_pruefung`), meldet keinen Fehler. Neuer Test `test_api_linie_aufloesen_pruefen_ruft_die_kette_ohne_fehler`.
- Kette wirkungsfrei (ADR-0005 §4); Test prüft `fehler_melden` allerdings nur über eine Textsuche im Quelltext, der neue API-Test über den Fehlerzähler.
- Advisory: AC-37 letzter Satz (Zähler, Prüfsumme, E) erst mit Story 010 am Kern belegt.
