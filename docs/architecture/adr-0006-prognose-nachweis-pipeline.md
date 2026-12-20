# ADR-0006: Prognose- und Nachweis-Pipeline (Forks und Kontrollverläufe)

## Status

Accepted (2026-12-11)

> **Freigabe:** Der Nutzer hat am 2026-12-11 alle acht ADRs der ersten Runde gemeinsam freigegeben (gemeinsam wegen der gegenseitigen Typabhängigkeiten, Architektur-Review 2026-12-11, Befund I7). Vorher wurden die blockierenden Befunde I1 bis I5 und R1 behoben (Commits 24e22d57 und 10790f2c).
>
> **Revisionsklausel „Messung an Prüfpunkt A“ (Entscheidung des Nutzers 2026-12-10):** Die Messungen der D5-Rechenzeit (Kontrollverläufe je 48 h) und der Prognose-Laufzeit (S2-b) an Prüfpunkt A (`production/estimates/pruefpunkt-a-messliste.md`) können diese ADR erneut öffnen. Verfehlt eine Messung ihr Budget, wird die ADR überarbeitet und erneut freigegeben oder durch eine neue ADR ersetzt.
>
> **Wer den Status ändern darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers. Kein anderer Agent und kein Skill allein.

## Date

2026-11-23

**Last Updated:** 2026-12-20, Nachtrag ADR-0015 (Aufrufweg um `kontrolle_gestartet` und `besuch_begonnen` ergänzt, `kommando_angenommen` mit Register; Zwischenstände, Aufträge und Versuchszähler persistiert wie in §3 vorgesehen; vom Nutzer freigegeben am 2026-12-20, Status bleibt Accepted); zuvor 2026-12-11, zweiter Nachtrag (Befunde R1, R6 und R7 aus dem Re-Review in `docs/architecture/architecture-review-2026-12-11.md`, Abschnitt „Nachtrag: Re-Review der Korrekturen“: `FensterGrenzePort` ist durch `NachweisPort` aus ADR-0001 Key Interfaces ersetzt; §3 nennt jetzt alle Aufrufe des Kerns an den Nachweis, die feste Reihenfolge beim ersten Eingriff, die bestätigte Zielzeit, das Lesen am Zwischenstand und am Halt des Kontrollverlaufs sowie den Weg der Aufträge und Fensterdaten; Key Interfaces verweisen für Port und `KontrollAuftrag` auf ADR-0001; §2 „Zähler für Anforderungsnummern“ statt „Laufnummern“, Zähler läuft über die Gründung weiter; Status bleibt Proposed); zuvor 2026-12-11, Nachtrag (blockierende Befunde I2, I3 und I5 aus `docs/architecture/architecture-review-2026-12-11.md`: Port `FensterGrenzePort` als Aufrufweg des Kerns zum Nachweis mit Abfrage der nächsten Grenze, auch für Form (b) (§3, Key Interfaces); Parametertyp `LesesichtRegister` für `messwerte_lesen` und `fensterende_erreicht` (§3, Key Interfaces); Vergabe der Anforderungsnummer für unterdrückte Anforderungen und den selbst gestarteten Lauf nach dem Bestätigen (§2, Key Interfaces); Status bleibt Proposed); zuvor 2026-12-11 (offene Punkte aus dem Architektur-Review `docs/architecture/architecture-review-2026-12-10.md`, Z.97 und Z.218–219: Steuerweg der Prognose über den neuen `PrognosePort` (TR-oberflaeche-005), Messen am Zwischenstand und Halt auf der Sekundengrenze (TR-nachweis-003), Sichern des Hauptwerts mitten im Nachholen (TR-nachweis-004); neuer Abschnitt Key Interfaces; `@abstract` in der Form von ADR-0005); zuvor 2026-12-06 (Ergänzungen aus dem Architektur-Review `docs/architecture/architecture-review-2026-12-06.md`: Wartet nach Rückfall (W-A), Verwerfen beim Schließen oder Überdecken der Oberfläche, Zählung der Zustände nach ADR-0001 (K4), Hinweis vor dem Bestätigen (N18), TR-Nummern); zuvor 2026-11-23

## Last Verified

2026-12-11 (gegen ADR-0001 Port-Tabelle und Entscheidungen 2 bis 4, ADR-0002 Abschnitt `klein` (`zielzeit`), ADR-0005 Abschnitt 7 und `@abstract`-Regel, ADR-0007 Key Interfaces; GDDs Prognose Regeln 1 bis 4, 10, 12, 15, Entscheidungs-Oberfläche Regel 15 und AC-19, Nachweis Regeln 3 bis 6 und Formel `wert_kumuliert`, Simulationskern Regeln 13 und 17, AC-70, Schiffe und Reisen Formel `wartezeit_kai_s`); zuvor 2026-11-23

## Decision Makers

Nutzer (S1-c Option A, 2026-11-23); Architektur-Entwurf in der Session `/create-architecture`. TD-ARCHITECTURE und LP-FEASIBILITY im Lean-Modus übersprungen.

## Summary

Prognose und Nachweis rechnen mit Kopien des Kernzustands. Sie konkurrieren im Single-Thread-Web um dasselbe Bildbudget wie der Hauptverlauf, und ihre Aufträge müssen Neuladen, Pausieren und Regeldaten-Wechsel überstehen oder sauber enden. Entschieden wird: Beide sind „Rechner“ hinter einer gemeinsamen Schnittstelle, die der Kern-Planer nach der Rangfolge aus ADR-0001 bedient. Prognose-Forks leben nur im Speicher. Kontrollaufträge des Nachweises liegen mit Zwischenstand in den Verwaltungsdaten und rechnen nacheinander, das älteste Fenster zuerst.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (Web-Export, Single-Thread) |
| **Domain** | Core |
| **Layer** | Feature |
| **Knowledge Risk** | HIGH (GDScript 4.5–4.7) |
| **References Consulted** | `docs/engine-reference/godot/breaking-changes.md`, `current-best-practices.md`; Spike 2 (`prototypes/simulationskern-spike2-2026-11-09/`) |
| **Post-Cutoff APIs Used** | `@abstract` (4.5) für `Rechner` |
| **Verification Required** | Rechenzeiten an Prüfpunkt A; bitgleiche Kontrollverläufe Chrome/Safari |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (Kern: Fork, Rangfolge, Nachweis-Vorlauf), ADR-0002 (Verwaltungsdaten im Spielstand) |
| **Enables** | ADR-0007 (Anzeige von Prognose und Nachweis) |
| **Blocks** | Epics Prognose und Nachweis |
| **Ordering Note** | ADR-0004 muss die Querprüfung `abschluesse_max` ≥ `eingriffe_nachweis_max` enthalten. |

## Context

### Problem Statement

- **Prognose:** Ein Lauf hat bis zu 4 Forks (Prognose Regel 3), dazu bis zu `abschluesse_max` 3 Abschlüsse mit je 2 Forks (Regel 12).
- **Nachweis:** Je Fenster laufen bis zu 6 Kontrollverläufe (Kern Regel 18), bei bis zu `zwischenstand_max` 2 offenen Fenstern.
- **Offene Schnittstelle:** Die Rechenreihenfolge ist offen (Prognose OQ 8, fällig in `/create-architecture`).
- **S1-c:** Fällige Kontrollverläufe sollen beim Öffnen fertig sein (Nachweis Z.250, AC-55; Entscheidung in ADR-0001).

### Constraints

- Ein Thread; die Zeitbudgets setzt ADR-0001.
- Der Nachweis zeigt nur echte Differenzen (Kern Regel 19); geschätzt wird nie.
- Die Prognose schreibt nie in Log, Journal oder Ereignisstrom (Prognose Regel 15).

