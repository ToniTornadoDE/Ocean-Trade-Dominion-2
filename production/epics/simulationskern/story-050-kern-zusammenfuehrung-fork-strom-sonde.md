# Story 050: Kern-Zusammenführung Fork, Ereignisstrom und Kostensonde

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 22, 24, 25; Formulas `scheiben_budget`)
**Requirement**: `TR-kern-010`, `TR-kern-009`, `TR-kern-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`KernFork.erzeugen` (026), `Ereignisstrom` (024) und `EreignisKostenSonde` (047) sind gebaut, aber `Kern.fork`, die Strom-Anbindung und die Sonde sind im `Kern` nicht verdrahtet. Diese Story verdrahtet sie. Sie ist die Lücke L2b aus `production/sprints/sprint-009.md`.

**ADR Governing Implementation**: ADR-0001 Entscheidung 4 (Fork); ADR-0007 §3 (`EreignisstromPort`); ADR-0008 §7 (Sonden nur im Messbau)
**ADR Decision Summary**: `Kern.fork(art, seed_ersatz)` kopiert tief und berührt weder Journal, Speicher noch Ereignisstrom. Der Kern bemisst `ereignis_puffer` aus `zeitraffer_us`; `abonnieren`, `entnehmen`, `abmelden` laufen über den Port. Die Sonde läuft nur bei `KernEinstellungen.messbau`.
**ADR Version**: 2026-12-11 (ADR-0001, ADR-0007), 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Uhr der Sonde nur über `ScheibenPort`; Packed-Array-Schreiben ohne Setter (4.7) darf bei der Kopie keine Änderung verlieren.

**Control Manifest Rules (this layer)**:
- Required: `Kern.fork` kopiert tief; eigene Warteschlange, eigenes Log, eigene `KommandoPort`-Instanz, eigener `FehlerPort`
- Forbidden: Forks berühren Journal, Speicher oder Ereignisstrom; Sonde außerhalb des Messbaus
- Guardrail: `puffer_max` 65 536, vorläufig (Klasse B)

---

## Acceptance Criteria

*Wiederholung von AC-34 (026), AC-32 (024) und AC-2/AC-3 (047) gegen den echten `Kern`:*

- [x] **AC-1** GIVEN ein gestarteter `Kern` mit Testsystemen in Live, WHEN `kern.fork(art, 0)` rechnet, KI- und Prognose-Kommandos annimmt, einen Fehlaufruf meldet und verworfen wird, THEN sind Log-Länge, Journal (`FakeSpeicher` 0 Aufrufe), Ereignisstrom und E des Hauptverlaufs unverändert, und seine Prüfsumme gleicht dem Lauf ohne Fork.
- [x] **AC-2** GIVEN `abonnieren(zeitraffer_us)` über den Port, eine Abwesenheit und `ereignisse_pro_tag`, WHEN der Kern den Puffer bemisst, THEN entspricht die Kapazität `Ereignisstrom.bemessen` mit genau diesen Werten (mindestens 1, höchstens `puffer_max` aus Klasse B); `abonnieren(0)` heißt Überspringen ohne Puffer.
- [x] **AC-3** GIVEN voller Puffer mit Abnehmer, WHEN der Kern nachholt, THEN rechnet er nicht weiter, bis entnommen oder abgemeldet wird; danach erreicht er die Zielzeit mit derselben Prüfsumme wie ohne Abnehmer.
- [x] **AC-4** GIVEN `messbau = true` beziehungsweise `false`, WHEN `SZ` über den `Kern` läuft, THEN liefert die vom Kern angehängte Sonde im ersten Fall Werte je Ereignisart und liest im zweiten die Uhr kein einziges Mal; Prüfsumme, E und Kommando-Log sind in beiden Fällen gleich. Ein Fork erbt die Sonde nicht.
- [x] **AC-B1** (Koordinator 2026-12-14 nach Empfehlung, aus dem Review von simulationskern/052) GIVEN zwei Zwischenstand-Forks vom selben Hauptverlauf zur selben Zeit, WHEN beide dieselbe Kommandofolge mit Zufallsereignissen rechnen, THEN ziehen sie denselben Zufall und enden mit gleicher Prüfsumme; `_besuch_verdrahten` legt keinen frischen `ZufallZustand` an, sondern leitet ihn deterministisch aus dem Hauptverlauf ab.
- [x] **AC-B2** (Koordinator 2026-12-14 nach Empfehlung, aus simulationskern/039) GIVEN ein gestarteter `Kern`, WHEN `Kern.bild()` rechnet, THEN läuft die Rechenarbeit über `RechenPlaner` (Live zuerst, dann Prognose, dann Kontrolle mit `kontroll_anteil_min` aus Klasse B über `Ganzzahl.lesen`); ein Adapter über `KontrollVerwaltung` ist der Kontrollrechner, bei unsichtbarem Tab oder `gedrosselt` ruht die echte Kontrolle ohne Versuch, und ein Rückfall nach Nachholen ruft `prognose_verwerfen()`.
- [x] **AC-B3** (Koordinator 2026-12-14 nach Empfehlung, aus simulationskern/035) `Kern.klasse_b_uebernehmen` liest die beiden Kontingentwerte, übergibt sie an `KontrollPlaner.aus_klasse_b` und verdrahtet den Planer mit `ZwischenstandAblauf`; die Fixture `kern_regeln.json` trägt beide Werte; AC-29, AC-39, AC-81 und AC-84 sind damit am echten Kern belegt.
- [x] **AC-B4** (Koordinator 2026-12-14 nach Empfehlung, aus simulationskern/040) `Kern` legt `NachweisVorlauf` an, ruft `oeffnen()` je Öffnen, liest `nachweis_vorlauf_us` und `vorlauf_anteil` als Klasse-B-Text aus `kern_regeln.json` (Fixture ergänzen) und bindet den Vorlauf an den echten `Nachholen` und die Halte des echten Nachweises; AC-82 und AC-70 sind damit am echten Kern belegt.
- [x] **AC-B5** (aus simulationskern/041, 2026-12-14; (a), (b) teilweise, (c), (e) erledigt, Rest nach story-054 AC-B14/B15) (a) `Regeldaten` liefert die Phase je Ereignisart (ADR-0004 §4); `Kern.ereignisphasen_setzen` entfällt und der Kern liest sie dort. (b) `LadeStand` trägt die Fensterdaten des Nachweises (Änderung in `lade_stand.gd`/`laden.gd`, Lane spielstand); der Kern ruft bei unveränderter Version `zuruecksetzen(fensterdaten)` und bei geänderter `zuruecksetzen(null)`, und meldet auch Aufträge, die nur in den Fensterdaten stehen (heute nur die der laufenden `KontrollVerwaltung`). (c) Für ein verworfenes Journal-Kommando nennt der Kern das `t_z` seines Fensters statt des Zeitstempels. (d) Die Gültigkeitsprüfung beim Laden (`RegelWechsel.journal_anwenden`) prüft zum Zeitpunkt des Kommandos statt beim Laden. (e) Ein Journal-Kommando wirkt auch vor einem KI-Kommando derselben Sekunde mit höherem Log-Index als Letztes.
- [x] **AC-B6** (Review simulationskern/031, 2026-12-14) GIVEN der Kern ist nach „woanders geöffnet“ in Pausiert, WHEN `_uhr_lesen` eine ungültige oder unplausible Geräteuhr findet, THEN bleibt `kern_status().grund` `woanders_geoeffnet`: `_uhr_lesen` setzt `ungueltige_geraeteuhr` und `UhrPruefung.GRUND` bisher auch bei `_zustand.haengt()` und überschreibt so den Grund der Sperre (der Zweig „gültige Uhr“ schützt ihn schon). Gilt ebenso für „Sichern hängt“.
- [x] **AC-B7** (Review simulationskern/031, 2026-12-14) GIVEN ein Schreibergebnis `woanders_geoeffnet` trifft in Laden ein oder nach `zur_gruendung()` (die `_haengt` aufhebt), WHEN der Kern danach nach Live geht oder weiterschreibt, THEN geht er trotzdem nach Pausiert: `_auf_woanders` wirkt in Laden nicht, und `Generation` meldet nur einmal, ein zweites Signal kommt nie. `_auf_laden_bereit` und die Gründung prüfen `woanders_geoeffnet()` erneut. Außerdem ruft der Kern `Generation.loesen()`, wenn ein neuer Kern denselben Speicher übernimmt, damit der alte Kern nicht mehr hört.

---

## Implementation Notes

- Story 024 steht auf In Progress wegen der Logbuch-Zusammenfassungen (Lücke L4, nicht entschieden). Diese Story verdrahtet nur den Strom; sie entscheidet L4 nicht.
- Die Werte `ereignisse_pro_tag` und `puffer_max` kommen aus Regeldaten beziehungsweise Klasse B, nie als Zahl im Code.
- Baut auf dem Kern-Aufbau aus Story 049 auf (`EreignisLauf` und `Nachholen` gehören dann dem `Kern`).

---

## Out of Scope

- Story 049: Laden und Nachholen im Kern
- Story 051: Gründung und Journalweg
- Host-Epic: Messbau-Steuerung (`host/story-018`)
- Zeitraffer-Epic: Abnehmer und Anzeige

---

## Files

- `src/kern/kern.gd` (`fork`, Strom, Sonde)
- Teil A (S14-03a): `src/kern/kern.gd` (`_woanders_sperren`, `loesen`, Grund-Schutz in `_uhr_lesen`), `tests/integration/simulationskern/simulationskern_kern_woanders_luecken_test.gd` (neu)
- Teil B (S14-03b): `src/kern/kern.gd` (`bild`, `rechen_planer`, `nachweis_vorlauf`, `kontroll_planer`), `src/kern/zwischenstand_ablauf.gd` (`planer_anbinden`), `tests/fixtures/simulationskern/kern_regeln.json`, `tests/integration/simulationskern/simulationskern_kern_planer_test.gd` (neu)
- `tests/integration/simulationskern/simulationskern_kern_fork_strom_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_kern_fork_strom_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-024-ereignisstrom-puffer-und-ueberspringen.md`, `production/epics/simulationskern/story-026-fork-tiefe-kopie.md`, `production/epics/simulationskern/story-047-messbau-kosten-je-ereignisart.md`, `production/epics/simulationskern/story-049-kern-zusammenfuehrung-laden.md`
- Unlocks: None

---

## Completion Notes

**Teil A fertig (S14-03a, 2026-12-14): AC-B6 und AC-B7.** Status bleibt In Progress bis zu den Teilen B, C und D.

- `Kern._uhr_lesen` setzt den Grund bei ungültiger oder unplausibler Uhr nur noch, wenn `_zustand.haengt()` nicht gilt; „woanders geöffnet“ und „Sichern hängt“ behalten ihren Grund.
- `Kern._woanders_sperren()`: kennt `Generation` „woanders“, geht der Kern aus Laden über `geladen()` und `sichern_haengt()` nach Pausiert, Grund `woanders_geoeffnet`. Aufgerufen in `_auf_laden_bereit` (vor dem Nachholen), `zeit_pruefen`, `uhr_rueckfrage_beantworten(true)` und nach erfolgreicher Gründung (Signal `abgeschlossen`, nur bei `ok` und `nicht_verfuegbar`; scheitert die Gründung, bleibt ihr Grund).
- `Kern.loesen()` ruft `Generation.loesen()`: Der Host ruft es, wenn ein neuer Kern denselben Speicher übernimmt. Eigene Entscheidung: Der Kern erkennt den Wechsel nicht selbst, daher öffentliche Methode. Der Host-Aufruf steht aus (Host-Epic).
- Test: `tests/integration/simulationskern/simulationskern_kern_woanders_luecken_test.gd` (9 Fälle). `generation.gd`, `uhr_pruefung.gd`, `gruendung_ablauf.gd` blieben unverändert.
- Offen: Die Gründung wird bei bereits gemeldetem „woanders“ nicht abgelehnt, sie endet nur in Pausiert (Empfehlung der Story-Formulierung); ob sie vorher abgelehnt werden soll, entscheidet das Gründungs-Epic.

**Teil B fertig (S14-03b, 2026-12-14): AC-B2, AC-B3, AC-B4.** Status bleibt In Progress bis zu den Teilen C und D.

- `Kern.bild()` ruft `RechenPlaner.durchlauf` (Zustand, Tab-Sichtbarkeit aus `sichtbarkeit_setzen`). Hauptrechner: eine Scheibe des echten `Nachholen`; Kontrollrechner: `NachweisVorlauf` über der `KontrollVerwaltung` ohne Kontingentgrenze. `kontroll_anteil_min`, `vorlauf_anteil` (0 bis 100) und `nachweis_vorlauf_us` liest `klasse_b_uebernehmen` mit `Ganzzahl.lesen`; ungültig ist Startfehler, fehlend heißt 0 (Vorlauf aus, keine Reserve), damit Aufrufer mit Teilblöcken weiterlaufen.
- `klasse_b_uebernehmen` baut `KontrollPlaner.aus_klasse_b`; `ZwischenstandAblauf.planer_anbinden` legt Aufträge ohne Kontingentplatz nicht ab (kein Verlauf, kein `kontrolle_nicht_ermittelt`); der Auftrag ID 0 folgt ab dem zweiten Platz des Fensters.
- `NachweisVorlauf.oeffnen()` läuft in `_oeffnen_pruefen` (jedes Öffnen) und in `_nachholen_beginnen`.
- Test: `simulationskern_kern_planer_test.gd` (10 Fälle).
- Offen: (1) Der echte `Nachholen` nimmt kein Budget je Aufruf (`scheibe_rechnen` liest `budget_us` selbst, `nachholen.gd` ist nicht in Bahn K Teil B): der Hauptrechner kann den Vorlauf-Anteil überziehen. (2) Der Kern setzt `KontrollAuftrag.halt` nirgends selbst und schließt im echten Nachholen kein Fenster; die Halte setzen die Tests. Gehört zu Teil D oder dem Nachweis-Epic. (3) Live-Ereignisse in Live hat der Kern noch nicht; der Hauptrechner arbeitet nur im Nachholen.

**Teil C fertig (S14-03c, 2026-12-14): AC-1 bis AC-4 und AC-B1.** Status bleibt In Progress (Teil D, AC-B8 bis AC-B12 offen; AC-B10 bewusst nicht in diesem Lauf).

- `Kern.fork(art, seed_ersatz)` ruft `KernFork.erzeugen` über `_verlauf` (Teile des Hauptverlaufs, gebaut in `_maschine_bauen`); null vor dem Start. `_besuch_verdrahten` nutzt dasselbe `_verlauf` mit dem Zufall des Kerns (`zufall_zustand()`), nicht mehr einen frischen `ZufallZustand` (AC-B1); der Fork kopiert ihn.
- Strom: `Kern.ereignisstrom()` gibt den `Ereignisstrom` als Port; Klasse-B-Werte `puffer_max` und `ereignisse_pro_tag` (optional, `Ganzzahl.lesen`; ohne `puffer_max` kein Strom). Der Kern bemisst den Puffer beim Beginn des Nachholens (`_strom_bemessen`: Abwesenheit, `ereignisse_pro_tag`). `Ereignisstrom.zeitraffer_us()` neu (merkt den Wert aus `abonnieren`).
- Sonde: `Kern.kosten_sonde()`, gebaut aus `messschwelle_us` und `c_max_us` (Klasse B, optional); nur am Hauptlauf, Forks erben sie nicht.
- Eigene Entscheidung: Tabellen Ereignisart-ID und Kommandoart-Nummer über `Kern.ereignis_tabellen_setzen` (VORLÄUFIG wie `ereignisphasen_setzen`); `Kern.welt_seed_setzen` (VORLÄUFIG).
- Test: `simulationskern_kern_fork_strom_test.gd` (12 Fälle). Suite: 1801 Fälle grün.
- Offen: `puffer_max` und `ereignisse_pro_tag` stehen nicht in `kern_regeln.json` (der Test setzt sie); Welt-Seed wird bei Laden und Gründung noch nicht automatisch an `welt_seed_setzen` gegeben; Zufall wird bei Gründung nicht zurückgesetzt und ist nicht im Spielstand; Strom und Sonde laufen nur über `ereignis_tabellen_setzen` und Klasse B, Anbindung durch Host steht aus; AC-B10 offen.

**Umschnitt 2026-12-14 (Koordinator, Schnittlinie aus sprint-014.md):** AC-B8 bis AC-B12 gehen an simulationskern/story-054 (Sprint 15). Teil D dieser Story umfasst nur noch AC-B5.

**Teil D fertig (S14-03d, 2026-12-14): AC-B5 (a), (b) teilweise, (c), (e) erledigt; (d) und der Rest von (b) nach story-054 AC-B14/AC-B15.** Status Complete, Suite 1805 Tests, Exit 0.
- AC-B5 (a) erledigt: `Regeldaten.ereignisphasen()` (dritter Konstruktorparameter, nur Name auf 0..254); `Kern.ereignisphasen_setzen` entfällt, der Kern liest `_regeln.ereignisphasen()`. Tests: `test_regeldaten_liefern_nur_gueltige_phasen_als_kopie`, `test_geaenderte_phase_gibt_der_warteschlange_neue_schluessel`.
- AC-B5 (b) teilweise: `LadeStand.fensterdaten`; unveränderte Version ruft `zuruecksetzen(fensterdaten)` (nur wenn nicht null), geänderte `zuruecksetzen(null)`. Tests: `test_gleiche_regeldaten_geben_die_fensterdaten_an_den_nachweis`, `test_geaenderte_regeldaten_setzen_den_nachweis_mit_null_zurueck`. Offen: Aufträge nur in den Fensterdaten melden (Format der Fensterdaten ist nicht festgelegt), und `Spielstand.lade_stand_bauen` füllt das Feld noch nicht.
- AC-B5 (c) erledigt: `RegelWechsel.journal_anwenden(..., fenster_t_z)`; Fenster-t_z = offenes Fenster, sonst Zeitstempel des ersten Journal-Eingriffs. Grenze: Fensterende durch `fenster_max_s` wird nicht nachgezogen. Test: `test_verworfenes_kommando_nennt_das_t_z_des_fensters`.
- AC-B5 (e) erledigt: `EreignisLauf.QUELLE_JOURNAL = 1`; Journal-Kommandos unter geänderten Regeldaten laufen mit Quelle 1 nach allen Quelle-0-Kommandos der Sekunde. Abweichung von ADR-0001 ("Quelle 0 für Kommandos"), ADR-Nachtrag nötig. Test: `test_journal_kommando_laeuft_nach_kommando_mit_hoeherem_index`.
- Fremder Test angepasst: `spielstand_abschnitt_kern_test.gd` `_stand_aus` setzt jetzt `regeldaten_version`; vorher lag die Version unter der des Kerns und löste mit Phasen aus Regeldaten ein Neuschlüsseln aus.
- `TestNachweis.zuruecksetzungen` und `SzFabrik._regeldaten_in` (Phasen an `Regeldaten`) ergänzt.


### Nachtrag Koordinator, 2026-12-20 (nachweis/028)

AC-B5 (b) ist geändert: Auch bei geänderten Regeldaten gibt der Kern die geladenen Fensterdaten an den Nachweis (`zuruecksetzen(fensterdaten)`, wie ADR-0006 es nach dem Laden vorsieht), danach meldet er die offenen Aufträge als „nicht ermittelt“. Mit `null` gingen freigegebene Fenster und der Eintrag des verworfenen Auftrags verloren. Test: `test_geaenderte_regeldaten_geben_die_fensterdaten_an_den_nachweis`.
