# Story 010: Lesesicht `investitionen` und Vorprüfung `kauf_vorpruefen`

> **Epic**: Investitionen und Netzstile
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Regeln 11, 17, 19; Edge Case „Hafen nicht erschlossen“; AC-18, AC-26)
**Requirement**: `TR-investitionen-008`, `TR-investitionen-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Lesesicht je Besitzer zeigt erschlossene Regionen, `erschlossen(hafen)`, die aktuellen Preise (Schiff je Klasse, Linie, ein zusätzlicher Kai, nächste Region oder „keine“), je Kaufart die Deckung durch die Kasse und das Stilmaß. Dazu gehört die wirkungsfreie Vorprüfung `kauf_vorpruefen(besitzer, kommando)`, die Oberfläche und KI vor einem Kaufkommando rufen. „Erschlossen“ ist bewusst nicht Teil der Kommandoprüfung, damit geloggte Käufe im Kontrollverlauf laufen.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 Lesesichten und Lesesicht-Hook, §7 `kauf_vorpruefen` als Abfrage der Investitionen-Lesesicht)
**ADR Decision Summary**: Eine Lesesicht ist eine schreibgeschützte Unterklasse von `Lesesicht` mit Werten oder tiefen Kopien. `kauf_vorpruefen` hängt am `LesesichtPort`, nicht am `KommandoPort`, ändert keinen Zustand, vergibt keine Eingriffs-ID und erhöht E nicht.
**ADR Version**: ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `duplicate(true)` bei Array und Dictionary; ein flaches `duplicate()` auf verschachtelten Werten ist verboten.

**Control Manifest Rules (this layer)**:
- Required: Lesesicht über den optionalen Hook der Basisklasse; `kauf_vorpruefen` ist eine wirkungsfreie Abfrage der Investitionen-Lesesicht, Aufrufer nur EO und KI.
- Forbidden: Eine Lesesicht aus dem `LesesichtRegister` wird nie zwischengespeichert; Lesesichten enthalten nie Referenzen auf Zustandsobjekte.
- Guardrail: Berechnete Lesesichten sind reine Funktionen des Snapshots, ohne Wirkung auf Zähler oder E.

---

## Acceptance Criteria

*Aus `design/gdd/investitionen-und-netzstile.md`, auf diese Story zugeschnitten:*

- [x] **AC-18** GIVEN Region 2 nicht erschlossen und `kasse` 10 000 000, WHEN `kommando_pruefen(linie_kaufen([1, 3], 0))` läuft, THEN ist die Antwort `ok`; die Kommandoprüfung kennt „erschlossen“ nicht. WHEN `kauf_vorpruefen` für `linie_kaufen([1, 3], 0)`, `linie_kaufen([1, 2, 3], 0)`, `schiff_kaufen(3, K)` und `kai_kaufen(3, 2)` läuft, THEN lautet die Antwort jeweils `hafen_nicht_erschlossen`, kein Kommando erreicht den Kern, Log und Zähler bleiben unverändert. Für `linie_kaufen([1, 2], 0)` und für `linie_kaufen([1, 99], 0)` lautet sie `ok`; das zweite scheitert danach im Kommando an `hafen_unbekannt`.
- [x] **AC-26** GIVEN den Startzustand und `kasse` 10 000 000, WHEN die Lesesicht von Besitzer 1 gelesen wird, THEN zeigt sie Regionen [1]; `erschlossen(1)` und `erschlossen(2)` wahr, `erschlossen(3)` falsch; Preise K 7 200 000, H 24 000 000, Linie 2 000 000, ein zusätzlicher Kai 3 000 000 je Hafen, nächste Region 6 000 000; gedeckt K ja, H nein, Linie ja, Kai ja, Region ja; Stilmaß 0, „zu klein“. Bei `kasse` 2 999 999 ist nur die Linie gedeckt. Sind alle Regionen erschlossen, zeigt „nächste Region“ „keine“. 1000 Lesungen lassen P, E und Log unverändert.

---

## Implementation Notes

*Aus ADR-0005 §3, §7:*

- Die Lesesicht ist eine eigene Klasse `InvestitionenLesesicht` (Unterklasse von `Lesesicht`) mit `snapshot_id` und `gueltig_ab_s`; `kauf_vorpruefen` ist eine Methode dieser Lesesicht und liest nur ihre Werte. Damit braucht der `LesesichtPort` keine eigene Methode.
- Betroffene Häfen: bei `linie_kaufen` alle Häfen der Folge, bei `schiff_kaufen` und `kai_kaufen` der Hafen. Unbekannte Kennungen lässt die Vorprüfung durch.
- Deckung: `kasse` aus der Wirtschafts-Lesesicht ≥ Preis. Stilmaß: Hafenfolgen der aktiven eigenen Linien aus der Liniennetz-Lesesicht (liniennetz/022), Rechnung mit der Formel aus Story 003; das Stilmaß gehört nicht in den Abschnitt.
- Aktualisierung der Lesesicht nur über ausdrückliche Methoden, keine Beobachtung über Setter.

---

## Out of Scope

- Presentation-Epic der Entscheidungs-Oberfläche: Anzeige im Investieren-Blatt, hohle Häfen, gedimmte Einträge (AC-36, AC-37).
- KI-Epic: Aufruf von `kauf_vorpruefen` höchstens viermal je Zug.

---

## Files

- `src/systeme/investitionen/investitionen_lesesicht.gd` (neu)
- `src/systeme/investitionen/investitionen.gd` (Lesesicht-Hook)
- `tests/unit/investitionen/investitionen_lesesicht_test.gd` (neu)
- `tests/integration/investitionen/investitionen_lesesicht_echt_test.gd` (neu, echte Systeme)
- `src/systeme/wirtschaft/wirtschaft.gd`, `src/systeme/wirtschaft/wirtschaft_lesesicht.gd` (Review: Kasse und Deckung je Konto in der Wirtschafts-Lesesicht)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/investitionen/investitionen_lesesicht_test.gd` — must exist and pass

