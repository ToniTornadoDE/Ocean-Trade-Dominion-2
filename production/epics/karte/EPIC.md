# Epic: Karte und Netzdarstellung

> **Layer**: Presentation
> **GDD**: design/gdd/karte-und-netzdarstellung.md
> **Architecture Module**: `src/anzeige/karte/` (Presentation, Bildschirm Karte)
> **Status**: Ready
> **Stories**: 42 angelegt (001 bis 026 am 2026-12-21 mit `/create-stories karte`, 027 bis 042 am 2026-12-24; Stand 2026-12-24: 16 Done, 14 In Review, 2 In Progress, 7 Ready, 3 Blocked); Tabelle unter „Stories“
> **Control Manifest**: Version 2026-12-20
> **Governing ADRs**: ADR-0003, ADR-0005, ADR-0007, ADR-0008, ADR-0009, ADR-0013
> **Engine Risk**: HIGH (ADR-0003, ADR-0007, ADR-0009 HIGH; Godot 4.7.2, Knowledge Risk HIGH laut `docs/engine-reference/godot/VERSION.md`)
> **Requirements covered by Accepted ADRs**: 11 / 12

## Overview

Dieses Epic baut unter `src/anzeige/karte/` die Karte: die Spielwelt als ruhige, belebte Seekarte im Hochformat mit Küsten und Häfen, eigenen Routen in Hausfarbe mit Taktringen und Stundenmarken, fahrenden Rümpfen, fremden Linien (auch der KI-Reederei, gedämpft) und den Zeichen einer Entscheidung: Engpass-Marke, Messing-Strichelung der Prognose und Nachweislinie mit Kerbe. Die Karte besitzt keinen Spielzustand und liest den Kern nicht direkt. Sie liest nur Lesesichten der Fachsysteme, zeichnet jedes Bild aus genau einem Snapshot und sendet nie ein Kommando (ADR-0007). Das Epic legt Ebenenfolge 1 bis 14, Platzwahl in Schritten mit Meldung an den Host, Dichte-Stufen, Ausschnitt (Welt fest, Nahsicht per Knopf), Trefferflächen, Render-on-Demand mit `welle_fps`/`rumpf_fps`, Touch mit nur dem ersten Finger und die Ruf-Schnittstellen zu Zeitraffer, Rückkehr, Logbuch (16), Entscheidungs-Oberfläche (17) und Einstieg (19) um. Browser-Zoom, Gesten-Sperren, Safe Area und reduzierte Bewegung kommen aus dem Web-Plattform-Bündel (ADR-0009); die Schließzeiten der Nachweis-Folge aus ADR-0013. Panels, Sheets und Kommandos gehören 17; die Karte meldet nur, was getroffen wurde.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0003: Host, Hauptschleife und Web-Plattform | Hauptschleife, Sichtbarkeit, Scheibenbudget, Leerlaufmodus. Deckt TR-karte-003 und -010 (zusammen mit ADR-0007). | HIGH |
| ADR-0005: Fachsystem-Modulvertrag | Lesesichten der Fachsysteme, Besitzer und `quelle` (Sortierschlüssel innerhalb einer Ebene). Teilbezug für TR-karte-012. | HIGH |
| ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand | Lesesichten als einziger Leseweg, ein Bild = ein Snapshot, Render-on-Demand, Platzwahl in Schritten, Touch und Antwortbudgets, Ruf-Schnittstellen. Deckt TR-karte-001, -002, -003, -004, -006, -007, -008 und -010. | HIGH |
| ADR-0008: Test- und Messinfrastruktur | gdUnit4 headless, Fakes, Test-Seams, Sonden; Architektur-Scan „Karte schreibt nie“. Deckt TR-karte-001 (Test). | HIGH |
| ADR-0009: Web-Plattform-Bündel | Gesperrter Browser-Zoom, Doppeltipp, Pull-to-Refresh und Zurück-Wischen (§3, §5); `safe_o`/`safe_u` vom Host (§2, §4); wirksamer Wert der reduzierten Bewegung (§7). Deckt TR-karte-005, -009 und -011. | HIGH |
| ADR-0013: Schließzeiten des Nachweises für die Darstellung | Wertobjekt mit `schliessen_halten_ms` und `schliessen_max_ms`; Karte als Empfänger in „Rückkehr-Einsetzen“ und „Nachweis-Folge“. Keine eigene TR. | LOW |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-karte-001 | Die Karte liest nur Lesesichten von Weltdaten, Liniennetz, Schiffe, Engpass, Fracht, Brennpunkte, Prognose, Nachweis, Ereignisse und Identität. Sie schreibt nie, sendet kein Kommando und ändert die Prüfsumme nicht. Test: 1000 Bilder plus Tipps ergeben ein leeres Kommando-Log. | ADR-0007 §1, §2; ADR-0008 ✅ |
| TR-karte-002 | Ein Bild, ein Snapshot: Alle Ebenen eines Bildes tragen dieselbe Snapshot-Kennung. Nur fahrende Rümpfe werden zwischen zwei Snapshots interpoliert (`rumpf_ort`, Bogenlänge, L64). | ADR-0007 §1, §5, §6 ✅ |
| TR-karte-003 | Render-on-Demand: Neu gezeichnet wird nur bei neuem Snapshot, Übergang oder Ziehen. Im Leerlauf gilt `welle_fps` 10 bei eigenem fahrendem Rumpf im Bild, sonst `rumpf_fps` 1, ohne Bewegung 0. Am Gerät: 10 ± 1 Bilder/s, ohne eigenen Rumpf ≤ 1. | ADR-0003, ADR-0007 §5 ✅ |
| TR-karte-004 | Touch: Nur der erste Finger zählt; Touch-ID beim Aufsetzen merken (iOS liefert IDs ≠ 0). Tipp unter 12 dp und 500 ms. Ziehen nur in der Nahsicht, 1:1 ohne Nachlauf. Pinch, Doppeltipp und Langdruck ohne Wirkung. Gesperrte Ränder: 20 dp seitlich, 24 dp plus Safe Area oben. | ADR-0007 §7 ✅ |
| TR-karte-005 | Im Web-Export sind Browser-Zoom, Doppeltipp-Zoom, Pull-to-Refresh und Zurück-Wischen technisch gesperrt. Die Seite zoomt nicht und lädt nicht neu. | ADR-0009 §3, §5 ✅ |
| TR-karte-006 | Platzwahl (12 Sektoren je Hafen, Dichte-Stufe) nur bei geänderter Geometrie, nie je Bild und nie beim Ziehen; je Bild ganze Häfen bis `platzwahl_bild_us` (Klasse B, Platzhalter 4 000 µs), Schritt im Bild davor beim Host angemeldet, Kern-Scheibe um denselben Betrag gekürzt, nie unter `budget_min_us`; Ergebnis gleich einem Lauf am Stück. Summe ≤ 16 ms geschätzt, beim Bau zu messen. | ADR-0007 §6; ADR-0003 ✅ |
| TR-karte-007 | Bildrate: Beim Ziehen in der Nahsicht ≥ 55 FPS, höchstens ein Bild Versatz zum Finger. Die Treffer-Meldung an 17 steht im selben Bild wie das Ende des Tipps. Referenz: iPhone 18 Pro im Safari-Tab. | ADR-0007 §5 bis §7 ✅ |
| TR-karte-008 | Schnittstellen: Ruf-Eingänge Nah, Welt, Fokus, Linienfilter, Hafenauswahl, Hafenwahl und Sheet-Oberkante (von 17), Lauf, `t_lauf`, Ende und Halbblatt-Oberkante (von 16), Einstieg und Welt (von 19). Ausgänge: Treffer, Ausschnitt-Zustand, Element-Rechtecke in Bildschirm-dp, „Tipp im Lauf“, „Ende der Einsetz-Folge“. | ADR-0007 §1, §5, §7 ✅ (Vertrag) |
| TR-karte-009 | Ändern sich Bildmaß, Drehung, Browserleiste oder Safe Area, werden `massstab_ue` und Platzwahl ohne Übergang neu gerechnet. Die Formel braucht `safe_o` und `safe_u` vom Host. | ADR-0009 §2, §4 ✅ |
| TR-karte-010 | Im versteckten Tab zeichnet die Karte nichts. Bei der Rückkehr und bei einem Snapshot, der in der Zeit zurückspringt, erscheint das neue Bild ohne Übergang. | ADR-0003, ADR-0007 §5 ✅ |
| TR-karte-011 | Reduzierte Bewegung schaltet die Heckwelle und alle Übergänge ab; nur das Schlussbild. Umschalten wirkt sofort bzw. ab dem nächsten Übergang. Quelle: Feld „Bewegung reduzieren“ im Sheet „Darstellung“ von 17; die Karte liest nur den wirksamen Wert. | ADR-0009 §7 ✅ |
| TR-karte-012 | Feste Ebenenfolge 1 bis 14. Innerhalb einer Ebene ist nach `quelle` sortiert, damit nichts flackert. Die Zeichenliste ist für Tests lesbar. | ❌ No ADR (ADR-0007 §5, ADR-0005 §6 und ADR-0008 §6 berühren es nur; stabile Zeichenordnung und Test-Seam „Zeichenliste“ nicht festgelegt) |

