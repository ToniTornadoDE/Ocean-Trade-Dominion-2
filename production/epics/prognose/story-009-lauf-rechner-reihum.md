# Story 009: Lauf-Rechner reihum über die Messpunkte

> **Epic**: Prognose
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/prognose.md` (Regel 6; States and Transitions „Lauf“; Messkonvention der Formel `erl`/`be`; AC-15, AC-19)
**Requirement**: `TR-prognose-003`, `TR-prognose-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Forks rechnen reihum Messpunkt für Messpunkt (3 600 / 14 400 / 43 200 / 86 400 / 172 800 s): Kein Fork erreicht Messpunkt j + 1, solange ein anderer j nicht erreicht hat. An jedem Messpunkt misst der Rechner nach allen Ereignissen der Messsekunde und hält `delta`, `erl(Basis)` und `stufe_idx` je Kandidat fest. Der Lauf geht von Rechnet nach Reift am ersten Messpunkt und nach Fertig am Horizont.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§1 Rechner, §2 Lauf-Rechner)
**ADR Decision Summary**: Ein Lauf-Rechner rechnet die n + 1 Forks reihum Messpunkt für Messpunkt, damit alle Kandidaten gleichzeitig die nächste Stufe erreichen. Rechner enden an Ereignisrändern und überschreiten das Budget höchstens um `c_max_us`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zeit in Tests nur aus Scheibenzählungen (`scheiben_bis(m)`), nie Wanduhr (ADR-0008).

**Control Manifest Rules (Feature)**:
- Required: Prognose-Lauf mit n + 1 Forks, reihum Messpunkt für Messpunkt. Rechner enden an Ereignisrändern und überschreiten das übergebene Budget höchstens um `c_max_us`.
- Guardrail: Prognose-Lauf 3,2 s (Spike) bzw. 15,5 s (Platzhalter), wartet auf Messung A.

---

## Acceptance Criteria

- [ ] **AC-1 Reihum (GDD AC-19).** Bei 4 Forks mit verschiedener Rechenlast hat nach jeder Scheibe kein Fork Messpunkt j + 1 erreicht, solange ein anderer Fork Messpunkt j noch nicht erreicht hat. Alle Forks enden bei `horizont_s` = 172 800.
- [ ] **AC-2 Messkonvention (GDD AC-15).** Fällt ein Stichtag genau in die Sekunde start_s + 3 600, ist er an Messpunkt 1 h bereits eingerechnet; die Messung liest erst nach allen Ereignissen dieser Sekunde.
- [ ] **AC-3 Zustände.** Der Lauf steht nach dem Anlegen der Forks auf Rechnet, am ersten Messpunkt auf Reift (erste Stufe sichtbar, `erstanzeige()` des Rechners wahr) und nach dem letzten Messpunkt auf Fertig. Je Messpunkt hält er `delta`, `erl(Basis)` und `stufe_idx` je Kandidat fest; die Lesesicht aus Story 006 zeigt sie.
- [ ] **AC-4 Lesesicht über den LesesichtPort (aus Story 006; geändert im Review).** Die Prognose liefert `PrognoseLesesicht.aus_lauf(...)` bzw. `leer(...)` über `LesesichtPort.prognose_lesen(snapshot)` mit Snapshot-ID und Spielzeit des Snapshots, gesetztem Zustand und gesetzter Anforderungsnummer. Das `LesesichtRegister` liefert sie nicht (ADR-0005 §7: Die KI darf die Prognose nicht lesen; die Prognose ist kein Fachsystem). Test über den Port mit echter Snapshot-ID und ein Test, dass `register.sicht(&"prognose")` null liefert.

---

## Implementation Notes

- Der Kern bietet `KernFork.bis(zielzeit_s)`; die Zielzeit-Barriere ist der nächste Messpunkt.
- Der `RechenPlaner` hat heute einen einzigen Prognose-Platz mit `hat_arbeit`, `rechnen`, `erstanzeige` und `verwerfen`, nicht die Schnittstelle `schritt`, `fertig`, `klasse` aus dem Manifest. Diese Story baut den Lauf-Rechner gegen die vorhandene Schnittstelle; die Abweichung im Abschluss vermerken, nicht umentscheiden.
- Messwerte mit ausdrücklich übergebener Sekunde lesen; hier über den `WA-Double` (Story 004).

---

## Out of Scope

- Story 012: Verteilung des Budgets zwischen Abschlüssen, Lauf und Kontrollverläufen
- Story 018: ungültige Messpunkte (`wert_gueltig`)

