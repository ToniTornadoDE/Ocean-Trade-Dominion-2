# Story 054: Kern-Zusammenführung Rest: Budget, Halte, Live-Arbeit und Log-Schalter

> **Epic**: Simulationskern
> **Status**: In Progress
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 14, 17, 22, 24, 26; Formulas `scheiben_budget`)
**Requirement**: `TR-kern-009`, `TR-kern-010`, `TR-kern-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ausgelagert aus simulationskern/story-050 an der Schnittlinie von Sprint 14 (`production/sprints/sprint-014.md`): Die Teile A bis C von 050 haben Planer, Fork, Strom und Sonde verdrahtet; die hier gesammelten Reste kamen in den Teilen A und B sowie aus spielstand/047 hinzu. Die ACs behalten ihre Nummern aus 050, damit Verweise gültig bleiben.

**ADR Governing Implementation**: ADR-0001 Entscheidungen 1, 3, 4 und 7; ADR-0002 §6
**ADR Decision Summary**: Der Kern rechnet über den `RechenPlaner` mit Budget je Anteil, setzt Halte der Kontrollaufträge selbst, meldet „woanders“ aus jeder Schreibantwort und schreibt das Log ab `log_beginn` (Regel 14).
**ADR Version**: 2026-12-14 (ADR-0001, ADR-0002)

**Engine**: Godot 4.7.2 | **Risk**: HIGH

**Control Manifest Rules (this layer)**:
- Required: Ganzzahlen; Fehler nur über FehlerPort; im Kern kein Node, Time, OS, Engine, JavaScriptBridge
- Forbidden: Forks berühren Journal, Speicher oder Ereignisstrom

## Acceptance Criteria

- [ ] **AC-B8** (Koordinator 2026-12-14, aus spielstand/047) Der Schalter `Kern.log_voll` (Standard false; true schreibt das ganze Log statt ab `log_beginn` nach Regel 14) ist für Golden-Run und CI-Bau verdrahtet oder bewusst aus `KernEinstellungen` gesteuert; ein Test belegt, dass der Golden-Run-Bau ihn so setzt, wie sk/043 es erwartet.
- [x] **AC-B9** (Koordinator 2026-12-14, aus Teil A) Das Schreibergebnis `woanders_geoeffnet` von `welt_anlegen` erreicht `Generation` (heute hört `Generation` nur auf `geschrieben`, `GruendungAblauf` nur auf `welt_angelegt`): GIVEN eine Gründung, deren `welt_anlegen` mit „woanders“ endet, THEN geht der Kern nach Pausiert mit `GRUND_WOANDERS`, und `Generation` meldet genau einmal.
- [x] **AC-B10** (Koordinator 2026-12-14, aus Teil B) `Nachholen.scheibe_rechnen` nimmt ein Budget je Aufruf an, damit der Hauptrechner des `RechenPlaner` seinen Anteil nicht über den Vorlauf hinaus überzieht; Test: bei `vorlauf_anteil` 50 rechnet der Hauptrechner je Scheibe höchstens die Hälfte des Budgets (Änderung in `src/kern/nachholen.gd`).
- [x] **AC-B11** (aus Teil B) Der Kern setzt `KontrollAuftrag.halt` selbst und schließt Fenster auch im Nachholen (`rechnen_bis` bzw. Fenstergrenze), sodass AC-70 am echten Kern ohne von Hand gesetzte Halte belegt ist.
- [x] **AC-B12** (aus Teil B) `HauptRechner.hat_arbeit` gilt auch in Live, sobald der Kern einen Live-Ereignislauf hat; dazu ein Test für die Reihenfolge Nachholen vor Kontrolle.
- [x] **AC-B13** (aus 050 Teil C) Laden und Gründung geben den Welt-Seed an den Kern (`welt_seed_setzen` entfällt als vorläufiger Setter oder wird aus dem Ladeweg gerufen); bei der Gründung startet der Zufall neu, und der Zufallszustand steht im Spielstand, sodass ein geladener Stand denselben Zufall zieht wie der ununterbrochene Lauf.
- [x] **AC-B14** (aus 050 AC-B5 (d)) `RegelWechsel.journal_anwenden` prüft die Gültigkeit eines Journal-Kommandos zum Zeitpunkt seines Laufs statt beim Laden (Vorprüfung im `EreignisLauf` vor `kommando_anwenden`); offen ist, wie ein dann verworfenes Kommando aus dem schon vergebenen Log-Index verschwindet (Log-Eintrag entfällt laut Story 041).
- [ ] **AC-B15** (aus 050 AC-B5 (b)) Der Kern meldet Aufträge, die nur in den Fensterdaten des Nachweises stehen, als `kontrolle_nicht_ermittelt`; dazu braucht `NachweisPort` ein festes Format der Fensterdaten, und `Spielstand.lade_stand_bauen` muss `LadeStand.fensterdaten` füllen (spielstand-Lane).
- [x] **AC-B16** (Review Sprint 14, aus 050 Teil D) Journal-Kommandos mit `QUELLE_JOURNAL` sind aus dem Log allein nicht wiederholbar: Das Log führt die Quelle nicht, ein Replay (Golden-Run mit `log_voll`, Kontrollverlauf und Fork aus dem Hauptlog) reiht sie mit Quelle 0 ein und kann die Reihenfolge innerhalb der Sekunde gegenüber dem Originallauf ändern, wenn ein KI-Kommando mit höherem Log-Index derselben Sekunde existiert. GIVEN ein Platz mit geänderten Regeldaten, dessen Journal-Kommando und KI-Kommando in derselben Sekunde liegen, WHEN der Hauptlauf und danach ein Replay aus dem gespeicherten Log rechnen, THEN sind die Prüfsummen gleich. Lösung offen (Marker im Kommando und im Abschnitt `log`, oder Regeländerungs-Marke im Platz); Entscheidung mit dem ADR-Nachtrag zu Entscheidung 2 und Quelle 1.
- [ ] **AC-B17** (Review Sprint 14, aus spielstand/047 AC-B1, B2) Test, dass die Prüfsummen-Sicht (`abschnitte_schreiben()` ohne Argument) bei unterschiedlichem `log_beginn` und `log_ende` dieselbe Prüfsumme ergibt wie die Sicht mit Grenzen im Platz nur im `kern`-Teil abweicht (Spielstand AC-26, Regel 14). Heute prüft kein Test die Prüfsumme gegen die Grenzen; die Trennung hängt am Standardwert eines Parameters. Dazu klären, ob das Anheben von `KernAbschnitt.VERSION` auf 2 gepinnte Golden-Prüfsummen ändert (das Versionswort geht in die Prüfsumme).
- [x] **AC-B18** (Review Sprint 14, aus 050 Teil C) `_strom_bemessen` wirkt nur bei angemeldetem Abnehmer. Meldet sich der Abnehmer nach dem Start des Nachholens an (Laden startet es selbst), setzt `Ereignisstrom.abonnieren` die Kapazität auf `puffer_max` statt auf die Bemessung. Auch `GruendungAblauf._beenden` startet das Nachholen ohne Bemessung. GIVEN ein Abnehmer, der nach `_nachholen_beginnen` abonniert, THEN gilt die Kapazität nach `ereignis_puffer`.
- [x] **AC-B19** (Review Sprint 14, aus 050 Teil B/C) `klasse_b_uebernehmen` ist nicht atomar und prüft Paare nicht: Schlägt `_strom_und_sonde_uebernehmen` fehl, sind Fristen, Planungswerte und `_kontroll_planer` schon übernommen, obwohl `false` zurückkommt. Ein halbes Paar (`puffer_max` ohne `ereignisse_pro_tag`, nur eines von `messschwelle_us`/`c_max_us`) schaltet still ab oder bemisst mit 0 statt Startfehler. Ändert sich `klasse_b_uebernehmen` nach `_maschine_bauen`, bleiben `_rechen_planer` und `_vorlauf` auf den alten Werten (kein erneutes `_planer_verdrahten`). Außerdem fehlt `kontroll_anteil_min` still als 0, die GDD nennt 25 %; Standard oder Startfehler festlegen.
- [x] **AC-B20** (Review Sprint 14, aus 050 Teil D) `Kern._auf_laden_bereit` schlüsselt die Warteschlange bei geänderten Regeldaten nur um, wenn `Regeldaten.ereignisphasen()` nicht leer ist; fehlt die Tabelle (oder `_regeln` null), bleiben die alten Schlüssel ohne Fehlermeldung. Bei geänderter Version und leerer Phasentabelle ein Startfehler über den FehlerPort; Test dazu.
- [ ] **AC-B21** (Review Sprint 14, aus spielstand/047) `Kern._log_beginn_bestimmen` dupliziert die Formel aus `Journal.log_beginn` (`src/spielstand/journal.gd`) und klemmt zusätzlich auf den geladenen `log_beginn`. Nach einem Laden kennt die neue `KontrollVerwaltung` die Starts der Aufträge aus dem Platz nicht (AC-B15), `log_beginn` springt dann auf `log_ende`, und ein offener Auftrag verliert sein Log. Formel an einer Stelle halten und den Fall „Laden, dann sichern“ mit offenem Auftrag testen.
- [ ] **AC-B22** (Rest von AC-B13, Koordinator 2026-12-14) Der erste Platz einer neuen Welt trägt den Abschnitt `kern` mit Seed und Zufall (`GruendungAblauf.kern_hilfen_setzen`, Haken `kern_werte`, heute ungebunden, weil die `BrueckenPort` in `spielstand_kern_neue_welt_test.gd` für `kern` keine Version kennt). Dazu je ein Test: Gründen, dann Laden zieht denselben Zufall wie der ununterbrochene Lauf; `Kern._auf_laden_bereit` übernimmt Seed und Zufall aus dem `LadeStand`; `Spielstand._kern_uebernehmen` füllt beide Felder.
- [ ] **AC-B23** (Rest aus Teil B, Koordinator 2026-12-14) Ein Kontrollauftrag, den der Nachweis erst nach dem Fensterende ablegt, erhält einen Halt; die `Nachholen`-Sicherung am Ereignisrand (`_sicherung_pruefen`) beim Aufholen in Live ist getestet; der Kern liest `live_rueckstand_max_s` aus Klasse B statt über `rueckstand_max_setzen`.
- [ ] **AC-B24** (Rest aus Teil C, Koordinator 2026-12-14) Ein Fork erbt die Journal-Prüfung (`journal_pruefung_setzen`); AC-B16 ist zusätzlich am echten Kern über die Prüfsumme belegt; liefert `RegelWechsel.schlange_neu` null, meldet der Kern einen Startfehler über den FehlerPort statt still auf die alte Schlange zurückzufallen.

## Files

- `src/kern/regel_wechsel.gd`, `src/kern/ereignis_lauf.gd`, `src/kern/kommando.gd`, `src/kern/kommando_log.gd`, `src/kern/journal_wiedergabe.gd` (Teil C)
- `src/kern/kern.gd`, `src/kern/nachholen.gd`, `src/kern/kontroll_verwaltung.gd`, `src/kern/zwischenstand_ablauf.gd`, `src/kern/generation.gd`, `src/kern/gruendung_ablauf.gd`
- Tests unter `tests/integration/simulationskern/`

## Test Evidence

**Status**: Teil A: `tests/integration/simulationskern/simulationskern_kern_zusammenfuehrung_a_test.gd` (6 Tests); Teil B: `tests/integration/simulationskern/simulationskern_kern_zusammenfuehrung_b_test.gd` (5 Tests); Teil C: `tests/integration/simulationskern/simulationskern_kern_zusammenfuehrung_c_test.gd` (12 Tests)

## Completion Notes

### Teil A (S15-01a, 2026-12-14): AC-B9, AC-B13, AC-B18

- B9: `Generation` hört auch `welt_angelegt`; `Kern._auf_gruendung_abgeschlossen` sperrt auch bei „woanders“.
- B18: `Ereignisstrom` merkt die Bemessung (auch ohne Abnehmer), `abonnieren` bemisst sofort; `GruendungAblauf._beenden` ruft vor dem Nachholen `_strom_bemessen` über `kern_hilfen_setzen`.
- B13: Kern setzt Seed und frischen Zufall bei Gründung und aus dem `LadeStand` beim Laden. Entscheidung nach Empfehlung: Seed und Zufall stehen im Abschnitt `kern`, `VERSION` 3, nur in der Platz-Sicht (wie die Log-Grenzen, Prüfsummen-Sicht unverändert; das Versionswort geht trotzdem in die Prüfsumme; keine gepinnten Prüfsummen in Tests gefunden). `ZufallZustand.als_liste/aus_liste`, `KernAbschnitt.lesen` erkennt v1/v2/v3.
- OFFEN: Der Gründungsplatz trägt noch keinen Abschnitt `kern` (der fremde Test `spielstand_kern_neue_welt_test.gd` kennt dafür keine Version; Brücke/host/009). `GruendungAblauf` hat den Haken `kern_werte`, der Kern bindet ihn noch nicht. Ladeweg (`_auf_laden_bereit` übernimmt Seed/Zufall) ohne eigenen Kern-Test; nur `KernAbschnitt`-Rundlauf belegt. Berührt AC-B17 (VERSION 3).

### Teil B (S15-01b, 2026-12-14): AC-B10, AC-B11, AC-B12

- B10: `Nachholen.scheibe_rechnen(budget_us: int = -1)`; unter 0 gilt das Budget des Ports. `Kern._haupt_rechnen` reicht das Budget des Planers durch. `RechenPlaner` unverändert (er übergab schon den Rest nach dem Vorlauf).
- B11: `KontrollVerwaltung.halte_setzen`; `ZwischenstandAblauf.fenster_beenden/fenster_grenze_s` (neu, `rechnen_bis` nutzt sie) setzen die Halte bei Fensterende (Form a) und neuem Besuch (Form b). `Nachholen.fenster_anbinden` rechnet bis zur Fenstergrenze, ruft das Beenden und rechnet weiter; der Kern bindet es in `_maschine_bauen`. Entscheidung: `zwischenstand_ablauf.gd` mit angefasst (nicht in der Bahnliste), weil dort die Fensterenden entstehen.
- B12: `_haupt_hat_arbeit` gilt auch in Live (Spielzeit hinter Zielzeit); die Scheibe holt den Rückstand vor der Kontrolle nach. Das Sichern am Nachholende gilt nur im Zustand Nachholen.
- OFFEN: Ein Auftrag, den der Nachweis nach dem Fensterende ablegt, bekommt keinen Halt (nur Aufträge des Fensters zum Zeitpunkt des Endes). Einträge der laufenden Sekunde laufen in Live erst, wenn die Uhr weiterrückt. Ladeweg setzt keine Halte (AC-B15).

### Teil C (S15-01c, 2026-12-14): AC-B14, AC-B16, AC-B19, AC-B20

- B14: `EreignisLauf.journal_pruefung_setzen`; der Lauf prüft jedes Kommando mit Quelle 1 unmittelbar vor der Wirkung. `RegelWechsel.journal_anwenden` prüft beim Einspielen nur noch Besitzer und Art; die Annahme durch das System (`kommando_pruefen`) folgt zur Laufzeit. Entscheidung zur offenen Frage: Ein verworfenes Kommando bleibt mit seinem Index im Log, markiert mit `Kommando.verworfen` (Log-Schlüssel `verworfen`), wirkt nie und zählt nicht als Fehler. Grund: Die Warteschlange trägt den Index als Nummer, Entfernen verschöbe die Folgeindizes. Das weicht von „Log-Eintrag entfällt“ (Story 041) ab; Koordinator bitte bestätigen (ADR-Nachtrag zu Entscheidung 2).
- B16: `Kommando.quelle` (Standard 0); `journal_anwenden` setzt 1 vor dem Log-Eintrag, `kommando_einreihen` nimmt `ereignis.quelle` aus dem Kommando, `KommandoLog.ab` schreibt `quelle` nur bei Wert ungleich 0, `kommando_lesen` liest sie. Ein Replay aus dem Log hält so die Reihenfolge. Geänderter fremder Test: `tests/unit/simulationskern/simulationskern_ports_hinaus_test.gd` (Kommando hat jetzt 8 Felder statt 6, „ohne Quelle“ entfällt).
- B19: `klasse_b_uebernehmen` liest zuerst alles (`_strom_und_sonde_lesen`), setzt dann (`_strom_und_sonde_anwenden`); halbe Paare sind Startfehler; `kontroll_anteil_min` fehlt gilt als 25 (`KONTROLL_ANTEIL_MIN_STANDARD`, Standard statt Startfehler); ein späterer Aufruf verdrahtet den Planer neu. Fristen, Besuch und Fenster wirken weiter nur auf Teile, die danach entstehen.
- B20: Geänderte Version und leere Phasentabelle: Startfehler, `lade_grund` `phasen_fehlen`, der Kern bleibt unverändert.
- OFFEN: Ein Fork erbt die Journal-Prüfung nicht (ein noch nicht gelaufenes Journal-Kommando wirkt dort ohne Prüfung; das Verwerfen aus dem Log wird übernommen). `schlange_neu` = null fällt weiter still auf die alte Schlange zurück. Kern-Test für den Verwurf am Ende-zu-Ende-Weg nur über die bestehenden `simulationskern_regeldaten_aenderung_test.gd`.