### Requirements

- Prognose: erste Anzeige unter `prognose_erstanzeige_us` 100 000 µs ohne laufende Abschlüsse (AC-47). Abschlüsse rechnen vor dem sichtbaren Lauf (Prognose Regel 11).
- Nachweis: Die Ergebnisse eines Fensters erscheinen gemeinsam (Nachweis Regel 7). „Nicht ermittelt“ hat fünf Gründe (Nachweis Regel 12).
- Ein Kontrollverlauf überlebt das Verstecken mit seinem Fortschritt. Nach dem Schließen startet er neu ab dem Zwischenstand, höchstens `kontroll_versuche_max` Mal.

## Decision

### 1. Gemeinsame Schnittstelle „Rechner“

```gdscript
@abstract
class_name Rechner extends RefCounted
@abstract func schritt(budget_us: int) -> int     # rechnet bis zum Ereignisrand nach budget_us, liefert verbrauchte µs
@abstract func fertig() -> bool
@abstract func klasse() -> StringName              # &"prognose_abschluss", &"prognose_lauf", &"kontrolle"
func verwerfen() -> void: pass
```

Der Planer im Kern (ADR-0001, Entscheidung 3) hält die Rechner in drei Listen und verteilt je Bild:

1. Hauptverlauf.
2. Nachweis-Vorlauf: Kontrollrechner fälliger Fenster, nur im Zustand Nachholen, mit `vorlauf_anteil` und gedeckelt durch `nachweis_vorlauf_us`.
3. Prognose:
   - zuerst Abschlüsse, der älteste zuerst (Prognose Regel 11);
   - danach der sichtbare Lauf;
   - ab der Erstanzeige teilt sie das Budget mit den Kontrollverläufen (`kontroll_anteil_min`).
4. Kontrollverläufe: der Rest.

Damit ist Prognose OQ 8 beantwortet.

### 2. Prognose

- Ein Lauf legt n + 1 Forks an. Ein Lauf-Rechner rechnet sie reihum Messpunkt für Messpunkt, damit alle Kandidaten gleichzeitig die nächste Stufe erreichen. Ergebnisse gehen in die Ablage `prognose` (Verwaltungsdaten, Prognose Regel 13).
- Beim Bestätigen werden aus dem Lauf der Kandidaten- und der Basis-Fork zum Abschluss-Rechner. Die übrigen Forks fallen weg.
- **Verwerfen:** Wechselt der Kern nach Pausiert oder wegen Rückstand von Live nach Nachholen, verwirft er Lauf und Abschlüsse. Abschlüsse enden in der Ablage als „Abgelegt unvollständig“ (Prognose Regel 10 und 15, ADR-0001 W7).
- **Rückfall bei offener Oberfläche (W-A):** Fällt der Kern wegen Rückstand von Live nach Nachholen zurück, während die Oberfläche offen ist, bleiben die Kandidaten erhalten. Lauf und Abschlüsse werden wie oben verworfen, und jeder laufende Abschluss endet als „Abgelegt unvollständig“. Der Lauf geht nach „Wartet“. Beim nächsten Wechsel auf Live startet er mit den offenen Kandidaten vom dann aktuellen Stand neu (Prognose Z.42, Regel 10 Z.56, Laufzustände Z.84–85 und Z.95, AC-28).
- **Steuerung durch die Entscheidungs-Oberfläche:** Die Oberfläche liefert die Kandidaten und meldet Öffnen, Schließen, Wahl und „Katalog neu lesen“. Schließt die Oberfläche oder liegt eine andere Oberfläche oben, auch eine Ebene 2, wird der Lauf verworfen; nach „‹ Zurück“ startet er neu. Bei einem neuen Snapshot startet der Lauf nur dann neu, wenn sich die Kandidatenliste ändert (andere Kommandos, andere Ziele oder andere Reihenfolge); bleibt sie gleich, läuft er weiter. Die übrigen Neustarts nach Prognose Regel 10 bleiben bestehen: nach dem Bestätigen einer Maßnahme, solange noch Kandidaten offen sind, und beim erneuten Öffnen der Oberfläche. Dass die Spielzeit weiterläuft, startet keinen Lauf neu (Entscheidungs-Oberfläche Regel 15 Z.88, AC-19; Prognose Regel 10).
- Forks werden nie gespeichert. Nach dem Laden gibt es nur die Ablage.

