<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Ist das Stimmen von Linien mit Prognose und Nachweis befriedigend und verstaendlich? -->
<!-- Date: 2026-11-08 -->

# Concept Prototype Report: Linienwerk Kernschleife

> **Date**: 2026-11-08
> **Prototype Path**: HTML
> **Concept File**: design/gdd/game-concept.md

---

## Hypothesis

Wenn der Spieler an Linien Takt, Priorität und Flottenstärke stimmt und sofort Prognose und später Nachweis sieht, fühlt sich das wie das Stimmen eines Uhrwerks an. Das wissen wir, wenn er ohne Aufforderung mindestens 5 Eingriffe macht und danach richtig erklärt, welcher Eingriff welches Ergebnis brachte.

---

## Riskiest Assumption Tested

Der Nachweis ist verständlich. Die Annahme hat sich nicht bestätigt. Der Test zeigte zudem ein früheres Problem: Schon die Regler selbst blieben unverständlich, sodass der Nachweis gar nicht sinnvoll gelesen werden konnte.

---

## Approach

Eine einzelne HTML-Datei mit 5 Häfen, 3 Linien und dem gemeinsamen Engpass Rotterdam (6 Plätze pro 8 Stunden). Je Linie drei Regler: Abfahrten pro 8 h, Vorrang in Rotterdam, Schiffe. Sofortprognose mit festen Kosten als Zahl und Markterlös als Spanne. „8 Stunden vorspulen“ führt zum Nachweis je Eingriff: Ergebnis mit dem Eingriff minus Ergebnis ohne ihn bei erwartetem Markt, Rest als Zusammenspiel, Markt und Sperrung getrennt.

**Path chosen:** HTML
**Reason for path:** Geprüft wurden Regeln und Verständlichkeit, nicht das Bediengefühl der Engine. Der Test lief über einen privaten Link ohne Server.

**Shortcuts taken (intentional):**
- Fest eingetragene Werte, keine Speicherung
- Zeitraffer statt realer Stunden
- Keine KI-Reederei, keine Netzstile, keine Chronik, keine Flagge
- Einfaches Netzbild ohne fahrende Schiffe

---

## Result

Getestet hat der Entwickler selbst, ohne Erklärung vorab, auf dem iPhone. Er kannte das Konzept, die Regeln im Einzelnen aber nicht.

Beobachtungen des Testers:

- „Ich verstehe nicht was genau Abfahrten pro 8h bedeutet.“
- Der Zusammenhang zwischen „Schiffe“ und „Abfahrten pro 8h“ blieb unklar, ebenso „Vorrang in Rotterdam“.
- „Ich habe die Abfahrten pro 8h erhöht, dann hat sich auch der Erlös erhöht. Aber irgendwann wurde er wieder niedriger. Das kann ich nicht erklären.“
- Weiterspielen: „Nein, ich habe die Mechanik überhaupt nicht verstanden, daher würde ich auf keinen Fall weiterspielen.“
- Bester Moment: „dass das Netzbild interaktiv ist, finde ich cool.“ Einschränkung: „Es sollte aber deutlich dynamischer werden. So ist es auf jeden Fall sehr nüchtern.“
- Überraschungen: keine.

Ursachen, aus der Spielregel abgeleitet und erst nach dem Test erklärt: Die Nachfrage je Linie, die 6 Plätze in Rotterdam und die Umlaufzeit je Schiff bestimmen das Ergebnis, sind im Spiel aber nicht sichtbar oder nur als kurzer Hinweis. Ein zusätzliches Schiff oder eine zusätzliche Abfahrt kann deshalb ohne erkennbaren Grund Geld kosten.

Automatisch geprüft (Chromium, 390×844): Die Summe aus Erwartung, Eingriffen, Zusammenspiel, Markt und Sperrung ergab in 5 Runden exakt das Ergebnis. Das belegt die Rechnung, nicht die Verständlichkeit. Bei zwei Eingriffen an derselben Linie fiel das „Zusammenspiel“ sehr groß aus (zum Beispiel +628 € bei Einzeleffekten von −628 € und −778 €); das war vor dem Test bekannt und wurde bewusst nicht vorab erklärt.

---

## Metrics

| Metric | Value |
|--------|-------|
| Path used | HTML |
| Iterations to playable | N/A |
| Prototype duration | wenige Stunden, einschließlich Test am selben Tag |
| Playtesters | 1 intern / 0 extern |
| Feel assessment | Netzbild interaktiv „cool“, aber „sehr nüchtern“; Regler unverständlich |
| Hypothesis verdict | REFUTED |

---

## Recommendation: PIVOT

Das Erfolgssignal wurde verfehlt: Der Tester konnte Eingriffe und Ergebnisse nicht erklären und wollte nicht weiterspielen. Das widerlegt die Darstellung über drei abstrakte Regler, aber nicht die Kernidee, denn die Spiellogik war für den Tester gar nicht erfahrbar. Das Netzbild war der einzige positive Moment und ist der naheliegende Ansatzpunkt.

---

## If Proceeding

Nicht zutreffend.

---

## If Pivoting

**Pivot direction:** Direkte Arbeit am lebendigen Netz statt Regler. Schiffe fahren sichtbar und stauen sich in Rotterdam; ein Tipp auf den Stau bietet 2 bis 3 konkrete Maßnahmen, zum Beispiel „Süd bekommt ein Schiff mehr“.
**What to keep:** Interaktives Netzbild, sofort springende Prognose, Rechenmodell des Nachweises.
**Next step:** `/prototype` mit `PIVOT-NOTE.md`

---

## If Killing

Nicht zutreffend.

---

## Lessons Learned

- **What assumptions were broken by actually building this?**
  Abstrakte Stellgrößen sind nicht „einfach dargeboten“. Säule 2 (Tiefe in einfacher Hand) verlangt mehr als einen klaren Screen: Die Ursachen müssen sichtbar sein.

- **What surprised us that didn't show up in the brainstorm?**
  Die Verständlichkeit scheitert bereits vor dem Nachweis, bei der Bedeutung der Regler. Der Wunsch nach einem dynamischen Netz kollidiert außerdem mit der Regel des Visual Identity Anchor, Animation sei nur Atmosphäre. Das muss in `/art-bible` entschieden werden.

- **What would we test differently next time?**
  Zusammengehörige Eingriffe als eine Maßnahme zusammenfassen, Engpass und Nachfrage im Bild zeigen, und den Test von Personen ohne Konzeptkenntnis machen lassen.

---

> *Prototype code location: `prototypes/linienwerk-kern-concept/`*
> *This code is throwaway. Never refactor into production.*
