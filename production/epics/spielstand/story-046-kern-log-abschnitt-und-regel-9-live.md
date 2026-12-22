# Story 046: Log-Abschnitt am Kern und Regel 9 für Live-Kommandos

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/spielstand.md` (AC-26, Regel 9, K1)
**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port; ADR-0001: Simulationskern
**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

**Herkunft**: Koordinator 2026-12-14 nach Empfehlung. Die Teile aus spielstand/033, die eine Änderung an `src/kern/kern.gd` brauchen, sind hierher verschoben (versteckter Zyklus mit der Kern-Bahn).

---

## Acceptance Criteria

- [x] **AC-1** (aus spielstand/033 AC-B2) Ein Platz mit gekürztem Log (`log_beginn` > 0) lädt: `Kern._stand_pruefen` verlangt `stand.log.size() == log_ende` und lehnt sonst mit `log_ende_unstimmig` ab. Außerdem schreibt nichts den Abschnitt `log` in den Platz; K1 für das Log ist erst damit prüfbar.
- [x] **AC-2** (aus spielstand/033 AC-B3) `Kern._nachhol_sichern` nimmt `log_ende` nur aus dem geladenen Stand, nicht aus dem laufenden Log: In Live angenommene Kommandos zählen nicht für Regel 9.
  *Berichtigt durch Story 051 (2026-12-22): Der Satz widerspricht GDD Regel 9 und AC-18. Ein Platz enthält auch die Kommandos aus Live, `log_ende` zählt sie mit.*
- [x] **AC-3** (aus spielstand/033, K1 für das Log) Ein Platz-Abschnitt `log` mit Kommandos trägt die Kommandoart als Namen: Ein Test liest den gespeicherten Wertbaum und prüft Text; eine Nummer gilt nicht.
- [x] **AC-4** (Koordinator 2026-12-14 nach Empfehlung, aus spielstand/034) GIVEN ein Ersetzen wartet auf einen offenen Journal-Eintrag, WHEN die Journal-Frist des Kerns abläuft (`JournalFrist.haengt_gemeldet`), THEN ruft der Kern `SpielstandErsetzen.frist_abgelaufen()` und das Ersetzen beginnt; belegt über den echten Kern statt über einen direkten Aufruf.
- [x] **AC-5** (Koordinator 2026-12-14 nach Empfehlung, aus dem Review von spielstand/032) GIVEN ein Platzauftrag scheitert, WHEN danach eine Journal- oder zuletzt_aktiv-Antwort mit ok eintrifft, THEN bleibt `t_platz_ok` unverändert und „nicht gesichert“ bleibt bestehen (Regressionstest zu `Laden.platz_beantwortet`).
- [x] **AC-6** (Koordinator 2026-12-14 nach Empfehlung, aus dem Review von spielstand/044) GIVEN ein Platz mit Zustandsabschnitten, aber ohne Abschnitt `kern`, WHEN geladen wird, THEN scheitert das Laden mit L5 statt eines Frischstarts.
- [x] **AC-7** (Koordinator 2026-12-14 nach Empfehlung, aus dem Review von spielstand/045) GIVEN Ladecode L3, WHEN der Einstieg ausgewertet wird, THEN führt er nach GDD Einstieg Regel 2 zur Anleitung und nicht zur Gründung; `ohne_platz()` und `neue_welt_bestaetigen()` unterscheiden L3 entsprechend.

---

## Files

- `src/kern/kern.gd` (`_stand_pruefen`, `_nachhol_sichern`, Schreiben des Abschnitts `log`)
- `src/spielstand/log_abschnitt_leser.gd`, `src/spielstand/spielstand.gd` (`lade_stand_bauen`)
- `tests/integration/spielstand/spielstand_kern_log_abschnitt_test.gd`

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_kern_log_abschnitt_test.gd` — must exist and pass

**Status**: [x] `tests/integration/spielstand/spielstand_kern_log_abschnitt_test.gd` geschrieben, 10 Tests grün; Gesamtsuite 1668 Tests, Exit 0 (2026-12-14); `simulationskern_architektur_scan_test.gd` und `schiffe_flottengrenze_test.gd` einzeln grün.

| AC | Test |
|---|---|
| AC-1 | `test_ac1_log_abschnitt_rundlauf_voll`, `test_ac1_gekuerztes_log_laedt_und_falsche_laenge_wird_abgelehnt`, `test_ac1_unlesbarer_logeintrag_lehnt_der_kern_ab` |
| AC-2 | `test_ac2_live_kommandos_im_platz_zaehlen_fuer_regel_9` (berichtigt, Story 051) |
| AC-3 | `test_ac3_gespeicherter_wertbaum_traegt_die_kommandoart_als_text` |
| AC-4 | `test_ac4_frist_ablauf_ueber_den_kern_startet_das_ersetzen` (echter Kern, Frist; belegt den Beginn über die Sperre des Journals) |
| AC-5 | `test_ac5_fremde_antwort_ok_nach_gescheitertem_platz_meldet_keinen_platz_ok` (Laden), `test_ac5_kern_t_platz_ok_bleibt_nach_gescheitertem_platz` |
| AC-6 | `test_ac6_platz_ohne_kern_abschnitt_ergibt_l5_und_mit_kern_l1` |
| AC-7 | `test_ac7_l3_gilt_als_zur_anleitung_und_nicht_als_ohne_platz` |