**Steuerweg aus der Oberfläche: eigener Port `PrognosePort` im Kern (2026-12-11, TR-oberflaeche-005).** Der Kern stellt neben `KommandoPort` einen zweiten Eingang bereit, `PrognosePort` (Signaturen unter Key Interfaces). Nur die Entscheidungs-Oberfläche hält eine Referenz darauf, wie auf `KommandoPort`.
- **Warum kein Kommando:** Ein Kommando geht in Log und Journal, bekommt einen Log-Index und wird beim Laden und im Kontrollverlauf wieder abgespielt. Die Prognose darf nie in Log, Journal oder Ereignisstrom schreiben (Prognose Regel 15), und Steuerereignisse der Oberfläche gehören nicht in die Wiedergabe. `KommandoPort` bleibt der einzige Weg, der Simulationszustand ändert. `PrognosePort` ändert keinen Simulationszustand und keinen Abschnitt unter der Prüfsumme; er steuert nur den Laufzustand im Speicher (Ruht, Wartet, Rechnet, Reift, Fertig) und die Rechnerlisten des Planers.
- **Warum nicht außerhalb des Kerns:** Forks, Planer und Rangfolge liegen im Kern (Abschnitt 1, ADR-0001 Entscheidungen 3 und 4). Das Verwerfen bei Pausiert und Rückfall und der Abschluss beim Bestätigen hängen an Kernzuständen und an der Meldung `kommando_angenommen` mit Eingriffs-ID (ADR-0005 Abschnitt 7). Ein Fork im Host oder in der Darstellung müsste Kern-Interna lesen; das verbietet ADR-0007 („Die Darstellung darf nie Kern-Interna … nutzen“).
- **Zeitpunkt (Determinismus):** Der Port rechnet und forkt nie im Aufruf. Er legt jede Anforderung in eine Warteschlange und gibt sofort eine Anforderungsnummer zurück (Vergabe siehe „Anforderungsnummer“ unten). `Kern.bild()` verarbeitet die Warteschlange zu Beginn des nächsten Bildes in Aufrufreihenfolge, **vor** der Scheibe des Hauptverlaufs. Die Forks eines neuen Laufs entstehen also aus dem Live-Stand am Ende der Hauptverlaufs-Scheibe des vorigen Bildes, an einem Ereignisrand. Startsekunde ist die Spielzeit dieses Stands; `prognose_seed` folgt aus Spiel-Seed, Startsekunde und Log-Länge dieses Stands (Prognose Regel 4). Gleicher Stand ergibt dieselbe Prognose, gleich wann im Bild die Oberfläche den Port aufruft. Der Hauptverlauf ist von den Aufrufen unabhängig, weil Forks Kopien sind und nichts zurückschreiben. Ist der Kern an dieser Stelle nicht in Live, geht der Lauf nach Wartet (Prognose, Zustand Wartet, AC-30).
- **Kandidaten:** Die Oberfläche liefert die Liste ungefiltert in ihrer Anzeigereihenfolge, jeden Kandidaten vorher mit `kommando_pruefen` geprüft (Prognose Regel 1). Die Prognose verwirft Kommandos ohne Prognose (Investitionen, `linie_aufloesen`, Besitzer ≠ 1; AC-4) und rechnet die ersten `massnahmen_je_brennpunkt` (AC-2). Ist danach keiner übrig, startet kein Lauf (0 Forks).
- **Öffnen, Wahl, „‹ Zurück“ und „Katalog neu lesen“** laufen über `lauf_anfordern` mit dem Anlass als eigenem Wert (`&"oeffnen"`, `&"wahl"`, `&"zurueck"`, `&"katalog_neu"`). Der Anlass bleibt am Port unterscheidbar, damit ein Double „Katalog neu lesen“ getrennt zählen kann (Entscheidungs-Oberfläche AC-19). Ob sich die Kandidatenliste geändert hat, entscheidet allein die Oberfläche (Entscheidungs-Oberfläche Regel 15); der Port prüft das nicht nach, außer im Sonderfall „doppelter Neustart“ unten. Jede Anforderung ersetzt den laufenden oder wartenden Lauf (Prognose Regel 2: höchstens ein Lauf), außer im Sonderfall „doppelter Neustart“. Das Filtern und Vergleichen der Liste im Aufruf zählt nicht als Rechnen im Sinne der Zeitregel oben; geforkt und gerechnet wird weiter erst im nächsten `Kern.bild()`.
- **Schließen und Überdecken** laufen über `lauf_verwerfen` mit dem Anlass `&"schliessen"` oder `&"ueberdeckt"` (auch eine Ebene 2). Der Lauf geht nach Ruht; laufende Abschlüsse bleiben unberührt (Prognose Regel 12).
- **Bestätigen** braucht keinen Aufruf am Port. Die Oberfläche sendet das Kommando wie jedes andere über `KommandoPort`. Nimmt der Kern es an, gleicht die Prognose die Meldung `kommando_angenommen` gegen die Kandidaten des Laufs ab (Art, Ziel, neuer Wert, Besitzer 1). Trifft sie einen, wird daraus der Abschluss mit dieser Eingriffs-ID (Regel 12), und die Prognose startet den neuen Lauf mit den offenen Kandidaten selbst, im nächsten Bild nach derselben Zeitregel (Regel 10, AC-28). Ist kein Kandidat mehr offen, geht der Lauf nach Ruht.
- **Doppelter Neustart nach dem Bestätigen (Entscheidung des Nutzers 2026-12-11: Sonderfall in Entscheidungs-Oberfläche Regel 15):** Nach der Annahme ändert sich der Snapshot, und die Oberfläche kann für dieselbe Lage „Katalog neu lesen“ melden. Damit ein Bestätigen genau einen neuen Lauf ergibt, gilt: Eine Anforderung mit Anlass `&"katalog_neu"`, deren Kandidatenliste nach dem Filtern gleich der Liste des Laufs ist, der nach einem Bestätigen gestartet wurde oder auf seinen Start wartet, startet keinen weiteren Lauf. Für alle anderen Anlässe gilt das nicht. Das berührt Entscheidungs-Oberfläche Regel 15 („meldet 17 ‚Katalog neu lesen‘, und der Lauf startet neu“) nur in diesem Sonderfall; die Alternative ist, dass die Prognose nach dem Bestätigen nicht selbst neu startet und auf die Meldung der Oberfläche wartet (dann trägt die Oberfläche Prognose Regel 10 für diesen Fall).
- **Anforderungsnummer (2026-12-11, Architektur-Review 2026-12-11, I5).** Die Prognose führt einen einzigen Zähler für Anforderungsnummern (2026-12-11, Re-Review R6: nicht „Laufnummer“, die im Kern die Nummer im Bereich einer `quelle` ist, Simulationskern Regel 16); er gehört zum Laufzustand im Speicher, nicht zu Verwaltungsdaten oder Prüfsumme. Er läuft über die ganze Sitzung weiter, auch über `welt_gruenden` (ADR-0001 Entscheidung 7), weil eine über die Gründung offene Oberfläche sonst alle neuen Nummern als veraltet verwürfe; nur ein Neuladen der Seite beginnt bei 1. Jeder Lauf hat genau eine Nummer, und jede Nummer, die die Prognose vergibt, gehört zu genau einem Lauf oder zu einer Anforderung, die einen Lauf ersetzt. Jede neu vergebene Nummer ist größer als jede frühere; eine zurückgegebene Nummer kann aber gleich einer früheren sein (unterdrückte Anforderung). Es gilt:
  - **Anforderung, die einen Lauf startet oder ersetzt:** `lauf_anfordern` vergibt im Aufruf die nächste Nummer und gibt sie zurück. Startet die Anforderung keinen Lauf, weil nach dem Filtern kein Kandidat übrig ist (0 Forks), oder geht der Lauf nach Wartet, behält die Anforderung ihre Nummer; die Lesesicht meldet diese Nummer mit dem Zustand Ruht bzw. Wartet.
  - **Selbst gestarteter Lauf nach dem Bestätigen:** Trifft `kommando_angenommen` einen Kandidaten und sind noch Kandidaten offen, vergibt die Prognose in diesem Augenblick die nächste Nummer aus demselben Zähler und reiht den Neustart in dieselbe Warteschlange ein, die `Kern.bild()` zu Beginn des nächsten Bildes abarbeitet. Eine spätere Anforderung der Oberfläche hat deshalb immer eine größere Nummer und ersetzt den Neustart in Aufrufreihenfolge. Ist kein Kandidat mehr offen, vergibt die Prognose keine Nummer; die Lesesicht meldet Ruht mit der Nummer des abgeschlossenen Laufs.
  - **Unterdrückte Anforderung (Sonderfall „doppelter Neustart“ oben):** `lauf_anfordern` entscheidet im Aufruf, ob der Sonderfall greift: Anlass `&"katalog_neu"`, und der jüngste Lauf, laufend, wartend oder noch in der Warteschlange, ist der nach einem Bestätigen selbst gestartete, und dessen Kandidatenliste ist gleich der gefilterten Liste der Anforderung. Dann vergibt der Port **keine** neue Nummer, reiht nichts ein und gibt die Nummer dieses selbst gestarteten Laufs zurück. So entsteht nie eine Nummer, zu der kein Lauf gehört.
  - **Neustarts ohne Anforderung** (Wartet → Rechnet beim nächsten Wechsel auf Live, Rückfall bei offener Oberfläche) behalten die Nummer des Laufs. `lauf_verwerfen` vergibt keine Nummer.
  - **Vergleich in der Oberfläche:** (Gegenstück in ADR-0007 Implementation Guidelines, 2026-12-11, Re-Review R6.) Die Oberfläche merkt sich die zuletzt von `lauf_anfordern` erhaltene Nummer. Eine Lesesicht mit gleicher oder größerer Nummer ist aktuell und wird angezeigt (die größere stammt vom selbst gestarteten Lauf nach dem Bestätigen); eine kleinere ist veraltet und wird nicht angezeigt.
- **Rückmeldung an die Oberfläche** läuft nicht über den Port, sondern über die Lesesicht der Prognose im Snapshot (`LesesichtPort`, ADR-0005 Abschnitt 7, ADR-0007): je Kandidat Stufe, „lohnt ab“, Zustand des Laufs und die Anforderungsnummer, zu der der Lauf gehört (Vergabe siehe „Anforderungsnummer“).

### 3. Nachweis und Kontrollaufträge

