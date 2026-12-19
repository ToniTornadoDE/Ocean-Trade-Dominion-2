# Story 026: Speichern, Laden und Fork

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 13; AC-45, AC-48)
**Requirement**: `TR-fracht-005`, `TR-fracht-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story belegt, dass ein gespeicherter und in einer frischen Instanz geladener Verlauf mit wartenden und fahrenden Ladungen und aktivem Faktor denselben Verlauf liefert wie ein Lauf ohne Speichern, und dass ein Fork der Prognose den Hauptverlauf nicht verändert, den Zustand `fracht` aber vollständig mitführt.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§8 Abschnitte, §9 Ladefolge); ADR-0001: Simulationskern (Entscheidung 3 und 4 Fork)
**ADR Decision Summary**: Der Spielstand legt jeden Abschnitt bytegleich und versioniert ab; der Fork ist eine tiefe Kopie aller Abschnitte mit eigenem Lesesicht-Register.
**ADR Version**: ADR-0002 2026-12-12 · ADR-0001 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless läuft der Fake-Speicher; IndexedDB im Browser ist nicht Gegenstand dieser Story (ADR-0002 Klausel „WebKit-Rollback-Test“).

**Control Manifest Rules (this layer)**:
- Required: `kopieren()` führt `fracht` vollständig mit; Wegplan wird im Fork neu abgeleitet oder geteilt
- Forbidden: gemeinsame veränderliche Referenzen zwischen Original und Fork
- Guardrail: `kopieren()` hält die Größenordnung des Spike-Forks (442 KB, 0,56 ms)

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-45** [auf Fracht-Ebene belegt: `test_ac45_*`, frische Instanz mit Abschnitt und Schlangenkopie; über den echten Kern erst mit AC-B2] GIVEN den Verlauf aus AC-42 bis T + 43 200 mit wartenden und fahrenden Ladungen und aktivem Faktor an Hamburg, WHEN gespeichert, in einer frischen Instanz geladen und bis T + 216 000 weitergerechnet wird, THEN sind Ladungsliste und P gleich einem Lauf ohne Speichern.
- [x] **AC-48** [auf Fracht-Ebene belegt: `test_ac48_*`, `kopieren()` mit Schlangenkopie; Fork-Test im echten Kern erst mit AC-B2] GIVEN den Verlauf aus AC-42 bei T + 43 200 und P0 im Hauptverlauf, WHEN ein Fork 24 Stunden vorausrechnet und verworfen wird, THEN ist P im Hauptverlauf weiter P0, keine Ladung des Hauptverlaufs hat sich geändert, und der Stand `fracht` im Fork am Ende gleicht dem des Hauptverlaufs 24 Stunden später, wenn dort keine Kommandos kamen.

---
- [x] **AC-B1** [UMGESETZT 2026-12-14: `FrachtZufallsQuelle`, `Fracht.zufall_quelle_setzen`; vier Tests `test_b1_*` in `fracht_fork_test.gd`, Mutationsprobe rot] (Review Sprint 14, aus fracht/012) `Fracht.kopieren` teilt `_zufall` (Callable auf ein RefCounted, das die Kopie nicht am Leben hält) mit dem Original. Belegt: ein Fork zieht aus einer eigenen, gleich geseedeten Quelle (Index-Folge gleich dem Hauptverlauf), liefert auch nach Freigabe der Quelle des Hauptverlaufs gleiche Ergebnisse oder meldet den Fehler, und `zufall.call` mit nicht-ganzzahligem Ergebnis (`int(null)` = 0) wird erkannt.
- [x] **AC-B2** [UMGESETZT 2026-12-14, Teil B: `Kern.ereignisplan_anmelden`, `zufall_ziehen`/`zufall_rein`, `EreignisLauf.folgeplan_setzen`, `KernLesesichten`; `test_acb2_*` in `fracht_kern_anbindung_test.gd`; Regionen setzt der Test aus FN-Welt12] (aus fracht/013 AC-B4, Koordinator 2026-12-14) `fracht_entsteht` im echten Kern: `zufall_setzen` an `Kern.zufall_zustand().ziehen(...)` und `zufall_rein_setzen` an `Zufall.zufall_wert` gebunden (je Fork neu), `regionen_setzen` aus den Weltdaten, `geplante_ereignisse()` beim Start und Laden eingereiht. Belegt über einen Kernstart mit `welt_gruenden`, in dem an einem Hafen eine Ladung entsteht, das Folgeereignis eingereiht ist und `nachfrage_wandel` an zwei Folgetagen wirkt.
- [x] **AC-B4** [UMGESETZT 2026-12-14: `Fracht.nach_laden`, Fehlerart `fracht_entsteht_doppelt`; vier Tests `test_b4_*` in `fracht_speichern_laden_test.gd`, Mutationsprobe rot] (aus simulationskern/055 AC-B1, Entscheidung TD 2026-12-14) Nach dem Laden stellt Fracht `_entsteht_s` aus den eingereihten `fracht_entsteht` der Lesesicht am `Ladekontext` wieder her (in `nach_laden`), und die Invariante „genau ein `fracht_entsteht` je Hafen“ hält. Test mit geladenem Stand: `naechstes_entsteht_s(h)` gleich dem Lauf ohne Speichern für jeden Hafen; je Hafen genau ein eingereihtes `fracht_entsteht`; eine verletzte Invariante (zwei Ereignisse an einem Hafen im Stand) wird gemeldet.
- [x] **AC-B3** [HEADLESS-TEIL UMGESETZT 2026-12-14, Teil C: `test_acb3_*` in `fracht_ereignisbudget_test.gd`, Evidenz `production/qa/evidence/fracht-ereignisbudget.md`; GERÄTE-TEIL → fracht/029 AC-B1; Abschluss 2026-12-19: Headless belegt, Gerät per Übertrag in fracht/029 AC-B1 (Safari am iPhone: `fracht_entsteht` 6865, Maximum 1000 µs, Mittel 339 µs; Safari löst nur 1 ms auf, die Grenze 2000 µs ist damit nicht belegbar; „Maximum unter `c_max_us`“ beruht auf der Annahme des Nutzers vom 2026-12-15, nicht gemessen; siehe `production/qa/evidence/fracht-ereignisbudget.md`)] (Kostenteil von fracht/013 AC-56) Im Messbau meldet ein 30-Tage-Lauf je Ereignisart Anzahl, Summe und Maximum der Kosten ohne Überschreitung von `c_max_us`; Ergebnis in `production/qa/evidence/fracht-ereignisbudget.md`.
Übertrag: **Grenzprüfung `c_max_us` am Referenzgerät** → fracht/029 AC-B1 (`c_max_us` gilt für das iPhone; die Wanduhr des Rechners im Debug-Bau schwankt um den Faktor 4 und ist keine Prüfung der Grenze).
- [x] **AC-B5** [UMGESETZT 2026-12-14: `Laden.platz_sichern`, `JournalWeg.anhaengen`, `SpeicherBruecke.senke_setzen`; `spielstand_speicher_bruecke_minus_eins_test.gd`] (Entscheidung TD 2026-12-14, Sprint 17 V3; Kern- und Ladeweg-Teil, Bahn K, Teil von S17-01b, kein Fracht-Umfang) Liefert der `SpeicherPort` für `platz_schreiben` oder `journal_anhaengen` eine Auftrags-ID unter 0, behandelt der Kern das sofort wie die Antwort `gescheitert` dieses Auftrags (`Laden.platz_sichern`: kein Eintrag unter `_offen`; `JournalWeg`: `_abschliessen(false)`), wie `GruendungAblauf._platz_anlegen` es für `welt_anlegen` schon tut. `SpeicherBruecke` meldet jeden -1-Pfad (auch `journal_kuerzen`, `klein_schreiben`, `welt_anlegen`) einmal je Aufruf an eine injizierbare Senke (`func(weg: StringName) -> void`, Standard `push_warning`) und erhält keinen FehlerPort. Tests: Brücke ohne Schreiber, `platz_sichern` hinterlässt keinen offenen Auftrag und `schreibt()` ist danach `false`; Brücke ohne Journal, der Journal-Eintrag endet als gescheitert und bleibt nicht offen; E bleibt in beiden Fällen gleich; Senken-Double zählt je Pfad einen Aufruf.

## Implementation Notes

- **Entscheidung TD 2026-12-14 (Sprint 16 V1, aus simulationskern/055 AC-B1): Die Fracht-Seite liegt hier als AC-B4.** Der Kern liefert in 055 eine reine Leseabfrage auf die eingereihten Ereignisse am `Ladekontext` (nur beim Laden, Warteschlange nach einer Umrechnung bei Regeldatenwechsel). Fracht liest daraus in `nach_laden` ihre `fracht_entsteht` und füllt `_entsteht_s`; sie speichert `_entsteht_s` nicht im Abschnitt `fracht`, weil die Warteschlange die einzige Quelle bleibt. Fork: nichts zu tun, `kopieren` dupliziert `_entsteht_s`. AC-B4 startet erst, wenn die Kern-Seite von 055 AC-B1 liegt.
- **Entscheidung TD 2026-12-14 (Sprint 17 V3): `SpeicherBruecke` bekommt keinen FehlerPort. Die -1-Pfade werden über den Kern als gescheiterter Auftrag sichtbar und über eine Diagnose-Senke protokolliert (AC-B5).**
  - Grund gegen den FehlerPort: Er erhöht E, und E steht in der Prüfsumme. Ob ein Speicher schreibt, hängt von Plattform und Gerät ab; mit E in der Prüfsumme wichen Golden-Run, Replay und Fork voneinander ab, obwohl die Simulation gleich lief. Die Brücke ist auch kein Verlauf.
  - Befund (Code 2026-12-14): Der Klassenkommentar „Der Kern erkennt das am Rückgabewert“ gilt nur für `welt_anlegen`. `JournalWeg` speichert -1 als erwartete ID und bleibt offen; `Laden.platz_sichern` legt `_offen[-1]` an. Beide warten auf eine Antwort, die nie kommt. Erst dadurch werden Speicherfehler unsichtbar.
  - Schnitt: Teil von S17-01b, weil Bahn K `src/kern/` und den Ladeweg im Spielstand hält; die Story 026 ist schon Träger der Kern-Seite (AC-B2). AC-B5 zählt für `/story-done` von 026 wie AC-B2.
  - Verworfen: (a) FehlerPort in der Brücke, aus dem Grund oben; (b) eigene Story, weil der Umfang klein ist und dieselben Dateien wie S17-01b berührt.
  - Folge: Nachtrag in ADR-0002 (Key Interfaces `SpeicherPort`: ID unter 0 heißt „nicht angenommen“ und gilt als gescheitert), vom Nutzer freigegeben am 2026-12-14.
  - Klarstellung zu AC-B2 („`geplante_ereignisse()` beim Start und Laden eingereiht“): Eingereiht wird nur bei Start und Gründung. Beim Laden kommt die Warteschlange schon aus dem Abschnitt `kern`; ein erneutes Einreihen verdoppelte `fracht_entsteht` und `nachfrage_wandel` und bräche die Invariante aus AC-B4. Heute ruft nichts in `src/` `geplante_ereignisse()` auf.
- Die Größe von `kopieren()` wird im Test gemessen und im Bericht festgehalten; ein Grenzwert ist erst nach der Messung zu setzen (Guardrail aus ADR-0005 ist eine Größenordnung, kein Grenzwert).

---

## Out of Scope

- Story 003: Abschnittsformat und Verhalten bei fehlendem Abschnitt
- Story 017: Neubau des Wegplans

---

## Files

- `src/systeme/fracht/fracht.gd` (AC-B4, `nach_laden`)
- `tests/integration/fracht/fracht_speichern_laden_test.gd`
- `src/systeme/fracht/fracht_zufalls_quelle.gd` (AC-B1)
- `tests/integration/fracht/fracht_fork_test.gd` (AC-B1; AC-48 liegt vorerst in `fracht_speichern_laden_test.gd`)
- `tests/support/fracht/zw_stub_quelle.gd` (AC-B1, ZW-Stub als `FrachtZufallsQuelle`)
- `tests/integration/fracht/fracht_ereignisbudget_test.gd` (AC-B3, `test_acb3_*`)
- `production/qa/evidence/fracht-ereignisbudget.md` (AC-B3)
- `src/kern/kern.gd`, `src/kern/gruendung_ablauf.gd`, `tests/integration/fracht/fracht_kern_anbindung_test.gd` (Teil B, Bahn K)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/fracht/fracht_speichern_laden_test.gd` OR playtest doc

