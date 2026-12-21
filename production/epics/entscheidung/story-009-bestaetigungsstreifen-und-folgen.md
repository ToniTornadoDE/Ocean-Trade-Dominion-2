# Story 009: Bestätigungsstreifen, Nachweis-Hinweis und Folgen nach der Annahme

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regel 7; Edge Cases; AC-13, AC-45); übernommen `TR-nachweis-017` (Anzeige-Teil, Epic Nachweis)
**Requirement**: `TR-oberflaeche-006`; übernommen `TR-nachweis-017`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Rückfragen vor Käufen, vor `linie_aufloesen`, vor „Neue Welt“ und vor „Ersetzen“ sind keine eigene Ebene, sondern ein Streifen im offenen Sheet. Vor einem Eingriff, der einen Nachweis-Auftrag verdrängt, steht der Nachweis-Hinweis. Nach angenommenen Kommandos schließt oder bleibt der Stapel je nach Herkunft.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1, §2); ADR-0006: Prognose- und Nachweis-Pipeline (§3, Lesesicht `verdraengt_bei_naechstem_eingriff`)
**ADR Decision Summary**: Der Streifen ist Darstellungszustand im Sheet, nicht im Stapel. Vor dem Bestätigen eines verdrängenden Eingriffs zeigt die EO „Damit bleibt der Nachweis ab {Wochentag} {Uhrzeit} ohne Ergebnis.“; der Hinweis sperrt nichts und kostet keinen Tipp.
**ADR Version**: ADR-0007 2026-12-11; ADR-0006 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: keine besonderen.

**Control Manifest Rules (this layer)**:
- Required: Nachweis-Hinweis im Sheet als unterste Lesezeile des Kopfs über `daumen_oben`, im Bestätigungsstreifen als Zeile seines Texts.
- Forbidden: Zinnober am Ausführen-Knopf von `linie_aufloesen`.
- Guardrail: Stapel bleibt bei höchstens 2 Ebenen.

---

## Acceptance Criteria

- [ ] **AC-13** (Regel 7) **GIVEN** das Investieren-Blatt aus dem Kaikauf im Hafen-Panel (Hafen bekannt) mit annehmbarem `kai_kaufen`, **WHEN** der Eintrag getippt wird, **THEN** klappt im selben Sheet ein Bestätigungsstreifen mit Preis, Kasse danach, Nachweis-Hinweis und „nicht rückbaubar“ auf; er ersetzt den Listenbereich, direkt unter `daumen_oben` steht der Eintrag „Hafen: Rotterdam · ändern ›“ (48 dp), und der Stapel bleibt bei 2 Ebenen. „Abbrechen“ schließt nur den Streifen. **GIVEN** im Linien-Panel ist eine Schiffszahl gewählt, **WHEN** „Linie auflösen“ den Streifen öffnet, **THEN** sind Felder und Liste ersetzt und die Wahl ist verworfen (Z3). Bei `linie_aufloesen` ist der Ausführen-Knopf ein Umriss ohne Zinnober.
- [ ] **AC-45** **GIVEN** `FAKE_KERN` nimmt `linie_aufloesen` an, **WHEN** die Antwort kommt, **THEN** ist der Stapel geschlossen und `FAKE_KARTE` erhält das Ende des Linienfilters (Z1). **GIVEN** `FAKE_KERN` nimmt `kredit_aufnehmen` aus dem Kontor an, **WHEN** die Antwort kommt, **THEN** ist das Kontor offen (KZ1). **GIVEN** `FAKE_LS` ohne freien Kreditrahmen, **WHEN** das Kredit-Sheet öffnet, **THEN** sind alle Chips gesperrt, der Grund steht als Lesezeile, und der Kontor-Eintrag „Kredit“ war bedienbar (KZ2). **GIVEN** eine Wahl im Reiter Am Kai, **WHEN** auf Bei Stau gewechselt wird, **THEN** ist die Wahl verworfen und `daumen_oben` unverändert (KZ3). **GIVEN** der Abrechnungsbogen in der Folge mit 2 offenen Brennpunkten, **WHEN** er am Griff geschlossen wird, **THEN** öffnet die Brennpunktliste wie nach „Weiter“ (KZ4).
- [ ] **TR-nachweis-017** (Anzeige) **GIVEN** `FAKE_LS` mit `verdraengt_bei_naechstem_eingriff` für ein Fenster ab Dienstag 06:00, **WHEN** ein Brennpunkt-Sheet mit gewählter Maßnahme und danach ein Bestätigungsstreifen eines Kaufs gezeichnet werden, **THEN** steht „Damit bleibt der Nachweis ab Dienstag 06:00 ohne Ergebnis.“ im Sheet als unterste Lesezeile des Kopfs über `daumen_oben` und im Streifen als Zeile seines Texts; der Primärknopf bleibt frei, und kein zusätzlicher Tipp ist nötig. Ohne Eintrag in der Lesesicht fehlt die Zeile.

---

## Implementation Notes

- Streifen als Zustand des Sheets (Listenbereich ersetzt), nicht als Stapel-Ebene.
- Inhalte des Streifens kommen aus dem besitzenden System (Investitionen UI-2, Liniennetz, Spielstand).
- Das dritte Kriterium formuliert TR-nachweis-017 als prüfbaren Fall; Wortlaut und Ort wie im Nachweis-Epic und im Control Manifest (Presentation, Required). Wochentag und Uhrzeit kommen aus der Lesesicht des Nachweises.
- Folgen nach der Annahme je Herkunft: Linie aufgelöst schließt den Stapel, Kredit aus dem Kontor kehrt zum Kontor zurück.

---

## Out of Scope

- Story 011: Hafenwahl im Kaikauf („ändern ›“)
- Story 012, 013: Kredit- und Tilgen-Sheet im Einzelnen
- Story 015: Grundsätze-Blatt

---

## Files

- `src/anzeige/oberflaeche/bestaetigungsstreifen.gd` (neu), `src/anzeige/oberflaeche/sheet.gd`
- `tests/unit/entscheidungs_oberflaeche/bestaetigungsstreifen_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/entscheidungs_oberflaeche/bestaetigungsstreifen_test.gd`, grün.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-005-pruefen-waehlen-senden-warten.md`
- Unlocks: `production/epics/entscheidung/story-011-hafenwahl-linie-anlegen-schiffskauf.md`, `production/epics/entscheidung/story-012-kredit-und-tilgen-sheet.md`
