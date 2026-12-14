# Story 007: Weltplan, erste Planung und `ereignis_planen`

> **Epic**: Ereignisse (klein)
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/ereignisse.md` (Core Rules 1, 3, 4 und 9; Edge Case „kein Hafen frei“; AC-8, AC-10, AC-11)
**Requirement**: `TR-ereignisse-001`, `TR-ereignisse-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

In `startzustand_anlegen` legt das System das Stammobjekt Weltplan an (Besitzer 0, Bereich 1, nach den Häfen), setzt k = 0 und plant das erste `ereignis_planen` zur Startsekunde. `ereignis_planen` zieht fünf Werte, wählt unter den freien Häfen, legt (W, k) als Angekündigt an, plant `ereignis_beginn` zu `jetzt + vorlauf_s` und die nächste Planung zu `jetzt + abstand_s`. Ohne freien Hafen entsteht kein Ereignis; die Ziehungen laufen trotzdem.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§1 Hooks, §5, §6); ADR-0001 (Terminkalender)
**ADR Decision Summary**: `quelle = besitzer · 2^23 + laufnummer`; Ereignisse werden nur über den Kern geplant; Ziehungen nur über `zufall_wert` mit streng steigendem Index.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API; Ganzzahl-Rechnung.

**Control Manifest Rules (this layer)**:
- Required: Hooks in Systemordnung; Lesen über das `LesesichtRegister` des Verlaufs
- Forbidden: Planen abhängig von Spielerzustand; Fließkomma
- Guardrail: ein Ereignis überschreitet `c_max_us` nicht

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [x] **AC-8** GIVEN `FN-Welt12` und `EV-R0`, WHEN die Welt in Sekunde S angelegt wird, THEN gibt es genau ein Stammobjekt Weltplan mit Besitzer 0 und Bereich 1, seine `quelle` ist größer als die jedes Hafens, k ist 0, die Liste ist leer, F ist 0, und `ereignis_planen` ist für S geplant. Am Ende von S steht (W, 0) als Angekündigt im Zustand, mit Beginn S + 176 400.
- [x] **AC-10** GIVEN `FN-Welt12`, `EV-R0`, k = 5, angekündigte Ereignisse an den Häfen 1, 2 und 3 und `ZW-Stub` mit 40 → 2 555 591 991, 41 → 2 555 591 991, 42 → 1 234 567 890, 43 → 3 000 000 000, 44 → 3 000 000 000, WHEN in S `ereignis_planen` mit k = 5 läuft, THEN entsteht (W, 5) mit Hafen 9, Anlass `hafenstreik`, Faktor 550, Beginn S + 176 400, Dauer 172 800, Zustand Angekündigt; k ist 6; `ereignis_planen` ist für S + 103 550 und `ereignis_beginn` (W, 5) für S + 176 400 geplant; der Stub zeigt genau die Indizes 40 bis 44; F bleibt unverändert.
- [x] **AC-11** GIVEN alle 12 Häfen gesperrt, k = 7 und w_t (Index 60) = 0, WHEN in S geplant wird, THEN entsteht kein Ereignis, die Liste bleibt gleich, k ist 8, die nächste Planung liegt bei S + 43 200, der Stub zeigt die Indizes 56 bis 60, und F bleibt unverändert. Ein Vergleichslauf mit freiem Hafen 4 zeigt dasselbe Stub-Protokoll und dieselbe nächste Planung.

---

## Implementation Notes

- Reihenfolge in `ereignis_planen`: erst Aufräumen (Story 008 füllt es), dann alle fünf Ziehungen, dann Hafenwahl, dann Anlegen und Planen.
- Die Sperre liest nur den eigenen Zustand (Angekündigt oder Aktiv).
- Ereignisse tragen keine Tag-Liste (AC-9 der Kern-GDD, ADR-0005 §10).

### Entscheidung TD 2026-12-14 (Folgeplan und Weltplan-Quelle; Befund Bahn V)

**Frage 1: Wie kommen `ereignis_beginn` und `ereignis_ende` in die Warteschlange? Entscheidung: Option A, mit fester Identität.**