**Status**: [x] Vorhanden (per ls geprüft 2026-12-19, in diesem Abschluss nicht ausgeführt): `tests/integration/fracht/fracht_speichern_laden_test.gd` (AC-45, AC-48, AC-B4), `tests/integration/fracht/fracht_fork_test.gd` (AC-B1), `tests/integration/fracht/fracht_kern_anbindung_test.gd` (AC-B2, AC-45 und AC-48 im echten Kern), `tests/integration/fracht/fracht_ereignisbudget_test.gd` (AC-B3, headless), `tests/integration/spielstand/spielstand_speicher_bruecke_minus_eins_test.gd` und `tests/integration/simulationskern/simulationskern_journal_frist_test.gd` (AC-B5); Gerätenachweis zu AC-B3 in `production/qa/evidence/fracht-ereignisbudget.md` (fracht/029 AC-B1)

---

## Dependencies

- Depends on: `production/epics/fracht/story-003-abschnitt-schreiben-lesen.md`, `production/epics/fracht/story-025-determinismus-und-nachholen.md`; `production/epics/simulationskern/story-026-fork-tiefe-kopie.md` (Fork)
- Kante zu fracht/017 entfernt (Entscheidung TD 2026-12-14, Sprint 17 V5): Die offenen ACs B1, B2, B3 und B5 brauchen den Wegplan nicht, und der Neubau des Wegplans steht hier unter Out of Scope (Story 017). Beide Stories berühren `Fracht.nach_laden` und `kopieren`; die Reihenfolge regelt Bahn F, nicht der Graph.
- Unlocks: None
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Fork liefert Kern-Story 026. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

