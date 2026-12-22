# Epic: Zeitraffer, Rückkehr, Logbuch

> **Layer**: Presentation
> **GDD**: design/gdd/zeitraffer-rueckkehr-logbuch.md
> **Architecture Module**: `src/anzeige/zeitraffer/` (Presentation, Bildschirm Zeitraffer; Spielstand-Abschnitt `logbuch` über `EigenabschnittQuelle`)
> **Status**: Ready
> **Stories**: 19 stories (12 Complete, 7 In Progress, 0 Ready), angelegt 2026-12-21, 019 am 2026-12-22 — siehe Abschnitt „Stories“
> **Control Manifest**: Version 2026-12-20
> **Governing ADRs**: ADR-0001, ADR-0002, ADR-0003, ADR-0005, ADR-0007, ADR-0009
> **Engine Risk**: HIGH (alle governing ADRs HIGH; Godot 4.7.2, Knowledge Risk HIGH laut `docs/engine-reference/godot/VERSION.md`)
> **Requirements covered by Accepted ADRs**: 11 / 12

## Overview

Dieses Epic baut unter `src/anzeige/zeitraffer/` den Beginn jedes Besuchs. Auf das Kern-Signal „Öffnen“ spielt es die Abwesenheit als Lauf von 2 bis 5 s ab: links ein knochenweißer Logstreifen mit Gesamtzeit, Zeitstrichen, Ankünften und Läufer, rechts die gestauchte Karte, gesteuert nur über die Rufe „Lauf“, `t_lauf` und „Ende“. Danach nennt die Rückkehr-Ansicht im Halbblatt, was seit dem letzten Besuch geschah: Nachweise je Fenster, Abrechnungen, Ereignisse und Züge der KI-Reederei. Das Logbuch ist dieselbe Liste mit Filter „Alle“ und hält die letzten `nachweis_fenster_max` Fenster. Technisch ist das System ein reiner Abnehmer: Es meldet sich am `EreignisstromPort` an, meldet `t_lauf` je Bild, entnimmt Ereignisse im Pull-Verfahren und liest Kern-Status und Logbuch-Zusammenfassungen über `LesesichtPort` (ADR-0007 §3). Es sendet kein Kommando. Sein einziger eigener Zustand ist der Spielstand-Abschnitt `logbuch` außerhalb der Simulations-Prüfsumme, den es über `EigenabschnittQuelle` an den Spielstand gibt (ADR-0002 §15). Zuschauen und Überspringen ergeben ein byte-gleiches `logbuch`. Sichtbarkeit kommt vom Host (ADR-0003); reduzierte Bewegung, Live-Region und Tasten kommen aus dem Web-Plattform-Bündel (ADR-0009). Das Ende der Rückkehr meldet es an die Entscheidungs-Oberfläche, die die Folge führt.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge | Kern-Ausführung und Zustände; `zeitraffer_us` an den Kern (Entscheidung 1). Deckt TR-zeitraffer-003 (mit ADR-0007). | HIGH |
| ADR-0002: Spielstand und Speicher-Port | Eigene Abschnitte außerhalb der Prüfsumme über `EigenabschnittQuelle` (§15), neue Welt: `logbuch` leer (§16 Schritt 4). Deckt TR-zeitraffer-007. | HIGH |
| ADR-0003: Host, Hauptschleife und Web-Plattform | Sichtbarkeit: Kern Pausiert über `sichtbarkeit_setzen(false)`. Deckt TR-zeitraffer-010. | HIGH |
| ADR-0005: Fachsystem-Modulvertrag | Schreibweg der Eigenabschnitte (§7), „Netz holt auf“ (§7). Deckt TR-zeitraffer-005 und -007 (mit ADR-0007 und ADR-0002). | HIGH |
| ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand | Abnehmer am Ereignisstrom, `t_lauf_melden`, `entnehmen(max_n)`, Pull mit Gegendruck, Abmelden beim Tipp, Logbuch aus Zusammenfassungen, gekürzte Scheibe im Lauf, `kern_status()` mit `oeffnen_seit`. Deckt TR-zeitraffer-001, -002, -003, -005, -006, -008, -009 und -012. | HIGH |
| ADR-0009: Web-Plattform-Bündel | `prefers-reduced-motion` und wirksamer Wert (§7); ein Ansage-Kanal je Build und Tastenweg über den Canvas-Fokus (§10). Deckt TR-zeitraffer-011 und -012. | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-zeitraffer-001 | Ein Lauf beginnt nur auf das Kern-Signal „Öffnen“ (Pause ≥ `besuch_pause_s`), das 16 über `LesesichtPort.kern_status()` liest. Bei einer neuen Welt gibt es keinen Lauf und keine Rückkehr-Ansicht. | ADR-0007 §3 (`oeffnen_seit`) ✅ |
| TR-zeitraffer-002 | 16 meldet sich über `EreignisstromPort.abonnieren()` an, meldet `t_lauf` je Bild mit `t_lauf_melden(t_lauf)` und entnimmt Ereignisse mit `entnehmen(max_n)` je Bild. Der Kern rechnet höchstens eine Scheibe über den zuletzt gemeldeten `t_lauf`; Prüfsumme und Zusammenfassungen bleiben gleich. Der Wert von `max_n` ist offen. | ADR-0007 §3 ✅ |
| TR-zeitraffer-003 | Laufdauer `lauf_ms` 2000 bis 5000 ms Wanduhr (Art Bible: höchstens 5 s). `zeitraffer_us` = `lauf_ms`·1000 geht an den Kern, 0 heißt Überspringen. | ADR-0007 §3 (`abonnieren(zeitraffer_us)`); ADR-0001 Entscheidung 1 ✅ |
| TR-zeitraffer-004 | Das Produkt `abw_s · e_ms` braucht 64-Bit-Ganzzahl (bis 4,3·10¹⁰). Alle Formeln nutzen ganzzahlig `rund_div` und `ab_div`. | ❌ No ADR (Ganzzahl-Pflicht und Fließkomma-Scan in ADR-0001, ADR-0005 und ADR-0008 §4 gelten nur für den Kern; gemeinsame `rund_div`/`ab_div` für die Darstellung ungeregelt) |
| TR-zeitraffer-005 | Fehlt die Scheibe, hält der Läufer, und nach 600 ms erscheint „Netz holt auf …“. Ab etwa 2,6 Tagen Abwesenheit; bei 100 Tagen rund 187 s Halt. | ADR-0007 §3 (Pull mit Gegendruck); ADR-0005 §7 ✅ |
| TR-zeitraffer-006 | Ein Tipp beendet den Lauf sofort: Abmelden mit `EreignisstromPort.abmelden()`, Puffer leer, Grenze `t_lauf` entfällt, Zustand Aufholen bis Live. | ADR-0007 §3 ✅ |
| TR-zeitraffer-007 | Abschnitt `logbuch`: höchstens 128 Zeilen zu 16 B plus 32 B (`gesehen_bis_s`, `neu_ab_s`, `kasse_gesehen`, `kasse_neu_ab`) plus Kennzeichen „verworfen“; außerhalb der Simulations-Prüfsumme, in der Datenprüfsumme des Platzes; neue Welt leer; headless nicht vorhanden. | ADR-0002 §15, §16; ADR-0005 §7 ✅ |
| TR-zeitraffer-008 | Die Logbuch-Zeilen kommen aus den Kern-Zusammenfassungen, unabhängig vom Puffer. Zuschauen und Überspringen ergeben ein byte-gleiches `logbuch`. | ADR-0007 §3 ✅ |
| TR-zeitraffer-009 | Kein Bild des Laufs dauert länger als 33 ms (14 h Abwesenheit, Referenzgerät). Vorläufig bis zum Zeitraffer-Spike; `wand_pct` dort zu messen. | ADR-0007 §6 (gekürzte Scheibe) ✅ |
| TR-zeitraffer-010 | Ist der Tab im Lauf kürzer als `besuch_pause_s` versteckt, ruhen Lauf-Uhr und Rechnen. Länger versteckt: neues „Öffnen“ beginnt neuen Lauf ab `t_lauf`, `gesehen_bis_s` rückt nicht vor. | ADR-0003 ✅ |
| TR-zeitraffer-011 | Reduzierte Bewegung aus dem Feld „Bewegung reduzieren“ im Sheet „Darstellung“ von 17 (System / An / Aus; „System“ folgt `prefers-reduced-motion`). Dann kein Lauf und kein Streifen. Ob der Web-Build die Systemeinstellung liest, ist offen (ZR OQ-5). | ADR-0009 §7 ✅ |
| TR-zeitraffer-012 | Der Lauf-Satz wird genau einmal über eine Live-Region (`accessibility_live`, Godot 4.7) angesagt. Leertaste und Escape beenden den Lauf, Escape schließt Halbblatt und Logbuch. | ADR-0009 §10; ADR-0007 §7 ✅ |

