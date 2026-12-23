# Story 016: Hafen-Panel: Kai, wartende Fracht, Ziele und Fuß

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regel 8 Hafen-Panel); übernommen aus `design/gdd/engpass-und-grundsaetze.md` AC-41 und `design/gdd/fracht-und-nachfrage.md` AC-65, AC-66 (Panel-Kriterien, laut Epic Karte der Entscheidungs-Oberfläche zugeordnet)
**Requirement**: `TR-oberflaeche-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Hafen-Panel liest Engpass (Kais, Kai-Last, Warten, Stau), Fracht (wartend nach Besitz, Ziele, gelieferte Menge im Fuß), Ereignisse und Liniennetz (Linien je Hafen). Es öffnet aus dem Kartentreffer Hafen (Ebene 1) oder aus „Hafen ansehen“ (Ebene 2).

**ADR Governing Implementation**: ADR-0007: Darstellung (§1, §2); ADR-0005: Fachsystem-Modulvertrag (§7 Lesewege)
**ADR Decision Summary**: Inhalte nur aus den Lesesichten der Fachsysteme; Wortlaute gehören den Fachsystemen.
**ADR Version**: ADR-0007 2026-12-11; ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: keine besonderen.

**Control Manifest Rules (this layer)**:
- Required: Lesen nur über `LesesichtPort`, ein Snapshot je Bild.
- Forbidden: Rechnen von Fachwerten in der Darstellung (nur Formatieren und Runden laut UI Requirements der Fachsysteme).
- Guardrail: Panel ≤ 100 ms nach dem Tipp (Messung in Story 026).

---

## Acceptance Criteria

- [x] **Engpass AC-41** (UI) **GIVEN** die Lage aus AC-25, **WHEN** `eg-hafen-panel.png` entsteht, **THEN** stehen „Kais: 1, belegt 1“, „Kai-Last 18 %“, „Warten auf Kai: 2 Schiffe“ mit „wartet seit mindestens 6 h, geht vor“ an S1, „Stau seit 9 h“, „Umsteiger gebremst: 780 von 600 TEU“ und „Kai und Umstieg“; „Für ruhigen Betrieb“ entfällt. Bei 1067 ‰ stehen „Kai-Last 107 %“ und „Für ruhigen Betrieb: 2 Kais“, bei 3599 s „Stau seit unter 1 h“, bei 5400 s „Stau seit 2 h“.
- [x] **Fracht AC-65** (UI) **GIVEN** an Hafen 2 eigene 124 TEU, Welt 236 TEU, fremd 45 TEU und Ziele mit 6 verschiedenen Mengen, eines davon ohne Weg, **WHEN** der Screenshot `fn-hafen-panel.png` entsteht, **THEN** zeigt der Kopf 410 TEU gesamt, einen Balken in drei Stufen und darunter 120, 240 und 50 (Rundung auf 10; die Teilsummen müssen nicht die gerundete Gesamtsumme ergeben). Die Ziele stehen nach Menge absteigend, höchstens 4 Zeilen und eine Restzeile; jede Zeile trägt „über L…“ mit der ersten Linie oder das Wort „kein Weg“ und das gefüllte beziehungsweise Umriss-Zeichen.
- [x] **Fracht AC-66** (UI) **GIVEN** Besitzer 1 liefert an Hafen 3 an zwei aufeinanderfolgenden Tagen ab: 30 TEU um 23:59 Weltzeit des ersten Tages und 120 TEU um 00:01 des zweiten, **WHEN** die Screenshots `fn-hafen-fuss-vor.png` (23:59:30) und `fn-hafen-fuss-nach.png` (00:01:30) entstehen, **THEN** zeigt der Fuß zuerst 30 und dann 120 TEU.

---

## Implementation Notes

- Lagen „AC-25“ (Engpass) stammen aus `design/gdd/engpass-und-grundsaetze.md`.
- Schiffsliste im Hafen-Panel öffnet das Schiffs-Panel als Ebene 2 (Story 018).
- Eintrag Kaikauf öffnet das Investieren-Blatt (Story 011).

---

## Out of Scope

- Story 017: Linien-Panel
- Story 018: Schiffs-Panel
- Story 026: Antwortzeit am Gerät (Fracht AC-68)

---

## Files

- `src/anzeige/oberflaeche/hafen_panel.gd` (neu)
- `tests/unit/entscheidungs_oberflaeche/hafen_panel_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: Screenshots `eg-hafen-panel.png`, `fn-hafen-panel.png`, `fn-hafen-fuss-vor.png`, `fn-hafen-fuss-nach.png` in `production/qa/evidence/`.