---

## Completion Notes (Zwischenstand 2026-12-14, Status bleibt In Progress)

- Umgesetzt: AC-B4 (`Fracht.nach_laden` leert `_entsteht_s` und stellt es aus `Ladekontext.eingereihte_ereignisse` wieder her; bei zwei Ereignissen an einem Hafen meldet Fracht `fracht_entsteht_doppelt` mit dem Hafen als Schlüssel und behält das frühere; `geplante_ereignisse()` wird beim Laden nicht eingereiht). Dazu AC-45 und AC-48 auf Fracht-Ebene (ohne Kern).
- Offen: AC-B1 (Zufall im Fork), AC-B2 (Kernanbindung: `zufall_setzen`/`regionen_setzen`/Einreihen bei Gründung braucht Host oder Kern, nicht in `src/systeme/fracht/`), AC-B3 (Messbau). AC-45 und AC-48 über den echten Kern hängen an AC-B2.
- Eigene Entscheidung: Fehlerart `fracht_entsteht_doppelt` (kein Eintrag in einer Liste der Fehlerarten gefunden).

### Review Sprint 16
- `Fracht.abschnitt_schreiben` und `_gruppen_lesen` in je acht Hilfsmethoden je Gruppe zerlegt; Verhalten und Bytes unverändert (Fracht-Integrationstests grün).
- `Register` und `Verlauf` der Integrationstests liegen nun in `tests/support/fracht/fracht_register.gd` und `fracht_verlauf.gd` (`FrachtRegister`, `FrachtVerlauf`); Phasenkonstanten dort.

