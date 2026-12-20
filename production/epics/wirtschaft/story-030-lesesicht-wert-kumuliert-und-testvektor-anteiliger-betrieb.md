# Story 030: Lesesicht `wert_kumuliert` und `wert_gueltig` mit Testvektor für den anteiligen Betrieb

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review; angelegt nach Entscheidung des Nutzers vom 2026-12-20, Option A zu Prognose OQ-7)

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Regeln 4, 9 Punkt 1, 11 und 13; Formel `betrieb_periode`; AC-40); `design/gdd/nachweis.md` (Formeln `wert_kumuliert` und `wert_gueltig`; AC-1, AC-5, AC-51); `design/gdd/prognose.md` (Formel `erl`/`be`; AC-49; Open Questions 7)
**Requirement**: `TR-wirtschaft-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Lesesicht `WirtschaftLesesicht` (Story 024) trägt heute Werte und die Methode `deckt`, aber keinen kumulierten Wert zu einer ausdrücklich übergebenen Sekunde. Prognose/020 misst im Fork `erl` und `be` als Differenz zweier Werte von `wert_kumuliert`, und der Nachweis liest dieselbe Formel in `messwerte_lesen` (ADR-0006 §3). Prognose OQ-7 verlangt von Wirtschaft und Abrechnung, `wert_kumuliert` in der Lesesicht zu nennen und einen Testvektor für den anteiligen Betrieb einer Periode über einen Messpunkt zu liefern. Diese Story schließt beides. Der Nutzer hat am 2026-12-20 entschieden, dass das in einer Folgestory dieses Epics geschieht (Option A).

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 Lesesichten und `LesesichtRegister`, §7 Lesewege: Prognose liest im Fork `wert_kumuliert`); ADR-0006: Prognose- und Nachweis-Pipeline (§3 Messen mit ausdrücklich übergebener Sekunde, gesättigte Summanden setzen `gueltig` auf falsch)
**ADR Decision Summary**: Prognose und Nachweis lesen `wert_kumuliert` über die Lesesicht des gemessenen Verlaufs aus dessen aktuellem Stand, ohne Snapshot. Die Spielsekunde wird übergeben und nie aus der Laufzeit genommen, weil die Ereignisschleife Sekunden ohne Ereignis überspringt. Ein gesättigter Summand macht den Wert ungültig. Die Lesesicht enthält nur Werte oder tiefe Kopien, und das Lesen ändert nichts.
**ADR Version**: 2026-12-11 (ADR-0005); 2026-12-11 (ADR-0006)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine int64-Rechnung ohne Fließkomma; Division nur über `rund_div` (Statischer Scan aus Story 025). Kein Wert darf als JS-Zahl durch den Web-Build gehen.

**Control Manifest Rules (this layer)**:
- Required: Lesesicht enthält nur Werte oder tiefe Kopien; Lesen ändert P und E nicht
- Required: Messen mit ausdrücklich übergebener Sekunde; gesättigte Summanden setzen `gueltig` auf falsch (ADR-0006 §3)
- Forbidden: Fließkomma; Division außer `rund_div` und `ab_div`

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (Formeln `wert_kumuliert`, `wert_gueltig`), `design/gdd/wirtschaft-und-abrechnung.md` (Formel `betrieb_periode`) und `design/gdd/prognose.md` (Open Questions 7, AC-49):*

- [x] **AC-1 Formel.** GIVEN ein Konto mit `S`, gehaltenen Hauptbuch-Zeilen `Z` und laufender Periode, WHEN `wert_kumuliert(&"erloes", t)` beziehungsweise `wert_kumuliert(&"betriebsergebnis", t)` gelesen wird, THEN gilt `wert_kumuliert(erloes, t) = S_erloes + Σ Z_erloes,p + L_erloes` und `wert_kumuliert(betriebsergebnis, t) = wert_kumuliert(erloes, t) − wert_kumuliert(betrieb, t)` mit `L_betrieb(t)` = `betrieb_periode` mit Periodenende t. Die Werte aus Nachweis AC-1 (t = 28 800, laufende Erlöse 1 575 000: Betrieb 266 667, BE 1 308 333) und AC-2 (500 000 + 300 000 + 200 000 + 1 575 000 = 2 575 000; 14 gehaltene Zeilen gehen alle ein) werden erreicht. Kauf, Kredit, Zins und Tilgung im Hauptbuch ändern keinen der beiden Werte (Nachweis AC-3).
- [x] **AC-2 Testvektor anteiliger Betrieb, ein Schiff.** GIVEN `PG-1`-Lage für Wirtschaft (Besitzer 1, Konto im Startzustand bei t = 0, ein Küstenfrachter ohne Kaufmarke, `betriebskosten_tag` 800 000, keine Ablieferung), WHEN `wert_kumuliert(betrieb)` an start_s und start_s + m gelesen wird, THEN gelten die Werte der Tabellen V1 und V2 unten, und der Betriebsanteil von `be` ist die Differenz der beiden kumulierten Werte, nicht `rund_div(m · 800 000, 86 400)`. Ausschlaggebend ist V1 bei m = 3 600: Differenz 33 334, linear gerechnet 33 333.
- [x] **AC-3 Testvektor zweites Schiff (für Prognose/020 AC-1).** GIVEN dieselbe Lage und in Sekunde 10 000 ein `kauf_buchen` für einen zweiten Küstenfrachter (Kaufmarke t_m = 10 000), WHEN `wert_kumuliert(betrieb)` gelesen wird, THEN gelten die Werte der Tabelle V3, und der Kaufpreis 7 200 000 geht in keinen der beiden Werte ein.
- [x] **AC-4 Stichtag ohne Sprung.** GIVEN der Stichtag in Sekunde 21 600, WHEN `wert_kumuliert(betrieb)` bei 21 599, bei 21 600 vor und nach der Stichtagsbuchung und bei 21 601 gelesen wird, THEN sind die Werte 199 991, 200 000, 200 000 und 200 009 (Nachweis AC-51: in t_s gleich, Schritt je Sekunde bei einem K höchstens 10). Dasselbe gilt für `wert_kumuliert(erloes)`: Die Erlöse der laufenden Periode wandern in die Zeile `erloes`, und der Wert bleibt gleich.
- [x] **AC-5 Erlöse nur je Ablieferung.** GIVEN zwei `fracht_abgeliefert` in den Sekunden a < b, WHEN `wert_kumuliert(erloes, t)` für a ≤ t < b gelesen wird, THEN bleibt der Wert gleich, und bei b steigt er genau um den gebuchten Erlös der zweiten Ablieferung (Prognose AC-49, Wirtschaft Regel 5).
- [x] **AC-6 Gültigkeit.** GIVEN ein Summand des gelesenen Werts steht auf 2^63 − 1 (für `erloes`: `S_erloes`, eine Zeile `Z_erloes,p` oder `L_erloes`; für `betriebsergebnis` zusätzlich `S_betrieb`, eine Zeile `Z_betrieb,p` oder `L_betrieb(t)`), WHEN `wert_gueltig(art, t)` gelesen wird, THEN ist es falsch; ohne gesättigten Summanden ist es wahr. Ein gesättigter Summand von `teu` ändert `wert_gueltig` für beide Arten nicht (Nachweis Formel `wert_gueltig`: geprüft werden nur `erloes` und `betrieb`).
- [x] **AC-7 Lesen ohne Wirkung.** GIVEN eine Lesesicht, WHEN `wert_kumuliert` und `wert_gueltig` zweimal mit derselben Sekunde gelesen werden, THEN sind beide Ergebnisse gleich (Nachweis AC-5), und P und der Fehlerzähler E sind vor und nach dem Lesen gleich, auch wenn ein Summand gesättigt ist.

### Testvektor (Herleitung)

Alle Werte sind Rohzahlen mit `skala_geld` 100. Quelle der Eingangswerte: `betriebskosten_tag` K = 800 000 (Weltdaten, `assets/data/regeldaten/regeldaten.json`, Zeile der Klasse; Wirtschaft-GDD Startwerte), Stichtage nach Formel „Nächster Stichtag“ bei 21 600, 64 800, 108 000 und 151 200, `perioden_max` 14 (bis 48 h wird keine Zeile gefaltet). Dass die erste Periode bei t = 0 beginnt und das Startschiff ab t_s zählt, belegen Wirtschaft AC-40 (bei +10 800 sind 100 000 aufgelaufen) und die Formel `betrieb_periode` („Schiffe des Startzustands haben keine Kaufmarke und zählen ab t_s der ersten Periode“). start_s und die Kaufsekunde in V3 sind **Testeingaben**, keine Spielwerte. Die Messpunkte sind `messpunkte_s` aus `P0`.

Rechenweg: `wert_kumuliert(betrieb, t) = Σ Z_betrieb,p + L_betrieb(t)`. Eine volle Periode mit einem K ergibt rund_div(43 200 · 800 000, 86 400) = 400 000, die erste Periode (0 bis 21 600) rund_div(21 600 · 800 000, 86 400) = 200 000; beide ohne Rest. `L_betrieb(t) = rund_div(sekunden · 800 000, 86 400)` mit `sekunden = n · (t − t_s) − Σ (t_m − t_s)`. Weil 800 000 / 86 400 = 250 / 27 ist, hat nur `L` einen Rundungsrest, und die Differenz zweier gerundeter Werte kann um 1 von der linearen Rechnung abweichen.

**V1: start_s = 1** (Wert an start_s: L = rund_div(1 · 800 000, 86 400) = rund_div(800 000, 86 400) = 9, denn 800 000 = 9 · 86 400 + 22 400 und 2 · 22 400 ≥ 86 400)

| m | t = start_s + m | Zeilen Z_betrieb | t_s | L_betrieb(t) | wert_kumuliert(betrieb, t) | Δ zu start_s | linear rund_div(m · 800 000, 86 400) |
|---|---|---|---|---|---|---|---|
| 3 600 | 3 601 | – | 0 | rund_div(3 601 · 800 000, 86 400) = 33 343 | 33 343 | **33 334** | 33 333 |
| 14 400 | 14 401 | – | 0 | rund_div(14 401 · 800 000, 86 400) = 133 343 | 133 343 | **133 334** | 133 333 |
| 43 200 | 43 201 | 200 000 | 21 600 | rund_div(21 601 · 800 000, 86 400) = 200 009 | 400 009 | 400 000 | 400 000 |
| 86 400 | 86 401 | 200 000, 400 000 | 64 800 | 200 009 | 800 009 | 800 000 | 800 000 |
| 172 800 | 172 801 | 200 000, 400 000, 400 000, 400 000 | 151 200 | 200 009 | 1 600 009 | 1 600 000 | 1 600 000 |

Probe für m = 3 600: 3 601 · 250 / 27 = 33 342,59, gerundet 33 343; 1 · 250 / 27 = 9,26, gerundet 9; Differenz 33 334. Linear: 3 600 · 250 / 27 = 33 333,33, gerundet 33 333.

**V2: start_s = 10 000** (Wert an start_s: rund_div(10 000 · 800 000, 86 400) = 92 593; über einen Stichtag hinweg)

| m | t | Zeilen Z_betrieb | t_s | L_betrieb(t) | wert_kumuliert(betrieb, t) | Δ zu start_s |
|---|---|---|---|---|---|---|
| 3 600 | 13 600 | – | 0 | rund_div(13 600 · 800 000, 86 400) = 125 926 | 125 926 | 33 333 |
| 14 400 | 24 400 | 200 000 | 21 600 | rund_div(2 800 · 800 000, 86 400) = 25 926 | 225 926 | 133 333 |
| 43 200 | 53 200 | 200 000 | 21 600 | rund_div(31 600 · 800 000, 86 400) = 292 593 | 492 593 | 400 000 |
| 86 400 | 96 400 | 200 000, 400 000 | 64 800 | 292 593 | 892 593 | 800 000 |
| 172 800 | 182 800 | 200 000, 400 000, 400 000, 400 000 | 151 200 | 292 593 | 1 692 593 | 1 600 000 |

**V3: start_s = 10 000, zweiter K mit Kaufmarke t_m = 10 000** (Wert an start_s: sekunden = 2 · 10 000 − (10 000 − 0) = 10 000, also 92 593; die Kaufmarke gilt nur in der ersten Periode, ab 21 600 zählen beide Schiffe voll)

| m | t | Zeilen Z_betrieb | sekunden in L | L_betrieb(t) | wert_kumuliert(betrieb, t) | Δ zu start_s | linear für 2 K |
|---|---|---|---|---|---|---|---|
| 3 600 | 13 600 | – | 2 · 13 600 − 10 000 = 17 200 | 159 259 | 159 259 | **66 666** | 66 667 |
| 14 400 | 24 400 | 307 407 (= rund_div((2 · 21 600 − 10 000) · 800 000, 86 400) = rund_div(33 200 · 800 000, 86 400)) | 2 · 2 800 = 5 600 | 51 852 | 359 259 | **266 666** | 266 667 |
| 43 200 | 53 200 | 307 407 | 2 · 31 600 = 63 200 | 585 185 | 892 592 | **799 999** | 800 000 |
| 86 400 | 96 400 | 307 407, 800 000 | 63 200 | 585 185 | 1 692 592 | **1 599 999** | 1 600 000 |
| 172 800 | 182 800 | 307 407, 800 000, 800 000, 800 000 | 63 200 | 585 185 | 3 292 592 | **3 199 999** | 3 200 000 |

**Erlösteil von `be` in `PG-1`.** Der Zeitpunkt jeder Ablieferung folgt aus der echten Simulation von Schiffe und Reisen und Fracht und Nachfrage und lässt sich aus den GDDs nicht vorab ausrechnen. AC-2 von Prognose/020 prüft ihn deshalb relational: `erl(Basis, m)` ist die Summe der Erlöse aller `fracht_abgeliefert` in den Sekunden start_s + 1 bis start_s + m. Zur Einordnung: Eine Ablieferung mit 50 % Füllung eines K (`kapazitaet` 120, also 60 TEU) auf 65 sm bringt 60 · (2 000 + 50 · 65) = 60 · 5 250 = 315 000. Dann gilt `be(Basis, m) = erl(Basis, m) − Δbetrieb` mit Δbetrieb aus V1 oder V2.

---

## Implementation Notes

- Signaturen wie im Port der Prognose (`src/systeme/prognose/formeln/prognose_wert_quelle.gd`): `func wert_kumuliert(art: StringName, t: int) -> int` und `func wert_gueltig(art: StringName, t: int) -> bool` mit `&"erloes"` und `&"betriebsergebnis"`. Prognose/020 braucht dann nur einen dünnen Adapter von der Lesesicht auf `PrognoseWertQuelle`.
- **Gemeinsame Funktion mit dem Nachweis:** Intern rechnet eine Funktion je Fluss v ∈ {erloes, teu, betrieb} die Summe `S_v + Σ Z_v,p + L_v(t)` samt Sättigungsprüfung; `betriebsergebnis` wird daraus abgeleitet. `messwerte_lesen(sichten: LesesichtRegister, t_s)` im Nachweis (ADR-0006 §3, Key Interfaces `Messwerte`) liest `erloes`, `teu_abgeliefert` und `betriebskosten` über genau diese Funktion. Eine zweite Rechnung derselben Formel im Nachweis oder in der Prognose ist nicht vorgesehen.
- `L_betrieb(t)` nutzt die Formel `betrieb_periode` aus Story 004 mit `t_e` = t, wie `betrieb_aufgelaufen` aus Story 024; die Flotte je Klasse kommt aus der Lesesicht von Schiffe und Reisen im selben Verlauf, die Kaufmarken aus der laufenden Periode.
- Das Lesen meldet nichts an den Fehlerzähler: Die Summe wird nicht über `GeldRechnung.geld_addieren` mit dem `FehlerPort` des Verlaufs gebildet. Sättigung wird erkannt und über `wert_gueltig` gemeldet, nie gebucht.
- Die Sekunde t kommt immer vom Aufrufer (ADR-0006 §3). Gelesen wird über das `LesesichtRegister` des Verlaufs aus dessen aktuellem Stand (ADR-0005 §3); die Lesesicht wird nicht zwischengespeichert.
- Entsperrt Prognose/020 (Entscheidung des Nutzers am 2026-12-20, Option A zu Prognose OQ-7).

---

## Offene Punkte

- **OP-1 Überlauf der Summe ohne gesättigten Summanden.** Offen im GDD (Eigentümer: Nachweis mit Wirtschaft und Abrechnung). *Eigene Entscheidung dieser Umsetzung (sichere Seite):* Die Summe sättigt bei 2^63 − 1 (kein stiller Umlauf) und `wert_gueltig` wird falsch. Ein Test belegt es. Meldung an den Fehlerzähler des Verlaufs: keine.
- **OP-2 Bereich von t.** Offen im GDD. *Eigene Entscheidung dieser Umsetzung, ergänzt durch den Koordinator (Review 2026-12-20):* Berechenbar ist t von `max(gueltig_ab_s, periode_beginn_s)` bis einschließlich `naechster_stichtag_s` (ohne geplanten Stichtag keine obere Grenze). Flotte und Kaufmarken sind zum Bauzeitpunkt eingefroren und lassen sich davor nicht rekonstruieren. Außerhalb liefert `wert_kumuliert` 0 und `wert_gueltig` falsch; gleiches gilt für eine unbekannte Art. Prognose und Nachweis bauen die Sicht je Messpunkt bei dessen Sekunde und bilden Differenzen aus zwei Lesungen.
- **OP-3 `teu` und `betrieb` nach außen.** *Entscheidung des Koordinators (2026-12-20):* `teu` und `betrieb` sind ebenfalls über die Lesesicht lesbar (Arten `&"teu"`, `&"betrieb"`), über dieselbe interne Funktion je Fluss, damit der Nachweis (`messwerte_lesen`) keine zweite Änderung braucht. `wert_gueltig(&"teu", t)` prüft nur die Summanden von `teu`.
- **OP-4 Prognose-GDD.** Die Zeile 7 der Open Questions in `design/gdd/prognose.md` steht noch offen; mit dieser Story ist ihr Inhalt geliefert. Den Nachzug im GDD macht der Eigentümer des GDD.

---

## Folgearbeit (Story 004, `wirtschaft_formeln.gd`)

- `betrieb_periode` nullt bei `sekunden < 0` oder mehr Marken als Schiffen die ganze Klasse und meldet. Über die Lesesicht ist das nach der Regel `t >= gueltig_ab_s` nicht mehr erreichbar.
- `sekunden * betriebskosten_tag` ist nicht gegen int64-Überlauf gesichert (nur die Summe sättigt). Mit realen Weltdaten unkritisch.

---

## Out of Scope

- Prognose/020: Adapter auf `PrognoseWertQuelle`, Fixture `PG-1` und der Integrationstest im echten Fork
- Nachweis: `messwerte_lesen`, `Messwerte` und die Messwerte `wartezeit_kai_s` und `fracht_wartend_teu`
- Story 024: übrige Felder der Lesesicht

---

## Files

- `src/systeme/wirtschaft/wirtschaft_lesesicht.gd` (`wert_kumuliert`, `wert_gueltig`, interne Funktion je Fluss)
- `src/systeme/wirtschaft/wirtschaft.gd` (falls die Lesesicht für den Bau die Summen, Zeilen und Flotte zusätzlich braucht)
- `tests/unit/wirtschaft/wirtschaft_lesesicht_wert_kumuliert_test.gd` (neu)

Geändert: `wirtschaft_lesesicht.gd` (Konstanten `ART_*`, Felder `periode_nummer`, `periode_beginn_s`, `flotte`, `kaufmarken`, `betriebskosten_tag`, `wert_kumuliert`, `wert_gueltig`), `wirtschaft.gd` (`lesesicht_aufbauen` füllt die neuen Felder).

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_lesesicht_wert_kumuliert_test.gd` — must exist and pass

**Status**: [x] Created, 21 Tests grün

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-004-formel-betriebskosten.md`, `production/epics/wirtschaft/story-024-lesesicht-je-konto.md`, `production/epics/wirtschaft/story-028-geldrechnung-meldet-ueber-kern.md`
- Unlocks: `production/epics/prognose/story-020-messwert-im-echten-fork.md`; die spätere Nachweis-Story mit `messwerte_lesen` nutzt dieselbe Funktion
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Lesung für t vor dem Bauzeitpunkt mit eingefrorener Flotte gültig gemeldet); behoben: t < gueltig_ab_s ist ungültig, Leser bauen je Messpunkt eine Sicht. Dazu Stichtagstest und Kopientest. Volle Suite vor dem Commit grün: 4100 Fälle, 0 Fehler, 0 Failures.
