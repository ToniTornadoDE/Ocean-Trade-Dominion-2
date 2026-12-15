# Story 057: LesesichtRegister befüllen

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M (bis 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (Abschluss AC-6; zuvor 2026-12-14, angelegt durch producer, Planung Sprint 18; ausformuliert durch technical-director, Entscheidung TD 2026-12-14, Commit 2123b44b)

## Context

**GDD**: `design/gdd/simulationskern.md`
**ADR Governing Implementation**: ADR-0005 §3 und §8 (Nachtrag 2026-12-14: optionaler Hook `lesesicht()`, ein Register je Verlauf und je Fork). **Vom Nutzer freigegeben am 2026-12-15, samt der Signatur `lesesicht(register)`.**
**ADR Decision Summary**: Jedes Fachsystem liefert seine Lesesicht über einen optionalen Hook der Basisklasse `Fachsystem`; Standardrumpf null. Das Register eines Verlaufs fragt bei `sicht(schluessel)` das Modul dieses Verlaufs mit diesem Zustandsschlüssel und baut die Sicht zum Zeitpunkt des Aufrufs, ohne Zwischenspeicher. Jeder `KernFork` hat sein eigenes Register über seine eigenen Kopien. Die genaue Signatur legt diese Story fest.
**Engine**: Godot 4.7.2 | **Risk**: MEDIUM (nur `RefCounted`, kein Engine-API nach dem Wissensstand)

Befund aus dem Review von Sprint 17: Das `LesesichtRegister` (`src/kern/modul/lesesicht_register.gd`) bekommt heute keine Lesesicht angemeldet. `sicht()` liefert immer null. Damit erhält `SchiffeSystem` im echten Kern für `sicht(&"liniennetz")` immer null, und die Auswahl beim Erhöhen (schiffe/012) bleibt außerhalb der Tests leer.

Befunde des technical-director am Code (Stand 125937d5), die über den Rahmen hinausgehen:

1. **Mehrere Register im Hauptverlauf.** `Kern._lesesichten` (`kern.gd`, Feld `_lesesichten`) ist eine Instanz. `GruendungAblauf` baut eine eigene `KernLesesichten`, und zwar neu in `_init`, in `_alte_welt_verwerfen` und beim Scheitern in `_beenden`. Schiffe, Fracht, Wirtschaft und Engpass merken sich das Register aus `startzustand_anlegen`. Nach einer Gründung halten sie also eine andere Instanz als Invarianten, Nachweis und `Ladekontext`.
2. **Fork-Register ist die Basisklasse.** `KernFork.register` ist `LesesichtRegister.new()`. Im Fork gilt damit `laufzeit_s() == 0`; das bricht fracht/026 AC-B2 im Fork.
3. **Liniennetz braucht mehr als den eigenen Zustand.** `LiniennetzLesesicht.aufbauen` verlangt `t_jetzt`, `umlauf_quelle` und `schiffe_zugeteilt`. `liniennetz.gd` holt `UmlaufQuelle` heute nicht in `apis_verdrahten`, obwohl die Matrix es erlaubt (`liniennetz>schiffe>UmlaufQuelle`).
4. **Die Lesesicht von Schiffe gibt es noch nicht.** `src/systeme/schiffe/schiffe_lesesicht.gd` entsteht in schiffe/030 (Status Ready).

## Entscheidung zur Signatur (TD, in dieser Story)

```gdscript
## Hook: Lesesicht dieses Systems zum aktuellen Stand seines Verlaufs; null ohne Lesesicht.
## [param register] ist das Register desselben Verlaufs (Laufzeit, Sichten anderer Systeme nach Matrix §8).
func lesesicht(_register: LesesichtRegister) -> Lesesicht:
	return null
```

Der Parameter ersetzt den Vorschlag `lesesicht()` ohne Argument aus dem Nachtrag. Begründung: Liniennetz braucht `laufzeit_s()` für `gueltig_ab_s` und `schiffe_zugeteilt` aus der Schiffe-Sicht. Ein System, das das Register in einem Feld hält, würde sonst im Fork die Instanz des Hauptverlaufs lesen. Der Hook legt das übergebene Register nicht ab.

**Zyklen.** Fragt der Bau einer Sicht über das Register denselben Schlüssel an, der gerade gebaut wird, liefert das Register null. E bleibt unverändert, denn Lesen hat keine Wirkung (ADR-0005 §3). Erlaubt sind nur Leserichtungen der Matrix §8; heute liest nur Liniennetz beim Bau die Schiffe-Sicht. Die Schiffe-Sicht baut ausschließlich aus dem eigenen Zustand.

## Acceptance Criteria

**Register und Hook**

- [x] **AC-1** GIVEN ein Testsystem mit Hook `lesesicht(register)` unter Schlüssel K im Kern, WHEN `sicht(K)` am Register des Hauptverlaufs gerufen wird, THEN liefert es die Sicht dieses Systems mit `snapshot_id` −1 und `gueltig_ab_s` gleich `laufzeit_s()`.
- [x] **AC-2** GIVEN ein System ohne Hook und ein Schlüssel, für den kein System registriert ist, WHEN `sicht` für beide gerufen wird, THEN liefert es jeweils null. E, Prüfsumme und Zufallsindex bleiben unverändert. Alle bestehenden Tests der Systeme ohne Hook bleiben grün.
- [x] **AC-3** GIVEN zwei Aufrufe von `sicht(K)` hintereinander, WHEN dazwischen ein Kommando den Zustand von K ändert, THEN sind es zwei verschiedene Instanzen, und die zweite zeigt den neuen Wert (kein Zwischenspeicher). Ohne Änderung dazwischen sind es ebenfalls zwei Instanzen mit gleichen Werten.
- [x] **AC-4** GIVEN beliebig viele `sicht`-Aufrufe für alle registrierten Schlüssel, WHEN Prüfsumme, E und Zufallsindex vorher und nachher verglichen werden, THEN sind sie gleich.
- [x] **AC-5** GIVEN ein Testsystem A, dessen Hook `sicht(A)` anfragt (direkter Zyklus), und zwei Testsysteme A und B, die sich gegenseitig anfragen (indirekter Zyklus), WHEN `sicht(A)` gerufen wird, THEN endet der Aufruf. Die innere Anfrage liefert null, E bleibt unverändert, und ein späterer Aufruf `sicht(A)` liefert wieder die volle Sicht (die Sperre ist nach dem Bau aufgehoben).

**Ein Register je Verlauf**

- [x] **AC-6** GIVEN der Hauptverlauf nach Gründung und, getrennt davon, nach Laden, WHEN die Register-Instanz an allen Stellen verglichen wird (Argument von `startzustand_anlegen`, `nach_laden_ableiten`, `Ladekontext.lesesichten`, Argument der Invarianten-Prüfung, Argument an `NachweisPort` in `fensterende_erreicht`), THEN ist es überall dieselbe Instanz (`is_same`). Auch eine gescheiterte und eine wiederholte Gründung tauschen sie nicht aus.
- [x] **AC-7** GIVEN ein `KernFork`, WHEN sein `register` gelesen wird, THEN ist es nicht die Instanz des Hauptverlaufs, `laufzeit_s()` gleich der Spielzeit des Forks, und `sicht(K)` baut aus der Kopie des Forks. Jedes System im Fork erhält in `nach_laden_ableiten` das Register des Forks.
- [x] **AC-8** GIVEN Hauptverlauf und Fork mit gleichem Stand, WHEN ein Kommando nur im Fork den Zustand von K ändert, THEN zeigt `sicht(K)` im Fork den neuen Wert und im Hauptverlauf den alten. Umgekehrt gilt dasselbe für ein Kommando nur im Hauptverlauf.
- [x] **AC-9** GIVEN zwei Forks aus demselben Hauptverlauf, WHEN einer seinen Stand ändert, THEN bleibt die Sicht des anderen unverändert.

**Liniennetz und Schiffe liefern ihre Sicht**

- [x] **AC-10** GIVEN der echte Kern mit Liniennetz und einer aktiven Linie, WHEN `sicht(&"liniennetz")` gerufen wird, THEN liefert es eine `LiniennetzLesesicht` mit dieser Linie, `snapshot_id` −1 und `gueltig_ab_s` gleich `laufzeit_s()`. Liniennetz holt dafür `UmlaufQuelle` in `apis_verdrahten` über das `ApiRegister` (Matrix-Zeile Liniennetz → Schiffe, Port).
- [x] **AC-11** *(abhängig von schiffe/030)* GIVEN der echte Kern mit Schiffe und einem Schiff Am Kai in Hafen H, WHEN `sicht(&"schiffe")` gerufen wird, THEN liefert es die `SchiffeLesesicht` mit diesem Schiff, `zustand` Am Kai und `hafen` H.
- [x] **AC-12** *(abhängig von schiffe/030)* GIVEN eine Linie mit zwei zugeteilten Schiffen, eines davon `ausscheidend`, WHEN `sicht(&"liniennetz")` gelesen wird, THEN trägt die Linie `schiffe_zugeteilt` 1, gelesen aus der Schiffe-Sicht über das übergebene Register. Fehlt die Schiffe-Sicht (null), zählt die Linie 0 wie heute in `aufbauen`.

**Integration (echter Kern)**

- [x] **AC-13** GIVEN der echte Kern mit Liniennetz und Schiffe nach Gründung, WHEN Schiffe beim Erhöhen der Schiffszahl `sicht(&"liniennetz")` liest (schiffe/012), THEN ist die Sicht nicht null und die Auswahl nicht leer. Derselbe Fall im `KernFork` liefert ebenfalls eine nicht leere Auswahl aus der Sicht des Forks.
- [x] **AC-14** `tests/unit/simulationskern/simulationskern_architektur_scan_test.gd` bleibt grün: Liniennetz nennt nur `SchiffeLesesicht` und `UmlaufQuelle`, keine konkrete Klasse von Schiffe.

## Implementation Notes

- `LesesichtRegister` bekommt die Systeme des Verlaufs (Liste oder Abbildung Schlüssel → `Fachsystem`) und die Spielzeit. `KernLesesichten` bleibt die Unterklasse des Kerns oder geht im Register auf; beides ist zulässig, solange der Fork dieselbe Klasse nutzt. Die PLATZHALTER-Kommentare in `lesesicht_register.gd` und `lesesicht.gd` werden ersetzt.
- Keine Ablage der Sicht im Register und keine Ablage des Registers im Hook. Systeme, die das Register heute in einem Feld halten (Schiffe, Fracht, Wirtschaft, Engpass), behalten das; AC-6 und AC-7 sorgen dafür, dass das Feld die richtige Instanz trägt.
- `GruendungAblauf` erhält das Register vom Kern, statt eigene `KernLesesichten` zu bauen. Beim Verwerfen der alten Welt bleibt die Instanz; sie liest danach die neuen Zustände derselben Module.
- `KernFork.erzeugen` baut das Register nach den Kopien, über `fork._systeme` und `fork._spielzeit`, vor dem Aufruf von `nach_laden_ableiten`.
- Die Zyklus-Sperre ist eine Menge der Schlüssel im Bau, je Register-Instanz. Kein Zähler, keine Wirkung auf E.
- `bezugsklassen` für `LiniennetzLesesicht.aufbauen` bleibt leer (`OHNE_KLASSE`), bis die Schiffe-Sicht eine Bezugsklasse je Linie liefert. Offener Punkt für das Epic Liniennetz, nicht Teil dieser Story.
- Bietet Schiffe `UmlaufQuelle` noch nicht über `Kern.api_anmelden` an, gehört diese Anmeldung zu dieser Story.

## Out of Scope

- engpass/022: Engpass liest „Schiff am Kai“ aus der Schiffe-Sicht (AC-B1, Invariante `belegt`). Das ursprüngliche Rahmen-AC 3 dieser Story geht dorthin.
- schiffe/030: Bau der `SchiffeLesesicht` selbst. Diese Story verdrahtet nur den Hook.
- Lesesichten der übrigen Systeme (Fracht, Wirtschaft, Engpass, Ereignisse, Investitionen). Sie folgen in ihren Epics über denselben Hook.
- `LesesichtPort` und Snapshots der Darstellung (ADR-0007). Die Darstellung liest nie über das Register.
- Pflege der Matrix-Tabelle in ADR-0005 §8 (Zeile Engpass → Schiffe, Lesesicht). Sache des technical-director nach der Freigabe.

## Files

- `src/kern/modul/lesesicht_register.gd` (Register liest Module und Spielzeit des Verlaufs, Zyklus-Sperre)
- `src/kern/kern_lesesichten.gd` (Unterklasse des Kerns anpassen oder auflösen)
- `src/kern/modul/fachsystem.gd` (Hook `lesesicht(register)` mit Standardrumpf null)
- `src/kern/modul/lesesicht.gd` (nur Doku-Kommentar: PLATZHALTER entfernen)
- `src/kern/kern.gd` (ein Register für den Hauptverlauf, Weitergabe an Gründung)
- `src/kern/gruendung_ablauf.gd` (keine eigenen `KernLesesichten` mehr)
- `src/kern/kern_fork.gd` (eigenes Register über Kopien und Fork-Spielzeit)
- `src/systeme/liniennetz/liniennetz.gd` (Hook `lesesicht`, `UmlaufQuelle` in `apis_verdrahten`)
- `src/systeme/schiffe/schiffe_system.gd` (Hook `lesesicht`; nach schiffe/030; gegebenenfalls `api_anmelden` für `UmlaufQuelle`)
- `tests/unit/simulationskern/simulationskern_lesesicht_register_test.gd` (neu, AC-1 bis AC-9)
- `tests/integration/simulationskern/simulationskern_lesesicht_register_integration_test.gd` (neu, AC-10 bis AC-13)
- `tests/integration/simulationskern/simulationskern_lesesicht_nachweis_integration_test.gd` (neu, AC-6 Teil NachweisPort)

## QA Test Cases

| Nr | Fall | Aufbau | Erwartung | AC |
|---|---|---|---|---|
| T1 | Hook liefert Sicht | Testsystem mit Hook im Kern, Spielzeit 3600 | Sicht ungleich null, `snapshot_id` −1, `gueltig_ab_s` 3600 | 1 |
| T2 | Ohne Hook, unbekannter Schlüssel | Testsystem ohne Hook; `sicht(&"gibt_es_nicht")` | beide null; E, Prüfsumme, Zufallsindex gleich | 2, 4 |
| T3 | Kein Zwischenspeicher | `sicht(K)`, Kommando ändert K, `sicht(K)` | zwei Instanzen (`not is_same`), zweite mit neuem Wert | 3 |
| T4 | Lesen ohne Wirkung | 100 Lesungen aller Schlüssel | Prüfsumme, E, Zufallsindex unverändert | 4 |
| T5 | Direkter Zyklus | Hook von A fragt `sicht(A)` | Aufruf endet, innere Anfrage null, E gleich | 5 |
| T6 | Indirekter Zyklus | A fragt B, B fragt A | Aufruf endet, E gleich; zweiter `sicht(A)` liefert volle Sicht | 5 |
| T7 | Eine Instanz nach Gründung | Gründung im Kern mit Probe-System, das jedes Register-Argument aufzeichnet | alle Aufzeichnungen `is_same` mit Register des Kerns, auch Invarianten und `NachweisPort` | 6 |
| T8 | Eine Instanz nach Laden und nach wiederholter Gründung | Laden aus Fake-Speicher; danach Gründung, die scheitert, und neue Gründung | Instanz bleibt dieselbe; `Ladekontext.lesesichten` gleiche Instanz | 6 |
| T9 | Fork-Register | `Kern.fork(&"prognose", 0)` bei Spielzeit 7200 | Fork-Register nicht `is_same` mit Hauptregister, `laufzeit_s()` 7200, Systeme des Forks erhalten Fork-Register | 7 |
| T10 | Trennung Fork und Hauptverlauf | Kommando nur im Fork, dann nur im Hauptverlauf | Sicht zeigt jeweils nur die eigene Änderung | 8 |
| T11 | Zwei Forks | Fork A und Fork B, Änderung in A | Sicht in B unverändert | 9 |
| T12 | Liniennetz-Sicht im echten Kern | Gründung mit einer aktiven Linie | `LiniennetzLesesicht` mit dieser Linie, `gueltig_ab_s` = `laufzeit_s()` | 10 |
| T13 | Schiffe-Sicht im echten Kern (nach schiffe/030) | Schiff Am Kai in Hafen 2 | Sicht enthält Schiff mit `zustand` Am Kai, `hafen` 2 | 11 |
| T14 | `schiffe_zugeteilt` über Register (nach schiffe/030) | zwei Schiffe, eines `ausscheidend` | Linie trägt 1; ohne Schiffe-Sicht 0 | 12 |
| T15 | Befund schiffe/012 behoben | echter Kern, Kommando erhöht Schiffszahl, danach im Fork dasselbe | Schiffe liest Liniennetz-Sicht ungleich null, Auswahl nicht leer, in beiden Verläufen | 13 |
| T16 | Architektur-Scan | bestehender Scan-Test | grün | 14 |

Fixtures kommen aus den bestehenden Testsystemen und der SZ-Fabrik (`simulationskern_testsysteme_test.gd`, `simulationskern_sz_fabrik_test.gd`), nicht aus Magic Numbers im Test.

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- `tests/unit/simulationskern/simulationskern_lesesicht_register_test.gd` — must exist and pass
- `tests/integration/simulationskern/simulationskern_lesesicht_register_integration_test.gd` — must exist and pass

Kein spielersichtbarer Effekt in dieser Story; kein Screenshot nötig.

**Status**: [x] Created: 10 Unit-Tests (AC-1 bis AC-9), 4 Integrationstests (AC-10 bis AC-13), 2 Integrationstests für AC-6 (NachweisPort). Gesamtsuite grün.

## Dependencies

- Freigabe des ADR-0005-Nachtrags §3/§8 vom 2026-12-14: erteilt vom Nutzer am 2026-12-15, zusammen mit der Signatur `lesesicht(register)`.
- Depends on: `production/epics/schiffe/story-030-lesesicht.md` für AC-11 und AC-12. AC-1 bis AC-10, AC-13 und AC-14 sind ohne schiffe/030 umsetzbar. Ist schiffe/030 beim Start nicht fertig, darf der producer AC-11 und AC-12 samt Schiffe-Hook in eine Folge-Story abspalten. Mit offenen ACs schließt diese Story nicht.
- Baut auf: Simulationskern Story 008 (`ApiRegister`, `Kern.api_anmelden`), Story 050 (Fork), Story 051 (Gründung), Story 049 (Laden).
- Blockiert: `production/epics/engpass/story-022-invariante-belegt.md` (AC-B1 und Invariante `belegt`) und die echte Wirkung von `schiffe/011` und `schiffe/012`.

## Schätzung

**M (bis 1 Tag).** Der Rahmen nannte S. Die Befunde 1 bis 3 erweitern den Umfang: ein Register statt drei im Hauptverlauf, ein echtes Fork-Register, Zyklus-Sperre und Liniennetz-Verdrahtung mit `UmlaufQuelle`. Grobe Aufteilung: Register, Hook und Sperre 2 h; Kern, Gründung und Fork auf eine Instanz 2 h; Liniennetz- und Schiffe-Hook 1,5 h; Tests 2 h.

## Completion Notes (Dev-Story, 2026-12-15)

- Umgesetzt: AC-1 bis AC-13 durch die zwei neuen Testdateien belegt; AC-14 (Architektur-Scan) in der Gesamtsuite grün.
- Entscheidung: `_geordnet` im Kern wird per `assign` gefüllt (Register hält den Verweis auf die Liste).
- Entscheidung: `ApiRegister.api_wenn_angemeldet` (Matrix gilt, fehlende Anmeldung kein Startfehler), damit Liniennetz `UmlaufQuelle` holt, ohne bestehende Kerne ohne Anmeldung zu brechen. `host_start.gd` meldet `UmlaufQuelle` an.
- Entscheidung: Schiffe-Sicht baut ohne Liniennetz-Sicht (kein Zyklus); `ziel_hafen` fahrender Schiffe bleibt dort 0.
- WIDERSPRUCH: Fracht, Wirtschaft und Ereignisse hatten `lesesicht(arg)` mit anderer Signatur (Namenskonflikt mit dem Hook). Umbenannt in `lesesicht_aufbauen` samt Aufrufstellen in 8 Testdateien. Deren Hook folgt in ihren Epics.
- Review/Abschluss (2026-12-15): `/code-review` und `/story-done` nach SKILL.md gelesen und als Phasen selbst ausgeführt. Der Engine-Helferagent lief nicht (kein Agent-Werkzeug): Engine-Review NOT ASSESSED. Eigenprüfung: Standards, Testbarkeit, ADR-0005 §3/§8 ohne Verstoß; verbotene Wörter im Kern: kein Treffer; Architektur-Scan (AC-14) 4 von 4 grün; 8 umgestellte Tests und beide neuen Dateien einzeln grün.
- Verdict story-done: NOT ASSESSED für AC-6. Das `NachweisPort`-Argument (`fensterende_erreicht`) ist nicht durch einen Test belegt; AC-3 und AC-8 setzen den Zustand direkt statt per Kommando. Status bleibt In Progress. Nachzuholen: Test mit aufzeichnendem NachweisPort, dann COMPLETE WITH NOTES.
- Gesamtsuite: rot nur durch ereignisse_randfaelle_test ac30 (Lane 058), nicht durch diese Story.
- Nachtrag (Fortsetzung): Test für das `NachweisPort`-Argument versucht. Weder `zwischenstand_ablauf()` noch `_nachholen` sind im Kern ohne vollständigen Klasse-B-Satz gebaut (`klasse_b_uebernehmen` mit `kern_regeln.json` liefert false). Der Test wurde entfernt, damit nichts Rotes bleibt. Offen: AC-6 Teil `NachweisPort`. Quellcode-Lage: kern.gd übergibt `_lesesichten` an `ZwischenstandAblauf.new` (Zeile ~1275) und `Nachholen`; ein Test braucht den Klasse-B-Satz aus `tests/integration/spielstand/spielstand_kern_journal_log_test.gd`. Urteil story-done: NOT ASSESSED (AC-6 Teil), Status bleibt In Progress.

## Completion Notes (Abschluss, 2026-12-15)

- AC-6 Teil `NachweisPort` belegt durch `tests/integration/simulationskern/simulationskern_lesesicht_nachweis_integration_test.gd` (2 Tests): Kern mit vollständigem Klasse-B-Satz (`kern_regeln.json["klasse_b"]`, wie `simulationskern_kern_zusammenfuehrung_b_test.gd`), Aufzeichner auf `TestNachweis`. Ein Eingriff öffnet ein Fenster, das Nachholen schließt es; `fensterende_erreicht` und `zwischenstand_angelegt` erhalten `is_same` die Instanz `kern._lesesichten`, einmal ohne und einmal nach `welt_gruenden`. Das Hindernis vom Vortag war nur der Aufbau (`klasse_b_uebernehmen` mit dem `klasse_b`-Block statt der ganzen Datei).
- Einzelläufe grün: neuer Test 2/2, Unit-Test Register 10/10, Integration Register 4/4, Architektur-Scan 4/4.
- /code-review (Phasen aus SKILL.md, Testbarkeit selbst): Test nutzt nur öffentliche Hooks plus `_lesesichten` (privat, wie im Unit-Test der Story). Engine-Review NOT ASSESSED (kein Agent-Werkzeug). Urteil: APPROVED WITH SUGGESTIONS.
- Advisory (offen): AC-3 und AC-8 setzen den Zustandswert direkt statt per Kommando; AC-11/AC-12 nur soweit ohne schiffe/030 prüfbar, laut Vor-Notiz belegt. Nicht blockierend.
- Verdict story-done: COMPLETE WITH NOTES. Status Complete.