Abdeckung: 11 von 12 Anforderungen sind durch Accepted-ADRs gedeckt. Quellen: `docs/architecture/tr-registry.yaml` (Anforderungstexte, gekürzt), `docs/architecture/requirements-traceability.md` (Stand 2026-12-11) und die Tabellen „GDD Requirements Addressed“ der ADRs. TR-zeitraffer-011 steht in der Matrix noch auf „❌ geplant“; ADR-0009 (Accepted 2026-12-14) deckt sie seither. Kein Proposed-ADR vorhanden (15 von 15 Accepted, `adr-status.sh` 2026-12-20).

## Untraced Requirements

- **TR-zeitraffer-004** (64-Bit-Ganzzahl, `rund_div` und `ab_div` in den Formeln der Darstellung): Keine Accepted-ADR regelt Ganzzahl-Pflicht und gemeinsame Rundungsfunktionen außerhalb des Kerns (Befund seit Architektur-Review 2026-12-07, offen im Review 2026-12-11). Stufe standard, Layer Presentation: Information, keine Sperre. Die Story dazu läuft ohne governing ADR, oder `/architecture-decision` regelt es vorher.

## Offene Punkte vor Stories

- **UX-Spec freigegeben:** `design/ux/zeitraffer.md` ist seit 2026-12-21 Approved (Commit 2e9f30dd, Mockups `design/ux/mockups/zeitraffer-*.png`; `/ux-review` nicht gelaufen). Die Stories 011, 012, 014 und 017 sind damit Ready.
- **Logbuch-Zusammenfassungen des Kerns geregelt:** ADR-0007 §3a (Nachtrag 2026-12-21, Commit bdeab817, Wahl A des Nutzers) legt Ring, Lesemethoden und Hook `logbuch_werte` fest; ADR-0005 §7 und ADR-0001 Entscheidung 4 nachgezogen. Den Bau trägt Story 018 (Kern und Wirtschaft, Freigabe des Koordinators für geteilten Code), die Übernahme ins Logbuch Story 010. Das Control Manifest (2026-12-21, Commit f1f65289) führt die neuen Regeln.
- **`max_n`** für `entnehmen(max_n)` (TR-zeitraffer-002) ist als Wert offen.
- **Zeitraffer-Spike:** ZR OQ-5 (liest der Web-Build `prefers-reduced-motion`), OQ-7 (gestauchte Karte bei Dichte Stufe 1 lesbar), OQ-8 und AC-35 (Bildzeit im Lauf, `wand_pct`).
- **Prüfpunkt A:** ZR OQ-6 (`lauf_min_s`, `lauf_voll_s`, 5 s) und OQ-9 (Halt bei sehr langer Abwesenheit).
- **Vor Alpha:** ZR OQ-10 (Zeilen mehrerer KI-Reedereien bündeln oder nicht).

