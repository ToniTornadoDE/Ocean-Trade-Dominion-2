# Story 015: Fertigstellen eines Fensters: Ergebnisse, Rest-Karte und „zusammen“

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/nachweis.md` (Regeln 2, 7, 8, 11 und 12; Edge Cases „mehr als `eingriffe_nachweis_max`“, „Ergebnis genau 0“, Rücknahme (Zahlen); AC-35, AC-39 Zahlen, AC-41, AC-43)
**Requirement**: `TR-nachweis-005` (gemeinsame Freigabe); `TR-nachweis-011` (Werte beim Fertigstellen festgeschrieben)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Sobald ein Fenster freigegeben ist (Story 009), rechnet der Nachweis einmal alle Ergebnisse: je Eingriff `ergebnis`, `basis`, `stufe_idx`, `sp`, `vergleich`, `abstand` und `ursache`, ab zwei Eingriffen mit Kontrollverlauf den Rest „Zusammenspiel/Markt“ mit eigener Stufe und Ursache gegen OhneAlle, und darunter die Zeile „zusammen“ (`wert_haupt − wert_ohne_alle`, eingestuft mit der Basis von OhneAlle). Danach stehen die Werte fest.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3 Reihenfolge und Freigabe); ADR-0001: Simulationskern (Entscheidung 6, Ergebnis und Rest)
**ADR Decision Summary**: Ergebnisse eines Fensters werden erst freigegeben, wenn alle Aufträge fertig oder endgültig „nicht ermittelt“ sind; Ergebnis und Rest folgen der Kernformel.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Engine-API nach dem Stichtag.

**Control Manifest Rules (Feature)**:
- Required: Ergebnisse eines Fensters werden gemeinsam freigegeben (ADR-0006 §3).
- Forbidden: Der Nachweis schätzt nie einen Wert.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-35, AC-39, AC-41, AC-43), auf diese Story zugeschnitten:*

- [x] **AC-1 Rest-Karte (GDD AC-35).** GIVEN zwei Eingriffe mit Kontrollverlauf und Rest-Ebene 0, WHEN das Fenster fertig ist, THEN gibt es einen Rest-Eintrag mit Stufe 0, Betrag und der Zeile „zusammen“ hinter den Eingriffen. GIVEN genau ein Eingriff mit Kontrollverlauf, THEN gibt es weder Rest noch „zusammen“.
- [x] **AC-2 Zahlen mit Rest und „zusammen“ (GDD AC-39, Zahlenteil).** GIVEN E1 und E2 mit BE im Fenster Haupt 1 000 000, Kontrolle_1 990 000, Kontrolle_2 1 200 000, OhneAlle 1 000 000, THEN ist `ergebnis` E1 = +10 000, E2 = −200 000, Rest = +190 000 und „zusammen“ = 0 mit Stufe 0; beide Eingriffe behalten ihren eigenen Eintrag.
- [x] **AC-3 k = 1 an der Grenze (GDD AC-41).** GIVEN `eingriffe_nachweis_max` = 1 und zwei Maßnahmen, THEN gibt es keinen Rest, E2 lautet „nicht ermittelt (Grenze erreicht)“, und der Eintrag von E2 trägt die Angabe k = 1, damit der Satz sagen kann, dass seine Wirkung unbenannt bleibt.
- [x] **AC-4 Ergebnis 0 und Festschreiben (GDD AC-43).** GIVEN `ergebnis` = 0, THEN ist die Stufe 0, `ursache` = 0. Nach dem Fertigstellen ändern spätere Aufrufe (zweites Fertigstellen, geänderte Schwellen, neue Messwerte) keinen der festgeschriebenen Werte `sp`, `stufe_idx`, `ergebnis`, `basis`, `vergleich` und `ursache`.

---

## Implementation Notes

- Rest und „zusammen“ lauten „nicht ermittelt“, wenn OhneAlle „nicht ermittelt“ ist; der Grund ist der des Auftrags ohne alle.
- Die Plätze und k ergeben sich aus den Einträgen (Story 006); `KontrollPlaner.rest` rechnet den Rest.
- Die Wirkung der Eingriffe ohne Platz steckt im Rest, sobald k ≥ 2 ist (Edge Case); bei k = 1 bleibt sie unbenannt.

---

- Übernommen aus Story 014 (2026-12-20): Die Ergebnisrechnung ruft `NachweisErklaerwert.gueltig_je_erklaerwert` und `beitraege_gueltig` auf, sodass ein ungültiges `teu` c_teu am Eintrag auf 0 setzt; ein Test belegt GDD AC-28 am Eintrag von E1. Außerdem prüfen, ob `erl_ti_gueltig` in die Gültigkeit eingeht.

## Out of Scope

- Stories 016 und 017: Sätze und Bausteine.
- Story 020: Ausgabe in der Lesesicht.

---

## Files

- `src/systeme/nachweis/nachweis_fenster.gd`
- `src/systeme/nachweis/nachweis_fertigstellen.gd` (neu)
- `tests/unit/nachweis/nachweis_fertigstellen_test.gd` (neu)
- `src/systeme/nachweis/nachweis.gd` (`fenster_fertigstellen`, `fertig_quelle_setzen`), `nachweis_eintrag.gd` (`ursache`, `beitraege`, `k`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_fertigstellen_test.gd` — must exist and pass

