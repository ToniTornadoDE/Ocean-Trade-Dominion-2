<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Bleibt das Spiel mit Einstieg und abzuwaegenden Investitionen verstaendlich und fesselt es laenger? -->
<!-- Date: 2026-11-08 -->

# Concept Prototype Report: Linienwerk Tiefe

> **Date**: 2026-11-08
> **Prototype Path**: HTML
> **Concept File**: design/gdd/game-concept.md

---

## Hypothesis

Wenn der Spieler mit kurzem Einstieg startet und zwischen den Runden seinen Gewinn in etwas investiert, zwischen dem er abwägen muss, bleibt das Spiel verständlich und fesselt länger. Das wissen wir, wenn eine Person ohne Vorwissen nach 5 Runden ihre Investition begründen kann und weiterspielen möchte.

---

## Riskiest Assumption Tested

Mehr Tiefe durch Investitionen zerstört die Einfachheit nicht. Die Einfachheit blieb erhalten. Die Tiefe entstand aber nicht: Die genauen Prognosezahlen nahmen die Abwägung ab.

---

## Approach

Baut auf „Linienwerk Lebendiges Netz“ auf. Neu: Einstieg in drei Schritten, größere Frachtanzeige mit TEU-Zahl, nach jeder Runde eine Investition aus drei (zusätzlicher Kai, größere Schiffe, neue Kunden) mit Prognose und Preis, Wirkung im nächsten Rundenbericht, Hinweis bei „Vorrang“, dass nur die Reihenfolge wechselt.

**Path chosen:** HTML
**Reason for path:** Verständlichkeit und Entscheidungen, Verteilung per privatem Link.

**Shortcuts taken (intentional):**
- Fest eingetragene Werte, keine Speicherung
- Zeitraffer statt realer Stunden
- Keine freie Linienplanung, keine KI, keine Netzstile, keine Chronik, keine Flagge

Balance vor dem Test angepasst: Liegezeit 45 Minuten, Fracht wächst je Runde um 15 %, damit ein zweiter Kai etwas bringt und Brennpunkte nicht früh verschwinden.

---

## Result

Testperson ohne Vorwissen über Spiel und Regeln, vom Entwickler berichtet.

- Am Anfang unklar, was die Zahlen hinter den Quadraten bedeuten; Vermutung war dann die Warenmenge.
- „Zudem war es verwirrend, dass die roten Symbole oft so schnell wieder verschwunden sind, dass man nicht mal mehr drauf klicken konnte.“
- „Warum soll ich denn irgendwelche Angebote annehmen, bei denen ich ein Minus machen werde? Da würde ich immer ‚Nichts machen‘ auswählen.“
- Begründung der Investition: „Ich habe einfach immer nur auf die Zahlen geschaut, wo ich am meisten Geld dafür bekomme. Ich nehme natürlich nichts, wofür ich 0 oder super wenig bekomme. Ich habe nicht besonders strategisch gedacht, sondern nur auf die höchsten Zahlen geschaut.“
- Weiterspielen: „Ja, schon. Aber nicht mehr so lange, weil nach einer gewissen Zeit nicht mehr wirklich viel Neues passiert ist.“
- Bester Moment: das lebendige Netz.

---

## Metrics

| Metric | Value |
|--------|-------|
| Path used | HTML |
| Iterations to playable | N/A |
| Prototype duration | wenige Stunden |
| Playtesters | 0 intern / 1 extern (ohne Vorwissen) |
| Feel assessment | Lebendiges Netz trägt; Entscheidungen reduzieren sich auf „höchste Zahl“; Reiz lässt nach einigen Runden nach |
| Hypothesis verdict | PARTIALLY CONFIRMED |

---

## Recommendation: PROCEED

Eine Person ohne Vorwissen hat Ablauf und Maßnahmen verstanden und würde weiterspielen; das war die Kernfrage nach zwei Durchgängen. Die offenen Punkte sind Designfragen und gehören in die GDDs. Ein vierter Wegwerf-Prototyp würde sie kaum besser klären.

---

## If Proceeding

- **Core tuning values discovered:** Ein Kai mit 45 Minuten Liegezeit erzeugt Stau bei etwa 5 bis 7 Schiffen; 15 % Frachtwachstum je Runde hält Brennpunkte länger am Leben; ein weiterer Kai über den zweiten hinaus brachte fast nichts. Alle Werte stammen aus einem Wegwerf-Modell.
- **Assumptions confirmed:** Das Spiel lässt sich aus einem lebendigen Netz mit konkreten Maßnahmen verstehen. Bewegung trägt das Spielgefühl.
- **Assumptions disproved:** Exakte Prognosen stützen keine Abwägung, sie ersetzen sie. Maßnahmen, die erst später wirken, sehen bei Prognosen bis Rundenende sinnlos aus. Abstrakte Regler sind nicht „einfach dargeboten“.
- **Emergent mechanics:** Keine.

**Konsequenzen für das Design:**
- Brennpunkte bleiben, bis das Problem gelöst ist.
- Die Prognose nennt Richtung und längerfristigen Nutzen statt exakter Summen.
- Einführung der Frachtzahlen klarer machen.
- Ereignisse und Fortschritt für den längeren Reiz.
- Wiedergefundene Einschränkung: Reale Stunden, Besuchsrhythmus und iPhone-Lauf der Tiefe-Version sind nicht geprüft; nur eine Testperson.

**Next steps:**
1. `/design-review design/gdd/game-concept.md`
2. `/gate-check`
3. `/art-bible`
4. `/map-systems`
5. `/design-system [mechanic]` (use learnings in Tuning Knobs and Formulas sections)

---

## If Pivoting

Nicht zutreffend.

---

## If Killing

Nicht zutreffend.

---

## Lessons Learned

- **What assumptions were broken by actually building this?**
  Die Prognose war als Stärke gedacht und wurde zum Entscheidungsersatz. Der Creative Director hatte vor genau diesem Effekt gewarnt.

- **What surprised us that didn't show up in the brainstorm?**
  Spieler lehnen Maßnahmen mit kurzfristigem Minus ab, auch wenn sie sich später lohnen würden.

- **What would we test differently next time?**
  Mehrere Personen ohne Vorwissen und einen längeren Zeitraum, um Abnutzung zu messen.

---

> *Prototype code location: `prototypes/linienwerk-tiefe-concept/`*
> *This code is throwaway. Never refactor into production.*
