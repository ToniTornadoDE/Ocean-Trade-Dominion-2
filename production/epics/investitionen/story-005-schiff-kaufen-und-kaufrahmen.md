# Story 005: Kommando `schiff_kaufen` und der gemeinsame Kaufrahmen

> **Epic**: Investitionen und Netzstile
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: L (mehrere Tage)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Regeln 1 bis 4, 12, 14; Kommandotabelle Zeile `schiff_kaufen`; AC-7, AC-9, AC-21)
**Requirement**: `TR-investitionen-001`, `TR-investitionen-002`, `TR-investitionen-003`, `TR-investitionen-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das erste Kaufkommando baut zugleich den Rahmen, den die anderen drei übernehmen: Prüfkette Nutzdaten → Zielsystem → `kauf_pruefen` mit erstem Grund, Wirkung mit wiederholter Prüfung, dann `kauf_buchen` und Teilwirkung im selben Schritt, Vormerkung der `quelle` für das neue Schiff. `schiff_kaufen` trägt die Eingriffs-ID 0 und braucht keinen Kaufpreis in den Nutzdaten. Die Hülle meldet ab dieser Story `schiff_kaufen` in `kommandoarten()` an.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4 Prüfung und Anwendung, §6 `quelle`, §8 Matrix Investitionen → Wirtschaft und → Schiffe)
**ADR Decision Summary**: Das besitzende System prüft wirkungsfrei und verkettet die Teilprüfungen anderer Systeme als synchrone Fachaufrufe; `kommando_anwenden` wiederholt die vollständige Prüfung, wirkt in Phase 255 und liefert die `Wirkung` mit dem gezahlten Betrag. Scheitert die wiederholte Prüfung, steigt E nur bei einem Spielerkommando im Hauptverlauf.
**ADR Version**: ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Explizites `return` in allen Pfaden typisierter Überschreibungen (4.7); keine variadischen Argumente zwischen Systemen (4.5).

**Control Manifest Rules (this layer)**:
- Required: `kommando_anwenden` wiederholt die vollständige Prüfung und liefert `Wirkung` mit dem gezahlten Betrag; neue IDs nur über `stammobjekte_neu` und `neue_quellen`.
- Forbidden: `kommando_pruefen` ändert nie Zustand, Zähler, Zufallsindex oder Fehlerzähler; kein Fachsystem trägt Tags.
- Guardrail: Jede Prüfkette hat einen Test mit je einem Fall pro Grund und einem Fall mit zwei Verstößen.

---

## Acceptance Criteria

*Aus `design/gdd/investitionen-und-netzstile.md`, auf diese Story zugeschnitten:*

- [x] **AC-7** GIVEN `kasse` 10 000 000 und das `SR-Double` mit Grund `ok`, WHEN `kommando_pruefen(schiff_kaufen(1, K))` läuft, THEN steht im Aufrufprotokoll erst die Ziel-Prüfung, dann `kauf_pruefen(1, 7 200 000)`, die Antwort ist `ok`, und Log, P, E und die Zähler für `quelle` und Eingriffs-ID bleiben unverändert. GIVEN das `SR-Double` mit `flotte_max` und `kasse` 0, THEN lautet die Antwort `flotte_max`, und `kauf_pruefen` wird nicht gerufen.
- [x] **AC-9** GIVEN `kasse` 10 000 000 und eine verzögerte Journal-Bestätigung, WHEN der Spieler `schiff_kaufen(1, K)` gibt, der Seam während der Verzögerung `kasse` auf 7 199 999 setzt und danach bestätigt, THEN steht das Kommando im Log, aber `kauf_buchen` und die Teilwirkung werden nicht gerufen. Es gibt keine Kaufzeile und kein neues Schiff, `kasse` bleibt 7 199 999, E steigt um 1 (Spielerkommando).
- [x] **AC-21** GIVEN `kasse` 24 000 000, WHEN `schiff_kaufen(1, H)` angenommen ist, THEN liegt ein H unzugeteilt (Linie 0) an Hafen 1, seine `quelle` liegt in Bereich 0, die Kaufzeile ist 24 000 000, die Kaufmarke ist (H, Kaufsekunde), `kasse` ist 0. Das Kommando ruft weder `schiffszahl_setzen` noch eine Zuteilung.

---

## Implementation Notes

*Aus ADR-0005 §4, §6, §8:*

- Prüfreihenfolge im Kern: (1) Kern-Zustand, (2) Prüfung dieses Systems, (3) `quelle_erschoepft`. Innerhalb von (2): eigene Nutzdaten (Typen, Hafen, Klasse), dann `SchiffeApi.schiff_anlegen_pruefen` (`hafen_unbekannt`, `klasse_unbekannt`, `flotte_max`), zuletzt `WirtschaftApi.kauf_pruefen(besitzer, kaufpreis[klasse])`. Der erste Grund gilt.
- Wirkung: wiederholte Prüfung; besteht sie, `kauf_buchen(besitzer, preis, schiff, klasse)`, dann `schiff_anlegen(quelle, besitzer, hafen, klasse)` mit der vorgemerkten `quelle` aus `neue_quellen`. Scheitert sie, nichts buchen und nichts ändern; E+1 über `Kern.fehler_melden` nur bei Besitzer 1 im Hauptverlauf, bei der KI ohne E.
- Den Rahmen (Prüfkette, Wirkung, Fehlerfall) so schneiden, dass die Stories 007 bis 009 nur ihre Teilprüfung und Teilwirkung einhängen.
- Die APIs kommen nur über `apis_verdrahten(register)` (Matrix `investitionen>wirtschaft`, `investitionen>schiffe`), nie im Konstruktor.
- Die Kommandoart-Nummer 42 steht in ADR-0005 §4; die Nummerntabelle selbst ist nicht Teil dieser Story.

---

## Out of Scope

- Story 006: Startzustand mit Startschiff.
- Story 012: KI-Kommandos am Sekundenende und Kaufzeitpunkt (AC-10, AC-12).
- Story 013: vollständige Tabelle der Ablehnungsgründe mit echten Teilprüfungen (AC-27).
- Story 014: Integration mit echtem Wirtschaft und Schiffe (AC-28, AC-30).

---

## Files

- `src/systeme/investitionen/investitionen.gd` (Kommandoart, Prüfung, Anwendung, `apis_verdrahten`)
- `src/systeme/investitionen/investitionen_kauf.gd` (neu, gemeinsamer Kaufrahmen)
- `tests/unit/investitionen/investitionen_schiff_kaufen_test.gd` (neu)
- `tests/integration/investitionen/investitionen_schiff_kaufen_journal_test.gd` (neu)
- `tests/support/investitionen/in_szenario.gd`, `in_aufrufprotokoll.gd` (Nutzdaten-Schlüssel, `verdrahten`, `unerlaubte`)
- `tests/unit/simulationskern/simulationskern_architektur_scan_systeme_test.gd` (ERLAUBT investitionen: WirtschaftApi, SchiffeApi)
- `tests/unit/investitionen/investitionen_modulhuelle_test.gd` (erwartete Liste von `kommandoarten()` um `schiff_kaufen` erweitern; story-001 AC-1 erwartete eine leere Liste)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/investitionen/investitionen_schiff_kaufen_test.gd` — must exist and pass

