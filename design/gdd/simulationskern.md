# Simulationskern

> **Status**: Approved (Blocker des Re-Reviews vom 2026-11-09 behoben, vom Nutzer am 2026-11-13 freigegeben; Empfehlungen offen im Review-Log)
> **Author**: Nutzer + Agenten
> **Last Updated**: 2026-12-24 (States and Transitions und AC-86: Vorlauf der Gründung vor Live; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-23 (`kodier_anteil`: Das Kodieren zählt nicht mehr auf `platz_frist_ms`, Entscheidung des Nutzers, TD-001); zuvor 2026-12-13 (Klarstellung der Formel `pruefsumme` nach dem Code und ADR-0005 §1: Abschnitte in Systemordnung statt „Systemschlüssel sortiert“, Länge als Anzahl der Werte, Typmarken, Zerlegung eines `int`, Kodierung von Zeichenketten; Golden- und Referenzwerte unverändert; Status bleibt Approved, Klarstellung vom Nutzer freigegeben am 2026-12-13); zuvor 2026-12-11 (Nachzug ADR-Ergänzungen vor Accepted, Entscheidungen des Nutzers 2026-12-11: Regel 24 Ereignisstrom mit den KI-Kommandos `linie_kaufen` und `region_erschliessen` (ADR-0007 §3); Gründung im Zustand Laden unter States and Transitions (ADR-0001 Entscheidung 7); Welt-Seed vom Host in Regel 26); zuvor 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-23 (Cross-Review D5: eigene Nachweis-Grenze für Investitionen); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: A4, A10); zuvor 2026-11-22 (veraltete Vorläufig-Vermerke bereinigt, Gate-Check Technical Setup Lauf 2); zuvor 2026-11-22 (Status-Zellen „Designed“ auf Approved; zuvor 2026-11-21 (Nachzüge Prognose, Spielstand und Zeitraffer, Rückkehr, Logbuch; Cross-GDD-Review K2, K3, W13))
> **Last Verified**: 2026-11-08
> **Implements Pillar**: Säule 1 (Läuft von selbst), Säule 3 (Jeder Eingriff zeigt sich), Säule 4 (Kurzer Besuch, volle Wirkung)

## Summary

Der Simulationskern ist die Uhr und das Regelwerk der Spielwelt: Er rechnet das Netz in festen Ereignissen weiter, auch über Stunden und Tage ohne Spieler, und liefert bei gleichen Eingaben auf jedem Gerät dasselbe Ergebnis. Der Spieler sieht ihn nie direkt; er merkt nur, dass die Welt weiterlief und dass jeder Eingriff eine nachrechenbare Wirkung hat. Prognose, Nachweis, KI-Reederei und Spielstand bauen auf ihm auf.

> **Quick reference** — Layer: `Foundation` · Priority: `MVP` · Key deps: `None`

## Overview

Der Simulationskern ist die Daten- und Zeitschicht von Ocean Trade Dominion. Er hält den gesamten Spielzustand, führt die Zeit über eine injizierte Uhr als ganzzahlige Spielzeit und arbeitet Ereignisse in fester Reihenfolge ab, ohne Engine, Rendering oder UI zu kennen. Jede Zustandsänderung kommt als Kommando in ein zeitgestempeltes Log, von Spielern und von der KI-Reederei über dieselbe Schnittstelle. Gleiche Eingaben führen auf jedem Gerät zum gleichen Ergebnis. Den anderen Systemen stellt der Kern Snapshot, Ereignisstrom, Zustandskopie (Fork), Eingriffs-IDs mit Besitzer-Zuordnung und ein Schema für den Spielstand bereit; das Nachholen läuft in Zeitscheiben. Die Regeln zu Fracht, Schiffen und Geld liegen in den Systemen, die auf ihm aufbauen.

Spieler bedienen den Kern nie direkt. Sie spüren ihn daran, dass das Netz weiterfährt, während das Handy in der Tasche liegt: Beim Öffnen holt der Kern die Abwesenheit nach, und der Zeitraffer spielt sie aus seinem Ereignisstrom ab. Ohne ihn gäbe es weder das Weiterlaufen (Säule 1) noch eine Prognose und einen Nachweis, denen man trauen kann (Säule 3).

## Player Fantasy

Der Simulationskern hat keine eigene Fantasie, Spieler erleben ihn nur indirekt. Er trägt die Kernfantasie „Du bist der Reeder, dessen Netz läuft“ an der Stelle, an der sie am leichtesten bricht: in der Zeit, in der niemand hinsieht.

**Ankermoment.** Morgens in der Bahn öffnest du die App nach neun Stunden. Der Logstreifen zählt die Abwesenheit ab, deine Schiffe fahren, was sie in der Nacht gefahren sind, und das Netz steht dort, wo deine Regeln es hingebracht haben. Nichts wurde für dich angehalten, und nichts kam anders, weil du weg warst.

**Das Gefühl ist Verlässlichkeit.** Was der Zeitraffer zeigt, ist wirklich passiert. Neun Stunden Abwesenheit ergeben dasselbe Netz wie neun Stunden Zuschauen. Darauf ruhen zwei Säulen: „Vor dem Bestätigen die Prognose, danach der Nachweis“ (Säule 3) ist nur glaubwürdig, wenn der Verlauf reproduzierbar ist; „Abwesenheit kostet nie Substanz“ (Säule 4) nur, wenn das Nachholen dieselben Regeln anwendet wie das Zuschauen.

**Erfolg heißt, dass niemand an den Kern denkt.** Die Fantasie bricht, wenn das Öffnen spürbar hängt, wenn der Stand nach dem Zeitraffer nicht zu dem passt, was der Zeitraffer gezeigt hat, oder wenn dasselbe Netz auf zwei Geräten verschieden weiterläuft.

## Detailed Design

### Core Rules

**Zeit**

1. Spielzeit zählt ganzzahlige Sekunden ab UTC-Epoche. Eine Spielsekunde ist eine reale Sekunde; der Zeitraffer ändert nur die Anzeige.
2. Der Kern liest die Zeit nur von der injizierten Uhr.
3. Die Spielzeit läuft nie rückwärts. Zielzeit ist das Maximum aus aktueller Spielzeit und Uhr.

**Ereignisse**

4. Der Zustand ändert sich nur durch Ereignisse und Kommandos. Dazwischen geschieht nichts.
5. Ereignisse laufen in fester Reihenfolge nach dem Schlüssel (Zeit, Phase, Quelle, Nummer). Die Phase ist je Ereignisart fest und kommt aus Daten, die Quelle ist die stabile ID des auslösenden Stammobjekts (Regel 16), die Nummer ein Zähler je Quelle. Kommandos haben die reservierte Phase 255, die Quelle 0 und als Nummer ihren Log-Index; ihre Reihenfolge ergibt also allein das Log, der Besitzer steht im Kommando. Ein neu geplantes Ereignis muss einen größeren Schlüssel haben als das laufende; sonst wird es nicht geplant, und der Fehlerzähler steigt. Je Spielsekunde gilt eine Höchstzahl an Ereignissen, gezählt im Zustand und ohne Kommandos; was darüber liegt, wandert mit unveränderter Phase, Quelle und Nummer in die nächste Sekunde, und der Fehlerzähler steigt.
6. Der Kern führt den Terminkalender. Inhalt und Zeitpunkte, etwa der Abrechnung, legen die Systeme fest, die ihn nutzen.

**Determinismus**

7. Alle Werte im Zustand sind Ganzzahlen oder Festkomma. Im Kern gibt es kein Fließkomma und keine transzendenten Funktionen. Bei Überlauf wird gesättigt, bei Division durch null ist das Ergebnis 0; beides erhöht einen Fehlerzähler im Zustand.
8. Über ungeordnete Container wird nicht iteriert; Mengen werden nach stabiler ID verarbeitet.
9. Zufall wird je Ziehung aus Welt-Seed, Quelle, Ereignisart und einem logischen Index abgeleitet, etwa der Reisenummer. Den Index legt das besitzende System fest; er zählt je Quelle, nie global, und benennt die Ziehung unabhängig davon, wie viele andere Ziehungen vorher stattfanden. So bleiben unbeteiligte Ziehungen über Verläufe hinweg gleich; die stabilen IDs dafür legt Regel 16 fest; Ziehungen für Bewegungsobjekte laufen über die Quelle ihres Stammobjekts. Je Quelle und Ereignisart muss der Index streng steigen; der letzte Index liegt im Zustand und beginnt bei −1, 0 ist also ein gültiger erster Index. Ein Verstoß erhöht den Fehlerzähler und ändert den letzten Index nicht. Mehrere Ziehungen derselben Reise brauchen eigene Ereignisarten oder einen zusammengesetzten Index.
10. Gleicher Startzustand, Seed, gleiches Kommando-Log und gleiche Regeldaten ergeben auf jedem Gerät dieselbe Prüfsumme des Zustands.

**Kommandos**

11. Jede Änderung von außen ist ein Kommando mit Zeitstempel, Besitzer, Art, Nutzdaten und gegebenenfalls Eingriffs-ID. Es wird zuerst geprüft. Besteht es die Prüfung, merkt der Kern den nächsten Log-Index, die Eingriffs-ID und die IDs neuer Stammobjekte vor und trägt sie in das Kommando ein; Zähler ändern sich dabei nicht. Spielerkommandos gehen so vor ihrer Wirkung in das Journal (Regel 26); bis zur Bestätigung rechnet der Kern nicht weiter und nimmt kein weiteres Kommando an. Ein zweites Kommando wird in dieser Zeit mit dem Grund `wartet_auf_sicherung` abgelehnt und nicht vorgemerkt. Bleibt die Bestätigung länger als `journal_frist_ms` aus, geht der Kern nach Pausiert, schreibt nicht mehr und meldet „Sichern hängt“; das Kommando gilt dann nur, wenn sein Eintrag beim nächsten Laden im Journal steht. Die Frist misst der Host, sie ruht, solange der Tab versteckt ist. Übergänge nach Pausiert oder Nachholen warten auf Bestätigung, Scheitern oder Fristablauf. Erst mit der Bestätigung, bei KI-Kommandos direkt nach der Prüfung, ist das Kommando angenommen: Der Kern erhöht die Zähler und hängt es unverändert an das Log an. Scheitert das Schreiben, wird das Kommando mit dem Grund `nicht_gesichert` abgelehnt und wirkt nicht, und alle Vormerkungen verfallen. Bei der Wiedergabe aus Journal oder Log setzt der Kern jeden Zähler auf das Maximum aus seinem Wert und der im Kommando eingetragenen ID plus 1. KI-Kommandos stehen ebenfalls im Log; wird neu gerechnet, entstehen sie erneut, ihre Einträge dienen dann dem Vergleich.
12. Spieler und KI-Reederei nutzen dieselbe Schnittstelle.
13. Neue Spielerkommandos werden nur im Zustand Live angenommen. KI-Kommandos entstehen in jedem rechnenden Zustand und in Forks, und zwar nur beim Abarbeiten von Ereignissen; im Log liegen sie daher vor jedem Spielerkommando derselben Sekunde. Prognose-Kommandos gibt es nur im Fork und nur über dessen Schnittstelle. Spielerkommandos aus dem Log werden beim Laden und in Kontrollverläufen an ihrem Log-Index erneut angewandt. Ein Kommando wirkt zum Zeitpunkt seines Eintrags und als Letztes in seiner Sekunde. Ereignisse, die es auslöst, liegen frühestens in der nächsten Sekunde. Rückdatieren ist nicht möglich.
14. Ein ungültiges Kommando wird abgelehnt, ändert nichts und liefert einen Grund. Die Prüfung liegt beim zuständigen System. Sie ist ohne Wirkung und lässt sich über `kommando_pruefen(kommando)` auch einzeln aufrufen: Die Antwort ist Annahme oder Grund, es wird nichts vorgemerkt, kein Zähler ändert sich, und weder Log noch Journal werden geschrieben. Brennpunkte und Maßnahmen bietet damit nur Annehmbares an (Nachzug 2026-11-13).

**Eingriffs-IDs und Besitzer**

15. Jeder Eingriff des Spielers, also jede Maßnahme (Brennpunkte und Maßnahmen) und jede Investition, die das besitzende System als Eingriff führt, erhält eine Eingriffs-ID von 1 bis 2^32−1; 0 heißt „kein Eingriff“. Die ID vergibt der Kern nach Regel 11 aus einem Zähler im Zustand; sie steht im Kommando und im Log und bleibt so im Kontrollverlauf gleich. Ereignisse, Abfahrten, Ladungen und Buchungen tragen keine Eingriffs-ID; es gibt keine Tag-Listen. Den gezahlten Betrag eines Eingriffs legt der Nachweis bei der Annahme aus dem Kommando ab (Nachweis Regel 6). Das Ergebnis eines Eingriffs kommt allein aus Kontrollverläufen (Regel 19). Ein späterer Server kann Tag-Listen nachrüsten, mit einem neuen Zustandsabschnitt und Migration (Entscheidung des Nutzers, 2026-11-23).
16. Jede Linie, jedes Schiff, jede Kaikapazität und jeder Hauptbuch-Eintrag hat einen Besitzer. Der Zustand trennt geteilte Welt und Besitz. Es gibt zwei Arten von Objekten. **Stammobjekte** bestehen dauerhaft und können `quelle` sein, etwa Linie, Schiff und Hafen; eine Kaikapazität hat einen Besitzer, aber keine eigene `quelle`, weil Engpass und Grundsätze weder Ereignisse plant noch Zufall zieht; welche Arten dazugehören, legt das besitzende System fest. Ihre ID ist `quelle = besitzer · 2^23 + laufnummer`, mit Besitzer 0 bis 255 (0 ist die Welt, `quelle` 0 bleibt ihr vorbehalten), Laufnummer 0 bis 2^23−1; eine ID wird nie wiederverwendet. Die letzte Laufnummer 2^23−1 jedes Besitzers ab 1 ist dem Konto vorbehalten (Wirtschaft Regel 1); kein Zähler vergibt sie, Bereich 1 endet eine Nummer früher. So verschiebt das Konto keine andere `quelle`. Bit 22 der Laufnummer trennt zwei Bereiche mit je eigenem Zähler je Besitzer im Zustand: 0 für Stammobjekte aus Spielerkommandos, 1 für Stammobjekte aus KI-Kommandos, Ereignissen und dem Startzustand. **Bewegungsobjekte** entstehen laufend, etwa Ladung, Reise, Abfahrt und Hauptbuch-Eintrag. Sie sind nie `quelle`; Ereignisse und Ziehungen, die sie betreffen, nennen ihr Stammobjekt als Quelle. Ihre Kennung ist das Paar aus der `quelle` ihres Stammobjekts und einem Zähler je Stammobjekt und Art im Zustand (0 bis 2^32−1). Ein Eingriff verschiebt so nur Kennungen der Stammobjekte, die er berührt. Erzeugt ein Spielerkommando Stammobjekte, merkt die Prüfung ihre IDs vor (Regel 11) und schreibt sie in die Nutzdaten des Kommandos; der Kontrollverlauf übernimmt sie, die IDs weggelassener Kommandos bleiben frei. Im zweiten Bereich zählt der Kontrollverlauf selbst; legt die KI dort ein Stammobjekt mehr oder weniger an, ist das eine Folge des Eingriffs.

**Ergebnis je Eingriff**

17. Das Ergebnis eines Eingriffs ist die Differenz eines Werts zwischen Hauptverlauf und einem Kontrollverlauf, der genau diesen Eingriff weglässt, mit gleichem Seed und über dasselbe Fenster. Jeder Besuch legt vor seinem ersten Eingriff einen Zwischenstand an, von dem aus der Kontrollverlauf rechnet. Der Journal-Eintrag dieses Eingriffs trägt die Marke `zwischenstand_hier`. Fehlt der Zwischenstand beim Laden, weil der letzte gültige Platz älter ist, entsteht er bei der Wiedergabe neu, unmittelbar bevor der markierte Eintrag wirkt; ebenso der gesicherte Hauptwert eines dadurch geschlossenen Fensters und die Kontrollaufträge des Besuchs. Bei geänderten Regeldaten entfällt die Neuanlage (Edge Cases). KI-Kommandos werden dabei neu berechnet und nicht aus dem Log gelesen, damit die KI auf das Fehlen des Eingriffs reagieren kann. Der Kontrollverlauf zählt eigene Log-Indizes: In jeder Sekunde kommen zuerst die neu berechneten KI-Kommandos, dann die übernommenen Spielerkommandos in Log-Reihenfolge. Wert und Fenster legt der Nachweis fest. Das Fenster endet spätestens beim ersten Öffnen, das mindestens `fenster_min_s` nach dem letzten Eingriff des Besuchs liegt; ein Öffnen davor gilt als Blick und lässt es weiterlaufen. Unabhängig davon endet das Fenster spätestens `fenster_max_s` nach der Spielzeit des Zwischenstands; der Wert wird beim Anlegen des Zwischenstands festgeschrieben, damit eine geänderte Klasse-B-Datei das laufende Fenster nicht verschiebt. Die Marke `zwischenstand_hier` trägt diesen Wert; entsteht der Zwischenstand bei der Wiedergabe neu, gilt der Wert aus der Marke. Diese Grenze wirkt auch im Nachholen und in Live. Ein neuer Eingriff in einem späteren Besuch schließt ein noch offenes Fenster sofort, auch vor `fenster_min_s`, damit sich die Wirkungen nicht vermischen. An der festgeschriebenen Zielzeit dieses Öffnens, an der Grenze aus `fenster_max_s` oder zum Zeitpunkt des neuen Eingriffs wird der Wert des Hauptverlaufs gesichert: an der Grenze, sobald alle Ereignisse und Kommandos dieser Spielsekunde gelaufen sind und bevor ein späteres Ereignis läuft; beim neuen Eingriff vor dessen Wirkung und aus demselben Stand wie der neue Zwischenstand; dieser Eingriff gehört nicht mehr zum Fenster. Der Kontrollverlauf rechnet bis zu derselben Spielzeit. Als Öffnen gilt jede Rückkehr nach mindestens `besuch_pause_s` ohne Rechnen, gleich ob durch Laden der App, Rückkehr aus Pausiert oder den Übergang Live → Nachholen wegen Rückstand; maßgeblich ist der Abstand der Uhr zum Wert `zuletzt_aktiv` in den Verwaltungsdaten, den der Host in einen eigenen kleinen Eintrag schreibt: unmittelbar nachdem ein Öffnen festgestellt ist, in Nachholen und Live mindestens alle `zuletzt_aktiv_takt_s` Sekunden, nach jedem angenommenen Spielerkommando und beim Verstecken. Beendet ein Öffnen ein Fenster, steht dessen Zielzeit bestätigt im selben Eintrag, bevor gerechnet wird. Bis dahin rechnet der Kern nicht; scheitert das Schreiben oder bleibt die Bestätigung länger als `journal_frist_ms` aus, geht er nach Pausiert und meldet „Sichern hängt“ (Regel 11). Für alle anderen Schreibvorgänge von `zuletzt_aktiv` gilt der zuletzt bestätigte Wert; ein gescheiterter wird beim nächsten Anlass wiederholt. Eine kürzere Unterbrechung setzt denselben Besuch fort, auch nach einem Neuladen. Fehlt der Zwischenstand oder bricht die Rechnung endgültig ab, lautet das Ergebnis „nicht ermittelt“.
18. Bei mehreren Eingriffen läuft je Eingriff ein eigener Kontrollverlauf. Was die Summe der Einzelergebnisse nicht erklärt, wird offen als „Zusammenspiel/Markt“ ausgewiesen. Ab zwei Eingriffen läuft zusätzlich ein Verlauf ohne alle Eingriffe, aus dem sich dieser Rest ergibt. Es bestehen höchstens `zwischenstand_max` Zwischenstände. Eingriffe zählen in zwei getrennten Kontingenten: Investitionen mit ID (`linie_kaufen`, `kai_kaufen`, `linie_aufloesen`; Investitionen und Netzstile Regeln 7 und 9) bekommen je Fenster höchstens `investitionen_nachweis_max` Kontrollverläufe, alle übrigen Eingriffe (Maßnahmen) höchstens `eingriffe_nachweis_max`. Die Plätze gehen je Kontingent in Log-Reihenfolge an die ersten Eingriffe; ein Kauf nimmt nie einer Maßnahme den Platz und umgekehrt. Der Verlauf ohne alle Eingriffe bleibt einer und lässt beide Arten weg (Entscheidung des Nutzers, 2026-11-22, Cross-Review D5).
19. Diese Definition bleibt gültig. Der Nachweis zeigt nur echte Differenzen aus Kontrollverläufen. Gerechnet wird begrenzt: Kein Kontrollverlauf ist länger als `fenster_max_s` (Regel 17; Entscheidung des Nutzers nach Spike 2). Die Zuordnung zum Eingriff läuft allein über die Eingriffs-ID im Kommando-Log und im Kontrollverlauf; Kausal-Tags gibt es nicht (Entscheidung des Nutzers, 2026-11-23). Ist kein Kontrollverlauf möglich, lautet das Ergebnis „nicht ermittelt“.