- Nach jedem Ereignis eines Systems im Folgeplan (`Kern.ereignisplan_anmelden`) reiht der Kern jeden Eintrag aus `geplante_ereignisse()` ein, der (a) noch nicht in der Warteschlange steht, (b) nicht das laufende Ereignis ist und (c) einen Schlüssel größer als den des laufenden Ereignisses hat. Die Phase kommt je Art aus `ereignisphasen()`; fehlt sie, meldet der Kern `ereignisphase_fehlt` wie in `_plan_einreihen`.
- **Identität** eines Eintrags ist `(art, quelle, nummer)`, nicht die Zeit. Grund: `_nach_naechster_sekunde_verschieben` ändert `ereignis.zeit` in der Schlange; ein Vergleich über die Zeit reihte ein verschobenes Ereignis doppelt ein. Einträge, die (b) oder (c) nicht erfüllen, überspringt der Kern ohne Fehlerzähler (AC-10: F bleibt unverändert).
- **Pflicht für Ereignisse (diese Story und Story 008):** `geplante_ereignisse()` liefert das nächste `ereignis_planen` sowie je angekündigtem Ereignis sein `ereignis_beginn` und je aktivem sein `ereignis_ende`, alle mit `quelle` = W und **`nummer` = k** des betroffenen Ereignisses (für `ereignis_planen` die Planungsnummer, die es ausführen wird). Grund: `ereignis_beginn` und `ereignis_ende` haben beide Phase 4 (ADR-0005 §5); ohne `nummer` = k fielen zwei Einträge mit Quelle W in derselben Sekunde zusammen. `nummer` hat 32 Bit (`EreignisSchluessel.NUMMER_MAX`); die k-Grenze aus Story 010 muss darunter liegen.
- Ein Eintrag, dessen Identität schon in der Schlange steht, wird nicht verlegt. `geplante_ereignisse()` kann ein eingereihtes Ereignis also nicht umplanen.
- **Fracht (fracht/026) bleibt unverändert.** `nachfrage_wandel` hat Quelle 0, `fracht_entsteht` Quelle = Hafen, je Hafen steht genau ein `fracht_entsteht` in der Schlange (Invariante aus fracht/026 AC-B4). Nach jedem Fracht-Ereignis ist genau ein Eintrag neu, wie heute; Reihenfolge und Prüfsumme bleiben gleich. Unter Option B hätte Fracht den neuen Hook umsetzen müssen, oder der Kern hätte zwei Wege parallel geführt.
- Verworfen: **B** (neuer Hook `ereignisse_neu_geplant`): sauber und O(neu) je Ereignis, aber ein Puffer je System außerhalb des Zustands, der in Fork, Laden und Gründung leer sein muss, ein neuer Vertrag für alle planenden Systeme und eine Änderung an Fracht. Der Kostenvorteil von B entfällt mit dem Identitätsindex (siehe Kern-Story). **C** widerspricht GDD Regeln 3, 7 und 8.
- Kern-Anteil: `production/epics/simulationskern/story-056-folgeplan-und-stammobjekt-bei-gruendung.md`, AC-1 und AC-2.

**Nachtrag TD 2026-12-14 (Angleichung an Commit fa9c5e25, simulationskern/056):** Bedingung (b) ist keine Identitätssperre. Fracht plant den Folgetermin mit derselben Identität wie das laufende Ereignis (Quelle = Hafen, `nummer` 0); mit Sperre fehlten zwei Einträge in `test_acb2_*`. Das laufende Ereignis fällt nur über (c) weg: Es steht nach dem Entnehmen nicht mehr in der Schlange, und sein Schlüssel ist nicht größer als der laufende. ADR-0005 §1 ist angepasst (vom Nutzer freigegeben am 2026-12-14).

Prüfung, ob die Pflicht `nummer` = k weiter trägt: **ja, sie trägt und wird wichtiger.**
- Mehrere angekündigte Ereignisse haben gleichzeitig ein `ereignis_beginn` mit Quelle W. Hätten sie dieselbe `nummer`, sperrte Bedingung (a) alle außer dem ersten, und Beginne gingen verloren. Ebenso für mehrere `ereignis_ende`. Nur `nummer` = k hält die Identitäten der gleichzeitig geplanten Einträge auseinander.
- Die Kollision im Schlüssel bleibt ausgeschlossen: Beginn und Ende haben beide Phase 4, `nummer` = k trennt sie.
- `ereignis_planen` kann `nummer` = k behalten (k + 1 ist der Folgetermin mit eigener Identität). Fracht-artig mit fester `nummer` ginge auch; k ist vorzuziehen, weil es mit dem Index der Ziehungen und dem Ereignisstrom übereinstimmt.
- **Neue Pflicht, weil (b) keine Sperre ist:** Ein gelaufener Eintrag darf danach nicht mehr in `geplante_ereignisse()` stehen, außer mit Schlüssel kleiner oder gleich dem laufenden. Für Ereignisse heißt das: Nach `ereignis_beginn` (k) liefert das System für k nur noch `ereignis_ende` (Zustand Aktiv); nach `ereignis_ende` (k) nichts mehr für k (Zustand Beendet); lehnt Fracht ab, ist k sofort Beendet und liefert ebenfalls nichts. Der überschriebene Beginn (Regel 7) liegt in der laufenden Sekunde und fiele über (c) ohnehin weg. Story 008 prüft das mit einem Test: Nach `ereignis_beginn` steht genau ein `ereignis_ende` (W, k) und kein zweites `ereignis_beginn` (W, k) in der Schlange.

