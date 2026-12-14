# Story 008: `ereignis_beginn`, `ereignis_ende` und Aufräumen

> **Epic**: Ereignisse (klein)
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/ereignisse.md` (Core Rules 4, 7 und 8; States and Transitions; Edge Cases „Ende und Planung in derselben Sekunde“, „Fracht lehnt ab“, „`nachlauf_s` 0“; AC-12, AC-14 bis AC-16)
**Requirement**: `TR-ereignisse-006`, `TR-ereignisse-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`ereignis_beginn` setzt Aktiv, ruft `nachfrage_faktor(hafen, faktor_pm, dauer_s)` bei Fracht und Nachfrage und plant `ereignis_ende`. Lehnt Fracht ab: F + 1, Dauer 0, sofort Beendet, kein `ereignis_ende`. `ereignis_ende` setzt Beendet und gibt den Hafen frei, ohne Fracht zu rufen. Jedes `ereignis_planen` entfernt vor den Ziehungen alle Ereignisse mit `ende + nachlauf_s ≤ jetzt`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 synchrone Fachaufrufe, §13 eigener Zähler F)
**ADR Decision Summary**: Ereignisse ruft Fracht direkt und synchron innerhalb des Ereignisses über die `FrachtApi`; F zählt nicht in E.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API.

**Control Manifest Rules (this layer)**:
- Required: Aufruf nur in der Matrixrichtung Ereignisse → Fracht
- Forbidden: F über `Kern.fehler_melden` melden; eigenes Kern-Ereignis fürs Aufräumen
- Guardrail: konstante Kosten je Ereignis

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [x] **AC-14** GIVEN den Zustand nach AC-10, WHEN S + 176 400 erreicht ist, THEN ist (W, 5) Aktiv, `FN-Double` hat in Phase 4 genau einen Aufruf `nachfrage_faktor(9, 550, 172800)` protokolliert, `ereignis_ende` (W, 5) ist für S + 349 200 geplant, und F bleibt unverändert.
- [x] **AC-15** GIVEN AC-14, aber `FN-Double` lehnt ab, WHEN S + 176 400 läuft, THEN ist (W, 5) am Ende der Sekunde Beendet mit Dauer 0 und Ende S + 176 400, F ist um 1 gestiegen, für (W, 5) ist kein `ereignis_ende` geplant, es folgt kein weiterer Aufruf bei `FN-Double`, und Hafen 9 ist bei der nächsten Planung frei. (W, 5) steht bis S + 435 599 in der Lesesicht und ist nach der ersten Planung ab S + 435 600 aus dem Zustand entfernt.
- [x] **AC-16** GIVEN AC-14 und Planungen alle 86 400 s, WHEN S + 349 200 läuft, THEN ist (W, 5) Beendet, Hafen 9 ist frei, und `FN-Double` protokolliert in dieser Sekunde keinen Aufruf. (W, 5) steht am Ende von S + 608 399 in der Lesesicht und ab S + 608 400 nicht mehr; im Zustand steht es bis zur ersten Planung mit jetzt ≥ S + 608 400. Mit `nachlauf_s` 0 ist (W, 5) ab S + 349 200 nicht mehr in der Lesesicht, wird bei der nächsten Planung entfernt, und `ereignis_ende` steht weiter im Ereignisstrom.
- [x] **AC-12** GIVEN Hafen 1 Aktiv mit `ereignis_ende` bei S, die Häfen 2, 3 und 5 bis 12 gesperrt, nur Hafen 4 frei, WHEN in S geplant wird, THEN liegt das neue Ereignis für jedes w_h an Hafen 4, am Ende von S ist das Ereignis an Hafen 1 Beendet, und bei der nächsten Planung ist Hafen 1 der einzige freie Hafen und wird gewählt.

---

- [x] **AC-B1** (Teil erledigt 2026-12-14, Lane H S18-05: Startweg und Test; der Host-Aufruf hängt am Ort, der im Spiel `Kern.starten` ruft) (Übertrag aus ereignisse/007 Teil B, Sprint 17) Der Startweg meldet Ereignisse mit `kern.ereignisplan_anmelden(&"ereignisse")` an und übergibt die Häfen der Weltdaten mit `haefen_setzen`; ein Test über den echten Kern zeigt, dass danach das erste `ereignis_planen` eingereiht wird und eine Planung einen Hafen wählt. Liegt der Startweg dann noch nicht im Host, setzt ihn der Test (wie fracht/029 AC-B2) und der Host-Teil geht an den Ort, der `Kern.starten` im Spiel ruft.

## Implementation Notes

- Die Lesesicht-Teile von AC-15 und AC-16 prüft diese Story über einen Filter auf dem Zustand (`ende + nachlauf_s > jetzt`); die Lesesicht-Klasse baut Story 009 und übernimmt die Prüfung.
- Beginn im Zustand ist die tatsächliche Laufsekunde (Grundlage für AC-30, Story 010).

---

## Out of Scope

- Story 009: Lesesicht-Klasse und Ereignisstrom
- Story 013: Ablehnung durch die echte Fracht (AC-33)

---

## Files

