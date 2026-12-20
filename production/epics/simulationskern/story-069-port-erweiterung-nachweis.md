# Story 069: Port-Erweiterung Nachweis: `sichten`, `kontrolle_gestartet`, `besuch_begonnen` und `Wirkung.alter_wert`

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19 (ADR-0015 vom 2026-12-20 ist jünger als dieses Manifest; das Control Manifest ist noch nicht erneuert, die Regeln unten stammen deshalb direkt aus ADR-0015)
> **Last Updated**: 2026-12-20 (angelegt nach ADR-0015, Migration Plan Schritt 1); umgesetzt 2026-12-20, In Review

## Context

**GDD**: `design/gdd/nachweis.md` (Regel 6, States and Transitions, AC-31, AC-38, AC-56, AC-73), `design/gdd/simulationskern.md` (Regel 17)
**Requirement**: `TR-nachweis-001`, `TR-nachweis-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

ADR-0015 schließt die Lücken 1 bis 3 der Schnittstelle zwischen Kern und Nachweis. Die drei Port-Änderungen gehören laut ADR-0015 (Ordering Note) in eine Story, damit die sechs Test-Doubles von `NachweisPort` nur einmal angepasst werden. Diese Story ändert nur den Kern und die Doubles; das Füllen von `Wirkung.alter_wert` durch die Fachsysteme folgt in Story 070, die Nachweis-Seite in den Nachweis-Stories 007, 018 und 019.

**ADR Governing Implementation**: ADR-0015: Schnittstellen des Nachweises (Lücke 1 = 1a, Lücke 2 = 2a, Lücke 3 = 3a); ADR-0001: Simulationskern (Key Interfaces `NachweisPort`, Entscheidung 3); ADR-0005: Fachsystem-Modulvertrag (§3 Lesesichten, §4 `Wirkung`)
**ADR Decision Summary**: `kommando_angenommen` erhält das `LesesichtRegister` des Hauptverlaufs. Der neue Aufruf `kontrolle_gestartet(t_z, ohne_eingriff, versuch)` kommt in `KontrollVerwaltung.versuch_starten` nach dem Zählen und vor der Rechnung, nie beim Zurückstellen wegen Drosselung. Der neue Aufruf `besuch_begonnen(spielzeit_s)` kommt in beiden Öffnen-Wegen unmittelbar nach einem festgestellten Öffnen und vor `Fenster.oeffnen`. `Wirkung` erhält das Feld `alter_wert` (Standard 0).
**ADR Version**: 2026-12-20 (ADR-0015); 2026-12-20 (Nachträge in ADR-0001 und ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: `@abstract` wie in ADR-0005 festgelegt; keine weitere Engine-API nach dem Stichtag.

**Control Manifest Rules (Foundation, aus ADR-0015 bis zur Erneuerung des Manifests)**:
- Required: Der Kern ruft `kontrolle_gestartet` genau einmal je gezähltem Versuch, nach dem Zählen und vor der Rechnung.
- Required: Der Kern ruft `besuch_begonnen` in beiden Öffnen-Wegen unmittelbar nach einem festgestellten Öffnen und vor `Fenster.oeffnen`.
- Forbidden: Kein Port-Aufruf ändert Simulationszustand, Prüfsumme P oder einen Zähler unter P. Keine neue Datei in `src/kern` nutzt `Node`, `Time`, `OS`, `Engine` oder `JavaScriptBridge`.

---

## Acceptance Criteria

- [ ] **AC-1 Register an `kommando_angenommen`.** `NachweisPort.kommando_angenommen(kommando, log_index, zeit, wirkung, sichten)` ist `@abstract` mit fünf Parametern. GIVEN ein angenommenes Spielerkommando im Live-Betrieb und dasselbe Kommando in der Wiedergabe, WHEN `ZwischenstandAblauf._angenommen_melden` den Port ruft, THEN erhält das Double in beiden Fällen als `sichten` das Register des Hauptverlaufs (dasselbe Objekt wie `_sichten` des Ablaufs).
- [ ] **AC-2 Feld `alter_wert`.** `Wirkung.alter_wert` existiert mit dem Standardwert 0 und einem Doc-Kommentar nach ADR-0015; `Wirkung.new()` ohne weiteres Setzen liefert 0, und bestehende Aufrufer von `Wirkung.new()` bleiben unverändert grün.
- [ ] **AC-3 `kontrolle_gestartet`.** GIVEN ein fälliger Auftrag `(t_z, eingriff_id)`, WHEN `KontrollVerwaltung.versuch_starten` den Versuch zählt, THEN ruft der Kern genau einmal `kontrolle_gestartet(t_z, eingriff_id, versuche)` mit dem neuen Zählerstand ab 1, und zwar vor der ersten Rechnung des Kontrollverlaufs. Liefert `versuch_starten` `null` (Halt fehlt, Zwischenstand fehlt, Versuche erschöpft) oder werden die Verläufe wegen Drosselung zurückgestellt, kommt kein Aufruf. `KontrollPlaner.verlaeufe_rechnen` meldet weiterhin nichts, und ein Kommentar dort hält das fest.
- [ ] **AC-4 `besuch_begonnen`.** GIVEN ein Öffnen nach mindestens `besuch_pause_s`, WHEN `Kern._oeffnen_pruefen` (Live) oder `Kern._laden_oeffnen_feststellen` (nach der Wiedergabe in Schritt 11) das Öffnen feststellt, THEN ruft der Kern genau einmal `besuch_begonnen(spielzeit_s)` mit der Spielzeit beim Feststellen, und das Aufrufprotokoll des Doubles zeigt diesen Aufruf vor jeder Meldung aus `Fenster.oeffnen`. Ein Neuladen innerhalb desselben Besuchs ruft `besuch_begonnen` nicht.
- [ ] **AC-5 Doubles in einem Zug.** Alle sechs Implementierungen von `NachweisPort` (`tests/support/testsysteme/test_nachweis.gd`, `tests/integration/host/host_anmeldungen_test.gd`, `tests/integration/simulationskern/simulationskern_welt_gruenden_test.gd`, `tests/unit/host/host_gruendung_test.gd`, `tests/unit/simulationskern/simulationskern_spielzeit_test.gd`, `tests/unit/simulationskern/simulationskern_ports_hinaus_test.gd`) sind angepasst. `simulationskern_ports_hinaus_test.gd` erwartet die neue Argumentzahl von `kommando_angenommen` und prüft `kontrolle_gestartet` und `besuch_begonnen`. Die Suiten `tests/unit/simulationskern`, `tests/integration/simulationskern` und die Host-Suiten sind grün.
- [ ] **AC-6 Keine Wirkung auf P.** GIVEN zwei gleiche Läufe mit einem Eingriff, einem Kontrollverlauf und einem neuen Besuch, einmal mit einem Double, das alle drei Aufrufe protokolliert, und einmal mit einem Double ohne Protokoll, THEN sind `zustand_pruefsumme` und die Fehlerzähler am Ende gleich.

---

## Implementation Notes

- Signaturen wörtlich aus ADR-0015, Abschnitt „Key Interfaces“. `NachweisPort` bekommt `@abstract` (Empfehlung der ADR für sechs Doubles in einem Zug), nicht den Standardrumpf.
- `kontrolle_gestartet` steht in dieser Story direkt nach dem Zählen. Story 072 schiebt den Aufruf hinter die bestätigte Versuchsmarke; bis dahin gilt ohne angebundenen `SpeicherPort` genau dieses Verhalten weiter.
- Der erneute Aufruf von `kontrolle_gestartet` nach dem Laden (ADR-0015 Lücke 4, Regel 8) gehört zu Story 071.
- Der Doc-Kommentar von `NachweisPort.fensterdaten_lesen` wird erst in Story 071 geändert, weil sich das Verhalten erst dort ändert.

---

## Out of Scope

- Story 070: Die Fachsysteme setzen `alter_wert` und der Testbau-Test zur Invariante `erl_ti`.
- Story 071: Verwaltung im Platz, Zwischenstand-Datensätze und `kontrolle_gestartet` nach dem Laden.
- Story 072: Versuch bestätigt zählen.
- Nachweis 007, 018, 019: Auswertung der neuen Aufrufe im Nachweis.

---

## Files

- `src/kern/wirkung.gd`
- `src/kern/ports/nachweis_port.gd`
- `src/kern/zwischenstand_ablauf.gd` (`_angenommen_melden`)
- `src/kern/kontroll_verwaltung.gd` (`versuch_starten`)
- `src/kern/kontroll_planer.gd` (nur Kommentar zu `verlaeufe_rechnen`)
- `src/kern/kern.gd` (`_oeffnen_pruefen`, `_laden_oeffnen_feststellen`)
- die sechs Doubles aus AC-5
- `tests/unit/simulationskern/simulationskern_ports_hinaus_test.gd` (erweitert)
- `tests/integration/simulationskern/simulationskern_kern_besuch_fenster_test.gd` (erweitert um `besuch_begonnen`)
- `tests/integration/simulationskern/simulationskern_zwischenstaende_versuche_test.gd` (erweitert um `kontrolle_gestartet`)
- `tests/integration/simulationskern/simulationskern_laden_fenster_test.gd` (Ladeweg von `besuch_begonnen`)
- `tests/integration/simulationskern/simulationskern_kern_planer_test.gd` (Drosselung ohne `kontrolle_gestartet`; Signatur)
- Nur Signatur von `kommando_angenommen` angepasst (Unterklassen von `TestNachweis`): `tests/integration/simulationskern/simulationskern_arbeit_offen_test.gd`, `simulationskern_kern_b3_test.gd`, `simulationskern_kern_zusammenfuehrung_b_test.gd`, `tests/support/fenster_aufbau.gd`
- Doubles gesamt: 11 Dateien (die sechs aus AC-5 plus `simulationskern_kern_besuch_fenster_test.gd`, `simulationskern_kern_planer_test.gd`, `simulationskern_arbeit_offen_test.gd`, `simulationskern_kern_b3_test.gd`, `simulationskern_kern_zusammenfuehrung_b_test.gd`, `tests/support/fenster_aufbau.gd`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_ports_hinaus_test.gd` und die erweiterten Integrationstests aus „Files“ — must exist and pass