### Teil A (S17-01a, 2026-12-14): AC-B1, Status bleibt In Progress
- Neu: `FrachtZufallsQuelle` (Basisklasse mit `wert`, `wert_rein`, `kopieren`) und `Fracht.zufall_quelle_setzen(quelle)`. Fracht hält das Objekt stark; `kopieren()` ruft `quelle.kopieren()` und bindet die Callables der Kopie daran. Die Callable-Wege `zufall_setzen` und `zufall_rein_setzen` bleiben unverändert (der Fork teilt dann das Callable wie bisher).
- Neu: Alle Ziehungen laufen über `Fracht._ziehen_aus`; ein Ergebnis ohne Typ int meldet `fracht_zufall_keine_ganzzahl` (Schlüssel = Quelle der Ziehung) und liefert 0.
- Belegt durch `fracht_fork_test.gd`: (1) `test_b1_fork_zieht_aus_eigener_quelle_mit_gleicher_indexfolge`: Fork-Quelle ist ein anderes Objekt, nach 24 h Vorausrechnen ist das Ziehungsprotokoll gleich dem des Hauptverlaufs, ebenso der Abschnitt `fracht`. (2) `..._nach_freigabe_des_hauptverlaufs_gleiche_ergebnisse`: nach Freigabe von Verlauf und Quelle des Hauptverlaufs liefert der Fork denselben Abschnitt wie ein Lauf ohne Fork. (3) `test_b1_freigegebene_callable_quelle_meldet_fehler`: ein Callable auf eine freigegebene Quelle wird gemeldet (`fracht_ereignis_nicht_behandelt`). (4) `test_b1_zufall_ohne_ganzzahl_wird_erkannt`. Mutationsprobe (Fork teilt die Quelle) macht (1) rot.
- Hinweis für Teil B (Bahn K): Der Kern bindet statt `zufall_setzen(Callable)` besser eine Ableitung von `FrachtZufallsQuelle`, deren `kopieren()` den `ZufallZustand` mit `duplizieren()` und denselben `welt_seed` übernimmt; `wert_rein` bindet `Zufall.zufall_wert`. Mit reinen Callables auf `Kern.zufall_zustand()` bliebe der Fork-Zufall geteilt (AC-B1 nicht erfüllt).
- Offen: AC-B2, AC-B3.