---

## Dependencies

- Depends on: `production/epics/spielstand/story-033-kern-journal-log.md`, `production/epics/spielstand/story-044-abschnitt-kern-speichern-und-laden.md`
- Unlocks: Live-Freigabe

## Completion Notes

Stand 2026-12-14: Alle ACs belegt, Status Complete. Restpunkte stehen als AC-B in `story-047-log-abschnitt-feinschliff.md`.

**Nachtrag (Abschluss)**: Neu `src/spielstand/log_abschnitt_leser.gd` (`LogAbschnittLeser.uebernehmen`); `Spielstand.lade_stand_bauen` ruft ihn mit dem Abschnitt `Kern.LOG_SCHLUESSEL` auf und füllt `log`, `log_beginn`, `log_ende`. `log_beginn` ist der Index des ersten Eintrags (VORLÄUFIG, nicht die GDD-Formel: Zwischenstand- und Auftragsstarts kennt der Spielstand nicht). Unlesbare Einträge oder Lücken lassen `log` leer bei vollem `log_ende`; der Kern lehnt mit `log_ende_unstimmig` ab. Der Leser akzeptiert `zeit` (Kern) und `zeitstempel` (Journal).

**Umgesetzt**
- AC-1: `LadeStand.log_beginn` neu; `Kern._stand_pruefen` verlangt `log.size() == log_ende - log_beginn` (bei `log_beginn` 0 identisch zu `log_ende`; das gekürzte Log nach GDD Regel 14 hat nur `log_ende - log_beginn` Einträge, daher weicht der AC-Text bewusst ab). Beim Laden füllen Platzhalter-Kommandos die Indizes unter `log_beginn`, damit Position und Log-Index übereinstimmen (VORLÄUFIG). `Kern._nachhol_sichern` schreibt jetzt den Abschnitt `log` (`Kern.LOG_SCHLUESSEL`, Kommandoart als Text) in den Platz.
- AC-2: `log_ende` und `log_beginn` stammen nur aus dem geladenen Stand und seinem Journal, nie aus dem laufenden Log (Kommentar im Code).
- AC-4: `Kern` meldet `signal journal_frist_abgelaufen` (aus `JournalFrist.haengt_gemeldet`, auch bei `journal_frist_anbinden`). Der Kern kennt den Spielstand nicht; der Host verbindet das Signal mit `SpielstandErsetzen.frist_abgelaufen()`.
- AC-6: `AbschnittMigration.ausfuehren` scheitert (L5) bei Zustandsabschnitten ohne `kern`.
- AC-7: `Laden.ohne_platz()` enthält L3 nicht mehr; neu `Laden.zur_anleitung()`. `neue_welt_bestaetigen()` wirkt bei L3 nicht.
- AC-5: keine Codeänderung nötig (`Laden._verarbeiten` ignoriert fremde Antworten); Regressionstest fehlt.

**Angepasste fremde Tests (wegen AC-6 und AC-7)**: Fixtures bekamen einen Abschnitt `kern` (`StFixture.kern_abschnitt()`, `abschnitte_mit_kern()`); `spielstand_ladecodes_test` zählt `zur_anleitung()` als Prädikat; `spielstand_kern_laden_test` liest `versionen` mit Vorgabe für `log`.

**Offen**: siehe `story-047-log-abschnitt-feinschliff.md`.

**Review 2026-12-14 (unabhängig)**: Code-Review APPROVED WITH SUGGESTIONS, story-done COMPLETE WITH NOTES (Status bleibt Complete). Abweichung von GDD Regel 14: `log_beginn` folgt nicht der Formel, der Platz trägt das Log ab dem geladenen `log_beginn` (VORLÄUFIG), nicht gekürzt. Leerer Abschnitt bei `log_ende` > 0 ist heute nicht erreichbar, wird mit der Formel aber zum Normalfall; Reihenfolge B2 vor B1 steht als AC-B7 in Story 047. Platzhalter-Kommandos (`Kommando.new()`, `besitzer` 0) halten die Indizes und werden nie gespeichert; ihre Absicherung steht als AC-B8 in Story 047. AC-1 weicht im Wortlaut ab (`log.size() == log_ende - log_beginn`), bewusst.