**Nachholen**

20. Beim Öffnen rechnet der Kern von der Spielzeit bis zur Uhr, immer vollständig und mit denselben Regeln wie live. Einen vereinfachten Modus gibt es nicht.
21. Das Nachholen läuft in Zeitscheiben und gibt nach jedem Budget die Kontrolle ab. Eine Scheibe endet nur zwischen zwei Ereignissen. Die Echtzeit misst der Host; der Kern kennt nur die injizierte Uhr.
22. Der Zeitraffer spielt ab der ersten fertigen Scheibe aus einem Puffer. Überspringen wartet auf das Rechen-Ende.

**Ausgaben**

23. Ein Snapshot ist nur lesbar und gilt für einen Zeitpunkt zwischen zwei Ereignissen.
24. Der Ereignisstrom gibt die Ereignisse des Hauptverlaufs geordnet aus, dazu die KI-Kommandos `linie_kaufen` und `region_erschliessen`. Andere Kommandos und Forks stehen nicht im Strom (ADR-0007 §3). Der Puffer des Ereignisstroms hat eine feste Obergrenze. Ist er voll und ein Abnehmer angemeldet, wartet das Rechnen auf den Zeitraffer. Solange ein Abnehmer angemeldet ist, beginnt der Kern keine neue Scheibe, wenn seine Spielzeit die vom Abnehmer gemeldete Zeit `t_lauf` erreicht hat. Die Spielzeit liegt damit höchstens eine Scheibe über `t_lauf` (Zeitraffer, Rückkehr, Logbuch, Regel 4). Prüfsumme und Zusammenfassungen ändern sich dadurch nicht, weil Scheiben nur zwischen Ereignissen enden (Regel 21). Abmelden hebt die Grenze auf. Überspringen meldet den Abnehmer ab und leert den Puffer. Das Logbuch erhält Zusammenfassungen unabhängig vom Puffer.
25. Ein Fork ist eine unabhängige Kopie des Zustands. Er wirkt nicht auf den Hauptverlauf, schreibt weder in Log noch Ereignisstrom und wird verworfen. Forks rechnen in Zeitscheiben neben Live, der Hauptverlauf läuft weiter; eine Prognose bezieht sich auf den Stand bei ihrem Start und darf Zwischenstände zeigen. Kontrollverläufe rechnen neben Live und im Zustand Nachholen im Nachweis-Vorlauf. Je Durchlauf der Hauptschleife, auch wenn dabei nichts gezeichnet wird, teilen sich alle Rechner ein Scheibenbudget in fester Rangfolge: zuerst der Hauptverlauf (Nachholen oder Live-Ereignisse bis zur Zielzeit), dann der Nachweis-Vorlauf, dann das Kodieren eines Platzes in Scheiben (Spielstand Regel 8, ADR-0002 §10; es behält den Anteil `kodier_anteil` des Budgets zurück, erhält höchstens diesen Anteil, und je Scheibe gilt `c_max_us`), dann die Prognose, zuletzt die Kontrollverläufe neben Live. Kontrollverläufe laufen nacheinander und nie parallel, der älteste zuerst. Ein Kontrollauftrag ist fällig, sobald die Zielzeit seines Fensters feststeht: beim Öffnen, weil die Zielzeit dann bestätigt in `zuletzt_aktiv` steht (Regel 17), oder wenn die Grenze aus `fenster_max_s` in der Abwesenheit liegt. Im Zustand Nachholen erhält der Nachweis-Vorlauf je Durchlauf den Anteil `vorlauf_anteil` des Budgets für fällige Aufträge, je Öffnen insgesamt höchstens `nachweis_vorlauf_us` Wanduhr. Ist das verbraucht oder sind alle fälligen Aufträge fertig, erhält der Hauptverlauf wieder das ganze Budget; was übrig ist, rechnet neben Live weiter. Live kommt so um höchstens `nachweis_vorlauf_us` später, dafür steht das Ergebnis beim Übergang nach Live meist schon fest. In Live erhält die Prognose bis zu ihrer ersten Anzeige das ganze Restbudget. Danach erhalten Kontrollverläufe mindestens den Anteil `kontroll_anteil_min` des Restbudgets, solange Aufträge offen sind, und die Prognose den Rest; ohne laufende Prognose erhalten Kontrollverläufe das ganze Restbudget. Fällt der Kern wegen Rückstand von Live nach Nachholen zurück, wird eine laufende Prognose verworfen, und Kontrollverläufe rechnen ab dem nächsten Ereignisrand im Nachweis-Vorlauf weiter. Meldet der Host den Zustand `gedrosselt`, ruhen Nachweis-Vorlauf und Kontrollverläufe (Edge Cases, Tab und Abbruch); Hauptverlauf und Prognose laufen weiter. Alle Budgets sind Wanduhr-Mikrosekunden des Hauptthreads, gemessen vom Host. Ein Fork kann beim Anlegen einen Ersatz-Seed erhalten. Dann tritt dieser in allen Ziehungen des Forks (Regel 9) an die Stelle des Welt-Seeds; der Zustand selbst bleibt unverändert. Hauptverlauf und Kontrollverläufe ziehen immer mit dem Welt-Seed. Die Prognose nutzt das für `prognose_seed` (Prognose Regel 4). Sie leitet den Ersatz-Seed mit `zufall_wert` als reiner Funktion unter der reservierten Ereignisart `ART_PROGNOSE_SEED` ab. Das ist keine Ziehung nach Regel 9: Kein letzter Index und kein Fehlerzähler ändert sich. Kein System darf `ART_PROGNOSE_SEED` für eigene Ziehungen anmelden (Nachzug Prognose, 2026-11-21).
26. Jedes System legt seinen Zustand unter einem eigenen Schlüssel mit eigener Version ab; der Kern sammelt sie für den Spielstand. Der Spielstand liegt in zwei abwechselnd beschriebenen Plätzen, jeder mit Datenprüfsumme, Generation, `journal_basis`, Sicherungsnummer, Schema- und Regeldaten-Version; es gilt der gültige Platz mit der höchsten Sicherungsnummer. `journal_basis` ist die niedrigste Generation, deren Einträge der schreibende Tab übernommen und noch nicht in den Zustand eingearbeitet hat; ohne solche Einträge ist es seine eigene Generation. Beim Laden beansprucht ein Tab zuerst die nächsthöhere Generation in einem eigenen kleinen Eintrag, Lesen und Erhöhen in einer einzigen Transaktion, und liest erst danach Plätze und Journal; alle seine Sicherungen und Journal-Einträge tragen diese Generation. Scheitert das Beanspruchen, gilt jedes Spielerkommando als `nicht_gesichert`. Daneben liegt ein Anhänge-Journal für Spielerkommandos: Jeder Eintrag trägt Log-Index, Datenprüfsumme und die Generation des schreibenden Tabs, und er wird geschrieben, bevor das Kommando wirkt. Die Prüfung der Generation und der Journal-Eintrag liegen in derselben Transaktion. Im Web-Build liegen Plätze, Journal, Generation, `zuletzt_aktiv` und die Zielzeit eines endenden Fensters in einer eigenen IndexedDB-Datenbank, angesprochen über `JavaScriptBridge`; bestätigt ist ein Schreiben erst, wenn die Transaktion `oncomplete` meldet. `user://` genügt dafür nicht: Godot meldet das Ende des Syncs nicht an GDScript und liest IndexedDB nur beim Start, ein zweiter Tab bliebe also unsichtbar. Headless und in Tests tritt ein Fake-Speicher an ihre Stelle. Seed, Schlüssel und Prüfsumme werden als Text oder binär gespeichert, weil das Godot-JSON Zahlen als Fließkomma liest. Beim Laden gilt dieser Platz plus alle gültigen Journal-Einträge mit höherem Log-Index und einer Generation von mindestens seiner `journal_basis`, aufsteigend nach Log-Index; bei gleichem Log-Index gilt die höhere Generation. Ein beschädigter Eintrag beendet die Wiedergabe dort, er und alle Einträge dahinter werden gelöscht, bevor ein neuer Eintrag entsteht. Einträge entfallen erst, wenn beide Plätze sie enthalten und beide Schreibvorgänge bestätigt sind. Zum Simulationszustand gehören nur Werte, die aus Startzustand, Seed, Log und Regeldaten folgen. Zwischenstände, Kontrollaufträge, gesicherte Fensterwerte, Versuchszähler, Nachweis-Ergebnisse, die Prognose-Ablage (Eintrag `prognose`, Prognose Regel 13), `zuletzt_aktiv`, Generation, `journal_basis`, Sicherungsnummer und Datenprüfsumme sind Verwaltungsdaten des Spielstands und gehören nicht zur Prüfsumme. Ebenfalls außerhalb der Prüfsumme liegen die Abschnitte `messung`, `einstieg` und `logbuch` (Spielstand Regel 6): Sie halten Darstellung und Fortschritt, keinen Simulationszustand. Den Welt-Seed einer neuen Welt erzeugt der Host; in Tests kommt er aus der Fixture. Bei der Anlage einer neuen Welt legt Reederei-Identität ihren Abschnitt `identitaet` mit den Gründungsparametern (Name, Hausfarbe, Heimathafen) als Erstes an, vor dem Startzustand von Investitionen und Netzstile (Reederei-Identität Regel 8; Investitionen Regel 15). `identitaet` gehört zur Prüfsumme (Nachzug Reederei-Identität, 2026-11-21).
27. Rückfallregeln und Stabilisierung gehören in die Simulation, nicht in die UI.

### States and Transitions

| Zustand | Bedeutung | Kommandos | Übergang |
| ---- | ---- | ---- | ---- |
| Laden | Spielstand lesen, Schema migrieren, Uhr prüfen | nein | → Nachholen, wenn der Spielstand gültig und die Uhr plausibel oder bestätigt ist; sonst bleibt der Kern in Laden und rechnet nicht |
| Nachholen | Spielzeit läuft in Zeitscheiben zur Uhr; fällige Kontrollverläufe rechnen im Nachweis-Vorlauf mit (Regel 25) | nur KI | → Live, wenn Spielzeit ≥ Uhr, auch sofort bei 0 Scheiben; → Pausiert, wenn Tab versteckt |
| Live | Spielzeit folgt der Uhr | Spieler und KI | → Nachholen, wenn der Rückstand größer als `live_rueckstand_max_s` ist; → Laden mit Uhr-Rückfrage, wenn er größer als `uhr_plausibel_s` ist; → Pausiert, wenn Tab versteckt, bei offenem Journal-Eintrag erst nach Bestätigung, Scheitern oder Fristablauf; → Pausiert mit „Sichern hängt“, wenn `journal_frist_ms` abgelaufen ist |
| Pausiert | Tab versteckt, es wird nicht gerechnet, der Fortschritt bleibt | nein | → Nachholen, wenn Tab sichtbar, mit neuer Zielzeit; → Laden mit Uhr-Rückfrage, wenn der Rückstand größer als `uhr_plausibel_s` ist; nach „woanders geöffnet“ oder „Sichern hängt“ nur durch Neuladen |

