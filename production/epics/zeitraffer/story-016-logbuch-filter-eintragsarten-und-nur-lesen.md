# Story 016: Logbuch: Filter, Eintragsarten und nur lesen

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: In Review
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: L (mehrere Tage)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regeln 16, 17 und 19, Zustand Logbuch, Edge Case „neues Öffnen bei offenem Logbuch“); `design/gdd/ki-reederei.md` (AC-48)
**Requirement**: `TR-zeitraffer-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*
**UX Spec**: `design/ux/zeitraffer.md` (Status Approved, freigegeben vom Nutzer 2026-12-21, Commit 2e9f30dd; Mockups `design/ux/mockups/zeitraffer-*.png`)

Das Logbuch ist dieselbe Liste wie die Rückkehr-Ansicht, als Vollblatt mit Filter „Neu“ oder „Alle“. „Alle“ gruppiert nach Tagen, chronologisch, und öffnet beim neuesten Eintrag; Fenster stehen an ihrem Fensterbeginn. Eintragsarten: Nachweis-Fenster (Ergebniskarte), Abrechnung, Ereignis, KI. Eigene Eingriffe erscheinen nur über ihren Nachweis. Abrechnungs-, Ereignis- und KI-Zeilen sind nicht antippbar; Ergebniskarten reagieren wie im Nachweis. Die EO ruft das Logbuch mit „Logbuch öffnen“ und besitzt den Einstieg.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§1, §3)
**ADR Decision Summary**: Logbuch-Zeilen aus den Zusammenfassungen des Kerns, nicht aus dem Strom; Nachweis-Fenster je Öffnen aus der Lesesicht des Nachweises. Von den Kommandos stehen nur die KI-Kommandos `linie_kaufen` und `region_erschliessen` im Logbuch, kein Kredit.
**ADR Version**: ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Lange Listen im Web: nur sichtbare Zeilen instanziieren, falls die Bildzeit leidet. Doppelter Fokus (4.6).

**Control Manifest Rules (this layer)**:
- Required: Logbuch-Zeilen kommen aus den Zusammenfassungen des Kerns.
- Forbidden: Zeitraffer erhält nie `KommandoPort`; kein Eintrag ist ein Befehl.
- Guardrail: Antwort auf Tippen höchstens 100 ms.

---

## Acceptance Criteria

*From GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md` und `design/gdd/ki-reederei.md`, scoped to this story:*

- [x] **AC-23** (UI, Regel 16) GIVEN Einträge über 5 Tage, WHEN „Alle“ geöffnet wird, THEN stehen Tagesköpfe und chronologische Zeilen, der neueste Eintrag ist ohne Scrollen sichtbar, und Fenster stehen an ihrem Beginn.
- [x] **AC-24** (UI, Regel 17, Cross-System; deckt KI-Reederei **AC-48**) GIVEN in einer Periode der Lauf aus KI-Reederei AC-48, ein Ereignis mit Ankündigung, Beginn und Ende, ein Stichtag und eine eigene Maßnahme mit Nachweis, WHEN das Logbuch geöffnet wird, THEN zeigt es genau 1 Abrechnungszeile, 3 Ereigniszeilen, die 2 KI-Zeilen „Südkreuz erschließt Afrika.“ und „Südkreuz eröffnet Santos – Dakar.“, 1 Ergebniskarte, keine Zeile für den Kredit und keine eigene Zeile für die Maßnahme.
- [x] **AC-26** (UI, Regel 19) WHEN auf eine Abrechnungszeile getippt wird, THEN geschieht nichts; WHEN auf eine Ergebniskarte mit Kerbe getippt wird, THEN zeigt die Karte die Bahn (Nachweis, Game Feel).
- [x] **AC-31** GIVEN ein offenes Logbuch, WHEN „Öffnen“ kommt, THEN schließt es ohne Übergang, und der Lauf beginnt.

---

## Implementation Notes

- Listenmodell aus Story 009; Zeilen aus Story 010. Satzbausteine: Abrechnung „06:00 Abrechnung + 94 400“ (Saldo der Periode aus Wert 4 des `stichtag`-Eintrags, ADR-0007 §3a Punkt 4), Ereignis „Angekündigt/Begonnen/Beendet“ mit Winkel-Glyphe (Ereignisse (klein), UI Requirements), KI „{Reederei} eröffnet {Hub} – {Ziel}.“ und „{Reederei} erschließt {Region}.“ über Textschlüssel.
- Für AC-24 den Lauf aus KI AC-48 nutzen; die Strom-Einträge dafür sind in `production/epics/ki/story-016-ereignisstrom-fuer-das-logbuch.md` belegt. Die Zeilen kommen aber aus den Zusammenfassungen, nicht aus dem Strom.
- „Beendet“ eines abgelehnten Ereignisses ohne `ereignis_ende` aus der Lesesicht von Ereignisse (klein) (ADR-0007 §3).
- Tipp auf Ergebniskarte: wie im Nachweis (Bahn zeigen, Kerbe öffnet Karten der Linie) über den Weg der Karte, nicht über eine Referenz auf den Nachweis.
- Screenshots mit dem Playwright-Plugin im Web-Build.

