# Story 011: Logstreifen und Karte im Lauf

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: L (mehrere Tage)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regeln 3, 5 und 6, Visual/Audio Requirements, Game Feel, Formulas F3, F4, F8; Edge Cases „Bildmaß ändert sich“, „nicht gesichert im Lauf“)
**Requirement**: `TR-zeitraffer-002`, `TR-zeitraffer-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*
**UX Spec**: `design/ux/zeitraffer.md` (Status Approved, freigegeben vom Nutzer 2026-12-21, Commit 2e9f30dd; Mockups `design/ux/mockups/zeitraffer-*.png`)

Links steht der knochenweiße Logstreifen (56 dp) mit Gesamtzeit, Zeitstrichen, Ankunftspunkten, Ereignis-Klammern, Stichtags-Marken und dem Läufer mit Wochentag und Uhrzeit von `t_lauf`; rechts die gestauchte Karte in der Darstellung Lauf. Jedes Zeichen erscheint, wenn der Läufer es erreicht. Steht der Läufer, ist der Rest getönt, und nach `warte_hinweis_ms` erscheint „Netz holt auf …“. Die Karte gehört dem Epic Karte und Netzdarstellung; dieses System ruft sie nur über „Lauf“, `t_lauf` und „Ende“.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§3, §6 gekürzte Scheibe, §1 Snapshots)
**ADR Decision Summary**: Entnahme im Pull-Verfahren je Bild, nie per Signal je Ereignis; jeder Darstellungsknoten liest je Bild genau einen Snapshot. Im Lauf rechnet der Kern gekürzte Scheiben, damit kein Bild länger als 33 ms dauert (ZR AC-35, vorläufig bis zum Spike).
**ADR Version**: ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: 2D-Linien ohne Antialiasing-Saum (4.7, Verhaltensänderung) beim Zeichnen der Striche beachten. Zeichnen per `_draw()` und `queue_redraw()` nur bei Änderung.

**Control Manifest Rules (this layer)**:
- Required: Lesen nur über Snapshots, genau einmal je Bild.
- Required: Der Zeitraffer zeichnet nur Einträge mit Wert 3 = 1.
- Forbidden: Kein Darstellungsknoten liest in einem Bild aus mehr als einem Snapshot; der Zeitraffer entnimmt nie über ein Signal je Ereignis.
- Guardrail: Zeitraffer-Lauf hält die 33-ms-Grenze (ZR AC-35).

---

## Acceptance Criteria

*From GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`, scoped to this story:*

- [x] **AC-16** (Visual, Regeln 6 und 10) GIVEN 14 h mit 8 Ankünften, einem Ereignis und einem Stichtag, WHEN bei 50 % des Laufs `zr-lauf.png` entsteht, THEN ist der Streifen 56 dp breit und zeigt „14 h“ und das Läufer-Etikett, Ankunftspunkte stehen nur über dem Läufer, und die Karte zeigt keine Namen, Marken, Frachtpunkte oder Prognose. *(Die Darstellung Lauf der Karte baut `production/epics/karte/`; dieser Beleg entsteht mit der echten Karte.)*
- [ ] **AC-35** (Performance, **vorläufig: Spike**) GIVEN das Referenzgerät im Web-Build und 14 h Abwesenheit, THEN dauert kein Bild des Laufs länger als 33 ms. *Vorläufig bis zum Zeitraffer-Spike (ZR OQ-8, `wand_pct`); bis dahin Messung im Web-Build am Desktop als Teilbeleg, Gerätemessung offen.*
- [x] **AC-12, Teil Darstellung** (Regel 7; aus Story 005 übernommen 2026-12-21) GIVEN der Zustand Aufholen, THEN liegt die Aufholen-Decke über der Fläche und die Pille zeigt beide Weltzeiten (gerechnet und Ziel) wie im Mockup `zeitraffer-3-aufholen.png`.

---

## Implementation Notes

*Derived from ADR-0007 §1, §3, §6:*

- Geometrie aus Story 003, Lauf-Uhr aus Story 002, Einträge aus Story 005. Außer Gesamtzeit und Läufer-Uhr kein Text im Streifen; „nicht gesichert“ steht nur im Hinweisband.
- Bildmaß-Änderung: `y(t)` und Stauchung ohne Übergang neu rechnen; der Lauf läuft weiter.
- Die Darstellung Lauf der Karte (ohne Namen, Marken, Frachtpunkte, Prognose) baut das Karte-Epic (`production/epics/karte/EPIC.md`, noch ohne Stories). Bis dahin gegen eine Karten-Attrappe entwickeln; AC-16, Teil Karte, schließt erst mit der echten Karte.
- Farben, Lochung, Glyphen und Läufer-Etikett nach UX-Spec `design/ux/zeitraffer.md` und Art Bible.
- Screenshot `zr-lauf.png` mit dem Playwright-Plugin im Web-Build; nicht mit dem eingebauten Browser.