**Status**: [x] Erstellt und grün
- `tests/unit/investitionen/investitionen_schiff_kaufen_test.gd` (AC-7, AC-21, Prüfkette je Grund und zwei Verstöße, Wirkung, Programmfehler)
- `tests/integration/investitionen/investitionen_schiff_kaufen_journal_test.gd` (AC-9 mit echtem Dienst und verzögertem Journal, `quelle` in Bereich 0)

---

## Dependencies

- Depends on: `production/epics/investitionen/story-003-formeln-kaufpreis-regionspreis-und-stilmass.md`, `production/epics/investitionen/story-004-doubles-fixtures-und-aufrufprotokoll.md`, `production/epics/wirtschaft/story-010-kauf-pruefen-und-buchen.md`, `production/epics/schiffe/story-010-schiff-anlegen.md`, `production/epics/simulationskern/story-015-besitzer-quelle-und-eingriffs-id.md`, `production/epics/simulationskern/story-018-kommando-log-und-annahme.md`
- Unlocks: `production/epics/investitionen/story-007-region-erschliessen.md`, `production/epics/investitionen/story-008-linie-kaufen.md`, `production/epics/investitionen/story-009-kai-kaufen.md`, `production/epics/investitionen/story-012-ki-kaeufe-und-kaufzeitpunkt.md`