Abdeckung: 11 von 12 Anforderungen sind durch Accepted-ADRs gedeckt. Quellen: `docs/architecture/tr-registry.yaml` (Anforderungstexte, gekürzt), `docs/architecture/requirements-traceability.md` (Stand 2026-12-11) und die Tabellen „GDD Requirements Addressed“ der ADRs. TR-karte-005, -009 und -011 stehen in der Matrix noch auf „❌ geplant“; ADR-0009 (Accepted 2026-12-14) deckt sie seither. Kein Proposed-ADR vorhanden (15 von 15 Accepted, `adr-status.sh` 2026-12-20).

## Untraced Requirements

- **TR-karte-012** (Ebenenfolge, Sortierung nach `quelle`, lesbare Zeichenliste): Keine Accepted-ADR legt die stabile Zeichenordnung fest; der Test-Seam „Zeichenliste“ fehlt in der Seam-Tabelle von ADR-0008 §6 (Befund seit Architektur-Review 2026-12-07, offen im Review 2026-12-11). Stufe standard, Layer Presentation: Information, keine Sperre. Die Story dazu läuft ohne governing ADR, oder `/architecture-decision` ergänzt den Seam vorher.

## Offene Punkte vor Stories

- **UX-Spec:** `design/ux/hauptbildschirm.md` deckt die Karte (Leiste, Nah-Knopf, Zonen, Schriftgröße der Hafennamen; UX-Vermerk im Systems-Index).
- **KN OQ-4** („vor `/create-epics`“, Sperre von Browser-Zoom und Doppeltipp): beantwortet durch ADR-0009 §3 und §5.
- **KN OQ-1** (Dauer eines Platzwahl-Laufs, `platzwahl_bild_us` 4 000) und **KN OQ-5** (Akku der Heckwelle, AC-36): Frist Prüfpunkt A; Messung beim Bau der Karte.
- **KN OQ-2** (Drei-Sekunden-Blick): erster MVP-Spieltest.