---

## Out of Scope

- Story 015: Meldung „Ende der Rückkehr“ beim Schließen.
- Story 017: Hinweisband, Verbote, Graustufen.

---

## Files

- `src/anzeige/zeitraffer/logbuch_blatt.gd` (neu)
- `src/anzeige/zeitraffer/logbuch_blatt.tscn` (neu)
- `production/qa/evidence/zr-logbuch-alle.png`, `production/qa/evidence/zr-logbuch-arten.png` (Belege)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: Screenshot „Alle“ über 5 Tage (AC-23) und der Eintragsarten (AC-24, KI AC-48) in `production/qa/evidence/`

**Status**: [x] Belege liegen vor

---

## Dependencies

- Depends on: UX-Spec Zeitraffer (`design/ux/zeitraffer.md`, Approved); `production/epics/zeitraffer/story-009-logbuch-haltung-und-verworfen.md`, `production/epics/zeitraffer/story-010-kern-zusammenfassungen-und-gleiches-logbuch.md`, `production/epics/zeitraffer/story-014-rueckkehr-halbblatt-inhalt-und-groesse.md`, `production/epics/ki/story-016-ereignisstrom-fuer-das-logbuch.md`
- Unlocks: `production/epics/zeitraffer/story-015-ende-der-rueckkehr-an-die-entscheidungs-oberflaeche.md`, `production/epics/zeitraffer/story-017-hinweisband-verbote-und-graustufen.md`

## Progress Notes (2026-12-22)