**Zwischenstand.** Vor dem ersten Eingriff eines Besuchs serialisiert der Kern den Zustand als Zwischenstand. Er legt ihn mit der Marke `zwischenstand_hier` und dem festgeschriebenen `fenster_max_s` in die Verwaltungsdaten (Kern Regel 17, ADR-0002).
- Speicherbedarf: höchstens `zwischenstand_max` 2 × rund 442 KB, mit vollen Fachsystemen geschätzt bis 4-mal so viel.
- Fehlt der Zwischenstand beim Laden, entsteht er bei der Wiedergabe neu (Kern Regel 17).
- *Nachtrag 2026-12-20 (ADR-0015, Lücke 4):* Der Zwischenstand wird einmal als eigener Datensatz im Platzformat geschrieben (`zwischenstand/<t_z>`, ADR-0002 Nachtrag 2026-12-20); die Verwaltung mit Aufträgen und Versuchszählern steht im Abschnitt `fenster` (Version 3). Ein durch die Wiedergabe neu angelegter Zwischenstand hat Vorrang. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-20 („Ja, 4a und 3c“).

**Auftrag.** Je Fenster gibt es eine Auftragsliste mit diesen Plätzen (Typ `KontrollAuftrag` in ADR-0001 Key Interfaces; der Nachweis legt sie an und gibt sie als Rückgabe von `kommando_angenommen` an den Kern, der sie in den Verwaltungsdaten ablegt, über den Schlüssel (`t_z`, Eingriffs-ID) zusammenführt und Versuche und Status führt; 2026-12-11, Re-Review R1):
- je Maßnahme mit Platz ein Kontrollverlauf ohne diese Maßnahme;
- je Investition mit Platz einer ohne diese Investition;
- ab zwei Plätzen ein Verlauf ohne alle.

Je Auftrag werden gespeichert:
- die Eingriffs-ID;
- die Kommando-Art, das Ziel sowie der alte und neue Wert;
- der gezahlte Betrag aus dem Kommando, bei Käufen (W12; Nachweis Regel 6). Er kommt aus dem Kommando, nicht aus dem Hauptbuch und nicht aus Tags.
- der Versuchszähler;
- der Status.

**Fälligkeit.** Ein Auftrag ist fällig, sobald die Zielzeit seines Fensters feststeht. Das geschieht durch das Öffnen (bestätigt in `zuletzt_aktiv` und `zielzeit`; der Nachweis erfährt es über `NachweisPort.zielzeit_bestaetigt`, siehe „Aufrufweg“ unten), durch die `fenster_max_s`-Grenze oder durch einen neuen Eingriff. Fällige Aufträge rechnen im Nachweis-Vorlauf, der Rest neben Live.

**Messen am Zwischenstand und am Fensterende (2026-12-11, TR-nachweis-003).** Gemessen wird mit einer einzigen Funktion `messwerte_lesen` für Hauptverlauf und Kontrollverlauf (Key Interfaces). Sie liest die fünf Werte nur für Besitzer 1 über das `LesesichtRegister` des gemessenen Verlaufs (ADR-0005 Abschnitt 3; 2026-12-11, I3), also über den Leseweg, den ADR-0005 Abschnitt 7 für den Nachweis festlegt, aus dem aktuellen Stand des Verlaufs und ohne Snapshot: Wirtschaft `wert_kumuliert` für `erloes`, `teu` und `betrieb` (inklusive laufender Periode), Schiffe `wartezeit_kai_s(1, t)` und Fracht den Bestand `fracht_wartend_teu`. Eine zweite Lese-Abstraktion gibt es nicht. Die Spielsekunde wird ausdrücklich übergeben, nicht aus der Laufzeit des Verlaufs genommen: Beide Formeln sind in t geschlossen (Nachweis Formel `wert_kumuliert`, Schiffe und Reisen Formel `wartezeit_kai_s`). Das ist nötig, weil die Ereignisschleife Sekunden ohne Ereignis überspringt. Gesättigte Summanden setzen `gueltig` auf falsch (Formel `wert_gueltig`).
- **Am Zwischenstand `t_z`:** Die Werte werden einmal gelesen, aus demselben Stand, aus dem der Zwischenstand serialisiert wird (vor der Wirkung des ersten Eingriffs, Kern Regel 17), und mit dem Fenster in den Verwaltungsdaten abgelegt. Dafür ruft der Kern `zwischenstand_angelegt(t_z, eingriff_log_index, sichten)` mit dem Register des Hauptverlaufs, auch wenn kein Fenster offen ist (Schritt 3 der Reihenfolge unten; 2026-12-11, Re-Review R1); der Nachweis liest `messwerte_lesen(sichten, t_z)` und hält die Werte für das Fenster, das die folgende Annahme des Eingriffs öffnet. Haupt- und Kontrollverläufe starten aus diesem Stand, deshalb gilt der Wert an `t_z` für alle Verläufe des Fensters. Entsteht der Zwischenstand bei der Wiedergabe neu, entstehen die Werte mit ihm neu und gleich.
- **Halt auf der Sekundengrenze:** Jeder Kontrollrechner bekommt beim Start eine `HaltMarke` mit `t_ende` und rechnet nie über sie hinaus. Die Marke hat zwei Formen. (a) **Sekundenende** (Zielzeit des Öffnens oder Grenze `fenster_max_s`): Der Fork rechnet alle Ereignisse und Kommandos mit Zeit ≤ `t_ende` und hält vor dem ersten Ereignis mit Zeit > `t_ende`, auch wenn eine Scheibe noch Budget hätte. (b) **Vor einem neuen Eingriff:** Der Fork rechnet alle Ereignisse der Sekunde `t_ende` und deren KI-Kommandos sowie die übernommenen Spielerkommandos mit Log-Index kleiner als dem des neuen Eingriffs, und hält davor. Das entspricht dem Stand, aus dem der Hauptverlauf sichert, weil KI-Kommandos im Log vor jedem Spielerkommando derselben Sekunde liegen (Simulationskern Regel 13). Am Halt ruft der Planer `kontrolle_am_halt(t_z, ohne_eingriff, t_ende, fork.register)` mit dem `LesesichtRegister` des `KernFork`; der Nachweis liest dort `messwerte_lesen(fork.register, t_ende)` und legt den Wert im Fenster ab, und der Kontrollrechner ist fertig (2026-12-11, Re-Review R1 und R7). Die `HaltMarke` setzt der Kern, sobald `t_ende` des Fensters feststeht (ADR-0001 Entscheidung 3, „Kontrollverläufe“). Ein Ereignisrand mitten in der Sekunde `t_ende` ist nie ein Messpunkt. Der Lauf-Rechner der Prognose nutzt dieselbe Marke für seine Messpunkte (Prognose Regel 6).