---

## Completion Notes

- Nutzdaten `schiff_kaufen`: `hafen`, `klasse` (Ganzzahlen) und `stammobjekte_neu: 1` (Absender fordert die `quelle` an; Helfer `InvestitionenKauf.schiff_nutzdaten`). Der Kern fügt `neue_quellen` hinzu.
- Rahmen `InvestitionenKauf` mit Einhängepunkt `Kaufart`; `SchiffKaufen` ist die erste Art. Stories 007 bis 009 ergänzen eigene `Kaufart`-Klassen und tragen sie in `Investitionen.apis_verdrahten` ein.
- Eigene Gründe (GDD nennt keine): `nutzdaten_ungueltig`, `nicht_verdrahtet`; Programmfehler `quelle_fehlt`, `buchung_scheitert` zählen für jeden Besitzer in E.
- `Investitionen._init` hat einen dritten Parameter `welt: WeltLeser = null` (Schiffspreis `kaufpreis`). `src/host/host_systeme.gd` übergibt `welt` (Review-Nachbesserung); Beleg `tests/integration/investitionen/investitionen_schiff_kaufen_host_test.gd`.
- `KAUFART_SCHIFF = 0` ist eine Kopie von `Wirtschaft.KAUF_ART_SCHIFF` (Scan verbietet die Klasse im System); der Integrationstest `test_kaufart_schiff_gleicht_der_wirtschaft` hält beide gleich.
- Fachaufruf-Prüfung nach ADR-0005 §8: `AufrufProtokoll.unerlaubte()`.
- Review-Nachbesserung: Programmfehler (`quelle_fehlt`, `buchung_scheitert`) zählen in E nur bei Besitzer 1 (GDD Regel 3). Im Fork zählt `fehler_melden` nicht im Hauptverlauf: `KernFork` setzt für jede Kopie den Port des Forks (`kern_fork.gd:119`), E des Forks ist ein eigener Zähler.
- `nicht_verdrahtet`: Prüfung meldet den Grund, Anwendung `investitionen_nicht_verdrahtet` (für jeden Besitzer); eine fremde Art lautet in beiden `unbekannte_art` bzw. `investitionen_unbekannte_kommandoart`. `apis_verdrahten` warnt (`push_warning`) bei fehlender API oder fehlender Welt.
- Erschließung des Hafens prüft nur die Vorprüfung `kauf_vorpruefen` nach GDD Regel 11 (eigene Story), nicht `kommando_pruefen`.
- AC-21: Das Schiff trägt keine Linie (`schiff_anlegen` hat kein Linienargument, keine Zuteilung im Protokoll). Die Kaufmarke (H, Kaufsekunde) belegt Story 014.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Host übergab keine Weltdaten, Programmfehler zählten auch bei der KI); behoben: HostSysteme übergibt welt mit Host-Test, E nur bei Besitzer 1, nicht_verdrahtet angeglichen, Preis-Pfad, AC-7 über den echten Dienst, Vergleichstest KAUFART_SCHIFF. Eigene Läufe grün: unit und integration investitionen, unit simulationskern, unit und integration host. Offen: Kaufmarke (Story 014), Fork-Zähler nicht per Test.