### Teil B (S17-01b, 2026-12-14, Bahn K): AC-B2, AC-B5; AC-48 im echten Kern; Status bleibt In Progress
- Kern bindet die Zufallsquellen von Systemen mit `zufall_setzen` und `zufall_rein_setzen` beim Start (Wrapper `Kern.zufall_ziehen`, `Kern.zufall_rein`, lesen `_zufall` und `_welt_seed` je Aufruf); `KernFork.erzeugen` bindet sie je Fork neu an `fork.ziehen` und `fork.zufall_rein`. Statt der `FrachtZufallsQuelle` (Teil A) gilt die Callable-Bindung mit Neubindung im Fork: Der Kern darf keine Fracht-Klasse nennen.
- `Kern.ereignisplan_anmelden(&"fracht")` (vor dem Start): Gründung reiht `geplante_ereignisse()` über `GruendungAblauf.einreihen_setzen` nach dem Startzustand und vor dem ersten Platz ein (Phasen aus `Regeldaten.ereignisphasen()`, fehlt eine: Fehler `ereignisphase_fehlt`); `EreignisLauf` reiht nach jedem Ereignis des Systems das Folgeereignis gleicher Art und Quelle ein (Phase des gelaufenen). Beim Laden wird nichts eingereiht. Fork erbt den Folgeplan.
- Befund: Das Basisregister lieferte `laufzeit_s()` 0; Fracht plante bei der Gründung nahe Weltzeit 0. `KernLesesichten` (Spielzeit) ersetzt es in Kern und `GruendungAblauf`.
- AC-B5: `id < 0` gilt sofort als gescheitert (kein `_offen[-1]`, `JournalWeg` nicht offen); die Brücke meldet jeden -1-Pfad an die Senke (Standard `push_warning`).
- AC-45 im echten Kern belegt: `test_ac45_geladener_kern_rechnet_wie_lauf_ohne_speichern_weiter` (Stand bei 12 h mit Ladungen, Linie und Faktor an Hamburg, frischer Kern lädt, beide rechnen 48 h weiter, Abschnitt `fracht` gleich). Die vier alten Tests in `simulationskern_journal_frist_test.gd` (-1 wartet auf die Frist) sind auf AC-B5 umgestellt.
- Offen: AC-B3 (Bahn F), Regionen aus den Weltdaten im Kern (Host/Bahn H). AC-48 im Kern belegt: `test_ac48_fork_im_echten_kern_*`.