**Sichern des Hauptwerts, auch mitten im Nachholen (2026-12-11, TR-nachweis-004).** Der Hauptverlauf prüft dieselbe Grenze in seiner Ereignisschleife, unabhängig vom Kernzustand und von der Scheibe:
- Bevor der Hauptverlauf ein Ereignis mit Zeit > `t_ende` eines offenen Fensters ausführt, oder bevor seine Laufzeit ohne Ereignis über `t_ende` hinaus vorrückt, ruft die Schleife `fensterende_erreicht(t_ende, -1, sichten)` über den `NachweisPort` (Form (a); siehe „Aufrufweg“ unten). Der Nachweis liest dann `messwerte_lesen(sichten, t_ende)` und legt den Hauptwert im Fenster ab. Das gilt im Nachholen genauso wie in Live, und es passiert innerhalb der laufenden Scheibe: Eine Scheibe endet nie zwischen dem letzten Ereignis von `t_ende` und dem Sichern (Simulationskern Regel 17, AC-70).
- Beim neuen Eingriff sichert der Kern vor dessen Wirkung aus demselben Stand, aus dem der neue Zwischenstand entsteht (Form (b) der Marke). Dafür ruft er `fensterende_erreicht(t, log_index, sichten)` mit der Sekunde t und dem Log-Index des neuen Eingriffs, und zwar nur vor einem Eingriff, vor dem er einen neuen Zwischenstand anlegt (erster Eingriff eines Besuchs); weitere Eingriffe desselben Besuchs gehören zum selben Fenster und lösen den Aufruf nicht aus. Der Aufruf kommt, nachdem alle Ereignisse der Sekunde t, deren KI-Kommandos und die Spielerkommandos mit kleinerem Log-Index gelaufen sind, und vor der Wirkung des neuen Eingriffs. Das gilt auch, wenn das Nachholen geloggte Eingriffe wiedergibt. Ist kein Fenster offen oder sein Hauptwert schon gesichert, kehrt der Aufruf ohne Wirkung zurück. Mit `log_index` als `vor_log_index` setzt der Kern die `HaltMarke` der Kontrollaufträge des geschlossenen Fensters (Form (b)).
- **Aufrufweg: Port `NachweisPort` im Kern (2026-12-11, Architektur-Review 2026-12-11, I2; erweitert nach dem Re-Review R1, ersetzt `FensterGrenzePort`).** Die Schleife und der Planer gehören dem Kern, der Nachweis liegt in der Feature-Schicht; der Kern kennt deshalb nur den Port, nie die Klasse des Nachweises. Die Port-Klasse samt Signaturen steht in ADR-0001 Key Interfaces, weil der Kern sie definiert (`src/kern/ports/nachweis_port.gd`); diese ADR verweist nur.
  - **Implementiert** wird der Port vom Nachweis. **Angemeldet** wird er vom Host bzw. vom Testgerüst, das den Nachweis erzeugt, mit `Kern.nachweis_anmelden(port)`, vor dem Start des Ladens; so ruft schon das erste Nachholen den Port (ADR-0003 §2). Höchstens ein Port ist angemeldet; ein zweiter ist ein Programmfehler und lässt den Start scheitern. Ohne angemeldeten Port (Tests ohne Nachweis) gibt es keine Grenze und keine Kontrollaufträge.
  - **Aufrufe:** `naechste_grenze_s`, `fensterende_erreicht` (Formen (a) und (b)), `zielzeit_bestaetigt`, `zwischenstand_angelegt`, `kommando_angenommen` (Rückgabe: Kontrollaufträge), `kontrolle_am_halt`, `kontrolle_nicht_ermittelt` (endgültig ohne Wert auf Kernseite: Verdrängung, Versuche erschöpft, Regeldaten geändert), `zuruecksetzen` und `fensterdaten_lesen`. Die Meldung `kommando_angenommen` an den Nachweis ist dieser Port-Aufruf und kein Hook des `Fachsystem`-Vertrags (ADR-0005 Abschnitt 7).
  - **Reihenfolge beim ersten Eingriff eines Besuchs** (verbindlich in ADR-0001 Entscheidung 3): (1) alle Ereignisse der Sekunde t, deren KI-Kommandos und die Spielerkommandos mit kleinerem Log-Index; (2) `fensterende_erreicht(t, log_index, sichten)`; (3) `zwischenstand_angelegt(t, log_index, sichten)`, und der Kern serialisiert den Zwischenstand, beide in freier Reihenfolge untereinander, weil beide nur lesen; (4) die Wirkung des Eingriffs; (5) `kommando_angenommen(…)`, und der Kern legt die zurückgegebenen Aufträge ab; (6) neue Abfrage von `naechste_grenze_s()`. Für weitere Eingriffe desselben Besuchs entfallen (2) und (3); für jedes andere angenommene Spielerkommando gelten nur (4) bis (6).
  - **Grenze:** `naechste_grenze_s()` liefert das kleinste feststehende `t_ende` eines offenen Fensters mit noch nicht gesichertem Hauptwert, oder −1, wenn es keines gibt. Der Kern speichert diese Zahl und vergleicht je Ereignis und je Vorrücken der Laufzeit nur mit ihr. Neu fragt er nach `zuruecksetzen` (nach dem Laden und nach der Gründung), nach `zielzeit_bestaetigt`, nach jedem `kommando_angenommen` und nach jedem Aufruf von `fensterende_erreicht`.
  - **Wann:** im Hauptverlauf in Nachholen und Live, innerhalb der laufenden Scheibe. `sichten` ist bei allen Aufrufen außer `kontrolle_am_halt` das `LesesichtRegister` des Hauptverlaufs (ADR-0005 Abschnitt 3); bei `kontrolle_am_halt` ist es das Register des `KernFork`. Forks und Kontrollverläufe rufen den Port nie; sie halten an ihrer `HaltMarke`, und am Halt ruft der Planer.
  - **Wirkung:** Kein Aufruf schreibt außerhalb der Fensterdaten des Nachweises, plant ein Ereignis oder ändert Simulationszustand oder einen Zähler unter der Prüfsumme. Die Fensterdaten holt der Kern beim Bauen eines Platzes mit `fensterdaten_lesen()` und legt sie in den Verwaltungsdaten ab; nach dem Laden gibt er sie mit `zuruecksetzen(fensterdaten)` zurück, nach der Gründung ruft er `zuruecksetzen(null)` (ADR-0001 Entscheidung 3 und 7).
- **Einmalig:** Ein schon gesicherter Hauptwert wird nie überschrieben. `t_ende` steht fest, sobald die Zielzeit des Öffnens bestätigt in `zuletzt_aktiv` und `zielzeit` liegt (ADR-0001 Entscheidung 3, ADR-0002 Abschnitt `klein`), oder aus der beim Anlegen festgeschriebenen Grenze `fenster_max_s`. Unmittelbar nach der Bestätigung ruft der Kern `zielzeit_bestaetigt(t_ziel)`; nach dem Laden ruft er sie mit `LadeErgebnis.zielzeit`, wenn der Wert ≥ 0 ist, nach `zuruecksetzen` und vor der ersten Abfrage der Grenze (2026-12-11, Re-Review R1). Der Aufruf wirkt nur auf ein offenes Fenster mit `t_z` < `t_ziel` ohne festes `t_ende`; ein alter Wert in `klein` trifft so kein später geöffnetes Fenster. Ein zweites Öffnen setzt für ein Fenster mit festem `t_ende` keine neue Zielzeit (Nachweis AC-55).
- **Neuladen mitten im Nachholen:** Ist der gesicherte Hauptwert noch nicht im Spielstand, rechnet das nächste Nachholen ab dem gültigen Platz bitgleich bis zur selben Grenze und sichert denselben Wert erneut (Determinismus, Kern Regel 17). Eine Messung, die nach dem Sichern geschrieben, aber vor dem nächsten Platz verloren geht, ist daher kein Datenverlust. Liegt das bestätigte `t_ende` im Spielstand, gilt es auch nach dem Neuladen. War die Zielzeit des Öffnens beim Abbruch noch nicht bestätigt geschrieben, ist sie nicht festgeschrieben; dann setzt das nächste Öffnen sie (Kern Regel 17, „festgeschriebene Zielzeit“). Die Grenze `fenster_max_s` hängt davon nicht ab.

**Reihenfolge.** Das älteste Fenster zuerst. Im Fenster laufen die Aufträge in Log-Reihenfolge, der Verlauf ohne alle zuletzt. Immer rechnet höchstens ein Kontrollrechner. Seine Arbeitskopie entsteht aus dem Zwischenstand und wird nach dem Ende verworfen. Die Ergebnisse eines Fensters werden erst freigegeben, wenn alle seine Aufträge fertig oder endgültig „nicht ermittelt“ sind (Nachweis Regel 7).

