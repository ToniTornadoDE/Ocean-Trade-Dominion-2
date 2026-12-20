# Story 003: Formeln `kaufpreis_von`, `region_preis` und Stilmaß `hub_pm`

> **Epic**: Investitionen und Netzstile
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Formulas „Preis je Kaufart“, „Regionspreis“, „Stilmaß“; Regeln 6, 16, 17; AC-1, AC-2, AC-5)
**Requirement**: `TR-investitionen-011` (Preise und Stilmaß der Lesesicht), `TR-investitionen-013` (Werte aus den Regeldaten)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut die drei Rechenregeln als reine, ganzzahlige Funktionen ohne Zustand: den Preis je Kaufart, die geometrische Regionskurve und das Stilmaß mit seinem Etikett. Die Kommandos und die Lesesicht der späteren Stories rufen nur diese Funktionen; so gibt es jede Rechnung genau einmal.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 berechnete Lesesichten als reine Funktionen); ADR-0001 (Ganzzahl-Pflicht, `rund_div`)
**ADR Decision Summary**: Berechnete Lesesichten ohne Zustand sind reine Funktionen des Snapshots ohne Wirkung auf Zähler, Zufallsindex oder Fehlerzähler. Alle Rechnungen sind ganzzahlig, die einzige Division ist `rund_div` des Kerns.
**ADR Version**: ADR-0005 2026-12-11; ADR-0001 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Explizites `return` in allen Pfaden typisierter Funktionen (4.7). Keine Fließkommazahlen; der Fließkomma-Scan (ADR-0008) gilt für `src/systeme/investitionen/`.

**Control Manifest Rules (this layer)**:
- Required: Berechnete Lesesichten ohne Zustand sind reine Funktionen des Snapshots.
- Forbidden: Kein Fachsystem verwendet `OS`, `Time`, `Engine` oder einen `Node`.
- Guardrail: Keine Methode länger als 40 Zeilen, Zyklomatik höchstens 10.

---

## Acceptance Criteria

*Aus `design/gdd/investitionen-und-netzstile.md`, auf diese Story zugeschnitten:*

- [x] **AC-1** GIVEN `IN0`, WHEN `kaufpreis_von` rechnet, THEN gilt: `schiff` K 7 200 000, `schiff` H 24 000 000; `linie` mit Folge [1, 3] und [1, 2, 3, 4] je 2 000 000; `kai` mit aktuell 1 und zahl 2, 3, 4 ergibt 3 000 000, 6 000 000, 9 000 000; `region` mit n = 1 ergibt 6 000 000. P und E bleiben unverändert.
- [x] **AC-2** GIVEN `IN0`, WHEN `region_preis(n)` für n = 1 bis 5 rechnet, THEN ergeben sich 6 000 000, 10 800 000, 19 440 000, 34 992 000 und 62 985 600, zusammen 134 217 600. GIVEN `region_basis` 3 und `region_faktor_pm` 1500, THEN ergeben n = 1, 2, 3 die Werte 3, 5, 8; 4,5 und 7,5 runden von null weg.
- [x] **AC-5** GIVEN aktive Linien von Besitzer 1 laut Tabelle in AC-5 des GDD (Zeilen a bis i), WHEN das Stilmaß gelesen wird, THEN gelten `hub_pm` und Etikett der Tabelle; eine Linie von Besitzer 2 über [2, 6] und eine aufgelöste Linie von Besitzer 1 über [2, 6] ändern Zeile d nicht. WHEN das Etikett für die Zahlen 0, 167, 399, 400, 649, 650 und 1000 gebildet wird, THEN lautet es „zu klein“, „Direkt“, „Direkt“, „gemischt“, „gemischt“, „Hub“, „Hub“.

---

## Implementation Notes

*Aus ADR-0005 §3 und den Formulas des GDD:*

- `region_preis(n)`: Rekursion als Schleife mit `rund_div(vorher · region_faktor_pm, 1000)`; n kleiner als 1 gilt als 1 (Formulas, entfernte Heimatregion).
- `kaufpreis_von(kai, hafen, zahl)` braucht `aktuell` von Engpass; die Funktion nimmt `aktuell` als Argument und liest selbst nichts. Ist `zahl` ≤ `aktuell`, entsteht kein Preis (die Prüfung lehnt vorher mit `kein_rueckbau` ab).
- Stilmaß: L, P und grad(h) aus den aktiven eigenen Linien; je Linie zählt ein Hafen einmal, auch wenn er doppelt in der Folge steht. Eine aktive Linie ohne Schiffe zählt mit (Open Question im GDD, vorläufig ja). Die Funktion bekommt die Hafenfolgen als Werte, die Lesesicht (Story 010) liest sie aus der Liniennetz-Lesesicht.
- Das Etikett ist eine eigene Funktion über der Zahl, damit 399, 649 und 650 direkt prüfbar sind.