**Frage 2: Hat `startzustand_anlegen(gruendung, lesesichten)` Zugriff auf `Besitz`? Nein. Entscheidung: Vergabe über `Gruendung`, zur Aufrufzeit gebunden.**

- `Gruendung` trägt heute nur `name`, `hausfarbe`, `heimathafen` und `welt_seed`; das `LesesichtRegister` liest nur. Der Kern ergänzt `Gruendung.stammobjekt_vergeben(besitzer, bereich) -> int`. `GruendungAblauf` bindet die Methode vor `_startzustand_anlegen` an den `Besitz` und den Fehlerzähler der **neuen** Welt (nach `_gruendung_verwerfen`, das `Besitz` ersetzt) und löst die Bindung danach wieder. Außerhalb von `startzustand_anlegen` liefert sie `Kennungen.KEINE_QUELLE` und erhöht E.
- Ereignisse ruft in `startzustand_anlegen` genau einmal `gruendung.stammobjekt_vergeben(0, 1)` und schreibt das Ergebnis als W in den Abschnitt `ereignisse` (Regel 12). Beim Laden kommt W aus dem Abschnitt, der Zähler aus dem Abschnitt `kern`.
- „Nach den Häfen“ (AC-8): Häfen tragen als `quelle` ihre Weltdaten-ID (Besitzer 0, Bereich 0, klein); jede Nummer aus Bereich 1 liegt darüber. W wird trotzdem über `Besitz` vergeben, nicht als Konstante berechnet, damit der Zähler (0, 1) im Abschnitt `kern` steigt und kein späteres Stammobjekt der Welt W erneut bekommt.
- Verworfen: (a) Zugriff über `apis_verdrahten`: Die Verdrahtung läuft vor der Gründung, und die Gründung ersetzt `Besitz`; eine dort gemerkte Referenz wäre veraltet. (b) W als Konstante `Kennungen` + Bit 22: kein Zählerstand, Gefahr doppelter Vergabe. (c) Dritter Parameter des Hooks: bräche die Signatur aller Systeme.
- Reihenfolge geprüft: `GruendungAblauf.welt_gruenden` ruft `_alte_welt_verwerfen`, dann `_startzustand_anlegen`, dann den Einreih-Haken `Kern._plan_einreihen`. Das erste `ereignis_planen` bei S ist damit bei der Gründung eingereiht (AC-8).
- Kern-Anteil: simulationskern/story-056, AC-3.
- ADR: Nachtrag zu ADR-0005 §1 vom 2026-12-14, **vom Nutzer freigegeben am 2026-12-14** (Commit bf90f709). Die Story ist nicht mehr blockiert; story-056 ist umgesetzt (fa9c5e25).

---

## Out of Scope

- Story 008: Aufräumen, Beginn, Ende
- Story 010: Verteilung (AC-13), Höchstzahl (AC-30), k-Grenze (AC-31)

---

## Files

- `src/systeme/ereignisse/ablauf/ereignis_planung.gd`
- `src/systeme/ereignisse/ereignisse.gd` (Hooks und Ereignisrumpf)
- `tests/unit/ereignisse/ereignisse_planen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ereignisse/ereignisse_planen_test.gd` — must exist and pass

**Status**: [x] `tests/unit/ereignisse/ereignisse_planen_test.gd` besteht (Rechenlogik); [x] Anschluss an den echten Kern: `tests/unit/ereignisse/ereignisse_planen_kern_test.gd`

---

## Dependencies

- Depends on: `production/epics/ereignisse/story-004-formeln-index-und-hafenwahl.md`, `production/epics/ereignisse/story-005-formeln-anlass-faktor-abstand.md`, `production/epics/ereignisse/story-006-zustandsabschnitt-schreiben-lesen.md`, `production/epics/simulationskern/story-015-besitzer-quelle-und-eingriffs-id.md`, `production/epics/simulationskern/story-042-welt-gruenden.md`, `production/epics/simulationskern/story-056-folgeplan-und-stammobjekt-bei-gruendung.md` (TD 2026-12-14)
- Unlocks: `production/epics/ereignisse/story-008-beginn-ende-und-aufraeumen.md`, `production/epics/ereignisse/story-012-testvektor-und-statische-pruefung.md`