- Umgesetzt: `src/anzeige/zeitraffer/logbuch_blatt.gd`/`.tscn` (`LogbuchBlatt`), Unterobjekt `logbuch` und 16 vorläufige `zr.lb_*`-Texte in `zeitraffer_bild.json`, toleranter Ladeweg in `zeitraffer_bild_werte.gd` (`uhr_text`); Test `tests/unit/zeitraffer/logbuch_blatt_test.gd` (9 Fälle, grün; Gegenproben ohne Sortierung bzw. ohne Ans-Ende-Scrollen rot); Zeitraffer-Suiten 173 Fälle grün.
- Belege in `production/qa/evidence/story-016-logbuch-filter-eintragsarten-und-nur-lesen/` (Godot, SubViewport 390 × 844): `zr-logbuch-alle.png` (5 Tage, Tagesköpfe, öffnet am Ende), `zr-logbuch-arten.png` (1 Abrechnung, 2 KI-Zeilen, 1 Ergebniskarte, 3 Ereignisphasen).
- AC-23 erfüllt; AC-31 erfüllt für das Blatt (`oeffnen_kam()` schließt synchron, den Lauf startet der Aufrufer).
- AC-24 teilweise: Zählung über die echte `LogbuchUebernahme` mit synthetischem Ring nach KI AC-48, nicht mit dem echten Kernlauf; offen „Beendet“ ohne `ereignis_ende` aus der Lesesicht von Ereignisse.
- AC-26 teilweise: Zeilen nicht antippbar, Karte mit Kerbe sendet `bahn_zeigen_verlangt(bezug)`; Tipp nur per `gui_input.emit` simuliert; „Kerbe öffnet die Karten der Linie“ nicht gebaut.
- Offen: Der Saldo der Abrechnung erscheint als rohe Ganzzahl („+ 94 400“), nicht als Geldbetrag über das Geldformat; Namen und Ereignistexte kommen über ein injiziertes Callable (ohne: „#id“).
- Risiko für Story 015: `oeffnen_kam()` sendet dasselbe `geschlossen(aus_rueckkehr)` wie das Schließen durch den Nutzer; 015 muss bei „Öffnen“ ohne Meldung schließen.
- Abweichungen vom Mockup: Ergebniskarte ohne Rahmen und Chevron (EO-Komponente unverändert), sichtbare Scrollleiste, Tagesköpfe nicht fett; Hinweis „Ältere Einträge nicht gehalten“ liegt beim Öffnen außerhalb des Bilds (nur im Test).
- 2026-12-22: Geldformat nachgezogen. Der Saldo kommt als Wirtschaft-Rohzahl und wird über den Geldformatierer der EO (`StufenChips.anzeige`/`betrag_text`, `rund_div` durch `logbuch.geld_skala` = 100 in `zeitraffer_bild.json`, wie `geld_skala` der EO) als ganzes Geld gesetzt („Abrechnung + 94 400“). Test `test_abrechnung_teilt_die_rohzahl_durch_die_geld_skala_und_rundet_halbe_von_null_weg`; Gegenprobe ohne Teilen rot. Offen bleiben echter KI-Lauf und Kerbe.

- Nachtrag 2026-12-22: Das Logbuch bekommt im Host die Nachweis-Fenster als Ergebniskarten mit Fensterkopf (43e6342b, bbd3a572); Touch im Web schaltet den Filter (2c40db6f). AC-24 offen: „Beendet“ ohne `ereignis_ende` aus der Lesesicht von Ereignisse. Seit heute liegt die Lesesicht `ereignisse` im Snapshot der Darstellung (Hook `Ereignisse.lesesicht`), der Leseweg ist also da; die Zeile selbst ist noch nicht gebaut. Dazu fehlt der Beleg mit einem echten KI-Lauf. AC-26 offen: Kerbe öffnet die Karten der Linie.
- 2026-12-22 (später): „Beendet“ ohne `ereignis_ende` gebaut. `LogbuchUebernahme.abgelehnte_beenden` schreibt für jedes Ereignis der Lesesicht mit Zustand Beendet und Ende = Beginn (Fracht lehnt ab) eine Zeile wie aus `ereignis_ende`, genau einmal, nach Zeit einsortiert (gleiches `logbuch` bei Zuschauen und Überspringen). `HostZeitraffer.logbuch_uebernehmen` ruft sie je Bild nach dem Ring. Tests rot, dann grün. AC-24 bleibt offen nur für den Beleg mit einem echten KI-Lauf. Grenze: Ist die Lesesicht über `nachlauf_s` (3 Tage) hinaus nie gelesen worden, fehlt die Zeile; je Bild wird gelesen, auch beim Überspringen.
- 2026-12-22: Namen statt Kennungen in allen Zeilenarten und Ergebniskarten (78cff454, `HostZeitrafferNamen`, `ki_name` als Klasse B). Beleg `production/qa/evidence/zeitraffer-namen-2026-12-22.md`. Offen: Ereignisse nach `nachlauf_s` heißen nur „Ereignis“; Richtung, Zeit und Dauer der Ereigniszeilen fehlen.
- 2026-12-22: Das Logbuch schließt per Touch an Griff und Kopf (Wischen nach unten oder Ziehen über 30 % der Blatthöhe, `BlattZug`); vorher ging nur Escape. Wischen in der Liste scrollt weiter. Beleg `production/qa/evidence/zeitraffer-gesten-zeiten-2026-12-22.md`.
- 2026-12-22 (Nachtrag 2): Block NACHWEIS und Filter „Neu“ zeigen nur Fenster, die seit dem letzten Besuch fertig wurden oder noch rechnen (Regeln 12, 16, 18a; `LogbuchListe.fenster_neu`); „Alle“ zeigt weiter alle. Vorher standen alle gehaltenen Fenster im Halbblatt, und „Neu“ prüfte den Fensterbeginn. Tests: `host_rueckkehr_zeiten_test.gd`, `host_zeitraffer_fenster_test.gd`. Offen: Wird neu geladen, ohne dass das Verstecken gesichert hat, erscheint das Fenster erneut, weil in Live kein Platz geschrieben wird (Spielstand Regel 7, `platz_takt_s`).
- 2026-12-23: AC-26 gebaut (63b9adeb). Tipp auf eine Ergebniskarte mit Kerbe, im Logbuch und im Halbblatt: Die Karte fährt in die Übersicht und legt die Bahn in den freien Teil über dem Blatt; das Logbuch geht dafür auf halbe Höhe, ein Tipp darüber oder Hochziehen stellt die volle Höhe her. Tests: `bahn_zeigen_test.gd` (echte Karte); Bilder in [zeitraffer-host-2026-12-23.md](../../qa/evidence/zeitraffer-host-2026-12-23.md). Stand vorher die Nahsicht, steht sie danach wieder an derselben Stelle (`test_nach_der_bahn_steht_die_nahsicht_wieder_an_derselben_stelle`); ein neues „Öffnen“ beginnt in der Übersicht.
- 2026-12-23: AC-24 mit echtem KI-Lauf geprüft: `logbuch_ki_lauf_test.gd` (Region, Kredit, Linie, Stichtag über den Ring des Kerns; Gegenprobe ohne Regionszeile rot). Ereignisphasen und Ergebniskarte prüft weiter `logbuch_blatt_test.gd`. AC-31: Der Zeitraffer ruft `oeffnen_kam` bei jedem neuen Öffnen.
- 2026-12-23: Die Liste endete fest bei 810 dp. Auf 568 dp hohen Bildern lagen die neuesten Einträge unter dem Bildrand. Jetzt endet sie über der Safe Area (`test_liste_endet_auf_jeder_bildhoehe_ueber_der_safe_area`, vorher rot).
- 2026-12-23: Scrollen im Logbuch und Ziehen am Halbblatt ab einer Ergebniskarte zählten als Tipp und zeigten die Bahn (Review-Befund, Fehler aus 63b9adeb). `BlattZug.ist_tipp` entscheidet jetzt für beide Blätter: Ab `ziehen.ab` (8 dp) Weg seit dem Aufsetzen ist es kein Tipp. Tests: vier Fälle in `blatt_wischen_test.gd`, vorher rot; Browserbild `zr-016-scrollen-ab-der-karte.png`.