**Status**: [x] Created; Suiten unit/integration simulationskern und host grün

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/simulationskern/story-070-alter-wert-in-den-fachsystemen.md`, `production/epics/simulationskern/story-071-verwaltung-im-platz-und-zwischenstand-datensaetze.md`, `production/epics/simulationskern/story-072-versuch-bestaetigt-zaehlen.md`, `production/epics/nachweis/story-007-alter-wert-und-erl-ti.md`, `production/epics/nachweis/story-018-zustandsautomat-und-fenster-halten.md`, `production/epics/nachweis/story-019-gesehen-und-im-logbuch.md`

---

## Completion Notes

**Umgesetzt 2026-12-20, Status In Review (story-done offen, der Koordinator schließt).**
- Produktionscode wie in ADR-0015: `Wirkung.alter_wert`; `NachweisPort` mit `sichten` an `kommando_angenommen`, neu `kontrolle_gestartet` und `besuch_begonnen` (beide `@abstract`); Aufrufe in `ZwischenstandAblauf._angenommen_melden`, `KontrollVerwaltung.versuch_starten` (nach dem Zählen, vor dem Fork), `Kern._oeffnen_pruefen` und `Kern._laden_oeffnen_feststellen` (vor `Fenster.oeffnen`).
- AC-Belege: AC-1 und AC-4 (live) und AC-6 in `simulationskern_kern_besuch_fenster_test.gd`; AC-4 (Laden, ein Neuladen im selben Besuch ruft nichts) in `simulationskern_laden_fenster_test.gd`; AC-3 in `simulationskern_zwischenstaende_versuche_test.gd` und, für die Drosselung, `simulationskern_kern_planer_test.gd`; AC-2 und AC-5 in `simulationskern_ports_hinaus_test.gd`.
- AC-6 vergleicht Prüfsumme und Fehlerzähler zwischen protokollierendem und stillem Double, mit einem Kontrollversuch samt Halt im Lauf.
- `TestNachweis` hat neue Felder `gestartet_aufrufe`, `besuch_aufrufe`, `reihenfolge`.
- Abweichung von der Story: Betroffen sind 11 Double-Dateien, nicht 6 (Unterklassen von `TestNachweis`).
- Nicht committet.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Tests für Drosselung, Ladeweg und Neuladen von besuch_begonnen, Kontrollverlauf im Prüfsummenvergleich); behoben. Volle Suite vom Koordinator (suite-8): 4249 Fälle, 0 Fehler, 0 Failures, Exit 0.
