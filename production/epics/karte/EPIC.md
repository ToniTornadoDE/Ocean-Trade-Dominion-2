# Epic: Karte und Netzdarstellung

> **Layer**: Presentation
> **GDD**: design/gdd/karte-und-netzdarstellung.md
> **Architecture Module**: `src/anzeige/karte/` (Presentation, Bildschirm Karte)
> **Status**: Ready
> **Stories**: Not yet created — run `/create-stories karte`
> **Control Manifest**: Version 2026-12-20
> **Governing ADRs**: ADR-0003, ADR-0005, ADR-0007, ADR-0008, ADR-0009, ADR-0013
> **Engine Risk**: HIGH (ADR-0003, ADR-0007, ADR-0009 HIGH; Godot 4.7.2, Knowledge Risk HIGH laut `docs/engine-reference/godot/VERSION.md`)
> **Requirements covered by Accepted ADRs**: 11 / 12

## Overview

Dieses Epic baut unter `src/anzeige/karte/` die Karte: die Spielwelt als ruhige, gedruckte Seekarte im Hochformat mit Küsten und Häfen, eigenen Routen in Hausfarbe mit Taktringen und Stundenmarken, fahrenden Rümpfen, fremden Linien (auch der KI-Reederei, gedämpft) und den Zeichen einer Entscheidung: Engpass-Marke, Messing-Strichelung der Prognose und Nachweislinie mit Kerbe. Die Karte besitzt keinen Spielzustand und liest den Kern nicht direkt. Sie liest nur Lesesichten der Fachsysteme, zeichnet jedes Bild aus genau einem Snapshot und sendet nie ein Kommando (ADR-0007). Das Epic legt Ebenenfolge 1 bis 14, Platzwahl in Schritten mit Meldung an den Host, Dichte-Stufen, Ausschnitt (Welt fest, Nahsicht per Knopf), Trefferflächen, Render-on-Demand mit `welle_fps`/`rumpf_fps`, Touch mit nur dem ersten Finger und die Ruf-Schnittstellen zu Zeitraffer, Rückkehr, Logbuch (16), Entscheidungs-Oberfläche (17) und Einstieg (19) um. Browser-Zoom, Gesten-Sperren, Safe Area und reduzierte Bewegung kommen aus dem Web-Plattform-Bündel (ADR-0009); die Schließzeiten der Nachweis-Folge aus ADR-0013. Panels, Sheets und Kommandos gehören 17; die Karte meldet nur, was getroffen wurde.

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

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/karte-und-netzdarstellung.md (AC-1 bis AC-44) verified, dazu KI-Reederei AC-46 und AC-47
- Logic and Integration stories have passing tests in `tests/unit/karte/` and `tests/integration/karte/`
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