## An dieses Epic verwiesen (aus anderen Epics)

- **KI-Reederei AC-48** (UI: Logbuch-Zeilen „Südkreuz erschließt Afrika.“ und „Südkreuz eröffnet Santos – Dakar.“), aus `production/epics/ki/EPIC.md`; die Strom-Einträge dafür prüft ki/story-016.
- **AC-B1 aus simulationskern/story-024** (Kern AC-31, Teil „Logbuch-Zusammenfassungen gleich bei Abnehmer und Überspringen“; Umschnitt 2026-12-14), Übertrag laut `production/epics/index.md`.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | [Regeldaten, Laufdauer und `zeitraffer_us`](story-001-regeldaten-laufdauer-und-zeitraffer-us.md) | Logic | Complete | ADR-0007, ADR-0001 |
| 002 | [Gezeigte Zeit, Halt des Läufers und Warte-Hinweis](story-002-gezeigte-zeit-halt-und-warte-hinweis.md) | Logic | Complete | ADR-0007, ADR-0005 |
| 003 | [Zeitstriche, Zeichendichte und Ereignis-Spuren](story-003-zeitstriche-und-zeichendichte.md) | Logic | Complete | N/A (TR-zeitraffer-004 untraced); ADR-0007 §3 |
| 004 | [Besuchsbeginn und Zustandsmaschine](story-004-besuchsbeginn-und-zustaende.md) | Logic | Complete | ADR-0007 |
| 005 | [Abnehmer am Ereignisstrom, Rechengrenze und Tipp](story-005-abnehmer-am-ereignisstrom-und-tipp.md) | Integration | Complete | ADR-0007 |
| 006 | [Sichtbarkeit im Lauf und Rückkehr einmal je Besuch](story-006-sichtbarkeit-im-lauf-und-einmal-je-besuch.md) | Integration | Complete | ADR-0003, ADR-0007 |
| 007 | [Spielstand-Abschnitt `logbuch` als `EigenabschnittQuelle`](story-007-abschnitt-logbuch-als-eigenabschnitt.md) | Integration | Complete | ADR-0002, ADR-0005 |
| 008 | [Besuchsgrenze `gesehen_bis_s`, `neu_ab_s` und Kassenstände](story-008-besuchsgrenze-gesehen-bis-und-neu-ab.md) | Logic | Complete | ADR-0002, ADR-0005 |
| 009 | [Logbuch-Haltung und Kennzeichen „verworfen“](story-009-logbuch-haltung-und-verworfen.md) | Logic | Complete | ADR-0007, ADR-0002 |
| 010 | [Kern-Zusammenfassungen und gleiches Logbuch bei Zuschauen und Überspringen](story-010-kern-zusammenfassungen-und-gleiches-logbuch.md) | Integration | Complete | ADR-0007, ADR-0002, ADR-0001 |
| 011 | [Logstreifen und Karte im Lauf](story-011-lauf-streifen-und-karte-im-lauf.md) | Visual/Feel | In Progress (Streifen fertig; Karte, AC-35, Sign-off offen) | ADR-0007 |
| 012 | [Eingabe im Lauf, Tasten, Ansage und reduzierte Bewegung](story-012-eingabe-im-lauf-tasten-ansage-und-reduzierte-bewegung.md) | UI | In Progress (Eingabe fertig; Karte, Halbblatt, Gerät offen) | ADR-0009, ADR-0007 |
| 013 | [Ende des Laufs und Einsetz-Folge](story-013-ende-und-einsetz-folge.md) | Integration | In Progress (Knoten fertig; Web-Beleg, echte Karte offen) | ADR-0007 |
| 014 | [Rückkehr-Halbblatt: Inhalt und Größe](story-014-rueckkehr-halbblatt-inhalt-und-groesse.md) | UI | In Progress (Halbblatt fertig; Geste, Karte, Logbuch offen) | ADR-0007, ADR-0005 |
| 015 | [„Ende der Rückkehr“ an die Entscheidungs-Oberfläche](story-015-ende-der-rueckkehr-an-die-entscheidungs-oberflaeche.md) | Integration | Complete | ADR-0007 |
| 016 | [Logbuch: Filter, Eintragsarten und nur lesen](story-016-logbuch-filter-eintragsarten-und-nur-lesen.md) | UI | In Progress (Blatt fertig; echter KI-Lauf, Kerbe offen) | ADR-0007 |
| 017 | [Hinweisband, Verbote und Graustufen](story-017-hinweisband-verbote-und-graustufen.md) | Visual/Feel | In Progress (Belege fertig; Sign-off Lead, EO-Einhängung offen) | ADR-0007 |
| 018 | [Kern-Ring der Logbuch-Zusammenfassungen und Hook `logbuch_werte`](story-018-kern-ring-logbuch-zusammenfassungen-und-hook.md) | Integration | Complete | ADR-0007, ADR-0005, ADR-0001 |
| 019 | [Alle gezeigten Zeiten in Ortszeit](story-019-ortszeit-der-anzeige.md) | Logic | In Progress | ADR-0003 |

Abdeckung: GDD AC-1 bis AC-38 je genau einer Story, AC-39 in Story 019; KI-Reederei AC-48 in Story 016 (mit AC-24), AC-B1 aus simulationskern/story-024 in Story 018 (seit 2026-12-21; AC-13 bleibt in Story 010). Story 007 trägt zusätzlich die Kriterien L-1 bis L-3 aus ADR-0002 §15/§16 (Host-Anmeldung der Quelle), Story 010 L-4 und Story 018 R-1 und R-2 aus ADR-0007 §3a. QL-STORY-READY übersprungen (Lean-Modus).

Ready heißt hier: ADR-seitig frei. Die Integrations-Stories 013 und 015 laufen gegen Doubles von Karte und Entscheidungs-Oberfläche, bis deren Epics Stories haben; AC-17 und AC-16 (Teil Karte) schließen erst mit der echten Karte.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/zeitraffer-rueckkehr-logbuch.md (AC-1 bis AC-39) verified, dazu KI-Reederei AC-48 und AC-B1 aus simulationskern/story-024
- Logic and Integration stories have passing tests in `tests/unit/zeitraffer/` and `tests/integration/zeitraffer/`
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