**Status**: [x] `tests/unit/investitionen/investitionen_lesesicht_test.gd` (22 Fälle, grün) und `tests/integration/investitionen/investitionen_lesesicht_echt_test.gd` (3 Fälle, echte Systeme, grün)

---

## Dependencies

- Depends on: `production/epics/investitionen/story-003-formeln-kaufpreis-regionspreis-und-stilmass.md`, `production/epics/investitionen/story-006-startzustand-nach-regel-15.md`, `production/epics/investitionen/story-007-region-erschliessen.md`, `production/epics/investitionen/story-008-linie-kaufen.md`, `production/epics/simulationskern/story-057-lesesicht-register-befuellen.md`, `production/epics/liniennetz/story-022-lesesicht-je-linie.md`
- Unlocks: `production/epics/investitionen/story-013-ablehnungsgruende-und-dispo.md`, `production/epics/investitionen/story-015-integration-liniennetz-und-engpass.md`, `production/epics/investitionen/story-017-determinismus-live-nachholen-laden.md`

---

## Completion Notes

- Hook `Investitionen.lesesicht(register)` baut `InvestitionenLesesicht` (Sicht je Besitzer, `BesitzerSicht`); Kasse aus der Wirtschafts-Lesesicht (trägt nur Besitzer 1), Stilmaß aus der Liniennetz-Lesesicht (aktive eigene Linien). `kauf_vorpruefen(besitzer, kommando)` ist Methode der Sicht; der `LesesichtPort` bleibt unverändert.
- Review-Änderung: Die Wirtschafts-Lesesicht trägt jetzt `kassen` und `deckung_je_besitzer` für alle Konten (`hat_konto`, `kasse_von`, `deckt_von`, `deckt_betrag`); bestehende Leser von Besitzer 1 (`kasse`, `deckung`, `deckt`) bleiben unverändert. Die KI hat damit Deckung. Fehlt Wirtschafts- oder Liniennetz-Sicht im Register, meldet der Bau `investitionen_lesesicht_fehlt` über den FehlerPort.
- AC-18 „scheitert danach an `hafen_unbekannt`“ mit echtem Engpass: `test_unbekannter_hafen_vorpruefung_ok_und_kommando_lehnt_ab` (Integration).
- Tests: AC-18 und AC-26 in `investitionen_lesesicht_test.gd`; kein Test mit echtem Kern (Integration über Kern-Register offen, Story 015/017).
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED; behoben: Die Wirtschafts-Lesesicht liefert Kasse und Deckung für jeden Besitzer (GDD Wirtschaft Regel 13), Investitionen übernimmt die Deckung der Wirtschaft statt selbst zu rechnen, fehlende Sichten melden investitionen_lesesicht_fehlt, AC-18 mit echtem Engpass belegt (hafen_unbekannt). Offen: Integration mit echtem Kern (Stories 015 und 017). Eigene Läufe grün: unit investitionen, investitionen_lesesicht_echt_test, unit und integration wirtschaft, unit simulationskern.