---

## Completion Notes

*(Teil A, Sprint 17, 2026-12-14; die Story ist in Sprint 17 vorgezogen.)*

- Umgesetzt: reine Rechenlogik `EreignisPlanung` (`anlegen`, `planen`, innere Klasse `Termin`). Sie ändert den `EreignisseZustand` und gibt die zu planenden Termine als Werte zurück. AC-8, AC-10, AC-11 sind auf dieser Ebene belegt; AC-19 aus Story 006 mit dem echten Zustand nach AC-10 (`test_ac19_abschnitt_nach_echtem_ac10`).
- Vorläufig: `quelle` des Weltplans, Hafenliste, Zufallsquelle und Art-ID kommen als Parameter (injizierbar). Die Vergabe über `Besitz.stammobjekt_vergeben(0, 1, ...)` nach den Häfen folgt mit dem Kern-Anschluss (Bahn K).
- OFFEN (Story bleibt In Progress): AC-8 (Zeile "geplant für S"), AC-10 ("geplant") und AC-11 (nächste Planung) über den echten Kern. Der Kern reiht `ereignis_beginn` nicht ein (`EreignisLauf._folge_einreihen` nur gleiche Art und Quelle) und kann Duplikate bei mehreren offenen Beginn-Ereignissen erzeugen. Entscheidung des technical-director steht aus. Hooks in `ereignisse.gd` (`startzustand_anlegen`, `ereignis_behandeln`, `geplante_ereignisse`, `zufall_setzen`) folgen danach.
- Aufräumen (Story 008) ist nicht eingehängt; k-Grenze 2^29-1 gehört zu Story 010.

### Teil B (Sprint 17, 2026-12-14)

- Hooks in `ereignisse.gd`: `startzustand_anlegen` (W über `Gruendung.stammobjekt_vergeben(0, 1)`), `ereignis_behandeln` für `ereignis_planen`, `geplante_ereignisse()` (Planung, Beginn je Angekündigtem, Ende je Aktivem; Quelle W, `nummer` = k), `zufall_setzen` und `zufall_rein_setzen` (der Kern bindet beide), `haefen_setzen`. Die Art-ID von `ereignis_planen` kommt aus der Regeldatei: neu `EreignisRegeln.art_id()`, `EreignisRegelnPruefung.lesen` liefert dazu den Schlüssel `arten`.
- AC-8, AC-10, AC-11 im echten Kern: `ereignisse_planen_kern_test.gd` (Gründung, Einreihen, Lauf über den Kern). Nur die Ziehwerte von AC-10 und AC-11 sind durch `ZW-Stub` ersetzt, der Zustand (k, gesperrte Häfen) wird nach der Gründung gesetzt. AC-8 läuft mit dem echten Zufall.
- Gesamtsuite: 2469 Fälle, Exit 0.
- Hinweis zum Ablauf: Der Kern-Test wurde zusammen mit der Umsetzung geschrieben; ein eigener roter Lauf davor fehlt (die Teil-A-Tests waren zuerst rot).
- Offen für andere Bahnen: Der Host muss `ereignisplan_anmelden(&"ereignisse")` und `haefen_setzen(...)` aus den Weltdaten aufrufen (`src/host/host.gd`, Bahn H). Ohne `haefen_setzen` wählt die Planung nie einen Hafen. Beginn und Ende (Story 008) sind weiter Rümpfe; k-Grenze (Story 010) und Aufräumen (008) fehlen bewusst.
- Review (SKILL.md-Phasen als Selbstprüfung, kein Skill-Aufruf): keine BLOCKING-Befunde. ADVISORY: Test setzt Zustand nach der Gründung direkt; ein Lauf mit gebundenem echtem Zufall über k = 5 fehlt (Story 012).

### Unabhängiges Review Sprint 17, Teil A (2026-12-14)
- BLOCKING behoben: GDD Edge Case "k = 2^29 - 1" fehlte. `EreignisPlanung.planen` plant bei `k >= EreignisFormeln.K_MAX` kein weiteres `ereignis_planen`, k bleibt, F steigt um 1; Test `test_k_max_plant_nicht_weiter_und_zaehlt_f`.
- ADVISORY: `EreignisFormeln.hafen_index` mit `fehler == null` schluckt Fehler in einem Wegwerfzähler.