**Verdrängung (S2-a).** Es bleibt bei `zwischenstand_max` 2. Ein dritter Zwischenstand macht alle offenen Aufträge des ältesten Fensters zu „nicht ermittelt“ (Grund „Zwischenstand fehlt“); der Kern meldet jeden mit `kontrolle_nicht_ermittelt(t_z, ohne_eingriff, &"zwischenstand_fehlt")` an den Nachweis (2026-12-11, Re-Review R1). Die Lesesicht `verdraengt_bei_naechstem_eingriff` meldet der EO vor dem Bestätigen das betroffene Fenster. Die EO zeigt dann den Hinweis des Nachweises „Damit bleibt der Nachweis ab {Wochentag} {Uhrzeit} ohne Ergebnis.“ Das ist seit 2026-12-06 entschieden (Nachweis Z.508, N18; Entscheidungs-Oberfläche Regel 10, Entscheidung des Nutzers nach Mockup): Wird der Eingriff über den Primärknopf eines Sheets bestätigt, steht der Hinweis als unterste Lesezeile des Kopfs; wird er im Bestätigungsstreifen bestätigt, steht er als Zeile im Text des Streifens. Der Hinweis sperrt nichts und kostet keinen Tipp.

**Unterbrechungen.**
- Versteckter Tab: Der Rechner behält seinen Stand im Speicher.
- Neuladen oder Absturz: Neustart ab dem Zwischenstand, Versuch + 1; nach `kontroll_versuche_max` gilt „Versuche erschöpft“, und der Kern ruft `kontrolle_nicht_ermittelt(t_z, ohne_eingriff, &"versuche_erschoepft")`.
- Zurückstellen wegen Drosselung (ADR-0003) zählt keinen Versuch.

> **Nachtrag 2026-12-20 (ADR-0015):** „Aufrufweg“: Der Port hat zusätzlich `kontrolle_gestartet(t_z, ohne_eingriff, versuch)` (Beginn eines gezählten Versuchs, Quelle für „Wird gerechnet“) und `besuch_begonnen(spielzeit_s)` (festgestelltes Öffnen, Quelle für Gesehen → Im Logbuch); `kommando_angenommen` erhält das Register des Hauptverlaufs. Bereit → Gesehen meldet die Karte über den Host (ADR-0007, Nachtrag 2026-12-20). „Unterbrechungen“: Den Versuch zählt der Kern bestätigt in `klein`, bevor gerechnet wird; so übersteht der Versuchszähler auch einen Absturz mitten im Versuch. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-20 („Ja, 4a und 3c“).

**Regeldaten-Wechsel (W15).** Hat der Spielstand eine andere `regeldaten_version` als der Build, verwirft der Lader Zwischenstände und offene Aufträge. Ihre Ergebnisse lauten „nicht ermittelt“ mit dem Grund „Regeldaten geändert“ (Nachweis Regel 12, Kern Z.406); der Kern meldet jeden verworfenen Auftrag nach `zuruecksetzen` mit `kontrolle_nicht_ermittelt(t_z, ohne_eingriff, &"regeldaten_geaendert")`. Das ist gewollt: Ein Kontrollverlauf mit anderen Regeln wäre keine echte Differenz. Als Betriebsregel für Auslieferungen gilt: Ein Regeldaten-Versionssprung kostet jedem Spieler höchstens die offenen Nachweise von 2 Fenstern. Das steht in den Release-Notizen.

### 4. Speicher je Zeitpunkt

Die Zahl der gleichzeitig lebenden Zustände zählt nur ADR-0001, Entscheidung 4 (Speicher, W6); diese ADR führt keine eigene Zählung. Dort stehen Live, 2 Zwischenstände, 1 aktiver Kontrollverlauf, bis zu 10 Prognose-Kopien und 1 Arbeitspuffer, zusammen 15 Zustände zu je 442 KB, rund 6,6 MB bei Spike-Größe, mit Sicherheitsfaktor 4 rund 26 MB. Die 10 Prognose-Kopien teilen sich in dieser ADR auf höchstens 4 Lauf-Forks und 6 Abschluss-Forks auf.

### Architecture Diagram

```
Kern-Planer (je Bild)
 ├─ Hauptverlauf
 ├─ [nur Nachholen] Vorlauf ──▶ Kontrollrechner (fällig, ältestes Fenster)
 ├─ Prognose ──▶ Abschluss-Rechner (ältester zuerst) ──▶ Lauf-Rechner (n+1 Forks)
 │                        └─ ab Erstanzeige: ≥ kontroll_anteil_min an ──┐
 └─ Kontrolle ◀──────────────────────────────────────────────────────────┘
          Kontrollrechner: Zwischenstand (Verwaltungsdaten) → Arbeitskopie → Wert am Fensterende
          Ergebnisse je Fenster gemeinsam → Nachweis-Lesesicht → EO, Karte, Zeitraffer/Logbuch
```

### Key Interfaces

```gdscript
## src/kern/prognose/prognose_port.gd
## Steuerweg der Entscheidungs-Oberfläche in die Prognose (Abschnitt 2). Ändert keinen
## Simulationszustand; Anforderungen wirken zu Beginn des nächsten Kern.bild().
@abstract
class_name PrognosePort extends RefCounted
## quelle: &"brennpunkt", &"grundsaetze", &"linie", &"nach_schiffskauf" (Prognose Regel 2)
## anlass: &"oeffnen", &"wahl", &"zurueck", &"katalog_neu" (EO Regel 15)
## kandidaten: geprüft, in Anzeigereihenfolge, ungefiltert. Rückgabe: Anforderungsnummer (§2, „Anforderungsnummer“):
## eine neu vergebene, größer als jede frühere; bei einer unterdrückten Anforderung (Sonderfall
## „doppelter Neustart“) die Nummer des selbst gestarteten Laufs, ohne neue Nummer zu vergeben.
@abstract func lauf_anfordern(quelle: StringName, kandidaten: Array[Kommando], anlass: StringName) -> int
## anlass: &"schliessen", &"ueberdeckt". Laufende Abschlüsse bleiben unberührt.
@abstract func lauf_verwerfen(anlass: StringName) -> void

# Ergänzung am Kern (ADR-0001 Key Interfaces):  var prognose: PrognosePort

## src/kern/nachweis/halt_marke.gd
## Grenze eines Fork-Laufs (Abschnitt 3, Halt auf der Sekundengrenze).
class_name HaltMarke extends RefCounted
var t_s: int                  # t_ende bzw. Messpunkt
var vor_log_index: int = -1   # -1: Sekundenende (Form a); sonst Log-Index des neuen Eingriffs im HAUPTVERLAUF (Form b).
                              # Der Kontrollverlauf vergleicht ihn mit dem Original-Log-Index jedes übernommenen
                              # Spielerkommandos, nicht mit seiner eigenen Zählung (Kern Regel 17).
                              # Der Kern setzt ihn aus dem log_index, den er an fensterende_erreicht übergibt
                              # (Schritt 2 der Reihenfolge in Abschnitt 3; 2026-12-11, Re-Review R1).

# Ergänzung an KernFork (ADR-0001 Entscheidung 4):
# func halt_setzen(marke: HaltMarke) -> void
# func am_halt() -> bool                       # true, sobald alles bis zur Marke gelaufen ist und nichts danach

## src/kern/nachweis/messwerte.gd
## Die fünf Messwerte eines Verlaufs an einer Sekunde, nur Besitzer 1 (Nachweis Regel 3).
class_name Messwerte extends RefCounted
var t_s: int
var erloes: int               # wert_kumuliert(erloes, t)
var teu_abgeliefert: int      # wert_kumuliert(teu, t)
var betriebskosten: int       # wert_kumuliert(betrieb, t), inklusive laufender Periode
var wartezeit_kai_s: int      # wartezeit_kai_s(1, t)
var fracht_wartend_teu: int   # Bestand im gemessenen Stand
var gueltig: bool             # false, wenn ein Summand gesättigt ist (wert_gueltig)
func betriebsergebnis() -> int: return erloes - betriebskosten   # Hauptwert

# Im Nachweis-Modul; liest über die Lesesichten aus ADR-0005 Abschnitt 7 (Wirtschaft, Schiffe, Fracht)
# des übergebenen Verlaufs, Hauptverlauf oder Fork, aus dessen aktuellem Stand (kein Snapshot;
# LesesichtRegister aus ADR-0005 Key Interfaces, je Verlauf eines, ADR-0001 Entscheidung 4).
# t_s wird übergeben, nie aus der Laufzeit genommen.
# func messwerte_lesen(sichten: LesesichtRegister, t_s: int) -> Messwerte

# NachweisPort (src/kern/ports/nachweis_port.gd) und KontrollAuftrag (src/kern/kontroll_auftrag.gd):
# Klassen und Signaturen in ADR-0001 Key Interfaces, weil der Kern sie definiert (2026-12-11, Re-Review R1 und R7;
# ersetzt FensterGrenzePort aus I2). Aufrufe und Reihenfolge: Abschnitt 3, „Aufrufweg“.
# Ergänzung am Kern (ADR-0001 Key Interfaces): func nachweis_anmelden(port: NachweisPort) -> void
```