---

## Files

- `src/systeme/prognose/prognose_lauf_rechner.gd` (neu; statt `prognose_rechner.gd`, damit der Name nicht mit `RechenPlaner.PrognoseRechner` kollidiert; ersetzt `HuelleRechner`)
- `src/systeme/prognose/prognose.gd` (geändert: `Lauf` mit `erreicht`, `stufen`, `deltas`, `erl_basis`, Quellen; Messpunkte, Schwellen, `bk_min` als vorläufige Konstanten; `messung_verdrahten`, `lesesicht`)
- `src/systeme/prognose/prognose_lesesicht.gd` (geändert: `keine_prognose` je Kandidat, Parameter `keine_prognose` in `aus_lauf`)
- `src/kern/ports/lesesicht_port.gd` (`prognose_lesen`, Standard null), `src/kern/kern_lesesicht_port.gd` (stempelt Snapshot-ID und Spielzeit), `src/kern/ports/prognose_port.gd` (`lesesicht()`, Standard null)
- `tests/fixtures/prognose/prognose_einstellungen_fixture.gd` (neu: `PrognoseEinstellungen` aus `P0`-Werten, ohne Datei-I/O)
- `tests/integration/prognose/prognose_lauf_reihum_test.gd` (neu, 12 Tests; unter `integration`, weil echter Kern); `tests/unit/prognose/prognose_lohnt_ab_lesesicht_test.gd` (Feldliste, neuer Test)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/integration/prognose/prognose_lauf_reihum_test.gd` — must exist and pass

**Status**: [x] Created, 12 Tests grün

---

## Dependencies

- Depends on: `production/epics/prognose/story-004-formeln-erl-be-delta-basis.md`, `production/epics/prognose/story-006-lohnt-ab-und-lesesicht.md`, `production/epics/prognose/story-008-forks-anlegen.md`
- Unlocks: `production/epics/prognose/story-010-wartet-und-rueckfall.md`, `production/epics/prognose/story-012-budget-im-planer.md`, `production/epics/prognose/story-020-messwert-im-echten-fork.md`

---

## Completion Notes

- AC-1: `PrognoseLaufRechner` rechnet in Scheiben von `Prognose.scheibe_s` (Vorgabe 60) Spielsekunden jeweils den Fork, der am weitesten zurückliegt, nie über den nächsten Messpunkt hinaus; gemessen wird erst, wenn alle Forks in der Messsekunde stehen. Test: `test_reihum_kein_fork_laeuft_einem_anderen_einen_messpunkt_voraus` (nach jeder Scheibe höchstens ein Messpunkt Abstand) und `test_vorgaben_des_gdd_enden_bei_172800` (3 600 bis 172 800, alle Forks enden bei 172 800).
- AC-2: `KernFork.bis(ziel)` schließt die Zielsekunde ein; `test_messung_liest_nach_allen_ereignissen_der_messsekunde` prüft über `fork.als_verlauf().schlange.vorschau()`, dass beim Lesen in der Messsekunde kein Ereignis mit Zeit <= t mehr aussteht.
- AC-3: `Lauf.erreicht` zählt die Messpunkte; `Lauf.stufen`, `deltas` und `erl_basis` halten die Werte je Messpunkt. Zustände Rechnet, Reift (`erstanzeige()` wahr ab erstem Messpunkt), Fertig prüft `test_zustaende_rechnet_reift_fertig_und_die_lesesicht_zeigt_die_stufen`; Stufen -2, 1, 0 aus den Raten des Test-Doubles.
- AC-4 (nach Review geändert): Die Prognose ist kein Fachsystem und hat keinen Zustandsabschnitt; ein Register-Anbieter hätte ADR-0005 §1/§3/§7 verletzt und der KI den Zugriff eröffnet. Darum liest die Darstellung sie über `LesesichtPort.prognose_lesen(snapshot)` (`KernLesesichtPort` ruft `Prognose.lesesicht()` und stempelt Snapshot-ID und `gueltig_ab_s`), Lesepfad nach ADR-0006 §2 und ADR-0005 §7 Zeile Prognose. Kein ADR-Nachtrag nötig. Tests: `test_lesesicht_ueber_den_port_ruht_wartet_und_laeuft`, `test_sicht_traegt_snapshot_id_und_das_register_liefert_sie_nicht`, `test_lesen_der_sicht_aendert_den_hauptverlauf_nicht`.
- Abgelehnter Kandidat: `PrognoseLesesicht.aus_lauf(..., keine_prognose)` mit neuem Feld `Kandidat.keine_prognose`; solche Kandidaten halten den Zustand nicht auf (sonst bliebe der Lauf ewig auf Rechnet). Sind alle abgelehnt, gilt der Lauf als Fertig und hat keine Arbeit.
- Rot-Proben: Erst der Test, dann die Umsetzung (Parse-Fehler). Ohne Barriere am Messpunkt (`bis` ohne `mini(ziel_s, ...)`) und mit Messung eine Sekunde zu früh (`ziel_s - 1`) wurde der Reihum-Test jeweils rot. Dafür braucht der Test `scheibe_s` = 50, weil 60 die Messpunkte teilt.
- Einstellungen: `Prognose.einstellungen_setzen(PrognoseEinstellungen)` (Injektion, keine Konstanten); `Lauf` kopiert Messpunkte, Sprachschlüssel, Schwellen und `bk_min` beim Start und Rechner und Lesesicht lesen nur diese Kopie (`test_neue_einstellungen_aendern_einen_laufenden_lauf_nicht`). `assert` auf streng steigende Messpunkte und Schwellen in `einstellungen_setzen`. `bk_min_setzen` liefert der Host; ohne Wert gilt die benannte Konstante `BK_MIN_RUECKFALL` (GDD-Startwert) mit einmaliger `push_warning`. `prognose_einstellungen.gd` (Story 002, Bahn U) ist noch nicht committet; 009 wird erst nach 002 committet. Es fehlte kein Getter.
- Ohne verdrahtete Messung startet kein Lauf: `lauf_anfordern` vergibt die Nummer, reiht nichts ein, einmal `push_warning`; die Sicht bleibt Ruht (GDD kennt nur fünf Zustände). Verdrahtung im Host: AC-3 von Story 020.
- Fortschrittsgarantie: Rechnet `KernFork.bis` nicht weiter (Halt), wird `Lauf.fehlerhaft` gesetzt, der Rechner zählt `stillstaende`, und die Sicht meldet Ruht. Es ist kein Fehlerzähler des Kerns (die Architektur-Prüfung verbietet eigene Zähler in `src/systeme`, die Prognose hat keinen Fehler-Port).
- Alle Kandidaten abgelehnt: GDD Edge Cases (Zeile 311, „Wenn der Fork einen Kandidaten ablehnt“) nennt nur den einzelnen Kandidaten („keine Prognose“, ohne Stufe, ohne Abschluss). Für „alle abgelehnt“ gibt es keinen Wortlaut. Ich lasse den Lauf Fertig melden, alle Kandidaten mit `keine_prognose` (Zustandstabelle: Fertig = nichts mehr offen, Anzeige endgültig), weil „Rechnet“ ohne Aussicht auf Stufen falsch wäre. Lücke im GDD, bitte bestätigen.
- Schnittstelle des Planers: Der Rechner baut gegen die vorhandene `hat_arbeit`/`rechnen`/`erstanzeige`/`verwerfen`, nicht gegen `schritt`/`fertig`/`klasse`. Abweichung, nicht umentschieden.
- Offen für 012 und 020: (1) Host-Verdrahtung: AC-3 in Story 020 (Einstellungen, `bk_min`, Quelle-Fabrik, `ScheibenPort.messen_us`). Ohne Uhr rechnet ein Aufruf den Lauf zu Ende. (2) Das Budget wird höchstens um eine Scheibe überschritten (`scheibe_s`, Vorgabe 60 Spielsekunden eines Forks); ob das `c_max_us` einhält, misst 012. (3) Die Lesesicht meldet Wartet, sobald eine Anforderung in der Schlange liegt, auch in Live (echtes Wartet für nicht-Live: Story 010).

Abschluss (Koordinator, 2026-12-19): Review CHANGES REQUESTED, beide BLOCKING-Punkte behoben: Lesen über `KernLesesichtPort.prognose_lesen` statt Register-Anbieter (ADR-0005), Werte über `einstellungen_setzen(PrognoseEinstellungen)` statt duplizierter Konstanten. Angenommen wie empfohlen: alle Kandidaten abgelehnt ergibt Fertig mit `keine_prognose`; GDD-Nachtrag ist Folgearbeit (game-designer). Nachlauf Koordinator: volle Suite grün (3893 Tests, 0 Fehler). Status Complete.