**Status**: [x] `tests/unit/nachweis/nachweis_fertigstellen_test.gd` (20 Fälle, grün); tests/unit/nachweis, tests/integration/nachweis, tests/unit/simulationskern und tests/unit/prognose grün.

---

## Dependencies

- Depends on: `production/epics/nachweis/story-009-halt-nicht-ermittelt-und-freigabe.md`, `production/epics/nachweis/story-012-prognose-ablage-beim-fertigstellen.md`, `production/epics/nachweis/story-013-formel-erklaerwert-rang.md`, `production/epics/nachweis/story-014-wert-gueltig.md`
- Unlocks: `production/epics/nachweis/story-016-satz-was-warum-und-zusaetze.md`, `production/epics/nachweis/story-020-lesesicht-des-nachweises.md`

---

## Completion Notes

- AC-1: `test_zwei_eingriffe_geben_rest_und_zusammen`, `test_ein_eingriff_hat_weder_rest_noch_zusammen`. AC-2: `test_zahlen_mit_ruecknahme`. AC-3: `test_k_gleich_eins_an_der_grenze`. AC-4: `test_ergebnis_null_...`, `test_festwerte_aendern_sich_nicht_mehr`. GDD AC-28: `test_ungueltiges_teu_setzt_nur_c_teu_auf_null`.
- Neu: `Nachweis.fenster_fertigstellen(t_z, eingaben)`; mit `fertig_quelle_setzen` rechnet jede Freigabe sofort. Rest und „zusammen“ liegen in `NachweisFenster.rest` und `.zusammen` (NachweisEintrag mit `kommando_art` rest/zusammen).
- Entscheidung: `erl_ti_gueltig` falsch macht den Eintrag „nicht ermittelt (Wert ungültig)“ (sonst wäre `basis` geschätzt). Das ist strenger als die GDD-Formel `wert_gueltig` (nur t_z und t_ende); GDD-Klärung offen.
- KONFLIKT GDD AC-28 (Entscheidung des Koordinators nötig): Die Formel `erklaerwert_rang` bildet `m = rund_div(erl_H + erl_X, teu_H + teu_X)` mit X = dem verglichenen Verlauf (bei E1 Kontrolle_1). Ist `teu` in Kontrolle_1 ungültig, fehlt eine Quelle von `m`. Umgesetzt: Rückfall `m = erloes_grund`. Damit bleibt `c_wz` unverändert (hängt nicht von `m` ab), `c_wt` aber ändert sich, sobald `erloes_grund` vom wahren `m` abweicht (Test: erloes_grund 7 000 gibt c_wt −14 000 statt −10 500). AC-28 („übrige Erklärwerte unverändert“) ist für `c_wt` nur mit einer der Lesarten erfüllbar: m aus dem gesättigten Wert rechnen (verfälscht, geschätzt) oder m aus nur dem Hauptverlauf bilden (weicht von der Formel ab). Das GDD ist unverändert.
- Entscheidung: Fehlt ein Platz-Verlauf ohne Wert, lauten Rest und „zusammen“ „nicht ermittelt“ mit dessen Grund (Summe wäre unvollständig); Vorrang hat der Grund von OhneAlle.
- Offen (Strenge): Die Regel zu `erl_ti_gueltig` ist strenger als die GDD-Formel `wert_gueltig`.
- Offen: Host-Verdrahtung der Eingaben (`FertigEingaben`: Messpunkte, bk_min, erloes_grund, n_je_klasse/kosten_tag je Klasse) und von `haupt_entfaellt` (Fenster ohne Hauptwert werden nicht fertiggestellt); Persistenz (Stories 022/027).
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (AC-28-Test nur zufällig grün, neuer Bezeichner in nachweis.gd); behoben: pm_gueltig in nachweis_fertigstellen.gd, zusammen nur von OhneAlle abhängig, Dateninkonsistenz über FehlerPort, Tests erweitert (20 Fälle). GDD-Konflikt AC-28 für c_wt: Die Formel erklaerwert_rang bildet m aus Haupt und Kontrolle_X, ein ungültiges teu_X führt nach der Formel auf erloes_grund, c_wt ändert sich damit; umgesetzt ist die Formel, c_teu = 0 und c_wz unverändert sind belegt. Ein GDD-Nachtrag zu AC-28 ist offen (Entscheidung beim Nutzer). Eigene Läufe grün: unit und integration nachweis, unit simulationskern, unit prognose.