### Implementation Guidelines

- Nur die Entscheidungs-Oberfläche **darf** eine Referenz auf `PrognosePort` halten. Der Port **darf nie** im Aufruf forken oder rechnen; Anforderungen wirken zu Beginn des nächsten `Kern.bild()` vor der Scheibe des Hauptverlaufs.
- Messwerte **müssen** mit ausdrücklich übergebener Sekunde gelesen werden. Ein Kontrollrechner **darf nie** über seine `HaltMarke` hinaus rechnen, auch wenn Budget übrig ist. Ein gesicherter Hauptwert **darf nie** überschrieben werden.
- Rechner **müssen** an Ereignisrändern enden und dürfen das übergebene Budget höchstens um `c_max_us` überschreiten.
- Prognose-Forks **dürfen nie** gespeichert werden; Kontrollaufträge **müssen** in den Verwaltungsdaten stehen und dürfen nicht zur Prüfsumme gehören (Kern Regel 26).
- Kontrollverläufe **müssen** mit dem Welt-Seed ziehen, Prognose-Forks mit dem Ersatz-Seed (Kern Regel 25).
- Es **darf nie** mehr als ein Kontrollrechner gleichzeitig rechnen.
- Der Nachweis **darf nie** einen Wert schätzen; ohne fertigen Kontrollverlauf lautet das Ergebnis „nicht ermittelt“.

## Alternatives Considered

### Alternative 1: Getrennte Budgets statt gemeinsamer Rangfolge
- **Description**: Feste Prozentanteile je Rechnerart, auch ohne Arbeit reserviert.
- **Pros**: Einfach vorhersagbar.
- **Cons**: Verschenkt Budget, wenn eine Art nichts zu tun hat.
- **Estimated Effort**: gleich.
- **Rejection Reason**: Die Rangfolge mit Mindestanteil nutzt das Budget voll.

### Alternative 2: Kontrollverläufe nach jedem Besuch sofort und vollständig im Hintergrund
- **Description**: Rechnen nach dem Eingriff, solange der Tab offen ist.
- **Pros**: Frühere Ergebnisse.
- **Cons**: Das Fensterende steht erst beim nächsten Öffnen fest; vorher gibt es keine Zielzeit.
- **Estimated Effort**: —
- **Rejection Reason**: Nicht möglich, weil die Zielzeit fehlt (Kern Regel 17).

### Alternative 3: Prognose-Abschlüsse speichern und nach dem Laden fortsetzen
- **Description**: Fork-Zustände der Abschlüsse in den Spielstand.
- **Pros**: Weniger „Abgelegt unvollständig“.
- **Cons**: Bis 6 × 442 KB zusätzlicher Spielstand je Sicherung; widerspricht Prognose Regel 15.
- **Estimated Effort**: höher.
- **Rejection Reason**: Widerspricht einer Approved-GDD; der Nutzen ist klein.

## Consequences

### Positive
- Prognose OQ 8 ist beantwortet. Eine Schnittstelle für alle Rechner ist leicht zu testen (Fake-Budget).
- Der Nachweis verhungert beim Planen nicht.

### Negative
- Zwischenstände vergrößern jede Sicherung um bis zu 2 × 442 KB (Kodierdauer offen, ADR-0002).
- Ein Regeldaten-Versionssprung kostet offene Nachweise.

### Neutral
- Die Reihenfolge der Kontrollverläufe im Fenster ist fest; das hat keinen Einfluss auf Ergebnisse, nur auf deren Wartezeit.

## Risks

- **Prognose-Lauf mit Platzhalterwerten 15,5 s** und 3 Abschlüssen rund 20 s „wird gerechnet“. *Gegenmaßnahme:* Messung A; danach `kontroll_anteil_min`, `abschluesse_max` und die Messpunkte anpassen.
- **Zwischenstand-Kodieren zu lang für ein Bild.** *Gegenmaßnahme:* Kodieren in Scheiben (ADR-0002, offene Messung).
- **Zweiter Eingang in den Kern wird als Schreibweg missverstanden.** `PrognosePort` steht neben dem „einzigen Schreibweg“ `KommandoPort`. *Gegenmaßnahme:* Guideline „ändert keinen Simulationszustand“; ein Test prüft, dass Aufrufe von `PrognosePort` Prüfsumme, Log und Fehlerzähler des Hauptverlaufs nicht ändern; Folgeänderung der Port-Tabelle in ADR-0001.
- **Halt vor einem neuen Eingriff (Form b) ist feiner als eine Sekunde.** Kern Regel 17 sagt nur „dieselbe Spielzeit“; die Form b leitet sich aus der Log-Reihenfolge ab (Simulationskern Regel 13). *Gegenmaßnahme:* Integrationstest mit zwei Spielerkommandos in derselben Sekunde, von denen das zweite das Fenster schließt; Haupt- und Kontrollverlauf ohne Eingriff müssen am Halt bitgleich sein.
- **Doppelter Neustart nach dem Bestätigen.** Ohne die Regel aus Abschnitt 2 entstehen nach einem Bestätigen zwei Läufe, und die Erstanzeige verzögert sich. *Gegenmaßnahme:* Nutzerentscheidung vor dem Epic Prognose; Test „ein Bestätigen, genau ein neuer Lauf“.
- **Versuche erschöpft auf iPhone** durch häufig verworfene Tabs. *Gegenmaßnahme:* Nachweis-Vorlauf (ADR-0001); Messung der Abbruchrate in der Test-Messung.

## GDD Requirements Addressed

TR-IDs aus `docs/architecture/tr-baseline-vorlaeufig.md`, Teil B, sowie TR-kern aus ADR-0001; seit dem Architektur-Review vom 2026-12-06 fest (`docs/architecture/tr-registry.yaml`).