### Teil C (S17-01c, 2026-12-14, Bahn F): AC-B3
- Der Messlauf nutzt die vorhandene `EreignisKostenSonde` (Kern-Story 047) über `EreignisLauf.sonde_setzen`, keine neue Sonde. Drei Tests in `fracht_ereignisbudget_test.gd`: Zählung je Art gleich Ereignisstrom und Summe gleich 100 µs je Ereignis mit virtueller Uhr (`FakeScheibe`), keine Werte ohne Messbau, Messlauf mit Wanduhr (druckt, sichert nur die Zählung).
- Messung am Rechner (Debug, headless, parallele Last): `fracht_entsteht` 6633 Ereignisse, Mittel 1,0 bis 2,2 ms, Maximum 11,9 bis 42,6 ms; `nachfrage_wandel` 29 Ereignisse, Maximum 0,2 bis 0,8 ms. Nur `fracht_entsteht` erreicht die Messschwelle (10 ms) und bekommt einen Mittelwert.
- Befund für `technical-director`: Mittel über 1 ms je `fracht_entsteht` ist hoch (Grenze `c_max_us` 2000 µs gilt je Ereignis). Ob Debug-Bau und Last oder der Ereignisweg (Ziehung, Einreihen des Folgeereignisses sind mitgemessen) die Ursache sind, klärt erst der Gerätelauf. Kein Profil gezogen.
- Eigene Entscheidung: Die Zusicherung `maximum <= c_max_us` steht nicht im Test (Wanduhr, Testregel Determinismus); die Grenzprüfung geht als fracht/029 AC-B1 an das Referenzgerät.
- Alle ACs der Story erledigt oder übertragen: Status Complete.

### Unabhängiges Review Sprint 17, Teil A (2026-12-14): Status zurück auf In Progress
- Grund: AC-B3 verlangt "ohne Überschreitung von `c_max_us`". Die Grenzprüfung hängt am Referenzgerät (iPhone) und ist nur an fracht/029 AC-B1 übertragen; in allen drei Messläufen überschreitet `fracht_entsteht` im Debug-Bau `c_max_us` (Maximum 11,9 bis 42,6 ms). Der Gerätenachweis bleibt offen. Complete erst, wenn fracht/029 AC-B1 belegt ist oder der technical-director die Übertragung ausdrücklich als Abschluss gelten lässt. *(Vermerk 2026-12-19: Es gilt die Nutzerannahme vom 2026-12-15; fracht/029 AC-B1 ist abgehakt, die Grenze in Safari ist nicht gemessen, sondern vom Nutzer als erfolgreich angenommen. Damit ist die Bedingung für Complete erfüllt.)*
- ADVISORY: `FrachtZufallsQuelle` und `Fracht.zufall_quelle_setzen` bindet der Kern nicht (er bindet Callables und im Fork neu, `KernFork.erzeugen`); die Klasse ist in Produktion ungenutzt, AC-B1 beweist nur den Stub-Weg. Zusammen mit AC-48 im Kern belegt, aber Klasse entweder verwenden oder entfernen.
- ADVISORY: `SpeicherBruecke.journal_kuerzen` und `klein_schreiben` liefern immer -1 und lösen deshalb bei jedem Aufruf eine `push_warning` aus (Aufrufer: `besuch.gd`, `fenster.gd`, `journal_frist.gd`, `kern.gd` Z. 1122, `laden.gd` Z. 181). Entspricht dem ADR-0002-Nachtrag ("jeden Pfad"), ist aber Rauschen im Betrieb.
- ADVISORY: `EreignisLauf._folge_einreihen` und `Gruendung` zählen E über `Fehlerzaehler.erhoehen()` statt über `FehlerPort.melden`; erste Fehlerart und -schlüssel fehlen dann (`welt_bindung_setzen` reicht `_fehler_port.zaehler` durch).
- **Abschluss (Koordinator, 2026-12-19):** Status Complete. AC-B3 ist headless belegt; der Gerätenachweis liegt per Übertrag in fracht/029 AC-B1 (Safari-Auflösung 1 ms, Grenze nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen, siehe `production/qa/evidence/fracht-ereignisbudget.md`). Offener Hinweis an `technical-director`: `fracht_entsteht` kostet im Mittel über 1 ms je Ereignis (headless Debug 1,0 bis 2,2 ms; Chromium DURCHGEFALLEN mit Maximum 19 000 µs und Mittel 1109 µs); ein Profil steht aus. Die ADVISORY-Punkte aus dem Review Sprint 17 bleiben offen.