- Aufholen-Decke und Pille mit beiden Weltzeiten (UX-Spec `zeitraffer.md`, Zeile „Aufholen-Decke und Pille“, Mockup `zeitraffer-3-aufholen.png`) gehören hierher: Teil „die Pille zeigt beide Weltzeiten“ von AC-12, seit 2026-12-21 aus Story 005 übernommen. Die Werte liefert `ZeitrafferAbnehmer.pille_gerechnet_s()` und `pille_zielzeit_s()`.
---

## Out of Scope

- Story 012: Eingabe im Lauf, Tasten, Ansage.
- Story 013: Hinausfahren des Streifens und Einsetz-Folge.

---

## Files

- `src/anzeige/zeitraffer/logstreifen.gd` (neu)
- `src/anzeige/zeitraffer/logstreifen.tscn` (neu)
- `production/qa/evidence/zr-lauf.png` (Beleg)
- `production/qa/evidence/story-011-lauf-streifen-und-karte-im-lauf-evidence.md` (Beleg mit Sign-off)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: `production/qa/evidence/zr-lauf.png` + sign-off in `production/qa/evidence/story-011-lauf-streifen-und-karte-im-lauf-evidence.md`; Bildzeiten als JSON in `production/qa/evidence/`

**Status**: [x] Belege liegen vor; Bilder vom Nutzer abgenommen am 2026-12-23 ([Evidence](../../qa/evidence/story-011-lauf-streifen-und-karte-im-lauf-evidence.md)); AC-35 am Gerät offen

---

## Dependencies

- Depends on: UX-Spec Zeitraffer (`design/ux/zeitraffer.md`, Approved); `production/epics/zeitraffer/story-002-gezeigte-zeit-halt-und-warte-hinweis.md`, `production/epics/zeitraffer/story-003-zeitstriche-und-zeichendichte.md`, `production/epics/zeitraffer/story-005-abnehmer-am-ereignisstrom-und-tipp.md`; Darstellung Lauf der Karte aus `production/epics/karte/EPIC.md`
- Unlocks: `production/epics/zeitraffer/story-013-ende-und-einsetz-folge.md`

## Progress Notes (2026-12-22)

- Umgesetzt: Streifen, Pille, Warte-Tönung und Aufholen-Decke (`logstreifen.gd`, `logstreifen_zeichen.gd`, `streifen_geometrie.gd`); Zeichen je Bild aus dem Ereignisstrom (`streifen_zeichen_quelle.gd`, `Logstreifen.zeichen_anhaengen`, b09d1c5d); Host hängt den Streifen ein (ade0ac2c) und liest die Bildgröße bei Resize neu (b1fafdaa).
- Nachtrag 2026-12-22 (ADR-0007 §3, vom Nutzer freigegeben): Besitzer je Zeichenart. Ankunftspunkt und Stichtags-Marke nur mit Besitzer 1, Ereignis-Klammern mit jedem Besitzer. Der vorläufige Filter `ZeitrafferAbnehmer.nur_zeichen()` (alles außer Besitzer 1 weg) ist entfernt. Ein Ereignis, das beim geladenen Stand schon aktiv ist, bekommt jetzt eine Klammer ab t0 aus der Lesesicht `ereignisse` des Snapshots (`StreifenZeichenQuelle.offene_klammern`, `HostZeitraffer.aktive_ereignisse`, Hook `Ereignisse.lesesicht`, Anmeldung in `Host.sichten_der_darstellung`); ein späteres `ereignis_ende` schließt sie über k. Tests rot gesehen, dann grün.
- Belege: `production/qa/evidence/story-011-lauf-streifen-und-karte-im-lauf/` (`zr-lauf`, `zr-warten`, `zr-aufholen`, je Godot und Web), Übersicht `production/qa/evidence/zeitraffer-web-2026-12-22.md`.
- AC-12 Teil Darstellung erfüllt (`zr-aufholen-web.png`: Decke über der Fläche, Pille „Netz holt auf · Di 03:00 von Di 13:40“).
- AC-16 offen: Beleg bei 50 % mit der echten Darstellung Lauf der Karte (Karte-Epic); bisher Belegszene mit Kartenfläche.
- AC-35 offen: Messung am Referenzgerät (Spike, ZR OQ-8).
- Evidence-Datei mit Sign-off (`story-011-…-evidence.md`) steht aus; Sign-off durch den Lead.
- 2026-12-23: AC-16 mit der echten Karte belegt (`zr-lauf.png`, [zeitraffer-host-2026-12-23.md](../../qa/evidence/zeitraffer-host-2026-12-23.md)). Die Welt hatte zwei Ankünfte bis zur Mitte; acht Ankünfte und eine Klammer zeigt nur die Belegszene. AC-35 bleibt offen: Teilbeleg am Desktop mit Software-Grafik und fremder Last, kein Lauf hielt 33 ms; Referenzgerät nicht gemessen. Evidence-Datei `story-011-lauf-streifen-und-karte-im-lauf-evidence.md` angelegt, Sign-off des Leads offen.
- 2026-12-23 (später): Sign-off erteilt, die Bilder sind vom Nutzer abgenommen ([Evidence](../../qa/evidence/story-011-lauf-streifen-und-karte-im-lauf-evidence.md)). Die älteren Einträge, die ihn offen nennen, sind damit überholt. Offen bleibt AC-35.
