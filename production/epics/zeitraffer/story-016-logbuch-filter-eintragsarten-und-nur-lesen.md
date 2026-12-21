# Story 016: Logbuch: Filter, Eintragsarten und nur lesen

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: Blocked — BLOCKED: UX-Spec wartet auf Freigabe — `design/ux/zeitraffer.md` (Status In Review, Commit 1d6c6de0); Status bleibt Blocked, bis der Nutzer die Spec freigibt. Dazu hängt AC-24 an Story 010 (selbst Blocked, ADR-0007-Nachtrag)
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: L (mehrere Tage)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regeln 16, 17 und 19, Zustand Logbuch, Edge Case „neues Öffnen bei offenem Logbuch“); `design/gdd/ki-reederei.md` (AC-48)
**Requirement**: `TR-zeitraffer-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*
**UX Spec**: `design/ux/zeitraffer.md` (Status In Review, wartet auf Freigabe durch den Nutzer; Mockups `design/ux/mockups/zeitraffer-*.png`)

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

- [ ] **AC-23** (UI, Regel 16) GIVEN Einträge über 5 Tage, WHEN „Alle“ geöffnet wird, THEN stehen Tagesköpfe und chronologische Zeilen, der neueste Eintrag ist ohne Scrollen sichtbar, und Fenster stehen an ihrem Beginn.
- [ ] **AC-24** (UI, Regel 17, Cross-System; deckt KI-Reederei **AC-48**) GIVEN in einer Periode der Lauf aus KI-Reederei AC-48, ein Ereignis mit Ankündigung, Beginn und Ende, ein Stichtag und eine eigene Maßnahme mit Nachweis, WHEN das Logbuch geöffnet wird, THEN zeigt es genau 1 Abrechnungszeile, 3 Ereigniszeilen, die 2 KI-Zeilen „Südkreuz erschließt Afrika.“ und „Südkreuz eröffnet Santos – Dakar.“, 1 Ergebniskarte, keine Zeile für den Kredit und keine eigene Zeile für die Maßnahme.
- [ ] **AC-26** (UI, Regel 19) WHEN auf eine Abrechnungszeile getippt wird, THEN geschieht nichts; WHEN auf eine Ergebniskarte mit Kerbe getippt wird, THEN zeigt die Karte die Bahn (Nachweis, Game Feel).
- [ ] **AC-31** GIVEN ein offenes Logbuch, WHEN „Öffnen“ kommt, THEN schließt es ohne Übergang, und der Lauf beginnt.

---

## Implementation Notes

- Listenmodell aus Story 009; Zeilen aus Story 010. Satzbausteine: Abrechnung „06:00 Abrechnung + 94 400“ (Saldo der Periode, Lesesicht Wirtschaft), Ereignis „Angekündigt/Begonnen/Beendet“ mit Winkel-Glyphe (Ereignisse (klein), UI Requirements), KI „{Reederei} eröffnet {Hub} – {Ziel}.“ und „{Reederei} erschließt {Region}.“ über Textschlüssel.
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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: UX-Spec Zeitraffer (`design/ux/zeitraffer.md`, In Review, wartet auf Freigabe); `production/epics/zeitraffer/story-009-logbuch-haltung-und-verworfen.md`, `production/epics/zeitraffer/story-010-kern-zusammenfassungen-und-gleiches-logbuch.md`, `production/epics/zeitraffer/story-014-rueckkehr-halbblatt-inhalt-und-groesse.md`, `production/epics/ki/story-016-ereignisstrom-fuer-das-logbuch.md`
- Unlocks: `production/epics/zeitraffer/story-015-ende-der-rueckkehr-an-die-entscheidungs-oberflaeche.md`, `production/epics/zeitraffer/story-017-hinweisband-verbote-und-graustufen.md`