## An dieses Epic verwiesen (aus anderen Epics)

- **KI-Reederei AC-46** (Visual: KI-Linie `#9C9888`, 2 dp, gedämpfte Rümpfe) und **AC-47** (UI: Infokarte „Südkreuz“ ohne Buttons), aus `production/epics/ki/EPIC.md`. `/create-stories karte` ordnet sie Stories zu; AC-46 braucht als Visual/Feel einen Lead-Sign-off.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | [Kartenknoten im Host, liest nur Snapshots](story-001-kartenknoten-liest-nur-snapshots.md) | Integration | Done with Notes | ADR-0007, ADR-0008, ADR-0003, ADR-0013 |
| 002 | [Zeichenliste mit fester Ebenenfolge, nur Positionen skalieren](story-002-zeichenliste-und-ebenenfolge.md) | Logic | Done with Notes | N/A (TR-karte-012 ohne ADR) |
| 003 | [Formeln Maßstab, Nahsicht-Versatz, Auto-Versatz und Ringüberlappung](story-003-massstab-versatz-ringe.md) | Logic | Done with Notes | ADR-0009, ADR-0007 |
| 004 | [Rumpfort auf der Bogenlänge, fremde und KI-Linien, Heckwelle ohne Wirkung](story-004-rumpfort-fremde-linien-heckwelle.md) | Logic | Done with Notes | ADR-0007 |
| 005 | [Platzwahl je Hafen: Sektoren, Bahnenband und Dichte-Stufe](story-005-platzwahl-sektoren-und-dichte.md) | Logic | Done with Notes | ADR-0007 |
| 006 | [Platzwahl nur bei geänderter Geometrie, in Schritten mit Anmeldung beim Host](story-006-platzwahl-in-schritten.md) | Integration | Done with Notes | ADR-0007, ADR-0003 |
| 007 | [Gesten: erster Finger, Tipp gegen Ziehen, kein Nachlauf](story-007-gesten-erster-finger.md) | Logic | Done with Notes | ADR-0007 |
| 008 | [Treffer: genau ein Ziel je Tipp nach Vorrang](story-008-treffer.md) | Logic | Done with Notes | ADR-0007 |
| 009 | [Bildrate und Render-on-Demand, versteckter Tab, reduzierte Bewegung](story-009-bildrate-und-render-on-demand.md) | Logic | Done with Notes | ADR-0007, ADR-0003, ADR-0009 |
| 010 | [Nahsicht und Welt auf Ruf, Neuberechnung bei geändertem Bildmaß](story-010-nahsicht-welt-und-bildmass.md) | Integration | Done | ADR-0007, ADR-0009 |
| 011 | [Fokus mit Auto-Versatz über Sheet und Rückkehr-Halbblatt](story-011-auto-versatz-sheet-und-halbblatt.md) | Integration | Done | ADR-0007 |
| 012 | [Abdeckung für Hafenauswahl, Hafenwahl und Linienfilter](story-012-abdeckung-hafenauswahl-hafenwahl-linienfilter.md) | Integration | Done | ADR-0007 |
| 013 | [Einstieg: Element-Rechtecke, Führungsring und Ruf „Welt“ von System 19](story-013-einstieg-rechtecke-und-fuehrungsring.md) | Integration | Done | ADR-0007 |
| 014 | [Lauf im Zeitraffer: gestauchte Karte, Tipp beendet den Lauf](story-014-lauf-im-zeitraffer.md) | Integration | Done | ADR-0007 |
| 015 | [Rückkehr-Einsetzen und Nachweis-Folge im Besuch](story-015-rueckkehr-einsetzen-und-nachweis-folge.md) | Integration | Done | ADR-0013, ADR-0007 |
| 016 | [Beleg Ruhebild, Graustufen, Fokus und KI-Linie](story-016-beleg-ruhebild-und-fokus.md) | Visual/Feel | In Review | ADR-0007 |
| 017 | [Beleg Nahsicht, kleines Gerät, Stufe-1-Dichte und Treffer auf KI-Linie](story-017-beleg-nahsicht-klein-stufe1.md) | Visual/Feel | In Review | ADR-0007 |
| 018 | [Beleg Rümpfe je Zustand, Dichte-Stufen und Heckwelle](story-018-beleg-ruempfe-und-heckwelle.md) | Visual/Feel | In Review | ADR-0007 |
| 019 | [Beleg Frachtpunkte: Stufen, Umriss, Besitz und Platzmangel](story-019-beleg-frachtpunkte-stufen.md) | Visual/Feel | In Review | ADR-0007, ADR-0005 |
| 020 | [Beleg Frachtpunkte: Linienfilter, Schwinden, reduzierte Bewegung und Zeitraffer](story-020-beleg-frachtpunkte-filter-und-schwinden.md) | Visual/Feel | In Review | ADR-0007, ADR-0009 |
| 021 | [Beleg Bahnen: Prognose-Strichelung und Nachweislinie](story-021-beleg-bahnen-prognose-und-nachweis.md) | Visual/Feel | Done with Notes | ADR-0007 |
| 022 | [Beleg Nachweis auf der Karte: Grundsatz-Bogen, Graustufen, Drei-Sekunden-Blick, Kerbe](story-022-beleg-nachweis-auf-der-karte.md) | UI | In Review | ADR-0007 |
| 023 | [Leistung am Gerät: Bildrate, Treffer im selben Bild, Platzwahl-Schritte, 150 Rümpfe](story-023-leistung-am-geraet.md) | Integration | In Progress | ADR-0007, ADR-0008, ADR-0003 |
| 024 | [Gesten-Sperre im Safari-Tab und Akku der Heckwelle](story-024-gesten-sperre-und-akku-am-geraet.md) | Integration | In Progress | ADR-0009 |
| 025 | [Beleg Engpass-Marke: Gründe, Auswahl der drei und fremder Stau](story-025-beleg-engpass-marke.md) | Visual/Feel | In Review | ADR-0007, ADR-0005 |
| 026 | [Beleg Engpass-Marke: Einsetzen nach dem Zeitraffer, Abstände und Farbsehen](story-026-beleg-engpass-einsetzen-und-abstaende.md) | Visual/Feel | In Review | ADR-0007, ADR-0009 |
| 027 | [Container am Kai und stehender Kran](story-027-container-und-kran-am-kai.md) | Visual/Feel | In Review | ADR-0007 |
| 028 | [Kielwasser neben fahrenden eigenen Rümpfen](story-028-kielwasser.md) | Visual/Feel | In Review | ADR-0007, ADR-0009 |
| 029 | [Zier-Uhr mit Takt, Wellen und Brandung](story-029-zier-uhr-wellen-und-brandung.md) | Visual/Feel | In Review | ADR-0007, ADR-0003, ADR-0009 |
| 030 | [Wolken mit Schatten](story-030-wolken.md) | Visual/Feel | In Review | ADR-0007 |
| 031 | [Möwen und Fischerboote](story-031-moewen-und-fischerboote.md) | Visual/Feel | Ready | ADR-0007 |
| 032 | [Leuchtfeuer am Heimathafen](story-032-leuchtfeuer.md) | Visual/Feel | Ready | ADR-0007 |
| 033 | [Der Kran arbeitet, wenn ein Schiff am Kai liegt](story-033-kran-arbeitet.md) | Visual/Feel | Ready | ADR-0007 |
| 034 | [Eröffnungsfahrt auf der Karte](story-034-eroeffnungsfahrt-auf-der-karte.md) | Integration | Blocked | ADR-0007 |
| 035 | [Beleg belebte Karte: leiser als jedes Zeichen](story-035-beleg-belebte-karte.md) | Visual/Feel | Blocked | ADR-0007 |
| 036 | [Bildrate und Akku der Belebung am iPhone messen](story-036-belebung-am-iphone-messen.md) | Integration | Blocked | ADR-0007, ADR-0008 |
| 037 | [Vorschau der ersten Fernlinie](story-037-vorschau-der-ersten-fernlinie.md) | Visual/Feel | In Review | ADR-0007 |
| 038 | [Dunkle Kontur um alle Kartentexte](story-038-kontur-der-kartentexte.md) | Visual/Feel | In Review | ADR-0007 |
| 039 | [Ladung auf eigenen Rümpfen](story-039-ladung-auf-dem-rumpf.md) | Visual/Feel | Ready | ADR-0007 |
| 040 | [Eigene Rümpfe schaukeln sanft](story-040-ruempfe-schaukeln.md) | Visual/Feel | Ready | ADR-0007 |
| 041 | [Laufstriche auf eigenen Linien](story-041-laufstriche.md) | Visual/Feel | Ready | ADR-0007 |
| 042 | [Ring bei Ankunft und Ablegen](story-042-hafenring.md) | Visual/Feel | Ready | ADR-0007 |