---

## Out of Scope

- Story 010: Lesesicht, die Preise, Deckung und Stilmaß je Besitzer zusammenstellt.
- Story 007: Zählung von n mit entfernten Regionen im Zustand (AC-19).

---

## Files

- `src/systeme/investitionen/investitionen_formeln.gd` (neu)
- `tests/unit/investitionen/investitionen_formeln_test.gd` (neu)

## Completion Notes

- Umgesetzt als `InvestitionenFormeln` (nur statische Funktionen): `kaufpreis_schiff(preis_klasse)`, `kaufpreis_linie(r)`, `kaufpreis_kai(r, aktuell, zahl)` (Vorbedingung `zahl` > `aktuell`; sonst `PREIS_UNGUELTIG` = -1, nie 0), `kaufpreis_region(r, n)`, `region_preis(r, n)` (n < 1 gilt als 1), `hub_pm(r, folgen)` und `stil_etikett(r, hub_pm)`.
- AC-1: Tests `kaufpreis_*`. AC-2: `region_preis_*` inkl. Basis 3 / Faktor 1500 und Abgleich mit `region_preis_pruefwert`. AC-5: `stilmass_tabelle_ac5` (Zeilen a bis i), `etikett_grenzen`, Dopplung je Linie, Fremdlinien.
- Entscheidung: `hub_pm` nimmt `Array[PackedInt32Array]` (Hafenfolgen der aktiven eigenen Linien, auch ohne Schiffe). Besitzerfilter und Auflösungsfilter (AC-5 Zeile d mit Fremd- und aufgelöster Linie) liegen beim Aufrufer (Story 010); die Formel kennt keinen Besitzer. Der Test belegt nur, dass die Formel auf den übergebenen Folgen rechnet.
- Entscheidung: Die Funktionen nehmen keinen Fehlerzähler; `rund_div` läuft mit lokalem Zähler, da Divisor (1000, L > 0) und Wertebereich durch Ladeprüfung gesichert sind. So ändern Lesungen E nicht (AC-24/26).
- Etiketten als `String`-Konstanten („zu klein“, „Direkt“, „gemischt“, „Hub“).
- Suiten grün: tests/unit/investitionen, tests/integration/investitionen, tests/unit/simulationskern (Architektur-Scan).

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/investitionen/investitionen_formeln_test.gd` — must exist and pass

**Status**: [x] `tests/unit/investitionen/investitionen_formeln_test.gd` (19 Fälle, grün)

---

## Dependencies

- Depends on: `production/epics/investitionen/story-002-regeldaten-investitionen-laden-und-pruefen.md`
- Unlocks: `production/epics/investitionen/story-005-schiff-kaufen-und-kaufrahmen.md`, `production/epics/investitionen/story-007-region-erschliessen.md`, `production/epics/investitionen/story-010-lesesicht-und-kauf-vorpruefen.md`

### Nachbesserung nach Review

- `kaufpreis_kai` liefert bei verletzter Vorbedingung `PREIS_UNGUELTIG` (-1); Test umgestellt.
- `region_preis`: Vorbedingung `n` <= `regionen_zahl − 1` dokumentiert, aber nicht per assert geprüft; die Funktion kennt die Regionenzahl nicht (Aufrufer, Story 007). Ein assert auf n >= 1 widerspräche der Regel „n < 1 gilt als 1“ (GDD/Story), bleibt also bei der Klemmung.
- Lokale Fehlerzähler: Kommentar im Code, warum sie verworfen werden (E des Kerns bleibt unberührt).
- Test umbenannt zu `test_stilmass_rechnet_nur_auf_den_uebergebenen_folgen`; Besitzer- und Auflösungsfilter aus AC-5 (Zeile d) prüft erst Story 010.
- AC-1 Linie: `kaufpreis_linie` nimmt keine Folge; [1, 3] und [1, 2, 3, 4] kosten damit zwingend gleich viel.
- Grenztests: L = 12 (Stern 1000, getrennt 83) und große Preise bis 9·10^12 (Region) bzw. 10^13 (Kai).
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Kai-Preis 0 bei fehlendem Zuwachs); behoben: PREIS_UNGUELTIG (-1), Vorbedingungen dokumentiert, Grenztests L=12 und große Preise, Testnamen geschärft. Besitzer- und Auflösungsfilter des Stilmaßes prüft Story 010. Eigene Läufe grün: unit und integration investitionen, unit simulationskern.
