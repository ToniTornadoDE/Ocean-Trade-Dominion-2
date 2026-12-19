# Story 011: Neustart, Verwerfen und Anforderungsnummer

> **Epic**: Prognose
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Regeln 2 und 10; States and Transitions „Lauf“; AC-5, AC-27, AC-28 Teil Bestätigen, Schließen, Pausiert)
**Requirement**: `TR-prognose-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Es gibt höchstens einen sichtbaren Lauf. Eine neue Anforderung ersetzt ihn, Schließen und Überdecken verwerfen ihn, Pausiert verwirft alle Forks. Das Weiterlaufen der Spielzeit startet keinen Lauf neu. Nach dem Bestätigen eines Kandidaten startet die Prognose den neuen Lauf mit den offenen Kandidaten selbst. Dazu gehört die Anforderungsnummer mit dem Sonderfall „doppelter Neustart“ aus ADR-0006 §2 (Gegenstück: Entscheidungs-Oberfläche Regel 15).

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§2, „Steuerung“, „Bestätigen“, „Doppelter Neustart“, „Anforderungsnummer“)
**ADR Decision Summary**: Jede Anforderung ersetzt den laufenden oder wartenden Lauf, außer bei Anlass `&"katalog_neu"` mit gleicher gefilterter Liste wie der nach dem Bestätigen selbst gestartete Lauf. Ein einziger Zähler vergibt Anforderungsnummern, streng steigend über die Sitzung, auch über `welt_gruenden`; eine unterdrückte Anforderung gibt die Nummer des selbst gestarteten Laufs zurück.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: StringName-Anlässe (`&"oeffnen"`, `&"wahl"`, `&"zurueck"`, `&"katalog_neu"`, `&"schliessen"`, `&"ueberdeckt"`).

**Control Manifest Rules (Feature)**:
- Required: Jede Anforderung ersetzt den laufenden oder wartenden Lauf, außer im Sonderfall „doppelter Neustart“. Anforderungsnummer: ein einziger Zähler im Laufzustand, nicht in Verwaltungsdaten oder Prüfsumme; jede neu vergebene Nummer ist größer als jede frühere. Bestätigen läuft über `KommandoPort`, nicht über den Port.

---

## Acceptance Criteria

- [ ] **AC-1 Ersetzen (GDD AC-5).** Liefert bei einem Lauf in Reift eine andere Oberfläche Kandidaten, ist der alte Lauf verworfen, seine Forks sind freigegeben, und es gibt genau 1 laufenden Lauf.
- [ ] **AC-2 Kein Neustart durch Spielzeit (GDD AC-27).** Läuft bei einem Lauf in Reift die Spielzeit im Hauptverlauf um 3 600 s weiter, ohne Bestätigung und bei offener Oberfläche, startet der Lauf nicht neu, und seine Startsekunde bleibt gleich.
- [ ] **AC-3 Bestätigen, Schließen, Pausiert (GDD AC-28).** Bestätigt der Spieler bei 3 Kandidaten Kandidat 1 (Meldung `kommando_angenommen` passt nach Art, Ziel, neuem Wert und Besitzer 1), startet im nächsten Bild ein neuer Lauf mit den 2 offenen Kandidaten vom neuen Stand. `lauf_verwerfen(&"schliessen")` verwirft den Lauf, laufende Abschlüsse bleiben. Geht der Kern auf Pausiert, sind alle Forks des Laufs verworfen.
- [ ] **AC-4 Anforderungsnummer und doppelter Neustart (ADR-0006 §2).** Jede neu vergebene Nummer ist größer als jede frühere, auch über `welt_gruenden`. Der selbst gestartete Lauf nach dem Bestätigen erhält die nächste Nummer. Eine Anforderung mit Anlass `&"katalog_neu"` und gleicher gefilterter Liste wie dieser Lauf vergibt keine Nummer, startet keinen weiteren Lauf und gibt dessen Nummer zurück; mit Anlass `&"oeffnen"` und gleicher Liste ersetzt sie ihn mit neuer Nummer.

---

## Implementation Notes

- `lauf_verwerfen` vergibt keine Nummer; Neustarts ohne Anforderung (Wartet nach Live) behalten die Nummer.
- Ist nach dem Bestätigen kein Kandidat mehr offen, geht der Lauf nach Ruht, ohne neue Nummer.
- Die Meldung `kommando_angenommen` kommt aus dem Kern (ADR-0005 §7); die Prognose ist kein Fachsystem-Hook dafür. Den Anschluss im Kern so bauen wie für den Nachweis (Port-Aufruf), falls keiner existiert.

---

## Out of Scope

- Story 013: Abschluss für den angenommenen Kandidaten
- Story 014: Abschlüsse bei Pausiert

---

## Files

- `src/systeme/prognose/prognose.gd`
- `src/kern/kern.gd` (Meldung der Annahme an die Prognose, falls noch kein Weg besteht)
- `tests/unit/prognose/prognose_neustart_nummer_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_neustart_nummer_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/prognose/story-010-wartet-und-rueckfall.md`
- Unlocks: `production/epics/prognose/story-013-abschluss-beim-bestaetigen.md`


## Hinweis aus Story 008

Schon umgesetzt: `lauf_anfordern` ersetzt eine noch wartende (unverarbeitete) Anforderung. Hier bleibt das Ersetzen eines laufenden Laufs (GDD Regel 2, ADR-0006 §2).