| Anforderung | Quelle | Wie erfüllt |
|---|---|---|
| Rechenreihenfolge Prognose/Kontrolle (OQ 8) | Prognose Regel 11, OQ 8; TR-prognose-007 | Rechner-Schnittstelle und Planer |
| Lauf mit n + 1 Forks, Abschlüsse, Ablage | Prognose Regeln 3, 12, 13; TR-prognose-001, TR-prognose-003, TR-prognose-006, TR-prognose-010 | Abschnitt 2 |
| Verwerfen bei Pausiert und Rückfall; Wartet nach Rückfall bei offener Oberfläche; Verwerfen beim Schließen oder Überdecken | Prognose Regeln 10, 15, AC-28; Entscheidungs-Oberfläche Regel 15, AC-19; TR-prognose-005, TR-oberflaeche-005 | Abschnitt 2; Steuerweg über `PrognosePort` (`lauf_anfordern` mit Anlass, `lauf_verwerfen`), Bestätigen über `KommandoPort` und `kommando_angenommen`, Zeitpunkt zu Beginn des nächsten Bildes (Key Interfaces; Sonderfall „doppelter Neustart nach dem Bestätigen“ entschieden 2026-12-11, EO Regel 15) |
| Forks nie gespeichert, nach dem Laden nur die Ablage | Prognose Z.72, AC-38; TR-prognose-011 | Abschnitt 2, Alternative 3 |
| Ergebnis beim Öffnen | Nachweis Z.250, AC-55; TR-nachweis-004 | Fälligkeit und Vorlauf; Abschnitt 3, „Sichern des Hauptwerts“: Aufruf `fensterende_erreicht` über `NachweisPort` in der Ereignisschleife des Hauptverlaufs, auch im Nachholen und innerhalb der Scheibe, einmalig, nach Neuladen bitgleich wiederholt; bestätigte Zielzeit über `zielzeit_bestaetigt`, live und nach dem Laden aus `LadeErgebnis.zielzeit` (2026-12-11, Re-Review R1) |
| Ältestes rechnet zuerst | Nachweis Z.252, Kern Z.422 | Reihenfolge, Verdrängung |
| Gemeinsame Freigabe je Fenster | Nachweis Regel 7; TR-nachweis-005 | Abschnitt 3 |
| Zustand je Eintrag, Neustart nach Tab-Schließen | TR-nachweis-006, TR-nachweis-008 | Abschnitt 3, Auftrag (Status) und Unterbrechungen |
| Kaufpreis je Eingriff | Nachweis Regel 6, AC-31, OQ 8 | Auftrag speichert Betrag aus dem Kommando |
| Gründe „nicht ermittelt“ | Nachweis Regel 12; TR-nachweis-009 | Verdrängung, Versuche, Regeldaten |
| Persistenz der Einträge in den Verwaltungsdaten | TR-nachweis-010 | Guidelines |
| Messwerte und Lesesicht des Nachweises | TR-nachweis-003, TR-nachweis-012 | Abschnitt 3, Diagramm; Abschnitt 3, „Messen am Zwischenstand und am Fensterende“: `messwerte_lesen` mit übergebener Sekunde über den Leseweg aus ADR-0005 Abschnitt 7, Werte an `t_z` beim Anlegen des Zwischenstands über `zwischenstand_angelegt`, `HaltMarke` (Sekundenende oder vor neuem Eingriff) im Kontrollrechner, Lesen am Halt über `kontrolle_am_halt` mit dem Register des Forks (2026-12-11; Aufrufwege nach dem Re-Review R1) |
| Prognose-Ablage beim Fertigstellen lesen | TR-nachweis-015 | Abschnitt 2 (Ablage); den Leseweg vom Nachweis zur Ablage regelt ADR-0005 Abschnitt 7, Zeile Nachweis (Architektur-Review 2026-12-07, V2) |
| Verdrängung und Hinweis vor dem Bestätigen | Nachweis Z.508, N18; Entscheidungs-Oberfläche Regel 10; TR-nachweis-016, TR-nachweis-017 | Abschnitt 3, Verdrängung |
| Kontingente und Rest | Kern Regel 18; TR-kern-007; TR-nachweis-002 | Auftragsliste |
| Ergebnis je Eingriff aus dem Kontrollverlauf | Kern; TR-kern-006 | Abschnitte 2 und 3 (Zuordnung laut Rückverfolgungsmatrix des Architektur-Reviews vom 2026-12-06) |
| Kontrollverläufe sehen dieselben Ereignisse, unabhängig von Spieler- und KI-Kommandos | Ereignisse; TR-ereignisse-004 | Welt-Seed-Ziehung (Guidelines); die Ausnahme der Verschiebung nach t + 1 regelt ADR-0001 Entscheidung 1 |
| Abschnitt und Lesesicht der Identität headless und deterministisch, auch in Zwischenstand, Prognose-Fork und Kontrollverlauf | Reederei-Identität; TR-identitaet-004 | Abschnitt 3 (Forks und Zwischenstände als Zustandskopie, ADR-0001 Entscheidung 4) |
| Fork mit Ersatz-Seed | Kern Regel 25; TR-kern-010; TR-prognose-002 | Guidelines |

## Performance Implications

- **CPU (Wanduhr):**
  - Ein Kontrollverlauf über 48 h kostete gemessen 1 683 ms mit künstlichen Ereignissen.
  - Sechs Verläufe sind hochgerechnet ≈ 2 525 ms (D5), wartet auf Messung A.
  - Ein Prognose-Lauf dauert 3,2 s (Spike-Werte) bzw. 15,5 s (Platzhalter), wartet auf Messung A.
- **Speicher:** Zählung in ADR-0001, Entscheidung 4: 15 Zustände, rund 6,6 MB bei Spike-Größe (Abschnitt 4).
- **Spielstand:** bis 2 Zwischenstände in den Verwaltungsdaten.

## Migration Plan

Kein bestehender Code.

## Validation Criteria

- AC-Vorschlag: Bei 2 offenen Fenstern und einem neuen Eingriff werden die Aufträge des ältesten Fensters „nicht ermittelt“ mit Grund „Zwischenstand fehlt“, und die Lesesicht meldete das vorher über `verdraengt_bei_naechstem_eingriff`.
- AC-Vorschlag: Neuladen während eines Kontrollverlaufs erhöht den Versuchszähler um 1; Zurückstellen wegen Drosselung erhöht ihn nicht.
- AC-Vorschlag: Ein Regeldaten-Versionssprung verwirft Zwischenstände; alle offenen Aufträge lauten „nicht ermittelt“ mit Grund „Regeldaten geändert“.
- AC-Vorschlag: Mit Fake-Budget erhält der Abschluss-Rechner vor dem Lauf-Rechner Budget, und Kontrollrechner erhalten nach der Erstanzeige mindestens `kontroll_anteil_min`.
- AC-Vorschlag: Bei gleichem Live-Stand ergibt `lauf_anfordern` früh im Bild und `lauf_anfordern` spät im selben Bild (zwei getrennte Testläufe) Forks mit derselben Startsekunde und demselben `prognose_seed`; Prüfsumme und Log des Hauptverlaufs bleiben gleich wie ohne Aufruf.
- AC-Vorschlag: Ein Fenster mit `t_ende` in einer Sekunde ohne Ereignis, Fake-Budget mit Scheibenende kurz vor `t_ende`: Der Hauptwert wird im Nachholen gesichert und ist gleich dem Wert eines Laufs ohne Scheibenende; der Kontrollverlauf hält an derselben Sekunde, auch mit Restbudget. Ein Neuladen vor der nächsten Sicherung ergibt denselben Hauptwert.
- Messung A bestätigt oder ersetzt die Rechenzeiten.

## Related Decisions

- ADR-0001 Simulationskern; ADR-0002 Spielstand; ADR-0003 Host (Drosselung); ADR-0004 Regeldaten (Querprüfungen); ADR-0007 Darstellung
- `design/gdd/prognose.md`, `design/gdd/nachweis.md`, `design/gdd/simulationskern.md`
- `production/estimates/pruefpunkt-a-messliste.md`