**Status**: [x] Vorhanden: alle vier Bilder in `production/qa/evidence/story-016-hafen-panel/`, aus der Belegszene `tests/web/hafen_panel_szene.tscn`, nicht aus dem Spiel.

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-004-stapel-schliessen-oberkante.md`
- Unlocks: `production/epics/entscheidung/story-017-linien-panel.md`


## Stand 2026-12-21 (vor `/story-done`)
- Umgesetzt: `src/anzeige/oberflaeche/hafen_panel.gd` (`HafenPanel`, innere Klasse `WarteSchiff` wegen Namenskonflikt), `assets/data/darstellung/hafen_panel.json`, `tests/unit/entscheidungs_oberflaeche/hafen_panel_test.gd` (14 Tests grün) mit Fixture `fixtures/hafen_panel_lagen.gd`; Belegszene `tests/web/hafen_panel_szene.gd/.tscn` (`--satz=eg|fn|fuss_vor|fuss_nach`).
- **Offen, blockiert:** vier Screenshots unter `production/qa/evidence/story-016-hafen-panel/`. Rendern mit `DISPLAY=:10.0 … --rendering-driver opengl3` hängt am 2026-12-21 nach dem Laden (Exit 124), auch mit der Referenzszene `ergebniskarten_szene.tscn`, die vorher ging; kein Xvfb vorhanden. Umgebung, kein Code-Fehler.
- Offen: echter Leser-Adapter auf `EngpassPaarSicht`/`FrachtLesesicht`; Einhängen bei Treffer Hafen und „Hafen ansehen“ (Story 023).
- Eigene Entscheidungen: Wortlaute Restzeile, Kopf, Fuß; Tagesgrenze kommt aus `abgeliefert_heute`; Umsteigerzeile nur bei `wartend_b > 0`; Singular „1 Schiff“; stabile Sortierung; lokales `rund_div`; Farben aus `ErgebniskarteWerte`. Nicht umgesetzt (keine AC dieser Story): Ereigniszeile, Linien je Hafen, Schiffsliste, Verweise.


## Wortlaut-Prüfung 2026-12-21
- hafen_panel.json: Engpass-Zeilen GDD-fest; `teil_*`, `ziel`-Format, `rest`, `fuss`, `schiff`, `warten_eins` vorläufig; Einzahl `rest_eins` ergänzt. Vorläufige Wortlaute sind Vorschläge, bis GDD oder UX sie festlegen (Prüfung durch writer-Subagent, kein Widerspruch zum GDD).


## Nachtrag 2026-12-22: „Linien je Hafen“ (Tipplauf 541cc95, Befund 1)
- **Anlass:** Liegt eine Nachweis-Marke auf der kurzen Linie Hamburg – Rotterdam, ist das Linien-Panel über die Karte kaum erreichbar. Die Karte trifft dabei nach Regel (Karte Regel 15, Nachweis „Vorrang der Trefferflächen“): Die Bahn ist in der Übersicht 47,7 dp lang, die Kreise beider Häfen (je 22 dp) und der Marke (22 dp) decken sie ganz. Es fehlte der zweite Weg, den GDD 17 Regel 8 und `panels.md` (Linien-Eintrag) festlegen: „Linien je Hafen“ im Hafen-Panel.
- **Umgesetzt:** je eigener Linie ein Eintrag „Name · Lage ›“, 60 dp hoch, unter den Lesezeilen. Ein Tipp öffnet das Linien-Panel als Ebene 2 mit Linienfilter; Zurück stellt die Hafenauswahl der Karte wieder her. Ab 150 dp scrollt die Liste in sich. Trefferregeln und Karte sind unverändert.
- **Tests:** `hafen_panel_test.gd` (4 neue), `panel_tipp_ueber_snapshot_test.gd` (3 neue), `host_oberflaeche_leser_test.gd` (1 neuer).
- **Beleg** (Web-Bau Spieler, Chromium, 390 × 844, Touch, 48 h nach Schiffszahl 1 auf 0; Uhr der Seite vorgestellt): `production/qa/evidence/story-016-hafen-panel/linien-je-hafen-1` bis `-4`. Bild 1: Tipp auf die Linienmitte öffnet die Ergebniskarte. Bilder 2 bis 4: Rotterdam, Eintrag, Schiffszahl wieder auf 1 gesetzt, während die Marke steht.
- **„Nah“:** Die Marke fängt den Tipp auf der Linienmitte weiter; drei Punkte daneben trafen die Linie. „Nah“ hilft also, ist aber nicht nötig.
- **Offen:** Verweise, Schiffsliste und Ereigniszeile des Hafen-Panels; „scrollt · N weitere“ (PN-4); sichtbares „‹ Zurück“ auf Ebene 2 (die Systemgeste wirkt); Lage der Liste nach `daumen_oben` (PN-2). Am Gerät nicht geprüft.

## Completion Notes
**Reihenfolge angepasst**: 2026-12-23. Fracht und Ziele stehen jetzt vor Kai, Warteschlange und Umsteigern, wie `panels.md` sie festlegt (Information Hierarchy, UR7). Kein Kriterium dieser Story und keine Regel im GDD nennt eine andere Reihenfolge. Test `test_hafen_panel_lesezeilen_stehen_in_der_reihenfolge_der_spec` (vor der Änderung rot). Die Bilder der Story sind in der neuen Reihenfolge neu aufgenommen, außer `linien-je-hafen-*` und `spiel-hafen-ziele*`.
**Kai-Last behoben**: 2026-12-23, `c0c2da1b`. Im Spiel stand immer „Kai-Last 0 %“, und „Für ruhigen Betrieb“ erschien nie, weil Engpass die Linien am Hafen nicht las. Jetzt kommen Takt und Besuche aus der Lesesicht des Liniennetzes und die Liegezeit der Bezugsklasse aus der Lesesicht der Schiffe. Test mit echtem Host: `tests/integration/host/host_kai_last_test.gd` (vor der Änderung rot). Bild aus dem Spiel: `spiel-hafen-kai-last.png` (Rotterdam, eine Linie im Takt 24 h, „Kai-Last 2 %“). „Für ruhigen Betrieb: 2 Kais“ belegt im Spiel nur der Test. Die älteren Bilder `spiel-hafen-ziele*.png` zeigen noch „Kai-Last 0 %“ und gelten nur für die Ziele.
**Behoben**: 2026-12-23. `hafen_leser` füllt die Ziele aus `wartend_je_ziel` und `erste_linie_kennung`; gleiche Mengen stehen nach Hafenkennung. Regressionstest `test_host_oberflaeche_leser_hafen_ziele_mit_menge_und_erster_linie` (vor der Änderung rot). Bilder aus dem Spiel, Hamburg nach 50 h: `spiel-hafen-ziele.png` (390 × 844) und `spiel-hafen-ziele-320.png` (320 × 568). Fremde Ladung kommt darin nicht vor; den dreistufigen Balken zeigt weiter nur die Belegszene.
**Reopened**: 2026-12-23 (Entscheidung des Nutzers nach dem Code-Review). `hafen_leser` in `src/host/host_oberflaeche.gd` füllt die Ziele nie, deshalb fehlen die Zielzeilen im Spiel. Die Belegbilder stammen aus einer Testszene mit gesetzten Daten.
**Criteria**: 3/3 belegt, Abnahme durch den Nutzer offen
**Deviations**: Nur Hinweise. Die Bilder zeigen eine Belegszene, nicht das Spiel, und entstanden vor der Schiffsliste (`78422e5f`, Story 017). „Stau seit 2 h“ ist im Bild abgeschnitten und nur durch den Test belegt. Verweise und Ereigniszeile bleiben Folgearbeit.
**Test Evidence**: `tests/unit/entscheidungs_oberflaeche/hafen_panel_test.gd` (23 Fälle, am 2026-12-23 grün); Bilder `production/qa/evidence/story-016-hafen-panel/`
**Reviewed by**: self, no independent review

## Calls beyond the design
- Wortlaute „Wartend … TEU“, „… weitere Ziele: … TEU“, „1 weiteres Ziel: … TEU“, „Heute abgeliefert: … TEU“ und „Warten auf Kai: 1 Schiff“ (`assets/data/darstellung/hafen_panel.json`) · kept 2026-12-23