- `src/systeme/ereignisse/ablauf/ereignis_beginn_ende.gd`
- `src/systeme/ereignisse/ablauf/ereignis_planung.gd` (Aufräumen)
- `src/systeme/ereignisse/ereignisse.gd` (Hook `ereignis_behandeln` für Beginn und Ende)
- `tests/unit/ereignisse/ereignisse_beginn_ende_test.gd`
- `src/host/startweg.gd` (AC-B1, Lane H)
- `tests/unit/host/host_startweg_test.gd` (AC-B1, Lane H)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ereignisse/ereignisse_beginn_ende_test.gd` — must exist and pass

**Status**: [x] Created, 12 Fälle grün

---

## Dependencies

- Depends on: `production/epics/ereignisse/story-007-weltplan-und-planen.md`, `production/epics/fracht/story-010-nachfrage-faktor.md`
- Unlocks: `production/epics/ereignisse/story-009-lesesicht-und-ereignisstrom.md`, `production/epics/ereignisse/story-010-verteilung-hoechstzahl-und-k-grenze.md`, `production/epics/ereignisse/story-011-kosten-je-spieltag.md`

---

## Completion Notes

**Stand 2026-12-14 (Lane V, Sprint 18, S18-07): Systemseite fertig, Story bleibt In Progress wegen AC-B1.**

- AC-B1 (Host-Verdrahtung `ereignisplan_anmelden(&"ereignisse")` und `haefen_setzen`) gehört Lane H (S18-05) und ist hier bewusst offen. Das Ereignisse-System ist dafür bereit; ohne `haefen_setzen` wählt die Planung keinen Hafen.
- Belege: AC-14 `test_ac14_beginn_setzt_aktiv_ruft_fracht_und_plant_ende` und `test_ac14_im_kern_nach_beginn_steht_genau_ein_ende_und_kein_zweiter_beginn`; AC-15 `test_ac15_ablehnung_beendet_sofort_und_zaehlt_f` und `test_ac15_im_kern_ablehnung_plant_kein_ende`; AC-16 `test_ac16_ende_gibt_hafen_frei_ohne_fracht_und_wird_aufgeraeumt`, `test_ac16_nachlauf_null_entfernt_bei_naechster_planung`, `test_ac16_im_kern_ende_laeuft_ohne_fracht_und_danach_nichts_mehr`; AC-12 `test_ac12_ende_und_planung_in_derselben_sekunde`. Dazu `test_planen_raeumt_vor_den_ziehungen_auf`, `test_aufraeumen_laesst_angekuendigte_und_aktive_stehen`, `test_beginn_nimmt_die_tatsaechliche_laufsekunde`, `test_fehlaufrufe_zaehlen_in_f`.
- TD-Entscheidung (story-007): Nach `ereignis_beginn` (k) liefert `geplante_ereignisse()` für k nur `ereignis_ende`, nach `ereignis_ende` nichts mehr. Der Kern-Test prüft: genau ein `ereignis_ende` (W, 5) in der Schlange, kein zweites `ereignis_beginn`.
- Eigene Entscheidungen: (1) Beginn auf unbekanntes oder nicht angekündigtes k und Ende auf nicht aktives k sind Fehlaufrufe: F + 1, Zustand unverändert. (2) Fehlt die `FrachtApi`, gilt das wie eine Ablehnung (F + 1, Beendet, Dauer 0). (3) Aufräumen entfernt nur Beendete (Ende = beginn + dauer). (4) `EreignisPlanung._freie` heißt jetzt `freie_haefen` (öffentlich, für Tests).
- Offen: Die Phase von `nachfrage_faktor` (Phase 4) prüft der Test nicht über das Protokoll von `FN-Double`; die Phasen kommen aus `PHASEN` im Kern-Aufbau. Lesesicht-Filter (AC-15/16 Lesesicht-Teile) gehört Story 009; hier nur der Zustand.
- Review (SKILL.md-Phasen, kein Skill-Aufruf): keine BLOCKING-Befunde.

**Stand 2026-12-14 (Lane H, Sprint 18, S18-05): AC-B1 erledigt, Host-Aufruf offen.**
- Neu: `Startweg` (`src/host/startweg.gd`). `Startweg.vor_start(kern)` meldet `fracht` und `ereignisse` an (`ereignisplan_anmelden`, nur vor `Kern.starten` zulässig); `Startweg.nach_start(kern, welt)` übergibt über `module_in_ordnung()` die Häfen des `WeltLeser` an jedes Modul mit `haefen_setzen`.
- Beleg AC-B1: `tests/unit/host/host_startweg_test.gd::test_acb1_startweg_meldet_ereignisse_an_und_uebergibt_haefen` (echter Kern: erste `ereignis_planen` eingereiht, Planung wählt Hafen der Welt, F und E 0) und `test_acb1_ohne_startweg_wird_nichts_eingereiht`.
- Abweichung vom Auftragstext: Die Anmeldung geht nicht nach, sondern vor `Kern.starten` (der Kern meldet sonst Startfehler). Der Startweg hat deshalb zwei Schritte.
- Offen: Kein Ort im Code registriert Fachsysteme und ruft `Kern.starten` (host/014). Dort muss `Startweg.vor_start` vor und `Startweg.nach_start` nach dem Start laufen. Bis dahin ruft sie nur der Test. `host.gd` bleibt unverändert (meldet `fracht` selbst an).

**Abschluss (Koordinator, 2026-12-14)**: AC-B1 ist nach Wortlaut über `Startweg` belegt (Commit folgt mit Bahn H). Der Aufruf von `Startweg.vor_start` und `nach_start` im Spiel gehört an den Ort, der Fachsysteme registriert und `Kern.starten` ruft; dafür braucht es eine Story im Epic Einstieg. Status Complete.
