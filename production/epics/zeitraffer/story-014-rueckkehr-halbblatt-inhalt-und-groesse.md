# Story 014: Rückkehr-Halbblatt: Inhalt und Größe

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: In Review
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: L (mehrere Tage)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regeln 11, 12 und 14, UI Requirements, Formulas F8, Edge Cases „Fenster rechnet noch“, „Liste länger als das Halbblatt“, „Zahl der Brennpunkte ändert sich“)
**Requirement**: `TR-zeitraffer-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*
**UX Spec**: `design/ux/zeitraffer.md` (Status Approved, freigegeben vom Nutzer 2026-12-21, Commit 2e9f30dd; Mockups `design/ux/mockups/zeitraffer-*.png`)

Das Halbblatt nennt, was seit dem letzten Besuch geschah: Kopf „Seit {Wochentag Uhrzeit von `neu_ab_s`}“, Unterzeile „{Abwesenheit} · {N} Fenster“, Block NACHWEIS (Fenster in Form des Nachweises, „Nachweis wird gerechnet“ an seinem Platz) und Block VERLAUF (Logbuch-Zeilen chronologisch). Leere Blöcke entfallen. Es ist höchstens `blatt_hoehe_max` hoch, die Liste scrollt, der Knopf „Weiter“ steht unten; Hochziehen macht es zum Logbuch „Neu“. Seine Oberkante geht an die Karte für den Auto-Versatz.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§1, §3); ADR-0005 (§7, Lesesicht Nachweis)
**ADR Decision Summary**: Fenster liest das System über `LesesichtPort.nachweis_lesen(snapshot)` aus genau einem Snapshot je Bild; Logbuch-Zeilen aus dem Abschnitt `logbuch`. Kein Eintrag ist ein Befehl.
**ADR Version**: ADR-0007 2026-12-11; ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `ScrollContainer` mit Touch-Scroll im Web; Wischen über `InputEventScreenDrag`, nur der erste Finger zählt. Doppelter Fokus (4.6) für Tastaturwahl.

**Control Manifest Rules (this layer)**:
- Required: Lesen nur über Snapshots; Darstellung liest nur über `LesesichtPort`.
- Forbidden: Zeitraffer erhält nie `KommandoPort`; kein Darstellungsknoten liest aus mehr als einem Snapshot je Bild.
- Guardrail: Antwort auf Tippen höchstens 100 ms.

---

## Acceptance Criteria

*From GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`, scoped to this story:*

- [x] **AC-18** (UI, Regel 12) GIVEN der Spielstand aus Nachweis AC-54, WHEN die Rückkehr-Ansicht erscheint, THEN steht der Kopf „Seit {Zeit}“ mit Unterzeile, unter NACHWEIS steht F1 mit „Nachweis wird gerechnet“ über F2, und VERLAUF ist chronologisch.
- [x] **AC-21** (UI, Regel 14; Auto-Versatz (Karte Regel 7)) GIVEN 30 Einträge, THEN ist das Halbblatt höchstens 380 dp hoch (bei 844 dp), die Liste scrollt, der Knopf bleibt stehen, Ziehen über 30 % Zusatzhöhe öffnet das Logbuch mit „Neu“, und die Nachweisbahn liegt über der Oberkante.

---

## Implementation Notes

- Listenmodell aus Story 009 (Zeilen, „Ältere Einträge nicht gehalten“, Fenster); Grenze `neu_ab_s` aus Story 008.
- Form der Ergebniskarten nach Nachweis-GDD (Reihenfolge in der Liste 1, älteres oben). Wird ein Fenster Bereit, wechselt die Zeile ohne Animation (AC-30 in Story 013).
- Höhe `blatt_hoehe_max` (Prozent der Bildhöhe, Regeldatei); Oberkante je Änderung an die Karte melden.
- Hochziehen über 30 % Zusatzhöhe öffnet das Logbuch mit Filter „Neu“ und Merker `aus_rueckkehr` (nur im Speicher). Die Meldung beim Schließen prüft Story 015.
- Keine Pille „nicht gesichert“ im Kopf (Story 017).
- Übernimmt aus Story 006 (AC-28) die Anzeige: Nach abgebrochenem Besuch beginnen Kopf „Seit …“ und VERLAUF bei `neu_ab_s` vor dem Abbruch; im Screenshot-Satz mit belegen.
- Layout, Typografie und Glyphen aus der UX-Spec `design/ux/zeitraffer.md`. Screenshots mit dem Playwright-Plugin im Web-Build bei 390 × 844.

