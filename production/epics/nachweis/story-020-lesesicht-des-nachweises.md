# Story 020: Lesesicht des Nachweises im Snapshot

> **Epic**: Nachweis
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean; am selben Tag nach ADR-0015 angepasst)

## Context

**GDD**: `design/gdd/nachweis.md` (Interactions with Other Systems, Zeilen Karte, Zeitraffer/Logbuch, Test-Messung; UI Requirements, Reihenfolge in der Liste; Regel 7; AC-33 Lesen, AC-44 Markierung, AC-47 Bahn)
**Requirement**: `TR-nachweis-012` (Lesesicht für Karte, Rückkehr-Ansicht, Logbuch und Test-Messung; nach dem Laden ohne Rechnung verfügbar)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Karte, Rückkehr-Ansicht, Logbuch und Test-Messung lesen den Nachweis nur über seine Lesesicht im Snapshot. Vorbild ist die Prognose: `KernLesesichtPort.prognose_lesen(snapshot)` holt `prognose.lesesicht()` und stempelt sie. Diese Story baut die Lesesicht des Nachweises und den Zugang über den `LesesichtPort`.

**ADR Governing Implementation**: ADR-0015: Schnittstellen des Nachweises (Lücke 3: Kerbe nur auf Gesehen); ADR-0005: Fachsystem-Modulvertrag (§3 Lesesichten, §7 Zeilen Karte, Zeitraffer/Logbuch, Test-Messung); ADR-0007: Darstellung (Lesesichten als einziger Leseweg, Snapshot je Bild); ADR-0006: Prognose- und Nachweis-Pipeline (Diagramm: Ergebnisse je Fenster → Nachweis-Lesesicht)
**ADR Decision Summary**: Die Darstellung liest Spielzustand nur über Snapshots und Lesesichten; Lesesichten enthalten nur Werte oder tiefe Kopien, und Lesen ändert nichts. Die Test-Messung liest die Nachweis-Lesesicht und schreibt nichts.
**ADR Version**: 2026-12-11 (ADR-0005); 2026-12-11 (ADR-0007); 2026-12-11 (ADR-0006)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Lesesicht nach dem Vertrag aus ADR-0005 (`Lesesicht`, `LesesichtPort`); Stempel mit Snapshot-ID und Spielzeit.

**Control Manifest Rules (Core / Presentation)**:
- Required: Lesesicht enthält nur Werte oder tiefe Kopien; Lesen ändert Prüfsumme und Fehlerzähler nicht.
- Required: Die Darstellung liest nur über `LesesichtPort` (ADR-0007).

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (TR-nachweis-012, AC-33, AC-44, AC-47, UI Requirements), auf diese Story zugeschnitten:*

- [ ] **AC-1 Inhalt und Reihenfolge.** Die Lesesicht liefert die gehaltenen Fenster nach Beginn (älteres zuerst) mit Beginn und Länge, je Fenster die Einträge in Log-Reihenfolge mit Zustand, Stufe, Satz (bzw. Bausteinen), Betrag, Vergleich, Bahn und Kerbe, „aufgelöst“, „Einmalig gezahlt“ und Grund bei „nicht ermittelt“, und den Rest-Eintrag immer zuletzt. Ein Fenster, das noch rechnet, erscheint nur mit Beginn und Zustand.
- [ ] **AC-2 Atomar und ohne Rechnung (GDD AC-33; TR-nachweis-012).** Vor der Freigabe eines Fensters zeigt die Lesesicht für keinen Eingriff Stufe, Betrag oder Satz; nach der Freigabe alle im selben Snapshot. Nach dem Laden eines Spielstands liegen fertige Fenster ohne neue Rechnung vor.
- [ ] **AC-3 Test-Messung (GDD AC-44; Interactions).** Je Eingriff liefert die Lesesicht `sp`, `se`, `vergleich` und `abstand`; ein Eingriff mit `vergleich` = 9 ist als „nicht für die Trefferquote“ markiert und trägt kein `abstand`.
- [ ] **AC-4 Zugang und keine Wirkung.** `KernLesesichtPort` liefert die Lesesicht des Nachweises gestempelt mit Snapshot-ID und Spielzeit, ohne angemeldeten Nachweis `null`. Zweimaliges Lesen liefert gleiche Werte, und Prüfsumme und Fehlerzähler bleiben gleich. Die Lesesicht meldet für einen Eintrag ohne Bahn (Kaikauf, aufgelöste Linie aus GDD AC-47) keine Kerbe.
- [ ] **AC-5 Kerbe nur auf Gesehen (ADR-0015 Lücke 3; GDD Regel 13).** Die Lesesicht meldet die Kerbe eines Eintrags mit Bahn nur im Zustand Gesehen; auf Bereit und Im Logbuch meldet sie keine Kerbe.

---

## Implementation Notes

- Vorbild: `src/kern/kern_lesesicht_port.gd` (`prognose_lesen`), `src/systeme/prognose/prognose_lesesicht.gd`. Der Zugang am `LesesichtPort` ändert Dateien des Kerns (wie bei der Prognose); `/story-readiness` prüft, ob das in dieser Story oder in einer Folgestory des Epics Simulationskern geschieht.
- Die Kerbe bleibt bis zum Ende des Besuchs, in dem der Nachweis zuerst erschien (Regel 13). Nach ADR-0015 meldet die Lesesicht sie nur auf Gesehen (AC-5); den Zustand Gesehen liefert Story 019, deshalb hängt diese Story an 019.
- Die Felder für Satz und Bausteine füllt Story 016 (blockiert über Story 007); die Lesesicht führt sie von Anfang an, damit diese Story nicht auf 016 wartet.
- Die Lesesicht enthält keine Zahlen, die die Darstellung umrechnen müsste, außer dem Betrag als Rohzahl mit `skala_geld`.

---

## Out of Scope

- Story 021: `verdraengt_bei_naechstem_eingriff`.
- Zeichnen von Liste und Karte (Presentation-Epics, noch ohne Epic).

---

## Files

- `src/systeme/nachweis/nachweis_lesesicht.gd` (neu)
- `src/kern/kern_lesesicht_port.gd`, `src/kern/ports/lesesicht_port.gd`
- `tests/integration/nachweis/nachweis_lesesicht_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_lesesicht_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-015-fertigstellen-rest-und-zusammen.md`, `production/epics/nachweis/story-018-zustandsautomat-und-fenster-halten.md`, `production/epics/nachweis/story-019-gesehen-und-im-logbuch.md`
- Unlocks: `production/epics/nachweis/story-021-lesesicht-verdraengt-bei-naechstem-eingriff.md`, `production/epics/nachweis/story-026-integration-neuer-besuch-und-verdraengung.md`
