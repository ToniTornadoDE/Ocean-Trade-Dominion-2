# Story 010: S5 Takt, S2 Grundsätze, S3 Kai und Ruhezeit

> **Epic**: KI-Reederei
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: L (1 bis 2 Tage)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/ki-reederei.md` (Regel 5 S2, S3, S5; Regel 7; Formeln „Last für einen dichteren Takt“ Z.208–224, „Ruhezeit der Grundsätze“ Z.244–257; AC-17 Z.498, AC-18 Z.499, AC-19 Z.500, AC-20 Z.501)
**Requirement**: `TR-ki-004`, `TR-ki-005`, `TR-ki-007` (`grundsatz_seit` wird geschrieben)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Stufen reagieren auf Last und Engpass. S5 verdichtet den Takt einer Linie in der Lage `im_takt`, wenn in einer Richtung mindestens `ki_last_teu` eigene TEU warten. S3 kauft einen Kai beim schwersten Kai-Engpass. S2 setzt Bei Stau auf `kurz_laden`, wenn S3 den Kai-Engpass nicht lösen kann, und Beim Laden auf `direkt` bei einem Umstieg-Engpass; ein Fach geht nach `ki_ruhe_s` ohne Ursache zurück. Je Zug ändert sich höchstens ein Fach; Am Kai bleibt `zuerst_da`.

**ADR Governing Implementation**: ADR-0005 (§2 Zustandsabschnitt, §4, §7); ADR-0001 (Ganzzahl)
**ADR Decision Summary**: wie story-006; der Abschnitt `ki` hält nur `grundsatz_seit`, geschrieben in der Wirkung des Zugs.
**ADR Version**: ADR-0005 2026-12-11; ADR-0001 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Nur `int`; typisierte Rückgaben mit explizitem `return` (4.7); Packed-Array-Element schreiben ruft keinen Setter (4.7).

**Control Manifest Rules (Core Layer)**:
- Required: KI sendet höchstens ein Kommando je Zug — Z.351; `kauf_vorpruefen` ≤ 4 — Z.353.
- Forbidden: Die KI liest die Brennpunkt-Lesesicht nicht; sie liest Engpass und Grundsätze direkt (Z.338).

---

## Acceptance Criteria

*Aus `design/gdd/ki-reederei.md`, auf diese Story zugeschnitten:*

- [x] **AC-17** (Z.498; vorläufig: Seam `wartend_setzen`, Open Question 3) GIVEN `KI-Welt` und Linie [5, 6] (K, Stufe 0, `im_takt`), WHEN ein Zug mit wartenden TEU nach eigenem Wegplan in Richtung 5 → 6 läuft, THEN greift S5 bei 179 TEU nicht und gibt bei 180 `takt_setzen(20 971 520, 1)`; auf Stufe 3 oder außerhalb `im_takt` greift S5 nicht; bei 180 und 200 TEU auf zwei Linien bekommt die mit 200 das Kommando, bei Gleichstand die kleinere `quelle`. Die Formel ergibt 180 (K, 1500), 450 (H, 1500), 60 (K, 500), 600 (H, 2000); eine H-Linie greift bei 449 nicht, bei 450 schon.
- [x] **AC-18** (Z.499) GIVEN `KI-Welt`, ab +3500 erzwungener Kai-Engpass an 5 (kais 1) und Seam `kasse` 4 599 999 bei +3500, WHEN die Züge +3600 bis +10 800 laufen, THEN: +3600 S3 nicht gedeckt, S2 gibt `grundsatz_setzen(bei_stau, kurz_laden)`, `grundsatz_seit` (Bei Stau) wird +3600; +7200 S2 greift nicht (kein `kommando_pruefen` dafür), S3 und S7 nicht gedeckt, S8 gibt für S3 `kredit_aufnehmen(1)`; +10 800 S3 gibt `kai_kaufen(5, 2)`, `kasse` danach 1 600 000.
- [x] **AC-19** (Z.500) GIVEN `KI-Welt` mit Kai-Engpass an 5 bei kais 4 (`kais_max`) und Umstieg-Engpass ab +3500, WHEN die Züge +3600 und +7200 laufen, THEN gibt +3600 `grundsatz_setzen(bei_stau, kurz_laden)` und +7200 `grundsatz_setzen(beim_laden, direkt)`; je Zug höchstens ein Fach. Über 8 Tage `KI-Lauf` nie `grundsatz_setzen(am_kai, …)`.
- [x] **AC-20** (Z.501) GIVEN `KI-Welt`, `kais` an 5 auf 4 und Kai-Engpass an 5 von +25 000 bis +54 000, WHEN die Züge bis +111 600 laufen, THEN gibt +25 200 `grundsatz_setzen(bei_stau, kurz_laden)` (`grundsatz_seit` 1 794 121 200); +57 600 bis +108 000 nehmen nicht zurück; +111 600 gibt `grundsatz_setzen(bei_stau, voll_laden)` (86 400 s, ≥).

---

## Implementation Notes

- `ki_last_teu(L) = rund_div(kapazitaet_bezug(L) · ki_last_pm, 1000)`; eigene wartende TEU über `FrachtLesesicht.linie_wartend(linie, richtung, hafen)`.
- S3-Bedingung `kais < kais_max` und `kasse ≥ kai_preis + ki_reserve`; schwerster Engpass, dann kleinere Hafenkennung; Nutzdaten über `kai_nutzdaten`.
- `grundsatz_seit` setzt die KI in der Wirkung ihres `grundsatz_setzen` (Zeitpunkt des Zugs); Format aus story-001.

---

## Out of Scope

- Speichern und Laden von `grundsatz_seit` mit Migration (story-017).

---

## Open Points

- **OQ3:** Der Seam `wartend_setzen(linie, richtung, teu)` existiert nicht; `tests/fixtures/engpass_und_grundsaetze/fn_double.gd` hat `wartend_setzen(besitzer, hafen, teu)`. Die Story legt den Seam als Test-Double der Fracht-Lesesicht unter `tests/support/ki/` an oder baut die Ladung über einen echten Wegplan; welcher Weg, entscheidet `qa-lead` mit `systems-designer` (GDD-Zuständigkeit OQ3).

---

## Files

- `src/systeme/ki/ki_pruefleiter.gd` (ändern: S2, S3, S5), `src/systeme/ki/ki_formeln.gd` (ändern: `ki_last_teu`), `src/systeme/ki/ki_reederei.gd` (ändern: `grundsatz_seit` setzen)
- `tests/support/ki/wartend_seam.gd` (neu, Seam-Weg), `tests/support/ki/ki_leiter_bau.gd` (neu, gemeinsame Bauteile)
- Fremd, additiv und begründet: `src/systeme/liniennetz/lesesicht/liniennetz_lesesicht.gd` (Felder `takt_stufe`, `stufenzahl`), `src/host/host_systeme.gd` (`kaisregel_setzen`)
- `tests/unit/ki/ki_s5_takt_test.gd` (neu), `tests/unit/ki/ki_s2_s3_grundsatz_kai_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ki/ki_s5_takt_test.gd`, `tests/unit/ki/ki_s2_s3_grundsatz_kai_test.gd` — must exist and pass

**Status**: [x] Erstellt, grün (Unit-Ebene; siehe Completion Notes)

---

## Dependencies

- Depends on: `production/epics/ki/story-009-s8-kreditluecke.md`, `production/epics/investitionen/story-009-kai-kaufen.md`, `production/epics/engpass/story-021-lesesicht-engpassliste.md`, `production/epics/fracht/story-023-lesesicht-wegplan-und-linien.md`
- Unlocks: `production/epics/ki/story-011-konto-dispo-stichtag-und-wiederholte-pruefung.md`

---

## Completion Notes

**Umgesetzt (2026-12-20, In Review):** S2, S3 und S5 in `KiPruefleiter` (Reihenfolge S1, S2, S3, S4, S5, S6, S7, S8), `KiFormeln.ki_last_teu` und `ruhe_vorbei`, `grundsatz_seit` wird in `KiReederei` geschrieben, sobald der Port das `grundsatz_setzen` des Zugs annimmt (Zeitpunkt des Zugs).

**Entscheidungen**
- OQ3: Seam-Weg. `tests/support/ki/wartend_seam.gd` setzt die wartenden TEU in der Fracht-Doubles-Sicht; der Lagebild-Test belegt, dass sie in `wartend_hin/zurueck` landen. Kein Wegplan im Test.
- Stufe der Linie: `LinienSicht` kannte nur `takt_s`. Additiv ergänzt: `takt_stufe` und `stufenzahl` (fremde Datei, Liniennetz-Lesesicht, erlaubte Sicht nach ADR-0005 §7). `KiLage.LinieLage` spiegelt beide.
- `kais_max` kommt wie `linien_max` als Zahl vom Host (`KiReederei.kaisregel_setzen`, ein Aufruf in `host_systeme.gd`); 0 heißt: S2 (Kai-Teil) und S3 greifen nie.
- `grundsatz_seit` fließt über `KiLage.seit_beim_laden/seit_bei_stau` (gesetzt in `KiReederei.lage_bauen`) in die Leiter; kein Lesesicht-Zugriff nötig.
- S2-Auslöser Bei Stau: Kai-Engpass mit `kais ≥ kais_max`, oder schwerster lösbarer Kai-Engpass und `kasse < kai_preis + ki_reserve` (ohne Konto: kein Auslöser). Rücknahme dagegen wörtlich nach GDD Regel 7: kein Engpass mit Grund Kai in der Liste und Ruhezeit vorbei (also auch, wenn S3 ihn lösen könnte). Beim Laden analog mit Grund Umstieg.
- Bezugsklasse für `kapazitaet_bezug`: `ki_klasse(laenge_sm)`; Kapazität über `WeltLeser.feld(klasse, kapazitaet)`; fehlt sie: Fehlaufruf `ki_kapazitaet_fehlt`, Ruhe.

**Nachbesserung nach Review (2026-12-20)**
- AC-18 und AC-20 laufen jetzt im echten Kern (`tests/integration/ki/ki_s2_s3_kern_test.gd`, 3 Fälle). Neue Seams im Fixture `ki_szenarien.gd`: `SEAM_ENGPASS_KAI` (Paar mit wartendem Schiff, `stau_seit` = Seam-Sekunde − `stau_dauer_s`, optional `kais`) und `SEAM_ENGPASS_ENTFERNEN`. `grundsatz_seit` wird nicht von Hand fortgeschrieben: Der Test liest es aus der echten `KiReederei` (+3600, bei Rücknahme +111 600). AC-20: nur zwei `grundsatz_setzen` (+25 200 `kurz_laden`, +111 600 `voll_laden`), keines in +57 600 bis +108 000.
- AC-19 bleibt auf Unit-Ebene (192 Züge mit fortgeschriebenem Lagebild, nie `am_kai`); es gibt keinen Umstieg-Seam im Fixture. Der 8-Tage-Kern-Lauf "nie am_kai" ist nicht belegt.
- `ki_kais_fehlen` fällt je Zug einmal (nur S3 meldet).
- `KiLage.preis_kai` und `preis_linie` haben den Default `KiLage.KEIN_PREIS` (-1, gleich dem Wert von Investitionen): S3, S4, S6 bleiben in Ruhe, S2 ist über die Kasse nicht unlösbar (über `kais_max` weiterhin).
- Hüllentest: `kopieren()`, `abschnitt_schreiben` und `abschnitt_lesen` behalten `grundsatz_seit`.
- Fund 5 bleibt: Die Rücknahme folgt wörtlich Regel 7 (Ursache = irgendein Engpass mit diesem Grund in der Liste), auch wenn S3 ihn lösen könnte. Auslegung des GDD, bewusst so belassen.
- Abschluss (Koordinator, 2026-12-20): Review (cavecrew-reviewer): 0 blocker, 1 major (AC-18 bis AC-20 nur Unit), 4 minor; AC-18 und AC-20 jetzt im echten Kern über Engpass-Seam belegt, AC-19 nur auf Unit-Ebene (kein Umstieg-Seam; Logic-Story, Unit-Beleg ausreichend, Kern-Lauf über 8 Tage offen). Auslegung Regel 7 (Rücknahme erst ohne Kai-Engpass) in der Story vermerkt. Fremd: Liniennetz-Lesesicht takt_stufe/stufenzahl, Host kaisregel_setzen. Eigene Läufe grün: 14 Ordner inkl. liniennetz, wirtschaft, spielstand, prognose, nachweis, unit simulationskern.
