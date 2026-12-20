# Epic: Zeitraffer, Rückkehr, Logbuch

> **Layer**: Presentation
> **GDD**: design/gdd/zeitraffer-rueckkehr-logbuch.md
> **Architecture Module**: `src/anzeige/zeitraffer/` (Presentation, Bildschirm Zeitraffer; Spielstand-Abschnitt `logbuch` über `EigenabschnittQuelle`)
> **Status**: Ready
> **Stories**: Not yet created — run `/create-stories zeitraffer`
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

- **UX-Spec fehlt:** Der Systems-Index verlangt vor den Epics `/ux-design` für Lauf, Rückkehr und Logbuch. In `design/ux/` gibt es dafür keine Spec. UI-Stories brauchen sie vor `/story-readiness`.
- **Logbuch-Zusammenfassungen des Kerns fehlen noch:** TR-zeitraffer-008 liest sie über `LesesichtPort`; der Kern hat sie nicht (simulationskern/story-024, Umschnitt 2026-12-14). Ihr Bau gehört in dieses Epic oder als Vorbedingung in den Kern.
- **`max_n`** für `entnehmen(max_n)` (TR-zeitraffer-002) ist als Wert offen.
- **Zeitraffer-Spike:** ZR OQ-5 (liest der Web-Build `prefers-reduced-motion`), OQ-7 (gestauchte Karte bei Dichte Stufe 1 lesbar), OQ-8 und AC-35 (Bildzeit im Lauf, `wand_pct`).
- **Prüfpunkt A:** ZR OQ-6 (`lauf_min_s`, `lauf_voll_s`, 5 s) und OQ-9 (Halt bei sehr langer Abwesenheit).
- **Vor Alpha:** ZR OQ-10 (Zeilen mehrerer KI-Reedereien bündeln oder nicht).

## An dieses Epic verwiesen (aus anderen Epics)

- **KI-Reederei AC-48** (UI: Logbuch-Zeilen „Südkreuz erschließt Afrika.“ und „Südkreuz eröffnet Santos – Dakar.“), aus `production/epics/ki/EPIC.md`; die Strom-Einträge dafür prüft ki/story-016.
- **AC-B1 aus simulationskern/story-024** (Kern AC-31, Teil „Logbuch-Zusammenfassungen gleich bei Abnehmer und Überspringen“; Umschnitt 2026-12-14), Übertrag laut `production/epics/index.md`.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/zeitraffer-rueckkehr-logbuch.md (AC-1 bis AC-38) verified, dazu KI-Reederei AC-48 und AC-B1 aus simulationskern/story-024
- Logic and Integration stories have passing tests in `tests/unit/zeitraffer/` and `tests/integration/zeitraffer/`
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