Eine Gründung läuft im Zustand Laden; Spielerkommandos werden abgelehnt. Die Gründung nennt dem Kern einen Vorlauf `vorlauf_s` (Investitionen und Netzstile, Formulas; ohne Angabe 0). Die Gründungssekunde ist `t_g` = Uhr − `vorlauf_s`; dort entsteht der Startzustand. Liegt sie unter 0, gilt der Vorlauf 0. Bestätigt Spielstand das Anlegen beider Plätze, rechnet der Kern den Vorlauf im Zustand Nachholen mit der festen Zielzeit `t_g + vorlauf_s` und geht danach nach Live, ohne Vorlauf mit 0 Scheiben sofort. Eine längere Dauer des Schreibens ändert die Zielzeit nicht; danach folgt die Spielzeit der Uhr wie immer. Im Vorlauf laufen alle Ereignisse außer `ki_zug`, dessen erster Termin dahinter liegt (KI-Reederei Regel 3). Er gilt nicht als Abwesenheit: Er löst weder ein zusätzliches Öffnen noch einen Zeitraffer der Rückkehr aus. Wird der Tab im Vorlauf versteckt, gelten die gewohnten Übergänge über Pausiert mit neuer Zielzeit (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Scheitert das Anlegen, bleibt der Kern bis zum Neuladen in Laden. Ohne Speicher (IndexedDB fehlt) geht er ohne Sicherung nach Live (ADR-0001 Entscheidung 7).

Bei offenem Journal-Eintrag bleibt der Kern in Live und rechnet nicht. Wird der Tab dabei versteckt, ruht die Frist; das Warten darf dann beliebig lange dauern, weil nichts gerechnet wird. Ist der Tab wieder sichtbar, läuft die Frist weiter.

Prognose-Forks laufen nur neben Live. Kontrollverläufe laufen neben Live und im Zustand Nachholen im Nachweis-Vorlauf (Regel 25); in Laden und Pausiert rechnet keiner von beiden. Der Zeitraffer gehört zur Anzeige und läuft unabhängig von diesen Zuständen. Während des Zeitraffers gibt es keine Eingabe (Zeitraffer, Rückkehr, Logbuch, Regel 8). Ohne Sichtbarkeitssignal, also headless, gibt es den Zustand Pausiert nicht; Tests dürfen das Signal einspeisen.

### Interactions with Other Systems

Alle genannten GDDs sind Approved. Die Schnittstellen gehören dem Kern.

| System | Bekommt vom Kern | Gibt an den Kern |
| ---- | ---- | ---- |
| Liniennetz und Takt, Fracht und Nachfrage, Schiffe und Reisen, Engpass und Grundsätze, Wirtschaft und Abrechnung, Investitionen und Netzstile, Ereignisse (klein) | Zeit, Terminkalender, Zufall, Besitzer, Snapshot; Kommandos ihrer eigenen Arten zur wirkungsfreien Prüfung und zur Wirkung | Ereignisarten, Phasen, Zustand je Schlüssel, Lesesichten; Ereignisse zusätzlich einen eigenen Fehlerzähler. Diese Systeme besitzen ihre Kommandoarten, senden aber selbst keine Kommandos |
| Brennpunkte und Maßnahmen | `kommando_pruefen` mit Ablehnungsgrund, Log des laufenden Besuchs über die Log-Lesesicht (angenommene Spielerkommandos seit dem Öffnen, Regel 17), Meldung über angenommene Kommandos | nichts; das System bietet Maßnahmen als Kandidaten an, und die Entscheidungs-Oberfläche sendet sie als Kommandos |
| KI-Reederei | Ereignis `ki_zug` in Phase 60, Kommando-Schnittstelle im Kern (dieselbe wie für den Spieler), Besitzer, eingeschränkte Lesesichten | Zustand `ki`; höchstens ein Kommando je Zug, mit Eingriffs-ID 0 und ohne Journal |
| Prognose | Fork, auf Wunsch mit Ersatz-Seed (Regel 25); Lesesichten nur im eigenen Fork | Kommandos nur über die Kommando-Schnittstelle des eigenen Forks, nie in den Hauptverlauf |
| Nachweis | Kontrollverlauf nach Regel 17, den der Kern selbst abspielt, Log über die Log-Lesesicht, Eingriffs-IDs, Meldung über angenommene Kommandos mit gezahltem Betrag | Wert und Fenster; sendet keine Kommandos |
| Spielstand | Schreibaufträge über `SpeicherPort` (Zustand je Schlüssel, Seed, Log, Journal); der Kern definiert den Port, der Spielstand setzt ihn um | Bestätigung oder Scheitern jedes Schreibens, geladenen Zustand, Antwort auf die Uhr-Rückfrage |
| Entscheidungs-Oberfläche | Kern-Status über `LesesichtPort.kern_status()` (Zustand und Grund, etwa „Sichern hängt“ oder „woanders geöffnet“), Antwort von `kommando_pruefen`, Lesesichten | alle Spielerkommandos über `KommandoPort` |
| Zeitraffer, Rückkehr, Logbuch | Ereignisstrom über `EreignisstromPort`, An- und Abmeldung als Abnehmer | `t_lauf` über denselben Port als Rechengrenze (Regel 24); der Kern hängt nicht vom Zeitraffer ab |
| Test-Messung | Kommando-Log und Zähler über die Log-Lesesicht `LesesichtPort.log_lesen` | nichts; sie sendet nie ein Kommando |
| Gemeinsame Welt (Full Vision) | geteilte Welt, Besitzer | offen |

Karte, Einstieg und die Anzeige der Reederei-Identität senden nichts und lesen keine Kern-Interna; sie nutzen unveränderliche Lesesichten über `LesesichtPort`. Die Entscheidungs-Oberfläche ist die einzige Spieler-Front: Sie sendet Spielerkommandos über `KommandoPort` und liest den Kern-Status über `LesesichtPort` (Dependencies).

## Formulas

Die Formeln zerfallen in zwei Klassen. **Klasse A** bestimmt den Zustand und muss auf jedem Gerät bitgleich rechnen; sie nutzt nur Ganzzahlen. **Klasse B** plant Rechenzeit und Speicher; ihre Ergebnisse dürfen den Zustand nie beeinflussen, die Prüfsumme ist also unabhängig davon, wo Zeitscheiben enden. Alle Werte mit der Markierung `vorläufig, Spike` sind Platzhalter und keine Messwerte. `int` ist im Web-Build 64 Bit breit (Spike 1); alle Bereiche setzen das voraus.

Das Budget „48 Stunden unter 2 Sekunden“ meint reine Rechenzeit (Entscheidung des Nutzers, 2026-11-08). Die spürbare Zeit liegt ohne zweiten Thread etwa beim Doppelten. Formeln wurden von `systems-designer` vorgeschlagen; Beispielwerte sind nachgerechnet, die Hash-Testvektoren fehlen und entstehen im Spike.

### Klasse A: Zustandsformeln

The reihenfolge_schluessel formula is defined as:

`reihenfolge_schluessel = (t · 2^8 + phase, quelle · 2^32 + nummer)`

Zwei Schlüssel werden lexikografisch verglichen: erst das erste Element, bei Gleichheit das zweite.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| t | int | 0 bis 2^33−1 | calculated | Spielzeit des Ereignisses in Sekunden ab UTC-Epoche (reicht bis ins Jahr 2242) |
| phase | int | 0 bis 255; 255 ist für Kommandos reserviert | data file | Feste Phase der Ereignisart |
| quelle | int | 0 bis 2^31−1; 0 ist die Welt | calculated | Stabile, nie wiederverwendete ID des auslösenden Stammobjekts, aufgebaut nach Regel 16; bei Kommandos immer 0 |
| nummer | int | 0 bis 2^32−1 | calculated | Zähler je Quelle aus dem Zustand; bei Kommandos der Log-Index |

**Output Range:** Das erste Element liegt zwischen 0 und 2^41−1, das zweite zwischen 0 und 2^63−1. Beide bleiben nicht negativ, ein Überlauf ist innerhalb der Bereiche ausgeschlossen. Ein einzelner gepackter `int` genügt nicht: Die Felder brauchen 104 Bit, verfügbar sind 63. Da (phase, quelle, nummer) eindeutig ist, gibt es keine Gleichstände. Eine leere Warteschlange hat keinen Schlüssel; die Spielzeit springt dann direkt zur Zielzeit.
**Example:** t = 1794096000, phase = 40, quelle = 17, nummer = 3 ergibt (459288576040, 73014444035).

The zufall_wert formula is defined as:

`zufall_wert = fmix32(mix(mix(mix(welt_seed, quelle), ereignisart), index) XOR 12)`

Teilschritte, alle Werte als 32-Bit-Wörter:

- `mul32(a, b) = (a · (b & 0xFFFF) + (((a · (b >> 16)) & 0xFFFF) << 16)) & 0xFFFFFFFF`
- `rotl32(x, r) = ((x << r) | (x >> (32 − r))) & 0xFFFFFFFF`
- `mix(h, k)`: `k = mul32(rotl32(mul32(k, c1), 15), c2)`, `h = rotl32(h XOR k, 13)`, dann `h = (mul32(h, 5) + 0xE6546B64) & 0xFFFFFFFF`
- `fmix32(h)`: `h = h XOR (h >> 16)`, `h = mul32(h, 0x85EBCA6B)`, `h = h XOR (h >> 13)`, `h = mul32(h, 0xC2B2AE35)`, `h = h XOR (h >> 16)`

Anforderungen an jeden Kandidaten: nur Ganzzahlen; zustandslos über die vier Eingaben; kein Überlauf eines Zwischenprodukts; gute Lawinenwirkung auch bei aufeinanderfolgenden Indizes; jede Ziehung hat ein eigenes Tripel aus Quelle, Ereignisart und Index; feste Testvektoren für Safari und Chrome. Vorgeschlagen ist MurmurHash3 (32 Bit). Spike 1 belegt die Testvektoren und die Bitgleichheit auf Headless, Chromium und Safari am Referenzgerät; die Laufzeit ist in den Ereigniskosten aus Spike 2 enthalten. Die Verteilung bei den tatsächlichen Eingaben ist nicht belegt. SplitMix64 und FNV-1a 64 scheiden aus, weil sie auf Überlauf beim 64-Bit-Multiplizieren angewiesen sind, der in GDScript nicht belegt ist.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| welt_seed | int | 0 bis 2^32−1 | calculated | Seed der Welt, im Zustand |
| quelle | int | 0 bis 2^31−1 | calculated | Wie im Reihenfolgeschlüssel |
| ereignisart | int | 0 bis 65535 | data file | Numerische Art-ID |
| index | int | 0 bis 2^32−1 | calculated | Logischer Index der Ziehung, festgelegt vom besitzenden System, etwa die Reisenummer; steigt streng je Quelle und Ereignisart |
| c1 | int | 0xCC9E2D51 | constant | Mischkonstante |
| c2 | int | 0x1B873593 | constant | Mischkonstante |

**Output Range:** 0 bis 2^32−1, gleichverteilt angestrebt. Das größte Zwischenprodukt liegt unter 2^48 + 2^32, ein Überlauf ist ausgeschlossen. Division kommt nicht vor.
**Example:** Der erste Teilschritt mit k = 7 lautet mul32(7, 0xCC9E2D51) = 2555591991; das ist gleich (7 · 3432918353) mod 2^32. Testvektoren des vollständigen Hashes erzeugt der Spike gegen eine Referenzimplementierung.

The zufall_bereich formula is defined as:

`zufall_bereich = (zufall_wert · n) >> 32`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| zufall_wert | int | 0 bis 2^32−1 | calculated | Ergebnis der vorigen Formel |
| n | int | 1 bis 2^31 | calculated | Anzahl möglicher Ergebnisse |

**Output Range:** 0 bis n−1. Das größte Produkt ist 2^63 − 2^31 und passt in `int`. Die Verzerrung ist höchstens n / 2^32; wiederholte Ziehungen entfallen. n = 0 ist unzulässig: Ergebnis 0, Fehlerzähler plus 1.
**Example:** Mit dem Eingabewert 2555591991 und n = 100 ergibt sich 255559199100 >> 32 = 59.

The rund_div formula is defined as:

`rund_div(p, d) = trunc(p / d) + vorzeichen(p) · vorzeichen(d) · [2 · |p − trunc(p / d) · d| ≥ |d|]`

Abgeleitet: `fest_mul(a, b) = rund_div(a · b, skala)` und `fest_div(a, b) = rund_div(a · skala, b)`. Die eckige Klammer ist 1, wenn die Bedingung gilt, sonst 0. Die Regel rundet Halbe von null weg und ist symmetrisch. `trunc` ist die Ganzzahldivision von GDScript, Richtung null. Der Rest wird über Multiplikation bestimmt, damit kein Verhalten von `%` bei negativen Werten nötig ist.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| p | int | −(2^63−1) bis 2^63−1 | calculated | Dividend |
| d | int | ±1 bis ±2^62 | calculated | Divisor |
| a, b | int | Betragsprodukt höchstens 2^63−1 | calculated | Festkommawerte als Rohzahlen |
| skala | int | 1, 100, 1000, 10000 | data file | Dezimale Skala je Größe, festgelegt vom besitzenden System |

**Output Range:** Betrag höchstens |p| / |d| + 1. Ist a oder b gleich 0, ist das Produkt 0 ohne Fehlerzähler; sonst gilt vor der Multiplikation die Prüfung |a| ≤ (2^63−1) / |b|. Bei Überlauf wird auf ±(2^63−1) gesättigt, bei d = 0 ist das Ergebnis 0; in beiden Fällen steigt der Fehlerzähler im Zustand um 1.
**Example:** a = 12345, b = 335, skala = 1000 ergibt p = 4135575, trunc = 4135, Rest 575, Ergebnis 4136. Mit a = −12345: −4136. Grenzfall p = −500, d = 1000: −1. GDScript allein ergäbe −7 / 2 = −3; rund_div(−7, 2) ergibt −4.

The pruefsumme formula is defined as:

`pruefsumme = h1 · 2^31 + h2`, mit `h_j(i) = (h_j(i−1) · B_j + w_i) mod P_j` und `h_j(0) = 1`

Die Wortfolge w entsteht kanonisch (Klarstellung 2026-12-13 nach `src/kern/pruefsumme.gd` und ADR-0005 §1). Die Abschnitte laufen in Systemordnung, nicht alphabetisch: zuerst `kern`, dann die Systeme in der Reihenfolge von `Kern.SYSTEMORDNUNG` (`identitaet`, `liniennetz`, `schiffe`, `engpass`, `fracht`, `wirtschaft`, `investitionen`, `ki`, `ereignisse`). Je Abschnitt folgen der Systemschlüssel als Zeichenkette, die Version als `int` und dann die Werte des Abschnitts als eine Liste in der kanonischen Kodierung des Wertbaums (ADR-0002 §7). Von dort gilt nur die Kodierung der Werte; die Reihenfolge der Abschnitte im gespeicherten Platz (nach UTF-8-Schlüssel sortiert) ist eine andere und gilt für die Prüfsumme nicht. Die Länge des Abschnitts ist die Anzahl seiner Werte im Kopf dieser Liste; ein Längenwort in Bytes für den ganzen Abschnitt gibt es nicht. Jeder Wert im Wertbaum beginnt mit einem Wort Typmarke (0 Ganzzahl, 1 Text, 2 Bytes, 3 Liste, 4 Tabelle). Danach folgt ein `int`: bei einer Ganzzahl ihr Wert, bei Text und Bytes die Länge in Bytes, bei einer Liste die Anzahl der Werte, bei einer Tabelle die Anzahl der Paare. Die Werte stehen in der festen Schreibreihenfolge des Systems; Listen von Stammobjekten ordnet das System nach stabiler ID (ADR-0005 §2). Tabellen sortiert der Kodierer nach Schlüssel, Ganzzahlen aufsteigend mit Vorzeichen und Texte nach ihren UTF-8-Bytes, und schreibt je Paar Schlüssel und Wert. Jeder `int`, auch jede Länge und Anzahl, wird im Zweierkomplement in zwei 32-Bit-Wörter geteilt, das niederwertige zuerst. Zeichenketten werden als UTF-8-Bytes mit vorangestellter Länge in Bytes kodiert, je Byte ein Wort; Bytes ebenso. Im Wertbaum steht vor der Länge die Typmarke, beim Systemschlüssel nicht. Die Felder des Kerns liegen unter dem Systemschlüssel `kern`. Warteschlange und Fehlerzähler gehören dazu, das Kommando-Log als Eingabe und die Verwaltungsdaten aus Regel 26 nicht. Die Prüfsumme läuft im Golden-Run und in Tests, im Live-Betrieb des MVP nicht. Davon getrennt ist die Datenprüfsumme, mit der der Spielstand seine gespeicherten Daten prüft.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| w_i | int | 0 bis 2^32−1 | calculated | i-tes Wort des kanonischen Zustands |
| P_1 | int | 2147483647 | constant | Erster Primzahl-Modul |
| P_2 | int | 2147483629 | constant | Zweiter Primzahl-Modul |
| B_1 | int | 1000003, festgelegt (Spike 1) | constant | Basis zu P_1 |
| B_2 | int | 1000033, festgelegt (Spike 1) | constant | Basis zu P_2 |

**Output Range:** 0 bis unter 2^62, ohne Überlauf. Eine Abweichung in genau einem Wort wird immer erkannt; bei mehreren Wörtern ist eine Kollision möglich, aber unwahrscheinlich. Ein leerer Zustand ergibt 2^31 + 1 und ist gültig. Eine Prüfsumme ist nur innerhalb derselben Schema-Version vergleichbar. Alternative für den Spike: natives `HashingContext` mit SHA-256; die Verfügbarkeit im Web-Export ist nicht belegt.
**Example:** Wörter [5, 7] mit P_1, B_1: h(1) = 1000008; h(2) = (1000008 · 1000003 + 7) mod 2147483647 = 1431104176.

The eingriffs_ergebnis formula is defined as:

`eingriffs_ergebnis_i = wert_haupt − wert_kontrolle_i`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| wert_haupt | int | Betrag bis 2^60 | calculated | Wert im Hauptverlauf am Fensterende, festgelegt vom Nachweis |
| wert_kontrolle_i | int | Betrag bis 2^60 | calculated | Derselbe Wert im Kontrollverlauf ohne Eingriff i |

**Output Range:** Betrag bis 2^61, ohne Überlauf. Negative Ergebnisse sind gültig. Bei k = 0 gibt es kein Ergebnis.
**Example:** wert_haupt = 120000, wert_kontrolle_1 = 100000, wert_kontrolle_2 = 110000 ergibt 20000 und 10000.

The zusammenspiel_rest formula is defined as:

`zusammenspiel_rest = (wert_haupt − wert_ohne_alle) − Σ eingriffs_ergebnis_i`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| wert_ohne_alle | int | Betrag bis 2^60 | calculated | Wert in einem eigenen Verlauf ohne alle Eingriffe des Fensters, auch ohne die über `eingriffe_nachweis_max` oder `investitionen_nachweis_max` |
| eingriffs_ergebnis_i | int | Betrag bis 2^61 | calculated | Einzelergebnisse |
| k | int | 0 bis `eingriffe_nachweis_max` + `investitionen_nachweis_max` | calculated | Anzahl Eingriffe mit Kontrollverlauf im Fenster, Maßnahmen und Investitionen zusammen (Regel 18) |

**Output Range:** Bei k = 0 entfällt der Rest, bei k = 1 ist er per Definition 0, und der zusätzliche Verlauf entfällt. Ab k = 2 läuft der Verlauf ohne alle Eingriffe.
**Example:** Mit den Werten oben und wert_ohne_alle = 85000: (120000 − 85000) − (20000 + 10000) = 5000.

### Klasse B: Planungsformeln, nicht im Zustand

Die Rechendichte `q_ns` ist die zentrale Eingabe. Aus dem Budget folgt ihre Obergrenze: 2 · 10^9 ns / 172800 s = 11574 ns je Spielsekunde. Das ist abgeleitet, nicht gemessen. Das Budget `nachhol_budget_us` ist als Ziel durch Spike 2 gestützt; der Kern allein kostet auf dem Referenzgerät 8 µs je Ereignis, gemessen mit künstlichen Ereignissen.

The abwesenheit_s formula is defined as:

`abwesenheit_s = max(spielzeit, uhr) − spielzeit`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| spielzeit | int | 0 bis 2^33−1 | calculated | Aktuelle Spielzeit |
| uhr | int | 0 bis 2^33−1 | calculated | Wert der injizierten Uhr |

**Output Range:** 0 bis 2^33−1. Eine zurückgestellte Uhr ergibt 0 (Regel 3). Eine falsch vorgestellte Geräteuhr ist hier nicht begrenzt; die Behandlung steht in den Edge Cases.
**Example:** spielzeit = 1794096000, uhr = 1794128400 ergibt 32400 (9 Stunden). Mit uhr = 1794095000 ergibt sich 0.

The nachhol_rechenzeit formula is defined as:

`nachhol_rechenzeit_us = abwesenheit_s · q_ns / 1000`, mit `q_ns = min(10^9, ereignisse_pro_tag · c_e_us · 1000 / 86400)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| abwesenheit_s | int | 0 bis 2^33−1 | calculated | Aus der vorigen Formel |
| q_ns | int | 0 bis 10^9; Budgetgrenze 11574, `vorläufig` | calculated | Rechenzeit in Nanosekunden je Spielsekunde |
| ereignisse_pro_tag | int | 0 bis 10^6, Platzhalter 26 000, `vorläufig`; Entscheidung des Nutzers, der Faktor der Ereignisdichte je Schiff ist eine Annahme | calculated | Mittlere Ereignisdichte einschließlich KI und Abrechnung |
| c_e_us | int | 0 bis 10^6, Platzhalter 38, `vorläufig`; Budgetgrenze bei 26 000 Ereignissen je Tag, der Kern allein kostet gemessen 8 (Spike 2, künstliche Ereignisse) | calculated | Mittlere Kosten je Ereignis in Mikrosekunden |

**Output Range:** 0 bis etwa 8,6 · 10^15 µs an den Bereichsgrenzen. Der Wert wächst linear und ist bewusst nicht begrenzt. Eine Rechendichte über 10^9 wird abgeschnitten; dort endet das Nachholen ohnehin nie. Die Budgetgrenze erlaubt bei 720 Ereignissen je Tag 1389 µs je Ereignis, bei 2880 Ereignissen 347 µs, bei 11520 Ereignissen 87 µs, bei 26 000 Ereignissen 38 µs. Laden und Migration sind nicht enthalten.
**Example:** 172800 · 11574 / 1000 = 1999987 µs (2,00 s). 14 Tage ergeben 13999910 µs, 90 Tage 89999424 µs.

The scheiben_budget formula is defined as:

`scheiben_budget_us = clamp(frame_us − render_us − reserve_us, budget_min_us, budget_max_us)`

Nur im Zustand Nachholen gilt stattdessen (Entscheidung des Nutzers 2026-12-22):

`scheiben_budget_us = max(Wert der Formel oben, min(frame_us / nachhol_bild_teiler, nachhol_bild_max_us))`

Der Host misst und rechnet; der Kern kennt keine Echtzeit. Zieht der Host vom Wert der Formel oben Zusatzkosten oder die Stufen seiner Überzugsregel ab (ADR-0003 §4), geschieht das vor dem Maximum; der zweite Teil des Maximums bleibt davon unberührt.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| frame_us | int | 8333 bis 33333, Platzhalter 16667, `vorläufig, Spike` | calculated | Frame-Zeit des Geräts |
| render_us | int | 0 bis 100000, Platzhalter 6000, `vorläufig, Spike` | calculated | Gemessener Anteil von Rendering und Zeitraffer |
| reserve_us | int | 0 bis 8000, Platzhalter 2000, `vorläufig, Spike` | data file | Sicherheitsabstand |
| budget_min_us | int | ≥ 1, Platzhalter 2000, `vorläufig, Spike` | data file | Untergrenze, sichert Fortschritt |
| budget_max_us | int | ≥ budget_min_us, Platzhalter 10000, `vorläufig, Spike` | data file | Obergrenze, im Zustand Nachholen nur für den ersten Teil des Maximums |
| nachhol_bild_teiler | int | ≥ 1, Startwert 3, vorläufig | data file | Teil der Bildzeit, den Rechnen im Zustand Nachholen erhält: 1 durch diesen Wert |
| nachhol_bild_max_us | int | ≥ 0, Startwert 150000, vorläufig | data file | Obergrenze dieses Teils |

**Output Range:** budget_min_us bis budget_max_us, im Zustand Nachholen bis zum größeren Wert aus budget_max_us und nachhol_bild_max_us. `frame_us` liegt auf langsamen Geräten über der genannten Spanne und enthält die Rechenzeit selbst; das Budget pendelt sich deshalb bei der Hälfte der übrigen Bildzeit ein, und ein Bild wird höchstens um die Hälfte länger. Eine Scheibe rechnet mindestens ein Ereignis und endet nach dem Ereignis, das das Budget überschreitet; sie dauert also höchstens scheiben_budget_us + c_max_us, wobei `c_max_us` die Obergrenze für die Kosten eines einzelnen Ereignisses ist. Eine große Abrechnung als einzelnes Ereignis würde jede Scheibe sprengen und ist vom besitzenden System zu teilen.
**Example:** 16667 − 6000 − 2000 = 8667. Bei render_us = 30000 ergibt die Differenz −15333, das Budget wird 2000. Im Zustand Nachholen: bei frame_us = 16667 ist 16667 / 3 = 5555, es bleibt bei 8667; bei frame_us = 319000 wird das Budget 106333, bei frame_us = 600000 gilt die Obergrenze 150000.

The scheiben_anzahl formula is defined as:

`scheiben_anzahl = 0, wenn abwesenheit_s = 0; sonst max(1, (rechenzeit_us + scheiben_budget_us − 1) / scheiben_budget_us)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| rechenzeit_us | int | ≥ 0 | calculated | Nachhol-Rechenzeit |
| scheiben_budget_us | int | wie in der vorigen Formel, Zustand Nachholen | calculated | Aus der vorigen Formel, nie 0 |

**Output Range:** 0 bis rechenzeit_us / budget_min_us, aufgerundet. 0 Scheiben heißt: sofort Live. Bei Abwesenheit über 0 und leerer Warteschlange gibt es genau eine Scheibe, die die Zeit zur Uhr springen lässt.
**Example:** (1999987 + 8667 − 1) / 8667 = 231.

The nachhol_wandzeit formula is defined as:

`nachhol_wandzeit_us = scheiben_anzahl · max(frame_us, render_us + scheiben_budget_us + reserve_us)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| scheiben_anzahl | int | ≥ 0 | calculated | Aus der vorigen Formel |
| frame_us, render_us, reserve_us | int | wie oben | calculated | Alles teilt sich den Hauptthread |
| scheiben_budget_us | int | wie oben | calculated | Budget je Scheibe |

**Output Range:** Bei 0 Scheiben 0, sonst linear in der Scheibenzahl. Nicht enthalten sind Überziehungen durch teure Einzelereignisse und Wartezeit durch den vollen Puffer. Fällige Kontrollaufträge verlängern das Nachholen um höchstens `nachweis_vorlauf_us`, weil der Hauptverlauf im Nachweis-Vorlauf nur den Anteil 1 − `vorlauf_anteil` des Budgets erhält (Regel 25); die Formel und ihr Beispiel gelten ohne fällige Aufträge.
**Example:** 231 · 16667 = 3850077 µs (3,85 s) für 48 Stunden.

The nachhol_tempo formula is defined as:

`nachhol_tempo = scheiben_budget_us · 10^9 / (max(frame_us, render_us + scheiben_budget_us + reserve_us) · max(1, q_ns))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| scheiben_budget_us | int | wie oben | calculated | Budget je Scheibe |
| frame_us, render_us, reserve_us | int | wie oben | calculated | Bildzeit wie in der Nachhol-Wandzeit; das Maximum ist nie 0 |
| q_ns | int | 0 bis 10^9 | calculated | Gegen Division durch null geschützt |

**Output Range:** Spielsekunden je Wanduhrsekunde. Da die Uhr beim Nachholen weiterläuft, wird Live nur bei einem Tempo über 1 erreicht; bei höchstens 1 endet das Nachholen nie.
**Example:** 8667 · 10^9 / (16667 · 11574) ≈ 44929 Spielsekunden je Sekunde.

The kontroll_rechenzeit formula is defined as:

`kontroll_rechenzeit_us = Σ_(j = 1 bis l, fenster_s_j > 0) (zwischenstand_us + fenster_s_j · q_ns / 1000)`, mit `l = k`, wenn k < 2, sonst `l = k + 1`

Fällige Verläufe rechnen im Nachholen zuerst im Nachweis-Vorlauf, je Öffnen höchstens `nachweis_vorlauf_us`; das verzögert den Übergang nach Live um höchstens diesen Wert. Der Rest läuft neben Live und verzögert nur das Erscheinen des Nachweises.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| k | int | 0 bis `eingriffe_nachweis_max` + `investitionen_nachweis_max` | calculated | Eingriffe mit Kontrollverlauf im Fenster, Maßnahmen und Investitionen zusammen (Regel 18) |
| l | int | 0 bis `eingriffe_nachweis_max` + `investitionen_nachweis_max` + 1 | calculated | Verläufe: je Eingriff einer, ab k = 2 zusätzlich der Verlauf ohne alle |
| fenster_s_j | int | 0 bis `fenster_max_s` (Regel 17) | calculated | Fenster, festgelegt vom Nachweis |
| zwischenstand_us | int | Platzhalter 10000, `vorläufig, Spike` | calculated | Kosten, den Zwischenstand des Besuchs zu laden |
| q_ns | int | wie oben | calculated | Rechendichte |

**Output Range:** 0 bei k = 0 oder Abwesenheit 0, sonst linear in Abwesenheit und l. Die Bauart ist begrenzt mit `fenster_max_s` = 172 800 s (Entscheidung des Nutzers nach Spike 2); gemessen mit künstlichen Ereignissen kostet das bei k = 3 und 48 Stunden 1 683 ms auf dem Referenzgerät. Mit 3 Maßnahmen und 2 Investitionen (k = 5, l = 6) sind es hochgerechnet rund 2 525 ms (1 683 · 6 / 4, nicht gemessen; Cross-Review D5).
**Example:** k = 3, 48 Stunden: l = 4, 4 · (10000 + 1999987) = 8039948 µs. Mit k = 5 (3 Maßnahmen, 2 Investitionen): l = 6, 6 · 2009987 = 12059922 µs.

The prognose_rechenzeit formula is defined as:

`prognose_rechenzeit_us = fork_us + horizont_s · q_ns / 1000`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| fork_us | int | Platzhalter 10000, `vorläufig`; gemessen 561 µs für 442 KB Ballast (Spike 2) | calculated | Zustandskopie |
| horizont_s | int | 0 bis `fenster_max_s`; das Prognose-GDD setzt 172 800 | data file | Vorausschau in Spielsekunden |
| q_ns | int | wie oben | calculated | Rechendichte |

**Output Range:** Minimum fork_us, nach oben linear. `prognose_erstanzeige_us` (100 ms) ist Wanduhr bis zur ersten Anzeige. Der größte Horizont ohne Zwischenanzeige ist `(⌊prognose_erstanzeige_us / frame_us⌋ · scheiben_budget_us − fork_us) · 1000 / q_ns`; mit 5 Bildern (⌊100000 / 16667⌋), 8667 µs je Scheibe, dem Platzhalter fork_us und q_ns = 11574 sind das 2880 s, 48 Minuten. Längere Horizonte rechnen in Zeitscheiben mit Zwischenanzeige. Die Formel gilt je Fork. Ein Prognose-Lauf mit n Kandidaten rechnet n + 1 Forks und braucht bis zu das (n + 1)-Fache (Prognose, Formel `lauf_rechenzeit`).
**Example:** horizont_s = 7200: 10000 + 83332 = 93332 µs.

The ereignis_puffer formula is defined as:

`ereignis_puffer = 0, wenn zeitraffer_us = 0; sonst min(N_e, puffer_max)`

Dazu `N_e = abwesenheit_s · ereignisse_pro_tag / 86400` und `puffer_bytes = ereignis_puffer · bytes_je_ereignis`. Ist der Puffer voll, wartet das Rechnen auf den Zeitraffer; Überspringen löst den Gegendruck.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| zeitraffer_us | int | 0 oder 2 000 000 bis 5 000 000; 0 bedeutet Überspringen | calculated | Abspieldauer des Laufs, `lauf_ms` · 1000 (Zeitraffer, Rückkehr, Logbuch, F6) |
| puffer_max | int | Platzhalter 65536, `vorläufig` | data file | Obergrenze des Puffers |
| bytes_je_ereignis | int | Platzhalter 48, `vorläufig, Spike` | constant | 6 ints in einem gepackten Array |
| ereignisse_pro_tag | int | wie oben | calculated | Siehe Nachhol-Rechenzeit |

**Output Range:** 0 bei Überspringen oder Abwesenheit 0, sonst höchstens puffer_max, das sind 3,1 MB mit den Platzhaltern.
**Example:** 48 Stunden: N_e = 52000, 2496000 Byte. 90 Tage: N_e = 2340000, begrenzt auf 65536 Ereignisse, 3145728 Byte.

## Edge Cases

Werte mit der Markierung `vorläufig, Spike` sind Platzhalter. Entscheidungen des Nutzers vom 2026-11-08: Rückfrage bei unplausibler Uhr, neue Regeldaten gelten für die ganze Abwesenheit, höchstens zwei Zwischenstände, Kommandos in Log-Reihenfolge, Indexprüfung auch im Spielerbetrieb.

**Uhr**

- **If die Uhr beim Laden oder beim Übergang von Live oder Pausiert nach Nachholen mehr als `uhr_plausibel_s` (8 640 000 s = 100 Tage, vorläufig, Spike) später als die Spielzeit ist**: Der Kern bleibt in Laden oder wechselt dorthin, ohne den Spielstand neu zu lesen, rechnet nichts und fragt, ob das angezeigte Datum stimmt. Bei Ja holt er vollständig und ohne Deckel nach; bei Nein rechnet er nicht und fragt beim nächsten Start erneut. Die Spielzeit kann nie zurück, ein falsches Datum wäre sonst endgültig.
- **If die Uhr negativ oder größer als 2^33−1 ist**: Der Kern rechnet nicht, bietet kein Ja an und meldet eine ungültige Geräteuhr. Solche Werte liegen außerhalb des Bereichs von `t`.
- **If die Uhr hinter der Spielzeit liegt**: Die Zielzeit bleibt die Spielzeit, es gibt 0 Scheiben und der Kern geht direkt nach Live. Die Spielzeit steht, bis die Uhr aufgeholt hat; Kommandos tragen die Spielzeit als Zeitstempel. Das folgt aus Regel 3.

**Tab und Abbruch**

- **If der Tab während des Rechnens versteckt wird**: Die laufende Arbeit endet am nächsten Ereignisrand, der Kern geht nach Pausiert und sichert sofort. Nachholen und Kontrollverläufe behalten ihren Fortschritt; das Nachholen setzt mit neuer Zielzeit fort. Eine laufende Prognose wird verworfen, weil sie sich auf einen veralteten Stand beziehen würde.
- **If der Tab im Nachholen geschlossen wird oder abstürzt**: Beim nächsten Start gilt der letzte gültige Spielstand, und der Kern rechnet von dort erneut. Während des Nachholens löst der Host alle `nachhol_sicherung_s` (30, vorläufig, Spike) Wanduhrsekunden eine Sicherung am Ereignisrand aus, damit lange Nachholläufe nicht von vorn beginnen.
- **If der Tab direkt nach einem Spielerkommando geschlossen wird**: Das Kommando steht bereits im Journal und wird beim Laden an seinem Log-Index erneut angewandt. KI-Kommandos entstehen dabei neu und erhalten durch den Determinismus dieselben Indizes. Spike 3 belegt: Nach der Bestätigung durch IndexedDB überstand das Kommando auf dem Referenzgerät 10 von 10 Schließvorgängen.
- **If die Bestätigung eines Journal-Eintrags ausbleibt**: Nach `journal_frist_ms` (2000, vorläufig, Spike) Wanduhr im sichtbaren Tab geht der Kern nach Pausiert, schreibt nicht mehr und meldet „Sichern hängt“; er verlässt diesen Zustand nur durch Neuladen. Je Bild zählen höchstens `frist_bild_max_ms` auf diese Frist, damit lange Bilder nicht als Ausfall des Speichers gelten; bei langen Bildern erscheint ein echter Ausfall deshalb später (Entscheidung des Nutzers 2026-12-22). Ob das Kommando gilt, entscheidet beim Laden das Journal, so wird nie ein falscher Stand gemeldet. Läuft der Rückstand beim Warten über `live_rueckstand_max_s`, wirkt das bestätigte Kommando zuerst; erst danach wechselt der Kern nach Nachholen.
- **If der Tab in einem Kontrollverlauf oder einer Prognose geschlossen wird**: Die Prognose ist verloren. Der Kontrollverlauf startet neu ab seinem Zwischenstand; ein Versuchszähler im Spielstand begrenzt das auf `kontroll_versuche_max` (3, vorläufig, Spike) Versuche, danach gilt das Ergebnis als „nicht ermittelt“. So kann ein Verlauf, der immer wieder abbricht, nicht endlos Rechenzeit kosten.
- **If der Host den Zustand `gedrosselt` meldet**: Am nächsten Ereignisrand stellt der Kern Nachweis-Vorlauf und Kontrollverläufe zurück. Sie behalten ihren Fortschritt im Speicher, und der Versuchszähler bleibt unverändert; der Nachweis zeigt so lange „wird gerechnet“. Hauptverlauf und Prognose laufen weiter. Endet `gedrosselt`, rechnen die Aufträge an ihrem Stand weiter. Kontrollverläufe rechnen ohnehin nur bei sichtbarem Tab, weil ein versteckter Tab den Kern pausiert.
- **If ein zweiter Tab denselben Spielstand öffnet**: Der neue Tab beansprucht beim Laden die nächsthöhere Generation (Regel 26) und gewinnt damit. Findet ein Tab eine höhere Generation als seine eigene, schreibt er nicht mehr, geht nach Pausiert, verlässt diesen Zustand nur durch Neuladen und meldet, dass das Spiel woanders geöffnet ist. Das gilt auch für Journal-Einträge: In derselben Transaktion wie den Eintrag prüft der Tab die Generation, ein Kommando bei höherer Generation wird mit `nicht_gesichert` abgelehnt und wirkt nicht.

**Spielstand und Regeldaten**

- **If die Schema-Version neuer ist als der Build oder eine Migration scheitert**: Der Kern bleibt in Laden, der Spielstand bleibt unverändert, und die UI zeigt „Bitte aktualisieren“ beziehungsweise eine Fehlermeldung mit Export. Migrationen laufen auf einer Kopie. Scheitert ein einziger Systemschlüssel, scheitert der ganze Ladevorgang, weil ein teilweise geladener Zustand die Determinismusgarantie bricht.
- **If ein Spielstandplatz beschädigt ist**: Es gibt zwei abwechselnd beschriebene Plätze mit je einer Datenprüfsumme; es gilt der neueste gültige. Sind beide ungültig, bleibt der Kern in Laden, überschreibt nichts und legt eine neue Welt nur nach ausdrücklicher Bestätigung an.
- **If das Schreiben eines Spielstands fehlschlägt**: Der andere Platz bleibt erhalten, das Spiel läuft weiter, und am nächsten Sicherungspunkt (Tab versteckt, Ende des Nachholens, Takt aus dem Spielstand-GDD) wird erneut geschrieben. „Tab versteckt“ ist nur ein zusätzlicher Versuch: In Spike 3 blieb auf dem Referenzgerät kein Schreibvorgang aus `pagehide` erhalten (0 von 68) und nur 8 von 74 aus `visibilitychange`; Journal-Einträge, Generation, `zuletzt_aktiv` und die Zielzeit eines endenden Fensters sind deshalb vorher bestätigt (Regel 26). Die UI zeigt „nicht gesichert“, bis ein Schreibvorgang gelingt. Scheitert dagegen ein Journal-Eintrag, wird das Kommando mit `nicht_gesichert` abgelehnt und wirkt nicht.
- **If beim Laden andere Regeldaten vorliegen als beim Sichern**: Die neue Version gilt ab der gespeicherten Spielzeit für die ganze Abwesenheit. Zwischenstände und offene Kontrollverläufe werden verworfen, die betroffenen Eingriffe erhalten „nicht ermittelt (Regeländerung)“. Bei geänderten Phasen erhält die Warteschlange neue Schlüssel. Entfällt eine Ereignisart ohne Migration, gilt das als gescheiterte Migration. Unter neuen Regeldaten können KI-Kommandos andere Log-Indizes erhalten; Journal-Einträge wirken dann zu ihrem Zeitstempel als Letzte ihrer Sekunde in Journal-Reihenfolge und erhalten neue Log-Indizes. Ein dadurch ungültiges Kommando wird verworfen, der Fehlerzähler bleibt unverändert, und sein Eingriff lautet „nicht ermittelt (Regeländerung)“. Alte Regeldaten mitzuliefern würde Paketgröße und Tests mit jedem Deploy wachsen lassen.
- **If eine Klasse-B-Datei die Grenzen der Nachweis-Kontingente verletzt**: Gilt nicht `eingriffe_nachweis_max` + `investitionen_nachweis_max` ≤ 5, `eingriffe_nachweis_max` ≥ 2 und `investitionen_nachweis_max` ≥ 1, wird die ganze Datei abgelehnt. Es gelten die Vorgaben, und der Host schreibt einen Protokolleintrag. Prüfsumme und Zwischenstände bleiben unberührt, weil Klasse B nicht zum Zustand gehört. So laufen je Fenster nie mehr als 6 Kontrollverläufe.

**Zufall, Puffer und Grenzen**

- **If ein Tripel aus Quelle, Ereignisart und Index erneut benutzt wird**: Die Ziehung liefert denselben Wert, der Fehlerzähler steigt um 1. Erkannt wird das, weil der Index je Quelle und Ereignisart streng steigen muss; das gilt auch im Spielerbetrieb.
- **If der Ereignispuffer voll ist und der Spieler überspringt**: Der Abnehmer meldet sich ab, der Puffer wird geleert, der Gegendruck endet, das Rechnen läuft weiter. Gegendruck gibt es nur bei einem angemeldeten Abnehmer, headless also nie. Zusammenfassungen für das Logbuch entstehen unabhängig vom Puffer. Im Lauf des Zeitraffers tritt ein voller Puffer wegen der Rechengrenze (Regel 24) nicht ein; der Gegendruck bleibt als Sicherung.
- **If der Zeitraffer den Puffer leergespielt hat und das Rechnen noch läuft**: Der Zeitraffer wartet auf die nächste Scheibe und erfindet keine Ereignisse.
- **If die Höchstzahl an Ereignissen je Spielsekunde (`ereignisse_je_sekunde_max`, 7 000, vorläufig, Spike) überschritten wird**: Überzählige Ereignisse wandern mit unveränderter Phase, Quelle und Nummer in die nächste Sekunde, der Fehlerzähler steigt je Verschiebung um 1. Der Sekundenzähler liegt im Zustand, Kommandos zählen nicht mit.
- **If ein Wert seinen Bereich verlässt**: Ein Ereignis mit `t` über 2^33−1 wird nicht geplant. Sind `quelle`, `nummer` oder der Zähler eines Bewegungsobjekts erschöpft, entsteht weder Objekt noch Ereignis, und der Fehlerzähler steigt. Ist der Log-Index erschöpft, wird das Kommando abgelehnt. Würde ein KI-Kommando ein Stammobjekt in einem erschöpften Bereich 1 anlegen, lehnt `kommando_pruefen` es mit `quelle_erschoepft` ab; dieser Grund kommt zuletzt, nach allen Gründen des zuständigen Systems, denn vorgemerkt wird nur ein sonst annehmbares Kommando (Regel 11); es steht nicht im Log, der Fehlerzähler bleibt unverändert (KI-Reederei, Edge Cases; Entscheidung des Nutzers, 2026-11-16). Ein Zufallsindex über 2^32−1 wird maskiert und erhöht den Fehlerzähler; ein zusätzlicher Indexverstoß zählt getrennt. Eine Phase außerhalb von 0 bis 254 lässt die Regeldaten beim Laden scheitern. Bei Spielzeit 2^33−1 steht die Zeit.
- **If es keine Ereignisse gibt oder die Abwesenheit 0 ist**: Bei Abwesenheit 0 gibt es 0 Scheiben, und der Kern geht sofort nach Live. Bei Abwesenheit über 0 und leerer Warteschlange springt eine Scheibe zur Uhr. Der Puffer ist leer, der Zeitraffer endet sofort, die Prüfsumme bleibt gültig.

**Kommandos und Kontrollverläufe**

- **If ein Spielerkommando in Live eintrifft und die Spielzeit nicht der Uhr entspricht**: Bei einem Rückstand bis `live_rueckstand_max_s` (5, vorläufig, Spike) laufen erst die fälligen Ereignisse, dann wirkt das Kommando mit der neuen Spielzeit. Bei größerem Rückstand wechselt der Kern nach Nachholen und lehnt mit dem Grund `nicht_live` ab. Außerhalb von Live gilt dieselbe Ablehnung; ein Kommando wird nie vorgemerkt.
- **If zwei Kommandos in derselben Spielsekunde eintreffen**: Sie wirken in Log-Reihenfolge, das zweite sieht das Ergebnis des ersten. Geplante Folgeereignisse liegen frühestens in der nächsten Sekunde.
- **If ein Kommando abgelehnt wird**: Es kommt nicht ins Log und verbraucht keinen Log-Index. Ist ein geloggtes Kommando nur im Kontrollverlauf ungültig, wird es dort abgelehnt, der Fehlerzähler bleibt unverändert, und die Wirkung fließt in das Ergebnis ein.
- **If ein Kontrollverlauf noch läuft, wenn ein neuer Besuch beginnt**: Eingriffe des neuen Besuchs wirken nicht auf ihn, weil sein Fenster spätestens beim ersten Eingriff des neuen Besuchs endet (Regel 17). Der älteste Auftrag rechnet zuerst, im Nachholen im Nachweis-Vorlauf, sonst mit dem Restbudget neben Live. Endet der Besuch, weil der Tab versteckt wird, behält der Auftrag seinen Fortschritt. Wird der Tab geschlossen oder stürzt er ab, startet der Auftrag beim nächsten Besuch neu ab seinem Zwischenstand und zählt einen Versuch (Edge Case „Tab in einem Kontrollverlauf oder einer Prognose geschlossen“). Es gibt höchstens `zwischenstand_max` (2, vorläufig, Spike) Zwischenstände; bei einem weiteren gilt der älteste Auftrag als „nicht ermittelt“.
- **If der Zwischenstand eines Eingriffs auch nach der Neuanlage aus der Wiedergabe (Regel 17) fehlt**: Der Eingriff wirkt normal, sein Ergebnis lautet „nicht ermittelt“. Eine Schätzung gibt es nicht, weil der Nachweis nur echte Differenzen zeigen darf.
- **If ein Fenster mehr als `eingriffe_nachweis_max` (3, vorläufig, Spike) Maßnahmen oder mehr als `investitionen_nachweis_max` (2, vorläufig, Spike) Investitionen mit ID enthält**: Alle Eingriffe wirken normal. Für die späteren derselben Art läuft kein Kontrollverlauf (Regel 18), ihr Ergebnis lautet „nicht ermittelt“, und im Rest „Zusammenspiel/Markt“ steckt auch ihre Wirkung. Das Konzept erlaubt Planen jederzeit, eine Sperre wäre ein Bruch.
- **If eine Entität ohne gültigen Besitzer angelegt werden soll**: Sie wird nicht angelegt, der Fehlerzähler steigt um 1. Besitz ist Teil jeder Zuordnung und darf nicht fehlen.
- **If der Fehlerzähler größer als 0 ist**: Die Simulation läuft unverändert weiter, der Spieler sieht keine Meldung. Der Zähler wird gespeichert, gehört zur Prüfsumme und sättigt bei 2^63−1. Der Host protokolliert Art und Schlüssel des ersten Fehlers lokal; Forks zählen eigenständig. Im Golden-Run und im Standardszenario der CI gilt jeder Wert von E über 0 als Fehlschlag, ebenso jeder Wert über 0 im eigenen Fehlerzähler eines Systems, etwa im Zähler F der Ereignisse. Ein System-Zähler zählt nicht zusätzlich in E. Golden-Run-Bericht und CI melden E und alle System-Zähler einzeln. Tests, die einen Zähler absichtlich erhöhen, sind ausgenommen.

## Dependencies

Der Kern hängt von keinem anderen GDD-System ab; er läuft headless aus Seed und Regeldaten. Alle unten genannten GDDs sind Approved; ihre Schnittstellen sind dort festgelegt. Jedes dieser GDDs muss den Simulationskern als Abhängigkeit nennen. `Weltdaten` gehört nicht dazu: Der Kern kennt keine Häfen oder Distanzen, das tun die Systeme, die ihn nutzen. Die Regeldaten der Weltdaten versioniert der Kern als Teil der Regeldaten mit; ihren Inhalt prüft er nicht, das tut der Lader der Weltdaten vor dem Laden des Kerns (`design/gdd/weltdaten.md`, Regel 13).

**Eingänge von außen (kein eigenes System)**

| Eingang | Liefert | Art |
| ---- | ---- | ---- |
| Host: Uhr | UTC-Sekunden, injiziert (Regel 2) | hart |
| Host: Sichtbarkeit | Tab sichtbar oder versteckt; fehlt headless, dann gibt es kein Pausiert | weich |
| Host: Zeitscheiben-Budget | Ende der Scheibe; ohne Einfluss auf den Zustand (Regel 21) | weich |
| Host: Drosselzustand | `gedrosselt`, wenn der gemessene Durchsatz deutlich unter dem besten Wert des Besuchs liegt oder, wo der Browser den Akku meldet, der Akkustand unter der Grenze liegt und nicht geladen wird; ohne Einfluss auf den Zustand, stellt nur Nachweis-Vorlauf und Kontrollverläufe zurück (Regel 25); headless liefert ein Fake den Wert | weich |
| Host: Speicher über `SpeicherPort` | Schreiben von Plätzen, Journal und kleinen Einträgen, asynchron mit der Antwort bestätigt oder gescheitert (Regeln 11, 26); der Kern definiert den Port, der Spielstand setzt ihn um, der Host verdrahtet beide beim Start; headless tritt ein Fake-Speicher an seine Stelle | hart; „hart“ meint den Port, nicht das Modul |
| Systeme beim Start | Ereignisarten, Phasen, Zustandsschlüssel; ohne sie läuft nur die leere Warteschlange | weich |

**Systeme, die hart vom Kern abhängen**

| System | Nutzt | Gibt zurück |
| ---- | ---- | ---- |
| Liniennetz und Takt, Fracht und Nachfrage, Schiffe und Reisen, Engpass und Grundsätze, Wirtschaft und Abrechnung, Investitionen und Netzstile, Ereignisse (klein) | Zeit, Terminkalender, Zufall, Besitzer, Snapshot; Kommandos ihrer eigenen Arten zur wirkungsfreien Prüfung und zur Wirkung | Ereignisarten, Phasen, Zustand je Schlüssel, Lesesichten; Ereignisse zusätzlich einen eigenen Fehlerzähler. Diese Systeme besitzen ihre Kommandoarten, senden aber selbst keine Kommandos |
| Brennpunkte und Maßnahmen | `kommando_pruefen` mit Ablehnungsgrund, Eingriffs-IDs, Log des laufenden Besuchs über die Log-Lesesicht, Meldung über angenommene Kommandos | Kandidaten für Maßnahmen an die Entscheidungs-Oberfläche, die sie als Kommandos sendet; selbst sendet das System nicht |
| Entscheidungs-Oberfläche | `KommandoPort` für alle Spielerkommandos, `kommando_pruefen` beim Öffnen und bei jedem neuen Snapshot, Kern-Status über `LesesichtPort.kern_status()`, Lesesichten | Spielerkommandos |
| KI-Reederei | Ereignis `ki_zug` in Phase 60, Kommando-Schnittstelle im Kern, Besitzer, eingeschränkte Lesesichten (KI-Reederei Regel 11) | Zustand `ki`; höchstens ein Kommando je Zug, mit Eingriffs-ID 0 und ohne Journal; in Kontrollverläufen neu berechnet; der Zug wird nicht vorsorglich geteilt; liegt `ki_zug_us` über `c_max_us`, ist das ein Befund für `technical-director` |
| Prognose | Fork, auf Wunsch mit Ersatz-Seed (Regel 25); Lesesichten nur im eigenen Fork | Kommandos nur über die Kommando-Schnittstelle des eigenen Forks, nie in den Hauptverlauf |
| Nachweis | Kontrollverlauf, den der Kern selbst abspielt, Log über die Log-Lesesicht, Eingriffs-IDs, Meldung über angenommene Kommandos mit gezahltem Betrag, Status „nicht ermittelt“ | Wert und Fenster, Ende nach Regel 17; sendet keine Kommandos |
| Spielstand | Schreibaufträge über `SpeicherPort` (Zustand je Schlüssel, Seed, Log, Journal), Vorgaben aus Regel 26; der Kern definiert den Port, der Spielstand setzt ihn um, der Host verdrahtet beide | geladener Zustand, Schreibstatus (Bestätigung oder Scheitern), Meldung „nicht gesichert“ in der eigenen Lesesicht, Antwort auf die Uhr-Rückfrage |
| Zeitraffer, Rückkehr, Logbuch | `EreignisstromPort`: Ereignisstrom, An- und Abmeldung als Abnehmer; Zusammenfassungen | `t_lauf` über denselben Port als Rechengrenze (Regel 24), `zeitraffer_us`; der Kern hängt nicht vom Zeitraffer ab, jeder Abnehmer kann `t_lauf` melden |
| Test-Messung | Signal „Öffnen“ (Regel 17, `besuch_pause_s`); Kommando-Log und Zähler über die Log-Lesesicht `LesesichtPort.log_lesen` | nichts; sie sendet nie ein Kommando |
| Reederei-Identität | Anlage der Welt mit Gründungsparametern; Zustandsschlüssel `identitaet` in der Prüfsumme (Regel 26) | Abschnitt `identitaet` |
| Einstieg (indirekt) | Vorlauf der Gründung vor Live (hart für die Eröffnung), Kern-Status (Live, Nachholen) und Uhr-Rückfrage über `LesesichtPort.kern_status()` (Einstieg Regel 9, Edge Cases) | nichts |
| Gemeinsame Welt (Full Vision) | geteilte Welt, Besitzer | offen |

**Keine Kern-Interna:** Karte und Netzdarstellung sowie Entscheidungs-Oberfläche lesen keinen Kernzustand direkt (Entscheidung des Nutzers, 2026-11-08). Sie nutzen unveränderliche Lesesichten über `LesesichtPort`, die die Fachsysteme aus dem Snapshot anbieten; jedes Fachsystem-GDD muss seine Lesesicht festlegen. Die Entscheidungs-Oberfläche sendet Spielerkommandos über `KommandoPort` und liest den Kern-Status (Laden, Nachholen, Live, Pausiert und Gründe wie „Sichern hängt“ oder „woanders geöffnet“) über `LesesichtPort.kern_status()`. Meldungen, die dem Spielstand gehören, etwa „nicht gesichert“, liest sie über die Lesesicht des Spielstands. Welcher Bildschirm eine Meldung zeigt, legen die GDDs von Entscheidungs-Oberfläche, Spielstand und Einstieg fest.

## Tuning Knobs

Werte mit der Markierung `vorläufig, Spike` sind Platzhalter, die die Spikes vom 2026-11-09 nicht gemessen haben; sie werden mit echten Systemen gemessen. „Gerechnet“ heißt, die Spanne folgt aus den Formeln mit Platzhaltern und wird nach der Messung mit echten Systemen neu gerechnet; „geschätzt“ ist ein Urteil ohne Messung. **Klasse A** ändert Zustand oder Prüfsumme: Solche Werte stehen in den Regeldaten, eine Änderung braucht eine neue Regeldaten-Version. **Klasse B** betrifft nur Rechenzeit, Speicher, Annahme oder Anzeige: Diese Werte stehen in einer eigenen Datei außerhalb der Regeldaten-Version, damit eine Änderung keine Zwischenstände verwirft.

| Name | Wert | Sichere Spanne | Zu hoch | Zu niedrig | Klasse |
| ---- | ---- | ---- | ---- | ---- | ---- |
| `ereignisse_je_sekunde_max` | 7 000, vorläufig, Spike | geschätzt mindestens das Doppelte der gemessenen Spitze; gerechnet höchstens 68 400 | Kein Schutz vor Endlosläufen | Erlaubte Spitzen werden verschoben, CI schlägt an | A, vor dem ersten Golden-Run festlegen |
| `phase` je Ereignisart | offen, legen die Systeme fest | gerechnet 0 bis 254 | Reihenfolge innerhalb der Sekunde kippt | Reihenfolge innerhalb der Sekunde kippt | A |
| `skala` je Größe | offen, legen die Systeme fest | gerechnet 1, 100, 1000 oder 10 000 | Frühere Sättigung | Rundungsverlust | A, mit Migration |
| `uhr_plausibel_s` | 8 640 000, vorläufig, Spike | geschätzt 1 209 600 bis 31 536 000 | Falsches Datum wird endgültig | Rückfragen bei echten Pausen | B |
| `nachhol_sicherung_s` | 30, vorläufig, Spike | geschätzt 10 bis 60 | Mehr Verlust bei Absturz | Schreiblast | B |
| `journal_frist_ms` | 2000, vorläufig, Spike | geschätzt 500 bis 10 000; gemessen im Mittel 2,44 ms je Eintrag (Spike 3) | Ein Hänger dauert lange | Neuladen schon bei kurzen Aussetzern | B |
| `frist_bild_max_ms` | 100, vorläufig (Entscheidung des Nutzers 2026-12-22) | geschätzt 50 bis 250 | Ein echter Ausfall erscheint bei langen Bildern später | Lange Bilder gelten als Ausfall, die Sperre kommt ohne Grund | B |
| `live_rueckstand_max_s` | 5, vorläufig, Spike | gerechnet mindestens 1; geschätzt höchstens 30 | Stau vor dem Kommando | Ablehnung `nicht_live` schon bei Rucklern | B, die Wiedergabe liest das Log |
| `zwischenstand_max` | 2, vorläufig, Spike | gerechnet mindestens 1; geschätzt höchstens 4 | Speicher | Ältere Aufträge „nicht ermittelt“ | B |
| `kontroll_versuche_max` | 3, vorläufig, Spike | gerechnet mindestens 1; geschätzt höchstens 5 | Rechenzeit | Ein Absturz kostet das Ergebnis | B |
| `eingriffe_nachweis_max` | 3, vorläufig, Spike; zählt nur Maßnahmen, Investitionen mit ID zählen in `investitionen_nachweis_max` (Regel 18; Cross-Review D5) | gerechnet mindestens 2, sonst fehlt der Rest; geschätzt höchstens 4, weil `investitionen_nachweis_max` mindestens 1 ist und beide zusammen höchstens 5 sind | Rechenzeit wächst linear | Mehr Maßnahmen „nicht ermittelt“ | B |
| `investitionen_nachweis_max` | 2, vorläufig, Spike (Entscheidung des Nutzers, 2026-11-22, Cross-Review D5); deckt den häufigen Fall „Linie und Kai im selben Besuch“; die zwei Verläufe mehr kosten hochgerechnet rund 840 ms über 48 Stunden und verzögern das Erscheinen des Nachweises, der so lange „Nachweis wird gerechnet“ zeigt; rechnen sie im Nachweis-Vorlauf, verzögern sie auch den Übergang nach Live, zusammen mit allen fälligen Verläufen um höchstens `nachweis_vorlauf_us` (Nachweis, Zustand Wird gerechnet); keine Frist wartet darauf | gerechnet mindestens 1, denn 0 nähme jeder Investition den eigenen Nachweis (Investitionen und Netzstile Regel 7); geschätzt höchstens 3, zusammen mit `eingriffe_nachweis_max` höchstens 5 | Rechenzeit wächst linear, je Platz ein Verlauf mehr | Mehr Investitionen „nicht ermittelt“ | B |
| `fenster_max_s` | 172 800, Entscheidung des Nutzers nach Spike 2; das Nachweis-GDD übernimmt den Wert | gemessen 14 400 (142 ms) und 172 800 (1 683 ms), 3 Eingriffe, künstliche Ereignisse | Rechenzeit | Spätere Wirkung fehlt im Ergebnis | B |
| `besuch_pause_s` | 300, vorläufig, Spike | geschätzt 60 bis 1800 | Lange Pausen bleiben ein Besuch, Fenster werden zu lang | Ein kurzer Tabwechsel beendet den Besuch | B |
| `fenster_min_s` | 21 600 (6 h), festgelegt im Nachweis-GDD (Entscheidung des Nutzers, Nachzug 2026-11-14) | geschätzt 3600 bis 43 200; Nachweis-GDD legt fest | Nachweis erscheint erst viele Besuche später | Fenster endet vor der Wirkung, Ergebnis nahe 0 | B |
| `zuletzt_aktiv_takt_s` | 60, vorläufig, Spike | gerechnet unter `besuch_pause_s`; geschätzt 15 bis 120 | Ein kurzer Reload zählt als Öffnen | Schreiblast | B |
| `reserve_us` | 2000, vorläufig, Spike | geschätzt 1000 bis 4000 | Scheibe schrumpft | Bilder überziehen | B |
| `budget_min_us` | 2000, vorläufig, Spike | gerechnet 386 bis 8667 | Bilder überziehen | Nachholtempo nähert sich 1 | B |
| `budget_max_us` | 10 000, vorläufig, Spike | gerechnet 8667 bis 25 333 | Wirkungslos | Drosselt 60 Hz | B |
| `nachhol_bild_teiler` | 3, vorläufig (Entscheidung des Nutzers 2026-12-22); gilt nur im Zustand Nachholen | geschätzt 2 bis 6 | Nachholen dauert auf langsamen Geräten länger | Bilder werden während des Nachholens länger | B |
| `nachhol_bild_max_us` | 150 000, vorläufig (Entscheidung des Nutzers 2026-12-22); gilt nur im Zustand Nachholen | geschätzt 50 000 bis 250 000 | Ein Bild kommt mit einem teuren Ereignis über `sichtbar_luecke_ms`; der Host hält die Seite dann für versteckt | Nachholen dauert auf langsamen Geräten länger | B |
| `c_max_us` | 2000, vorläufig, Spike | geschätzt höchstens `reserve_us` | Einzelereignis überzieht das Bild | Systeme müssen unnötig teilen | B |
| `puffer_max` | 65 536, vorläufig | gerechnet mindestens 52 000; geschätzt höchstens 131 072 | Speicher | Früher Gegendruck | B |
| `zeitraffer_us` | kein eigener Wert: `lauf_ms` · 1000 (Zeitraffer, Rückkehr, Logbuch, F6) | 2 000 000 bis 5 000 000, gestellt über `lauf_min_ms` und `lauf_max_ms` im Zeitraffer | Läufer hält seltener, Lauf dauert länger | Läufer hält früher (Zeitraffer F5) | B |
| `horizont_s` | 172 800, gesetzt vom Prognose-GDD (gleich `fenster_max_s`) | ohne Zwischenanzeige höchstens 2880 (Formel `prognose_rechenzeit`), darüber in Zeitscheiben mit Zwischenanzeige | Erste Anzeige über Budget | Prognose zu kurz | B |
| `nachhol_budget_us` | 2 000 000, durch Spike 2 gestützt | Kern allein gemessen 414 000 mit künstlichen Ereignissen | Öffnen wird träge | Ereigniskosten unerreichbar | B |
| `prognose_erstanzeige_us` | 100 000, durch Spike 2 gestützt | Kern allein gemessen 7 000 ± 1 000 mit künstlichen Ereignissen | Prognose wird träge | Horizont schrumpft | B |
| `nachweis_vorlauf_us` | 2 000 000, vorläufig bis Prüfpunkt A; Wanduhr je Öffnen für den Nachweis-Vorlauf (Regel 25) | geschätzt 0 bis 5 000 000; 0 schaltet den Vorlauf ab | Live kommt nach dem Öffnen bis zu diesem Wert später | Ergebnisse fälliger Aufträge erscheinen erst nach Live; mehr Neustarts, wenn der Tab vorher geschlossen wird | B |
| `vorlauf_anteil` | 50 %, vorläufig bis Prüfpunkt A; gilt nur im Zustand Nachholen | geschätzt 25 bis 75 % | Der Hauptverlauf holt langsamer nach, der Zeitraffer hält öfter | Der Vorlauf braucht mehr Durchläufe, Ergebnisse sind beim Übergang nach Live seltener fertig | B |
| `kodier_anteil` | 25 %, vorläufig; Anteil des Durchlaufbudgets, den das Kodieren eines Platzes in Scheiben in Live und Nachholen behält (Regel 25) | 1 bis 100 | Zu klein: der Platz wird spät fertig, und ein Absturz davor kostet den neuen Platz; zu groß: Prognose und Hauptverlauf rechnen langsamer |
| `kontroll_anteil_min` | 25 %, vorläufig bis Prüfpunkt A; gilt nur in Live nach der ersten Anzeige der Prognose | geschätzt 10 bis 50 % | Die Prognose wird um bis zu diesen Anteil langsamer | Der Nachweis bleibt während langen Planens auf „wird gerechnet“ | B |

**Zusammenhänge**

- `budget_max_us` und `frame_us`: Bei 60 Hz ergibt die Formel 8667, der Deckel ist dort wirkungslos und greift erst bei 30 Hz.
- `nachhol_bild_teiler` und `nachhol_bild_max_us`: Bei 60 Hz ergibt der Teil 5555 und bleibt unter dem gewöhnlichen Budget; schnelle Geräte rechnen wie zuvor. Sie ändern nur, wie viele Ereignisse ein Bild rechnet, nie das Ergebnis.
- `budget_min_us` und `reserve_us`: Bei 120 Hz klemmt das Budget von 333 auf 2000. Die Reserve zählt dann nicht mehr, jedes Bild überzieht.
- `ereignisse_je_sekunde_max` und `live_rueckstand_max_s`: Die Höchstzahl darf `live_rueckstand_max_s · 10^6 · scheiben_budget_us / (frame_us · c_e_us)` nicht übersteigen, gerechnet rund 68 400, sonst fällt der Kern schon bei einer vollen Sekunde aus Live. Die Höchstzahl schützt vor Endlosläufen und ist keine Budgetgrenze: Tempo über 1 erlaubt bei 38 µs dauerhaft nur rund 13 680 Ereignisse je Sekunde.
- `puffer_max` und `zeitraffer_us`: Wegen der Rechengrenze (Regel 24) hält der Puffer im Lauf nur Ereignisse bis `t_lauf` plus eine Scheibe und wird dort nicht voll. Ab rund 2,6 Tagen Abwesenheit rechnet das Nachholen länger als der längste Lauf von 5 Sekunden; dann hält der Läufer (Zeitraffer F5).
- `zwischenstand_max`, `kontroll_versuche_max`, `eingriffe_nachweis_max` und `investitionen_nachweis_max`: Die Faktoren multiplizieren sich. 2 Besuche mit 6 Verläufen (3 Maßnahmen, 2 Investitionen, der Verlauf ohne alle), je 2 Sekunden und 3 Versuchen ergeben im schlimmsten Fall 72 Sekunden Rechenzeit je 48 Stunden Abwesenheit; mit nur einer gemeinsamen Grenze von 3 waren es 48 Sekunden. Die Summe beider Grenzen bleibt höchstens 5, damit je Fenster höchstens 6 Verläufe laufen; so viele ließ schon die Schätzung für `eingriffe_nachweis_max` allein zu. Fällige Verläufe rechnen zuerst im Nachweis-Vorlauf während des Nachholens und verzögern den Übergang nach Live um höchstens `nachweis_vorlauf_us`. Was dann noch offen ist, rechnet neben Live und verzögert nur das Erscheinen des Nachweises. Gerechnet wird nur bei sichtbarem Tab und ohne Drosselung; die 72 Sekunden verteilen sich auf diese Zeiten.
- `nachhol_sicherung_s` und `uhr_plausibel_s`: Die Sicherung greift erst ab rund 15,6 Tagen Abwesenheit; 100 Tage kosten rund 100 Sekunden Rechnen und 192 Sekunden Wanduhr.
- `vorlauf_anteil` und `kontroll_anteil_min`: `vorlauf_anteil` gilt nur im Nachholen, `kontroll_anteil_min` nur in Live; sie wirken nie gleichzeitig, eine Summengrenze ist nicht nötig. Beide und `nachweis_vorlauf_us` werden gesetzt, sobald Prüfpunkt A die Laufzeit der Prognose und die Kosten eines Kontrollverlaufs gemessen hat.

**Keine Stellschrauben:** Messgrößen sind `ereignisse_pro_tag`, `c_e_us`, `frame_us`, `render_us`, `zwischenstand_us` und `fork_us`. Fest bleiben P_1, P_2, c1, c2, die Murmur-Konstanten, B_1, B_2, die Bitbreiten, Phase 255, Kommando-Quelle 0, die Sättigung bei 2^63−1 und `bytes_je_ereignis`. Die Nummer `ereignisart` ist eine ID; eine Änderung mischt alle Ziehungen neu.

## Visual/Audio Requirements

Der Kern zeigt nichts und spielt nichts ab. Seine einzigen Ausgaben sind Snapshot, Ereignisstrom und Status. Bild und Ton entstehen in Zeitraffer, Rückkehr, Logbuch, Karte und Netzdarstellung sowie Audio. Der Kern stellt keine Asset-Anforderungen.

## Game Feel

Der Kern hat kein eigenes Spielgefühl. Er beeinflusst es an drei Stellen, deren Zielwerte in den Tuning Knobs stehen und vorläufig sind:

- **Flüssiges Bild:** Rechnen darf ein Bild höchstens um `c_max_us` überziehen (`scheiben_budget`). Im Zustand Nachholen darf Rechnen auf langsamen Geräten bis zu einem Drittel der Bildzeit belegen, höchstens `nachhol_bild_max_us`, damit das Netz früher Live ist (Entscheidung des Nutzers 2026-12-22).
- **Öffnen:** 48 Stunden Abwesenheit kosten höchstens `nachhol_budget_us` Rechenzeit; der Zeitraffer beginnt schon ab der ersten fertigen Scheibe. Fällige Kontrollverläufe im Nachweis-Vorlauf verlängern den Weg nach Live um höchstens `nachweis_vorlauf_us`; dafür steht ihr Ergebnis beim Übergang nach Live meist schon fest.
- **Eingriff:** In Live wirkt ein angenommenes Kommando, sobald sein Journal-Eintrag bestätigt ist; Spike 3 misst im Mittel 2,44 ms bis zur Bestätigung (100 Transaktionen, Referenzgerät). Eine Ablehnung aus der Prüfung kommt mit Grund sofort zurück.

## UI Requirements

Der Kern besitzt keine Oberfläche. Er liefert die folgenden Meldungen. Den Kern-Status mit Zustand und Grund, etwa „Sichern hängt“ oder „woanders geöffnet“, liest die Entscheidungs-Oberfläche über `LesesichtPort.kern_status()`; Meldungen des Spielstands wie „nicht gesichert“ kommen über dessen Lesesicht, Ergebnisse über den Nachweis; `nicht_live` geht an das System, das das Kommando gab, der Nachholfortschritt an den Zeitraffer. Texte und Layout sind vorläufig und gehören in die UX-Spezifikation.

| Meldung | Zustand | Inhalt | Aktion |
| ---- | ---- | ---- | ---- |
| Uhr unplausibel | Laden | Angezeigtes Datum, Frage, ob es stimmt | Ja oder Nein |
| Ungültige Geräteuhr | Laden | Hinweis auf die Geräteuhr | keine, es gibt kein Ja |
| Bitte aktualisieren | Laden | Spielstand ist neuer als der Build | Neu laden |
| Migration gescheitert | Laden | Fehlermeldung, Spielstand unverändert | Export |
| Beide Spielstandplätze ungültig | Laden | Nichts wurde überschrieben | Neue Welt nur nach Bestätigung |
| Nicht gesichert | Live | Dauerhinweis bis zum nächsten erfolgreichen Schreiben | keine |
| Woanders geöffnet | Pausiert | Dieser Tab schreibt nicht mehr | Neu laden |
| Ablehnung `nicht_live` | außerhalb von Live | Grund der Ablehnung | keine, nichts wird vorgemerkt |
| Ablehnung `nicht_gesichert` | Live | Das Kommando wurde nicht gesichert und wirkt nicht | erneut versuchen |
| Ablehnung `wartet_auf_sicherung` | Live | Das vorige Kommando wird noch gesichert | erneut versuchen |
| Sichern hängt | Pausiert | Die Bestätigung blieb aus; ob das Kommando gilt, zeigt sich nach dem Neuladen | Neu laden |
| Nachholfortschritt | Nachholen | Spielzeit gegenüber Zielzeit; Überspringen wartet auf das Rechen-Ende | Überspringen, geregelt im Zeitraffer-GDD |
| Ergebnis „nicht ermittelt“ | Nachweis | Anstelle des Werts, bei Regeländerung mit diesem Grund; nie eine Schätzung | keine |

Ein Fehlerzähler über 0 erzeugt keine Spielermeldung.

## Cross-References

Die genannten GDDs außer `game-concept.md` und `systems-index.md` existieren noch nicht. Beim Schreiben müssen sie ihren Teil bestätigen.

| Dieses GDD | Bezieht sich auf | Inhalt | Status |
| ---- | ---- | ---- | ---- |
| Regel 20, Formeln, `nachhol_budget_us` | `design/gdd/game-concept.md` | Budget „48 Stunden unter 2 Sekunden“ als Rechenzeit | vorhanden |
| Säulen 1, 3, 4; Edge Case Eingriffe | `design/gdd/game-concept.md` | Säulen, „Planen ist nie gesperrt“ | vorhanden |
| Verträge zu Fork und Headless; das Tag-Schema ist entfallen (Entscheidung des Nutzers, 2026-11-23) | `design/gdd/systems-index.md` | Verträge aus TD-PHASE-GATE, Schichten | vorhanden |
| Regeln 17 und 18, `fenster_max_s` | Nachweis | Wert und Fenster; Ende des Fensters und `fenster_min_s` nach Regel 17 | offen |
| Regeln 25 und 26, `horizont_s` | Prognose | Fork mit Ersatz-Seed, `ART_PROGNOSE_SEED`, Horizont 172 800, Zwischenanzeige, Ablage als Verwaltungsdaten | vorhanden (Approved) |
| Regel 26, Status | Spielstand | Zwei Plätze und Journal in IndexedDB (Regel 26), `journal_basis`, Datenprüfsumme, Generation, Sicherungstakt in Live, Weg der Meldungen | offen |
| Regeln 22 und 24, `zeitraffer_us` | Zeitraffer, Rückkehr, Logbuch | Abnehmer, Überspringen, Eingriffe während des Zeitraffers | vorhanden (Approved; `zeitraffer-rueckkehr-logbuch.md` Regeln 4, 7, 8, F6); Nachzug eingetragen 2026-11-21 |
| Regeln 11 bis 15, `eingriffe_nachweis_max` | Brennpunkte und Maßnahmen | Maßnahme als Kommando, Eingriffs-IDs, `kommando_pruefen`, Log des Besuchs | vorhanden (`design/gdd/brennpunkte-und-massnahmen.md`) |
| Regel 18, `investitionen_nachweis_max` | Investitionen und Netzstile | Investitionen mit ID (`linie_kaufen`, `kai_kaufen`, `linie_aufloesen`) zählen in einem eigenen Kontingent (Cross-Review D5) | vorhanden (`design/gdd/investitionen-und-netzstile.md`) |
| Regeln 12 und 17 | KI-Reederei | Gleiche Schnittstelle, Neuberechnung im Kontrollverlauf | vorhanden (Approved): Ereignis `ki_zug` in Phase 60, Zustand `ki` |
| Regeln 5 und 9, `phase`, `skala` | Fachsysteme der Simulation | Phasen, Zufallsindizes, Skalen, Stammobjekte und Eltern-Quelle der Bewegungsobjekte, Lesesichten für die UI | offen |
| Regel 27 | Engpass und Grundsätze | Rückfallregeln und Stabilisierung | offen |

## Acceptance Criteria

Kriterien von `qa-lead`, anschließend um die geklärten Punkte ergänzt. Fixtures liegen in `tests/fixtures/simulationskern/`: `SZ` ist das Standardszenario (fester Seed, Regeldaten `R1`, festes Kommando-Log, Fake-Uhr, Testsysteme, KI-Stub); E ist der Fehlerzähler. Benannte Schwellen liest der Test aus der Datendatei. Regel 27 prüfen die GDDs der Fachsysteme, die Rückfallregeln definieren.

### Logik-Einheitstests: `tests/unit/simulationskern/` (deterministisch)

- **AC-01** **GIVEN** Spielzeit 1794096000 und Fake-Uhr, **WHEN** die Uhr auf 1794128400 und danach auf 1794095000 springt, **THEN** ist die Abwesenheit 32400 beziehungsweise 0, und die Spielzeit bleibt bei 1794128400.
- **AC-02** **GIVEN** der Quelltext des Kerns, **WHEN** der Architektur-Scan läuft, **THEN** findet er 0 Wanduhr-Aufrufe, 0 Fließkomma-Typen, -Literale oder transzendente Funktionen und 0 Bezüge auf UI-Klassen.
- **AC-03** **GIVEN** ein Testsystem plant Ereignisse bei t1 und t2, **WHEN** die Uhr über beide läuft, **THEN** feuern sie genau bei t1 und t2, und dazwischen bleiben alle Systemabschnitte wortgleich.
- **AC-04** **GIVEN** t = 1794096000, Phase 40, Quelle 17, Nummer 3 und Ereignisse in verwürfelter Einfügefolge, **WHEN** Schlüssel gebildet und abgearbeitet werden, **THEN** ist der Schlüssel (459288576040, 73014444035), die Abarbeitung lexikografisch, und ein Kommando derselben Sekunde läuft nach Phase 254.
- **AC-05** **GIVEN** ein laufendes Ereignis mit Schlüssel s, **WHEN** ein System ein Ereignis mit Schlüssel kleiner oder gleich s plant, **THEN** wird es nicht geplant, und E steigt um 1.
- **AC-06** **GIVEN** `ereignisse_je_sekunde_max` + 2 Ereignisse in Sekunde t und zwei Kommandos, **WHEN** t abgearbeitet wird, **THEN** laufen genau die Höchstzahl Ereignisse und beide Kommandos in t, zwei Ereignisse wandern mit unveränderter Phase, Quelle und Nummer nach t + 1, und E steigt um 2.
- **AC-07** **GIVEN** die Eingaben (4135575, 1000), (−4135575, 1000), (−500, 1000), (−7, 2), (7, −2), **WHEN** `rund_div` rechnet, **THEN** sind die Ergebnisse 4136, −4136, −1, −4, −4, und E bleibt unverändert.
- **AC-08** **GIVEN** `rund_div(5, 0)` und ein `fest_mul`, dessen Betragsprodukt 2^63−1 übersteigt, **WHEN** gerechnet wird, **THEN** ist das Ergebnis 0 beziehungsweise ±(2^63−1) mit korrektem Vorzeichen, und E steigt je Fall um 1.
- **AC-09** **GIVEN** `fest_mul(a, 0)` und `fest_mul(0, b)`, **WHEN** gerechnet wird, **THEN** ist das Ergebnis 0, und E bleibt unverändert.
- **AC-10** **GIVEN** zwei Zustände mit gleichen Entitäten in umgekehrter Einfügefolge, **WHEN** `SZ` auf beiden läuft, **THEN** sind die Prüfsummen gleich.
- **AC-11** **GIVEN** Testvektoren einer externen MurmurHash3-x86-32-Referenz, **WHEN** `zufall_wert` sie rechnet, **THEN** stimmen alle bitgenau, und `mul32(7, 0xCC9E2D51)` ergibt 2555591991.
- **AC-12** **GIVEN** (Wert, n) = (2555591991, 100), (2^32−1, 2^31), (w, 1), (w, 0), **WHEN** `zufall_bereich` rechnet, **THEN** sind die Ergebnisse 59, 2^31−1, 0, 0, und E steigt nur im Fall n = 0 um 1.
- **AC-13** **GIVEN** zwei Läufe, von denen einer zusätzliche Ziehungen einer anderen Quelle macht, **WHEN** Quelle q mit Art a und Index i zieht, **THEN** ist der Wert in beiden Läufen gleich.
- **AC-14** **GIVEN** für (q, a) wurde Index i gezogen, **WHEN** derselbe Index erneut gezogen wird, **THEN** ist der Wert derselbe, und E steigt um 1.
- **AC-15** **GIVEN** (q, a) ohne bisherige Ziehung, **WHEN** die Indizes 0, 5, 3 und 6 nacheinander gezogen werden, **THEN** sind 0, 5 und 6 fehlerfrei, und nur bei 3 steigt E um 1.
- **AC-16** **GIVEN** die Wortfolgen [5, 7] und [] sowie eine Folge aus 64 Wörtern, **WHEN** die Prüfsumme rechnet, **THEN** ist h1 von [5, 7] gleich 1431104176, [] ergibt 2^31 + 1, und die Änderung eines beliebigen einzelnen Worts ändert die Prüfsumme.
- **AC-17** **GIVEN** zwei Spielstände, die sich nur in Generation, Sicherungsnummer, `zuletzt_aktiv`, Datenprüfsumme, Versuchszähler, Fensterwerten, Nachweis-Ergebnissen, Kontrollaufträgen und Zwischenständen unterscheiden, **WHEN** die Prüfsumme rechnet, **THEN** ist sie gleich; dasselbe gilt für einen Unterschied nur in `journal_basis`.
- **AC-18** **GIVEN** ein Stub-System lehnt Kommando A ab und nimmt B an, **WHEN** beide eintreffen, **THEN** liefert A einen Grund und lässt Log und Prüfsumme unverändert, B erhält den nächsten Log-Index unverändert, und das Spielerkommando liegt beim Rücksprung im Fake-Speicher.
- **AC-19** **GIVEN** der Kern in Laden, Nachholen, Live und Pausiert, **WHEN** Spieler und KI über dieselbe Schnittstelle kommandieren, **THEN** wird Spieler nur in Live angenommen, sonst `nicht_live` ohne Vormerkung, und KI nur in Nachholen und Live.
- **AC-20** **GIVEN** Live mit Rückstand `live_rueckstand_max_s` beziehungsweise dem Wert + 1, **WHEN** ein Spielerkommando eintrifft, **THEN** laufen im ersten Fall erst die fälligen Ereignisse und das Kommando wirkt zur neuen Spielzeit, im zweiten wechselt der Kern nach Nachholen und lehnt mit `nicht_live` ab.
- **AC-21** **GIVEN** zwei Kommandos derselben Sekunde, das zweite abhängig vom ersten, **WHEN** die Sekunde läuft, **THEN** sieht das zweite das Ergebnis des ersten, und Folgeereignisse liegen frühestens bei t + 1.
- **AC-22** **GIVEN** Eingriff X löst Abfahrt, Ladung und Buchung aus, **WHEN** die Kette läuft, **THEN** steht die Eingriffs-ID von X nur im Kommando und im Log, Abfahrt, Ladung und Buchung tragen keine Eingriffs-ID, jedes Objekt hat einen Besitzer, und der Zustand führt geteilte Welt und Besitz getrennt.
- **AC-23** **GIVEN** eine Entität ohne gültigen Besitzer, **WHEN** sie angelegt werden soll, **THEN** existiert sie danach nicht, und E steigt um 1.
- **AC-24** **GIVEN** Fake-Uhr und Fake-Sichtbarkeit, **WHEN** Spielzeit die Uhr erreicht, der Rückstand die Grenze übersteigt, der Tab versteckt und wieder sichtbar wird, **THEN** gelten Live, Nachholen, Pausiert (0 Ereignisse, Sicherung, Fortschritt bleibt) und Nachholen mit neuer Zielzeit.
- **AC-25** **GIVEN** die Uhr liegt genau `uhr_plausibel_s` beziehungsweise den Wert + 1 nach der Spielzeit, **WHEN** geladen wird, **THEN** rechnet der Kern im ersten Fall, im zweiten bleibt er in Laden mit 0 Ereignissen und fragt; „Ja“ holt vollständig nach, „Nein“ rechnet nicht und fragt beim nächsten Start erneut.
- **AC-26** **GIVEN** Uhr −1 beziehungsweise 2^33 beziehungsweise hinter der Spielzeit, **WHEN** geladen wird, **THEN** rechnet der Kern in den ersten beiden Fällen nicht und bietet kein „Ja“; im dritten gibt es 0 Scheiben, Endzustand Live, und Kommandos tragen die Spielzeit.
- **AC-27** **GIVEN** die Eingaben aus der Fixture, **WHEN** die Planungsformeln rechnen, **THEN** gilt: `scheiben_budget` 8667, bei `render_us` = 30000 `budget_min_us`; `scheiben_anzahl` 0 bei Abwesenheit 0, 1 bei Rechenzeit 0, 231 bei 1999987/8667; `q_ns` 11566 bei 2880/347, 10^9 am Deckel; `nachhol_rechenzeit` 1999987; `ereignis_puffer` 0 beim Überspringen, 5760 bei 48 Stunden, `puffer_max` bei 90 Tagen.
- **AC-28** **GIVEN** die Eingaben aus der Fixture, **WHEN** das Planungsmodell rechnet, **THEN** ist `nachhol_wandzeit` 3850077, `nachhol_tempo` 44929, `kontroll_rechenzeit` 8039948 bei k = 3 und 0 bei k = 0, `prognose_rechenzeit` 93332.
- **AC-29** **GIVEN** Haupt 120000, Kontrollen 100000 und 110000, ohne alle 85000, **WHEN** Ergebnisse und Rest rechnen, **THEN** sind sie 20000, 10000 und 5000; bei k = 1 ist der Rest 0, bei k = 0 gibt es kein Ergebnis, negative Ergebnisse bleiben erhalten.
- **AC-55** **GIVEN** ein Hauptverlauf, in dem der Spieler bei t1 und die KI bei t2 je eine Entität anlegen, **WHEN** der Kontrollverlauf ohne das Spielerkommando rechnet, **THEN** hat die KI-Entität dieselbe `quelle` und dieselbe Ziehung wie im Hauptverlauf, und ein von einem Ereignis angelegtes Stammobjekt des Spielers kollidiert nicht mit einer ID aus einem späteren Spielerkommando.
- **AC-56** **GIVEN** Besitzer 255 und Laufnummer 2^23−1, **WHEN** die `quelle` gebildet wird, **THEN** ist sie 2^31−1; ein weiteres Stammobjekt dieses Besitzers aus einem Ereignis wird nicht angelegt, und E steigt um 1; ein Stammobjekt aus einem Spielerkommando bleibt möglich, solange Bereich 0 frei ist.
- **AC-57** **GIVEN** eine Sekunde mit einem KI-Ereignis und einem Spielerkommando, **WHEN** die Sekunde im Hauptverlauf läuft, **THEN** liegt der Log-Index des KI-Kommandos vor dem des Spielerkommandos.
- **AC-58** (Regel 15, Tag-Listen entfallen) **GIVEN** der Quelltext von Kern und Fachsystemen und der Zustand nach `SZ`, **WHEN** der Architektur-Scan läuft, **THEN** findet er 0 Tag-Listen an Ereignissen, Abfahrten, Ladungen und Buchungen und 0 Vorkommen von `tags_gekappt` und `tags_je_objekt_max`; die Eingriffs-ID steht nur in Kommando, Log und Nachweis-Eintrag.
- **AC-59** **GIVEN** Live beziehungsweise Pausiert und eine Uhr `uhr_plausibel_s` + 1 nach der Spielzeit, **WHEN** der Übergang nach Nachholen ansteht, **THEN** wechselt der Kern nach Laden, rechnet 0 Ereignisse und stellt die Uhr-Rückfrage.

### Integration: `tests/integration/simulationskern/` (deterministisch)

- **AC-30** **GIVEN** `SZ`, **WHEN** es einmal sekundenweise live und einmal als Nachholen mit Scheibenenden nach 1, 7 und allen Ereignissen läuft, **THEN** sind alle Prüfsummen gleich, E ist 0, und jede Scheibe endet am Ereignisrand.
- **AC-31** **GIVEN** `SZ`, **WHEN** es mit Zeitraffer-Abnehmer und mit Überspringen läuft, **THEN** sind Prüfsumme und Logbuch-Zusammenfassungen gleich, nach der ersten Scheibe liegen Ereignisse geordnet im Puffer, und Überspringen meldet erst beim Rechen-Ende fertig.
- **AC-32** **GIVEN** voller Puffer mit Abnehmer, **WHEN** der Spieler überspringt, **THEN** rechnet der Kern vorher nicht weiter, danach ist der Puffer leer und das Rechnen läuft bis zur Zielzeit.
- **AC-33** **GIVEN** ein Snapshot am Ende einer Scheibe, **WHEN** ein Test ihn zu verändern versucht, **THEN** bleibt die Prüfsumme gleich.
- **AC-34** **GIVEN** Live mit Fork, in dem KI-Kommandos und 1 000 Prognose-Kommandos laufen und E steigt, **WHEN** der Fork rechnet und verworfen wird, **THEN** bleiben Log-Länge, Journal, Ereignisstrom und E des Hauptverlaufs unverändert, seine Prüfsumme gleicht der eines Laufs ohne Fork, und die Spielzeit läuft weiter.
- **AC-35** **GIVEN** Eingriff X, ein KI-Stub, der auf X reagiert, und ein geloggtes Kommando, das ohne X ungültig ist, **WHEN** der Kontrollverlauf vom Zwischenstand bis zum Fensterende nach Regel 17 rechnet, **THEN** weichen seine KI-Kommandos vom Log ab, das Kommando wird abgelehnt, E bleibt unverändert, und das Ergebnis ist Haupt minus Kontrolle.
- **AC-36** **GIVEN** Sekunde t mit neu berechneten KI-Kommandos und einem geloggten Spielerkommando, **WHEN** ein Kontrollverlauf t rechnet, **THEN** laufen die KI-Kommandos zuerst und das Spielerkommando danach, unabhängig von der Anzahl der KI-Kommandos.
- **AC-37** **GIVEN** ein fehlender Zwischenstand beziehungsweise ein Abbruch in jedem von `kontroll_versuche_max` Versuchen, **WHEN** der Nachweis abfragt, **THEN** wirkt der Eingriff normal, das Ergebnis lautet „nicht ermittelt“, und kein weiterer Versuch startet.
- **AC-38** **GIVEN** zwei Eingriffe beziehungsweise `zwischenstand_max` + 1 Besuche mit Eingriff, **WHEN** die Aufträge laufen, **THEN** entstehen drei Verläufe beziehungsweise wird der älteste Auftrag „nicht ermittelt“, und nie bestehen mehr als `zwischenstand_max` Zwischenstände.
- **AC-39** **GIVEN** `eingriffe_nachweis_max` + 1 Maßnahmen mit je +d Wirkung, **WHEN** der Nachweis rechnet, **THEN** wirken alle, der letzte ist „nicht ermittelt“, und der Rest beträgt d.
- **AC-81** (Regel 18, Cross-Review D5) **GIVEN** `eingriffe_nachweis_max` = 3, `investitionen_nachweis_max` = 2 und im Fenster in Log-Reihenfolge `linie_kaufen`, drei Maßnahmen, `kai_kaufen` und `linie_aufloesen`, je mit +d Wirkung, **WHEN** der Nachweis rechnet, **THEN** wirken alle sechs, die drei Maßnahmen und die ersten zwei Investitionen haben je einen Kontrollverlauf, `linie_aufloesen` ist „nicht ermittelt“, es laufen l = 6 Verläufe, und der Rest beträgt d.
- **AC-40** **GIVEN** eine Pause im Zustand Pausiert von `besuch_pause_s` − 1 beziehungsweise `besuch_pause_s` Sekunden, **WHEN** der Tab wieder sichtbar wird, **THEN** setzt im ersten Fall derselbe Besuch fort und das Fenster läuft weiter; im zweiten beginnt ein neuer Besuch, und das Fenster läuft nach Regel 17 weiter, solange `fenster_min_s` nicht erreicht ist.
- **AC-41** **GIVEN** zwei Spielstandplätze, **WHEN** der neueste beschädigt ist beziehungsweise ein Schreibvorgang scheitert, **THEN** lädt der ältere gültige Platz beziehungsweise bleibt der andere Platz erhalten, das Spiel läuft weiter, „nicht gesichert“ gilt bis zum nächsten Erfolg.
- **AC-86** (Integration; Entscheidung des Nutzers 2026-12-24, neuer Einstieg) **GIVEN** eine Gründung bei Uhr U mit `vorlauf_s` 9 750 und ein Schreiben der Plätze, das 40 s dauert, **WHEN** der Kern zum ersten Mal Live meldet, **THEN** ist die Spielzeit U, die Gründungssekunde U − 9 750, vorher wurde jedes Spielerkommando abgelehnt, die Zahl der gemeldeten Öffnen ist dieselbe wie bei `vorlauf_s` 0, und E ist 0. Mit `vorlauf_s` 0 ist die Gründungssekunde U, und es gibt 0 Scheiben. Mit U = 5 000 gilt der Vorlauf 0.
- **AC-42** **GIVEN** beide Plätze ungültig, **WHEN** geladen wird, **THEN** bleibt der Kern in Laden, beide Plätze bleiben bytegleich, und eine neue Welt entsteht nur nach Bestätigung.
- **AC-43** **GIVEN** `SZ` im Nachholen, Sicherung am Ereignisrand per Fake-Wanduhr nach `nachhol_sicherung_s`, **WHEN** der Lauf nach N Ereignissen abbricht und neu lädt, **THEN** beginnt er beim letzten gültigen Stand und endet mit der Prüfsumme des ununterbrochenen Laufs.
- **AC-44** **GIVEN** ein gesichertes Spielerkommando und kein neuer Spielstand danach, **WHEN** neu geladen wird, **THEN** wirkt es an seinem Log-Index, und Log, Zähler und Prüfsumme gleichen dem ununterbrochenen Lauf.
- **AC-45** **GIVEN** zwei Kern-Instanzen auf einem Fake-Speicher, **WHEN** die erste eine höhere Generation schreibt, **THEN** schreibt die zweite bei ihrem nächsten Versuch nichts, geht nach Pausiert und meldet „woanders geöffnet“.
- **AC-46** **GIVEN** ein Stand mit neuerer Schema-Version, einem scheiternden Systemschlüssel beziehungsweise einer entfallenen Ereignisart ohne Migration, oder Regeldaten mit Phase 255, **WHEN** geladen wird, **THEN** bleibt der Kern in Laden, kein System ist teilweise geladen, und beide Plätze bleiben bytegleich.
- **AC-47** **GIVEN** ein Stand aus `R1` mit Zwischenstand und offenem Kontrollauftrag, geladen mit `R2` (geänderte Phase), **WHEN** nachgeholt wird, **THEN** gilt `R2` ab der gespeicherten Spielzeit, die Warteschlange trägt neue Schlüssel, Zwischenstand und Auftrag sind verworfen, und die Eingriffe lauten „nicht ermittelt (Regeländerung)“.
- **AC-48** **GIVEN** `SZ` und eine geänderte Klasse-B-Datei, **WHEN** geladen wird, **THEN** bleiben Prüfsumme, Zwischenstände und Regeldaten-Version gleich.
- **AC-60** **GIVEN** ein Fake-Speicher, dessen Journal-Schreiben scheitert, **WHEN** ein gültiges Spielerkommando eintrifft, **THEN** lautet die Ablehnung `nicht_gesichert`, und Log, alle Zähler und Prüfsumme bleiben unverändert.
- **AC-61** **GIVEN** ein beschädigter neuester Platz und ein Journal mit gültigen Einträgen, **WHEN** geladen wird, **THEN** ergibt der ältere gültige Platz plus Journal die Prüfsumme des ununterbrochenen Laufs; ein beschädigter Eintrag beendet die Wiedergabe genau an dieser Stelle, und er und alle Einträge dahinter sind danach gelöscht.
- **AC-62** **GIVEN** eine Unterbrechung, nach der die Uhr `besuch_pause_s` − 1 beziehungsweise `besuch_pause_s` Sekunden nach dem letzten `zuletzt_aktiv` steht, einmal als Neuladen und einmal als Rückstand ohne Sichtbarkeitssignal, **WHEN** der Kern weiterläuft, **THEN** setzt im ersten Fall derselbe Besuch fort, im zweiten gilt in beiden Varianten ein Öffnen.
- **AC-63** **GIVEN** ein offenes Fenster, **WHEN** ein Öffnen vor `fenster_min_s`, ein Öffnen ab `fenster_min_s` beziehungsweise ein neuer Eingriff vor `fenster_min_s` eintritt, **THEN** läuft das Fenster im ersten Fall weiter, endet im zweiten an der Zielzeit und im dritten zum Zeitpunkt des Eingriffs.
- **AC-64** (Regel 25) **GIVEN** ein offener Kontrollauftrag und eine startende Prognose in Live, **WHEN** die nächsten Durchläufe das Budget verteilen, **THEN** rechnen zuerst fällige Live-Ereignisse; bis zur ersten Anzeige der Prognose erhält die Prognose das ganze Restbudget; danach erhält der Kontrollverlauf in jedem Fenster von 60 Durchläufen mindestens `kontroll_anteil_min` des Restbudgets; ohne laufende Prognose erhält er das ganze Restbudget.
- **AC-65** **GIVEN** ein Eingriff, der auf Stammobjekt A ein Bewegungsobjekt mehr erzeugt, **WHEN** der Kontrollverlauf ohne ihn rechnet, **THEN** sind Kennungen und Ziehungen aller Bewegungsobjekte von Stammobjekt B in beiden Verläufen gleich.
- **AC-66** **GIVEN** zwei Tabs auf einem Fake-Speicher, **WHEN** der zweite lädt und der erste danach ein Kommando gibt, **THEN** steht die höhere Generation vor dem ersten Lesen des zweiten Tabs fest, der erste lehnt mit `nicht_gesichert` ab, das Journal enthält keinen doppelten Log-Index, und ein Eintrag mit niedrigerer Generation als die `journal_basis` des Platzes wird beim Laden nicht wiedergegeben.
- **AC-67** **GIVEN** ein Öffnen nach langer Pause, ein Eingriff und ein Neuladen vor dem ersten Takt von `zuletzt_aktiv_takt_s`, **WHEN** ein zweiter Eingriff folgt, **THEN** gehören beide zum selben Besuch, und das Fenster bleibt offen.
- **AC-68** **GIVEN** ein offenes Fenster und ein neuer Eingriff X in einem späteren Besuch, **WHEN** X wirkt, **THEN** enthält der gesicherte Hauptwert X nicht und stimmt mit dem Wert des neuen Zwischenstands überein.
- **AC-69** **GIVEN** ein Journal-Eintrag aus `R1` und KI-Kommandos, die unter `R2` andere Log-Indizes ergeben, **WHEN** geladen wird, **THEN** wirkt das Kommando zu seinem Zeitstempel als Letztes seiner Sekunde; ist es nun ungültig, wird es verworfen, E bleibt unverändert, und sein Eingriff lautet „nicht ermittelt (Regeländerung)“.
- **AC-70** **GIVEN** ein Zwischenstand bei t0, ein Eingriff und eine Abwesenheit von 9 Tagen, **WHEN** nachgeholt wird, **THEN** ist der Hauptwert an t0 + `fenster_max_s` gesichert, nachdem alle Ereignisse und Kommandos dieser Sekunde gelaufen sind, der Kontrollverlauf endet an derselben Spielzeit, und das Öffnen ändert den Wert nicht; eine danach geänderte Klasse-B-Datei verschiebt die Grenze nicht.
- **AC-71** **GIVEN** ein bestätigter Eintrag 101 aus Generation 4, ein Platz, den Generation 5 im Nachholen vor dessen Zeitstempel schreibt, und ein Neuladen als Generation 6, **WHEN** geladen wird, **THEN** trägt der Platz `journal_basis` 4, Eintrag 101 wirkt, und die Prüfsumme gleicht dem ununterbrochenen Lauf.
- **AC-72** **GIVEN** ein Platz älter als der Besuch, zwei Eingriffe im Journal, deren erster die Marke `zwischenstand_hier` trägt, und ein Neuladen ohne neuen Platz, **WHEN** geladen wird, **THEN** entspricht der neu angelegte Zwischenstand dem Stand unmittelbar vor dem ersten Eingriff, und der Kontrollverlauf liefert dasselbe Ergebnis wie ohne Neuladen.
- **AC-73** **GIVEN** ein Fake-Speicher, der einen Journal-Eintrag nie beantwortet, **WHEN** `journal_frist_ms` verstreicht, **THEN** ist der Kern in Pausiert, schreibt nicht mehr und meldet „Sichern hängt“; beim Neuladen wirkt das Kommando genau dann, wenn sein Eintrag im Journal steht. Dauert jedes Bild 700 ms und kommt die Bestätigung vor dem Bild, in dem die Summe aus höchstens `frist_bild_max_ms` je Bild `journal_frist_ms` erreicht, sperrt der Kern nicht.
- **AC-74** **GIVEN** ein offener Journal-Eintrag, **WHEN** ein zweites Spielerkommando eintrifft, **THEN** lautet die Ablehnung `wartet_auf_sicherung`, und Vormerkungen, Log, Zähler und Prüfsumme bleiben unverändert.
- **AC-75** **GIVEN** ein Fake-Speicher, der das Schreiben des zweiten Platzes nicht bestätigt, **WHEN** eine Sicherung läuft, **THEN** bleiben die in den Plätzen enthaltenen Journal-Einträge erhalten, bis beide Schreibvorgänge bestätigt sind.
- **AC-76** **GIVEN** ein Zwischenstand, der nach einem Neuladen aus der Marke `zwischenstand_hier` neu entsteht, und eine danach geänderte Klasse-B-Datei, **WHEN** nachgeholt wird, **THEN** endet das Fenster an t0 plus dem Wert von `fenster_max_s` aus der Marke, und der gesicherte Hauptwert gleicht dem Lauf ohne Neuladen.
- **AC-77** **GIVEN** ein Öffnen ab `fenster_min_s` und ein Fake-Speicher, der den kleinen Eintrag mit der Zielzeit nie beantwortet beziehungsweise bestätigt, **WHEN** die Zielzeit geschrieben wird, **THEN** rechnet der Kern im ersten Fall 0 Ereignisse und ist nach `journal_frist_ms` in Pausiert mit „Sichern hängt“; im zweiten endet das Fenster nach Schließen und Neuladen ohne neuen Platz an derselben Zielzeit, und der gesicherte Hauptwert ist gleich.
- **AC-78** **GIVEN** ein offener Journal-Eintrag, **WHEN** der Tab versteckt wird und der Speicher erst nach dem Wiedersichtbarwerden bestätigt, **THEN** rechnet der Kern dazwischen 0 Ereignisse, die Frist zählt nur sichtbare Zeit, das Kommando wirkt zuerst, und erst danach wechselt der Kern nach Nachholen, wenn der Rückstand `live_rueckstand_max_s` übersteigt; bestätigt der Speicher noch im versteckten Tab, wirkt das Kommando, und der Kern geht danach nach Pausiert.
- **AC-79** **GIVEN** Besitzer 2 hat in Bereich 1 die letzte Laufnummer vergeben (`quelle` 25 165 822; 25 165 823 ist die reservierte Konto-Quelle, ADR-0005 §6; Klarstellung 2026-12-13), **WHEN** ein Stub-KI-Kommando ein Stammobjekt anlegen würde, **THEN** gilt: Ist es sonst annehmbar, lehnt der Kern mit `quelle_erschoepft` ab, ohne Log-Eintrag und ohne Objekt, und E bleibt gleich; hat das Zielsystem einen Grund (etwa `kasse_reicht_nicht`), kommt dieser Grund; ein Kommando ohne neues Stammobjekt wird angenommen; ein Spielerkommando aus Bereich 0 ist nicht betroffen (Edge Cases, Wert verlässt Bereich; Nachzug KI-Reederei 2026-11-16).
- **AC-80** (Integration, Regel 24) **GIVEN** `SZ` mit angemeldetem Abnehmer, der `t_lauf` je Bild meldet, **WHEN** der Lauf läuft, **THEN** beginnt keine Scheibe bei Spielzeit ≥ `t_lauf`, und die Spielzeit liegt in jedem Bild höchstens eine Scheibe über `t_lauf`; **WHEN** sich der Abnehmer abmeldet, **THEN** rechnet der Kern ohne Grenze bis zur Zielzeit. Prüfsumme und Zusammenfassungen gleichen dem Lauf ohne Abnehmer (AC-31). (Nachzug Zeitraffer, Rückkehr, Logbuch 2026-11-21)
- **AC-82** (Regel 25, Nachweis-Vorlauf) **GIVEN** `SZ`, eine Fake-Wanduhr und eine Abwesenheit von 48 Stunden mit 2 fälligen Fenstern und zusammen 6 Kontrollverläufen, deren Rechenzeit zusammen unter `nachweis_vorlauf_us` liegt, **WHEN** nachgeholt wird, **THEN** sind alle sechs Ergebnisse beim Übergang nach Live fertig, Live wird höchstens `nachweis_vorlauf_us` plus ein Durchlauf später erreicht als im selben Lauf ohne Vorlauf, und die Prüfsumme des Hauptverlaufs gleicht diesem Lauf.
- **AC-83** (Regel 25, Edge Case Drosselung) **GIVEN** ein offener Kontrollauftrag in Live, eine laufende Prognose und ein Fake des Scheibenbudgets, der `gedrosselt` meldet, **WHEN** Durchläufe laufen, **THEN** rechnet kein Kontrollverlauf und kein Nachweis-Vorlauf, der Versuchszähler bleibt unverändert, Hauptverlauf und Prognose rechnen weiter; endet `gedrosselt`, rechnet der Auftrag an seinem Stand weiter.
- **AC-84** (Edge Case Klasse-B-Grenzen) **GIVEN** `SZ` und eine Klasse-B-Datei mit `eingriffe_nachweis_max` = 3 und `investitionen_nachweis_max` = 3, **WHEN** geladen wird, **THEN** wird die Datei abgelehnt, es gelten die Vorgaben 3 und 2, ein Protokolleintrag entsteht, und Prüfsumme und Zwischenstände bleiben unverändert.
- **AC-85** **GIVEN** `nachhol_bild_teiler` 3 und `nachhol_bild_max_us` 150000, **WHEN** der Host das Budget rechnet, **THEN** gilt im Zustand Nachholen 8667 bei `frame_us` 16667, 106333 bei 319000 und 150000 bei 600000; in Live gilt bei denselben Werten die Formel ohne den zweiten Teil. 48 Stunden ergeben mit und ohne diesen Teil dieselbe Prüfsumme und dieselben Einträge im Ereignisstrom. (Entscheidung des Nutzers 2026-12-22)

### Golden-Run: Web-Build in Chrome und in Safari auf einem echten Apple-Gerät (deterministisch)

- **AC-49** **GIVEN** der Web-Build, **WHEN** die Sonde 2^62 + (2^62 − 1), die MurmurHash3-Testvektoren und die Bereichsgrenzen rechnet, **THEN** sind alle Ergebnisse in beiden Browsern bitgleich zur Headless-Referenz. **Spike 1:** JA, 9 von 9 Sonden auf Headless, Chromium und Safari am Referenzgerät.
- **AC-50** **GIVEN** drei feste Seeds mit festem Log, **WHEN** jeder Lauf in beiden Browsern und headless ohne UI rechnet, **THEN** sind die Prüfsummen je Seed identisch und E ist 0. **Spike 1:** JA am Ersatzlauf; am Szenario `SZ` nicht gemessen, weil der echte Kern fehlt.

### Messung im Spike (Referenzgerät iPhone 18 Pro; Stand der Spikes vom 2026-11-09 je Kriterium)

- **AC-51** **GIVEN** das Referenzgerät und die `SZ`-Dichte, **WHEN** 48 Stunden nachgeholt werden, **THEN** liegt die reine Rechenzeit unter `nachhol_budget_us`, und das Nachholtempo liegt über 1. **Spike 2:** JA mit künstlichen Ereignissen, 414 ms und Nachholtempo 212 285-fach; mit echten Fachsystemen erneut zu messen.
- **AC-52** **GIVEN** das Referenzgerät, **WHEN** eine Prognose startet beziehungsweise eine Scheibe läuft, **THEN** liegt die erste Anzeige unter `prognose_erstanzeige_us` beziehungsweise die Scheibe bei höchstens `scheiben_budget_us` + `c_max_us`; das gilt auch für jede Scheibe des Kodierens eines Platzes (Ausnahme: das Schreiben in einem Zug beim Verstecken, ADR-0002 §10). **Spike 2:** JA mit künstlichen Ereignissen, erste Anzeige 7 ms, längste Scheibe 9 ms bei Grenze 10,641 ms, 0 von 149 Scheiben darüber; beide Zeiten liegen unter der Messschwelle von 10 ms (± 1 ms).
- **AC-53** **GIVEN** das Referenzgerät, **WHEN** der Tab direkt nach einem Spielerkommando geschlossen wird, **THEN** enthält der Speicher beim nächsten Start das Kommando in allen Versuchen des Spike-Protokolls. **Spike 3:** JA mit IndexedDB direkt, 10 von 10; nach dem Wegwischen von Safari 3 von 3.
- **AC-54** **GIVEN** das Referenzgerät, volle und begrenzte Kontrollverläufe, **WHEN** beide gemessen sind, **THEN** dokumentiert der Spike die Kosten je Bauart und benennt die gewählte. **Spike 2:** voll über 48 Stunden 1 683 ms, begrenzt auf 4 Stunden 142 ms, gewählt ist begrenzt mit Deckel 48 Stunden; Kausal-Tags waren nicht Teil der Messung und entfallen seit 2026-11-23.

## Open Questions

Die Spikes vom 2026-11-09 sind abgeschlossen (Notizen in den Ordnern `prototypes/simulationskern-spike*-2026-11-09/`). Erledigte Fragen sind markiert, offene haben ein neues Ziel.

| Frage | Verantwortlich | Ziel |
| ---- | ---- | ---- |
| Bauart des Ergebnisses je Eingriff: voller oder begrenzter Kontrollverlauf, Kosten je Bauart | Spike | Erledigt (Spike 2): begrenzt, `fenster_max_s` 172 800 |
| Statistik für Budgets: Mittelwert oder Perzentil, Anzahl der Läufe; Toleranz zwischen Planungsmodell und Messung | Spike | Verfahren erledigt (Spike 2): Warmlauf, Median und Maximum, Werte unter dem Zehnfachen der Timer-Auflösung gelten als nicht gemessen; Toleranz offen bis zur Messung mit echten Systemen |
| Eignung und Verteilung von MurmurHash3 bei den tatsächlichen Eingaben, Testvektoren | Spike | Testvektoren und Bitgleichheit erledigt (Spike 1); Verteilung vor dem ersten Golden-Run |
| Ist `int` im Web-Build 64 Bit breit, wie schnell ist WASM, wie verhält sich die `Dictionary`-Reihenfolge, stehen Web-Threads zur Verfügung? | Spike | Erledigt (Spike 1 und 2): 64 Bit, `Dictionary`-Reihenfolge gleich, keine Web-Threads im Build ohne Thread-Unterstützung, Kern 8 µs je Ereignis |
| Liest das Godot-JSON Zahlen als Fließkomma? Dann müssen Seed, Schlüssel und Prüfsumme als Text oder binär gespeichert werden | Spike | Erledigt (Spike 1): ja, Regel 26 |
| Sichern auf dem Web-Hauptthread: Dauer, Abschluss beim Schließen des Tabs | Spike | Journal erledigt (Spike 3): 2,44 ms, 10 von 10; voller Spielstandplatz im Spielstand-GDD |
| Kommt das Sichtbarkeitssignal beim Einfrieren unter iOS an? Verhalten bei Speichermangel; `HashingContext` im Web-Export | Spike | `HashingContext` erledigt (Spike 1); `visibilitychange` kommt an, `freeze` nicht (Spike 3); Einfrieren und Speichermangel im Spielstand-GDD |
| Browser löschen Spielstände (Safari nach 7 Tagen); genügt persistenter Speicher, oder braucht es Export oder Home-Screen-App? | Spike, danach Nutzer | Teilweise (Spike 3): `persist()` im Tab false, in der App true, Speicher getrennt; 8-Tage-Nachprüfung frühestens 2026-11-17, Prüfpunkt A |
| Endgültiger Wert von `ereignisse_je_sekunde_max` | Messung mit echten Systemen | vor dem ersten Golden-Run |
| Schreibdauer eines vollen Platzes in IndexedDB auf dem Referenzgerät, Größe des echten Spielstands | Messung mit echten Systemen | vor der ADR zum Speicher, spätestens vor dem ersten Sprint mit Spielstand (Entscheidung des Nutzers, 2026-11-13) |
| Darf das Log im Spielerbetrieb gekürzt werden? Der Golden-Run braucht es ab Start | Spielstand-GDD | Freigabe des Spielstand-GDD |
| ~~Endgültiger Wert von `fenster_min_s` und gemessener Wert des Nachweises~~ Beantwortet 2026-11-14: `fenster_min_s` = 21 600; gemessen wird das Betriebsergebnis im Fenster (Nachweis-GDD, Regel 3) | Nachweis-GDD | erledigt |
| Das Konzept nennt beim Budget noch nicht ausdrücklich „Rechenzeit“ | Nutzer | Erledigt (2026-11-09) |
