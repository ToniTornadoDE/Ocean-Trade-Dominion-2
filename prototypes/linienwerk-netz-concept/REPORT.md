<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Erklaert sich das Spiel aus einem lebendigen Netz mit antippbaren Brennpunkten? -->
<!-- Date: 2026-11-08 -->

# Concept Prototype Report: Linienwerk Lebendiges Netz

> **Date**: 2026-11-08
> **Prototype Path**: HTML
> **Concept File**: design/gdd/game-concept.md

---

## Hypothesis

Wenn der Spieler ein lebendiges Netz sieht, einen Stau antippt und eine konkrete Maßnahme wählt, versteht er ohne Erklärung, was passiert. Das wissen wir, wenn er nach 5 Runden in eigenen Worten richtig erklärt, warum eine Maßnahme den Gewinn verändert hat, und weiterspielen möchte.

---

## Riskiest Assumption Tested

Das Spiel erklärt sich aus dem Bild. Weitgehend bestätigt, aber nur eingeschränkt belegt: Getestet hat der Entwickler, der das Konzept und das Regelmodell kannte. Geplant war eine Person ohne Vorwissen.

---

## Approach

Eine HTML-Datei: 5 Häfen, 3 Linien, Rotterdam mit einem Kai. Schiffe fahren sichtbar, volle und leere Schiffe sehen verschieden aus, wartende Fracht erscheint als Quadrate am Hafen. Stau, Frachtberge und leere Linien pulsieren rot und bieten 2 bis 3 Maßnahmen mit Prognose bis Rundenende. 8 Stunden laufen in 30 Sekunden. Der Rundenbericht zeigt je Maßnahme die Wirkung gegenüber derselben Runde ohne sie, als Satz.

**Path chosen:** HTML
**Reason for path:** Geprüft wurde Verständlichkeit, nicht die Engine; Verteilung per privatem Link.

**Shortcuts taken (intentional):**
- Fest eingetragene Werte, Fließkommazahlen, keine Speicherung
- Zeitraffer statt realer Stunden
- Keine Regler, keine freie Linienplanung, keine KI, keine Netzstile, keine Chronik, keine Flagge

Die erste Balance wurde vor dem Test korrigiert, weil neue Schiffe den einzigen Kai verstopften und fast jede sinnvolle Maßnahme Geld verlor (Liegezeit 60 auf 30 Minuten, Schiffskosten 500 auf 300 €, kürzere Fahrten).

---

## Result

Tester: der Entwickler selbst, auf dem iPhone.

- Einstieg: „Am Anfang habe ich einen Moment gebraucht um das UI zu verstehen. Das war aber nach der ersten Runde dann klar und ab der zweiten Runde kein Problem mehr. Mit einem kleinen StartUp Wizzard wäre es überhaupt kein Problem gewesen.“
- Schwachstelle: „Was ich am Anfang nicht gleich erkannt hatte, sind die Waren die am Hafen mit den kleinen Quadraten angezeigt wurden.“
- Erklärung der Maßnahme: „Ich habe die Reihenfolge der Abfertigung verändert. Daher wurden auf einer stark befahrenen Route die Waren bevorzugt abgeholt und der Stau in Rotterdam reduziert.“
- Weiterspielen: „Ja, das hat schon deutlich mehr Spaß gemacht, weil es interaktiv und dynamisch war.“
- Überraschung: „Das Spiel ist sehr einfach im Prinzip, aber trotzdem hat es Spaß gemacht und ich wollte noch eine weitere Runde austesten.“

Bewertung der Erklärung: „bevorzugt abgeholt“ stimmt. „Stau reduziert“ stimmt im Modell nicht allgemein, denn Vorrang ändert am einzigen Kai nur die Reihenfolge. Der Bericht hat das nicht deutlich genug gezeigt.

---

## Metrics

| Metric | Value |
|--------|-------|
| Path used | HTML |
| Iterations to playable | N/A |
| Prototype duration | wenige Stunden |
| Playtesters | 1 intern / 0 extern |
| Feel assessment | „deutlich mehr Spaß“, „interaktiv und dynamisch“; Einstieg braucht Hilfe |
| Hypothesis verdict | PARTIALLY CONFIRMED |

---

## Recommendation: PIVOT

Der Nutzer hat PIVOT gewählt; empfohlen war PROCEED. Die Bedienung am lebendigen Netz ist der richtige Weg, doch dem Spiel fehlt noch Tiefe, und die Selbsterklärung ist nicht durch eine Person ohne Vorwissen belegt.

---

## If Proceeding

Nicht zutreffend.

---

## If Pivoting

**Pivot direction:** Etwas mehr Tiefe durch Investitionen zwischen den Runden, bei denen abgewogen werden muss, und ein kurzer Einstieg, in dem die wartende Fracht sofort auffällt. Der Nachweis zeigt, dass Vorrang nur die Reihenfolge ändert.
**What to keep:** Lebendiges Netz, pulsierende Brennpunkte, konkrete Maßnahmen mit Prognose, Nachweis als Satz.
**Next step:** `/prototype` mit `PIVOT-NOTE.md`

---

## If Killing

Nicht zutreffend.

---

## Lessons Learned

- **What assumptions were broken by actually building this?**
  Tiefe entsteht nicht aus mehr Reglern. Konkrete Maßnahmen machten das Spiel verständlich und bereiteten mehr Freude, selbst bei einfachem Prinzip. Der erste Balance-Stand zeigte zudem, wie schnell ein einziger Kai jede Maßnahme entwertet.

- **What surprised us that didn't show up in the brainstorm?**
  Ein sehr einfaches Prinzip reichte für den Wunsch nach einer weiteren Runde.

- **What would we test differently next time?**
  Eine Person ohne Vorwissen testen lassen. Das Konzept braucht außerdem eine Antwort auf den Widerspruch zum Visual Identity Anchor („Animation ist nur Atmosphäre“), denn die Dynamik war der Grund für den Spaß.

---

> *Prototype code location: `prototypes/linienwerk-netz-concept/`*
> *This code is throwaway. Never refactor into production.*