**Belebte Karte (2026-12-24, Entscheidung des Nutzers, neuer Einstieg).** Baureihenfolge: 038, 039, 027, 028, dann 029 bis 033, 040 bis 042, 034, zuletzt 035 und 036; 037 ist unabhängig. 027 bis 034 und 037 bis 042 sind je für sich sichtbar, 035 belegt das Ganze, 036 misst am iPhone. 027 und 028 brauchen nur den Schnitt des Untergrunds (Paket D). 029 bis 033 und 040 bis 042 sind seit dem Nachtrag zu ADR-0007 §5 (vom Nutzer am 2026-12-24 freigegeben) frei, 034 wartet auf den Vorlauf der Gründung (`design/gdd/einstieg.md`, N10). Neue Kriterien: KN AC-48 bis AC-62 sowie die geänderten AC-8, AC-33 und AC-36.

**Übertragene Kriterien (2026-12-21).** Neben KN AC-1 bis AC-47 und KI-Reederei AC-46/AC-47 nehmen die Stories die Karten-Anteile auf, die andere Epics an dieses Epic abgegeben haben: Schiffe und Reisen AC-49 bis AC-53 und AC-62 (Stories 004, 018, 023), Fracht und Nachfrage AC-57 bis AC-64 (Stories 019, 020), Prognose AC-44 und AC-45 (Story 021), Brennpunkte und Maßnahmen AC-35 (Story 016), Nachweis AC-61, AC-62, AC-65, AC-70 bis AC-72 und AC-74 (Stories 015, 021, 022). Engpass und Grundsätze AC-33 bis AC-38 (Stories 025, 026). Übernommene ausgelagerte TRs: TR-schiffe-008 (Story 023), TR-nachweis-013 (Story 015). Die ausgelagerten Tipp-Antwort-TRs TR-fracht-011, TR-schiffe-012, TR-liniennetz-012, TR-engpass-010 und TR-wirtschaft-010 betreffen Panels und Blätter und gehören der Entscheidungs-Oberfläche. Panel-, Listen- und Sheet-Kriterien dieser Epics (zum Beispiel Fracht AC-65 bis AC-68, Schiffe AC-54 bis AC-58, Engpass AC-39 bis AC-43, KI AC-47 ohne den Treffer) gehören der Entscheidungs-Oberfläche.

**Offene Punkte aus dem Zuschnitt.**
- Erledigt 2026-12-21: Nachweis AC-72 (Kerbe als Tipp-Ziel) ist in KN Regel 15, Formel `treffer`, Edge Cases und neuem KN AC-45 nachgezogen (Entscheidung des Nutzers). Logik in Story 008, Beleg in Story 022.
- KI AC-47, Fracht AC-63 (Rückkehr-Ansicht) und Nachweis AC-65, AC-70, AC-71 schließen erst mit den Gegenstücken in den Epics Entscheidungs-Oberfläche und Zeitraffer, Rückkehr, Logbuch.
- Den wirksamen Wert „Bewegung reduzieren“ (EO Regel 24) liefert noch niemand; Story 001 sieht eine injizierte Quelle vor, bis dahin gilt `PlattformLage.reduzierte_bewegung_system`.

QL-STORY-READY übersprungen (Lean-Modus).

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/karte-und-netzdarstellung.md (AC-1 bis AC-62) verified, dazu KI-Reederei AC-46 und AC-47, dazu die übertragenen Kriterien unter „Stories“
- Logic and Integration stories have passing tests in `tests/unit/karte/` and `tests/integration/karte/`
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