---

## Out of Scope

- Story 015: Knopf „Weiter“, Wischen nach unten und die Meldung „Ende der Rückkehr“; kein Halbblatt bei leeren Blöcken (AC-19).
- Story 016: Logbuch-Vollblatt und Filter „Alle“.

---

## Files

- `src/anzeige/zeitraffer/rueckkehr_halbblatt.gd` (neu)
- `src/anzeige/zeitraffer/rueckkehr_halbblatt.tscn` (neu)
- `production/qa/evidence/zr-rueckkehr.png`, `production/qa/evidence/zr-rueckkehr-30.png` (Belege)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: Screenshot der Rückkehr-Ansicht (AC-18) und mit 30 Einträgen (AC-21) in `production/qa/evidence/`

**Status**: [x] Belege liegen vor

---

## Dependencies

- Depends on: UX-Spec Zeitraffer (`design/ux/zeitraffer.md`, Approved); `production/epics/zeitraffer/story-008-besuchsgrenze-gesehen-bis-und-neu-ab.md`, `production/epics/zeitraffer/story-009-logbuch-haltung-und-verworfen.md`, `production/epics/zeitraffer/story-010-kern-zusammenfassungen-und-gleiches-logbuch.md`; Auto-Versatz der Karte aus `production/epics/karte/EPIC.md`
- Unlocks: `production/epics/zeitraffer/story-013-ende-und-einsetz-folge.md`, `production/epics/zeitraffer/story-015-ende-der-rueckkehr-an-die-entscheidungs-oberflaeche.md`, `production/epics/zeitraffer/story-016-logbuch-filter-eintragsarten-und-nur-lesen.md`

## Progress Notes (2026-12-22)

- Umgesetzt: `src/anzeige/zeitraffer/rueckkehr_halbblatt.gd`/`.tscn` (`RueckkehrHalbblatt`, nur reine Daten), Unterobjekt `halbblatt` und sieben `zr.*`-Texte in `assets/data/darstellung/zeitraffer_bild.json`, toleranter Ladeweg in `zeitraffer_bild_werte.gd`; Test `tests/unit/zeitraffer/rueckkehr_halbblatt_test.gd` (8 Fälle, grün; Gegenprobe ohne Höhenkappung rot); Zeitraffer-Suiten 164 Fälle grün.
- Belege in `production/qa/evidence/story-014-rueckkehr-halbblatt-inhalt-und-groesse/` (Godot, 390 × 844): `zr-rueckkehr.png` (AC-54-Satz: Kopf „Seit Mo 19:40“, „14 h · 2 Fenster“, F1 „Nachweis wird gerechnet“ über F2), `zr-rueckkehr-30.png` (30 Einträge, Blatt 380 hoch, Liste bis VERLAUF gescrollt, „Weiter“ fest unten).
- AC-18 teilweise: Kopf, Unterzeile, Reihenfolge der Fenster und chronologischer VERLAUF erfüllt; der Spielstand bildet Nachweis AC-54 nach, nicht aus dem echten Nachweis.
- AC-21 teilweise: höchstens 380 dp, Scrollen, fester Knopf, Schwelle 30 %, Signal `oberkante_geaendert`; offen die Geste, die Nachweisbahn über der Oberkante (Karte über das Signal) und das Öffnen des Logbuchs (Story 016).
- Abweichungen vom Mockup: F1 über F2 nach AC (Mockup umgekehrt); Kartenzeile „Linie … · Takt …“ mit Chevron fehlt (`Ergebniskarte.Daten` kennt sie nicht); kein Rahmen um die Ergebniskarte; Standard-Scrollleiste; Titel nicht fett; keine Trennlinien; Karte als flache Fläche.
- Eigene Entscheidungen: `ziehen_beendet(zusatz_h)` prüft die Schwelle und sendet `logbuch_neu_verlangt(true)`; Schwelle aus `halbblatt.zieh_schwelle_pct`; ohne Text-Formatierer der Platzhalter „{art} · {a}“; Fenster ohne Daten zeigt „wird gerechnet“; ungültige Einzelwerte in `halbblatt` fallen still auf Startwerte zurück (Abweichung von der null-Regel der übrigen Felder); Szene rendert über einen SubViewport mit `save_png`.

- Nachtrag 2026-12-22: Das Halbblatt bekommt im Host die echten Nachweis-Fenster als Ergebniskarten (43e6342b), mit Fensterkopf „Fenster ab {Wochentag} {Uhrzeit} · {Dauer}“ (bbd3a572) und der Zeile „Einmalig gezahlt“ (533621c6). AC-18 ist damit mit dem echten Nachweis im Host prüfbar; ein Beleg aus dem Host-Lauf fehlt noch. AC-21 offen: Geste, Nachweisbahn über der Oberkante (Karte), Öffnen des Logbuchs aus der Geste. Offen bleibt die Kartenzeile „Linie … · Takt …“ aus dem Mockup: Es fehlt nur ein Feld in `Ergebniskarte.Daten`. Die Bausteine regelt der Nachtrag 2026-12-22 zu ADR-0015 (vom Nutzer freigegeben); Umsetzung im Adapter, sobald die API der Nachweis-Session steht.
- 2026-12-22 (später): Die Kartenzeile „Linie … · Takt …“ steht (`Ergebniskarte.Daten.bezug_text`, e6486b3b), gebaut aus den Bausteinen der Nachweis-Lesesicht (Nachtrag zu ADR-0015). Beleg aus der Belegszene mit dem echten Adapter: `zr-014-bausteine-kartenzeile-web.png`. Offen: Der Host kennt keine Linien- und Hafennamen und zeigt Kennungen („Linie 3“); einen Takt nennt er nur bei `takt_setzen`; der Zusatz „galt nur {Dauer}, dann zurückgenommen“ braucht `t_i` in `NachweisLesesicht.Zeile`; der Chevron fehlt.
- 2026-12-22 (später): Unterzeile nennt „· abgeliefert {n} TEU“ der Abwesenheit (Fracht AC-63, 2af0f50f).
- 2026-12-22: Namen statt Kennungen in allen Zeilenarten und Ergebniskarten (78cff454, `HostZeitrafferNamen`, `ki_name` als Klasse B). Beleg `production/qa/evidence/zeitraffer-namen-2026-12-22.md`. Offen: Ereignisse nach `nachlauf_s` heißen nur „Ereignis“; Richtung, Zeit und Dauer der Ereigniszeilen fehlen.
- 2026-12-22: Gesten gebaut (`BlattZug`). Griff, Kopf und die ganz oben stehende Liste nach unten gewischt wirken wie „Weiter“, Hochziehen über 30 % oder Wischen nach oben öffnet das Logbuch „Neu“, sonst federt das Blatt in 200 ms zurück; Escape wirkt wie „Weiter“. Werte im Unterobjekt `zug` von `zeitraffer_bild.json`. Test `blatt_wischen_test.gd` mit Touch-Ereignissen. AC-21 offen nur noch für die Nachweisbahn über der Oberkante. Beleg `production/qa/evidence/zeitraffer-gesten-zeiten-2026-12-22.md`.
- 2026-12-22 (Nachtrag 2): Block NACHWEIS und Filter „Neu“ zeigen nur Fenster, die seit dem letzten Besuch fertig wurden oder noch rechnen (Regeln 12, 16, 18a; `LogbuchListe.fenster_neu`); „Alle“ zeigt weiter alle. Vorher standen alle gehaltenen Fenster im Halbblatt, und „Neu“ prüfte den Fensterbeginn. Tests: `host_rueckkehr_zeiten_test.gd`, `host_zeitraffer_fenster_test.gd`. Offen: Wird neu geladen, ohne dass das Verstecken gesichert hat, erscheint das Fenster erneut, weil in Live kein Platz geschrieben wird (Spielstand Regel 7, `platz_takt_s`).
- 2026-12-23: Halbblatt mit dem echten Nachweis und Hochziehen zum Logbuch „Neu“ belegt ([zeitraffer-host-2026-12-23.md](../../qa/evidence/zeitraffer-host-2026-12-23.md)). AC-18: F1 rechnend über F2 zeigt die Belegszene (`zr-rueckkehr-web.png`) und prüft `test_reihenfolge_fenster_und_eintraege`; der Host behält die Reihenfolge der Lesesicht. AC-21: Die Bahn über der Oberkante prüft `bahn_zeigen_test.gd` mit der echten Karte.
