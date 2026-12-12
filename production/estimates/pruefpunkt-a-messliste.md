# Messliste für Prüfpunkt A und die Folgemessungen

Erstellt: 2026-11-23. Grundlage sind Producer-Punkt 3 und die akzeptierten Risiken 1, 2 und 7 aus `production/gate-checks/gate-check-technical-setup-2026-11-23.md` sowie die Einordnung der Warnungen in `design/gdd/gdd-cross-review-2026-11-21.md`.

## Befund beim Anlegen

Acht Messungen wurden im Cross-Review auf „Prüfpunkt A“ gelegt. Bei Prüfpunkt A sind aber nur Simulationskern, Weltdaten, ein minimales Netz mit Fracht und Schiffen, Spielstand und Prognose gebaut (Schätzung, Aufteilung Zeile 2). Wirtschaft mit Kredit, Investitionen, Engpass, Brennpunkte, KI-Reederei und Test-Messung kommen erst bis B oder C.

Die Liste legt deshalb jede Messung auf den frühesten Prüfpunkt, an dem die nötigen Systeme stehen. An A bleiben die Messungen zur Rechenzeit, die die Kern-ADR braucht.

## Zeitbox

Höchstens 5 Stunden Bau für alle Messungen zusammen, aufgeteilt auf A 2,5 h, B 2 h und C 0,5 h. Wird eine Zeitbox überschritten, bricht die Messung ab, und der Nutzer entscheidet über den Rest. Die Stunden laufen im Topf Bau und stehen in `production/hours.md` mit dem Vermerk „Messliste“.

## Messungen

**Art:** „Kriterium“ heißt, das Ergebnis entscheidet über einen Wert oder eine Regel. „Daten“ heißt, das Ergebnis geht an den Nutzer zur Entscheidung, ohne festen Schwellenwert.

### An Prüfpunkt A (2,5 h)

| ID | Frage | Messung | Art | Folge |
|---|---|---|---|---|
| D5 | Wie lange rechnen 6 Kontrollverläufe über 48 h mit den echten Fachsystemen von A? Hochgerechnet sind es etwa 2 525 ms (`simulationskern.md:348`). | Kern mit Netz, Fracht und Schiffen auf dem iPhone. 3 Maßnahmen und 2 Investitionen, 48 h Abwesenheit. Gemessen werden Rechenzeit und spürbare Zeit bis „Bereit“. | Kriterium | Liegt die Rechenzeit über 2 000 ms, geht der Vorschlag `investitionen_nachweis_max` = 1 an den technical-director. |
| Dauerlast | Was kostet der schlimmste Fall von 72 s je 48 h (`simulationskern.md:498`) an Akku und Wärme? | Derselbe Aufbau mit 3 Versuchen. Gemessen werden Wanduhr, Akkustand vorher und nachher und eine spürbare Drosselung. | Daten | Die Kern-ADR legt fest, ob Kontrollverläufe bei niedrigem Akku oder Drosselung zurückgestellt werden. |
| S2-b | Wie lange dauert ein Prognose-Lauf auf dem Gerät? Hochgerechnet sind es 15,5 s (`prognose.md:282`). | Prognose mit den Fachsystemen von A auf dem iPhone. | Daten | Die Kern-ADR legt die Rangfolge Live, Prognose, Kontrollverlauf fest. |

### An Prüfpunkt B (2 h)

Bei B ist die Kernschleife mit beiden Netzstilen gebaut. Gemessen wird in einem kopflosen 14-Tage-Lauf. Den Lauf baut man einmal, alle Messungen von B lesen ihn aus.

| ID | Frage | Messung | Art | Folge |
|---|---|---|---|---|
| D1 | Ist Kredit bei `zins_bp` 100 fast immer richtig? | Kasse an Tag 14 mit vollem Kredit, ohne Kredit und mit `zins_bp` 400 | Daten | Der Nutzer entscheidet, ob `zins_bp` steigt; die Fantasie „Hebel“ steht schon. |
| D3 | Wie groß ist der Abstand von Hub zu Direkt über 14 Tage? | Erlös beider Netzstile bei gleichem Start | Daten | Säule 5 ist nicht Teil des MVP-Tests. Die Zahl geht in Wirtschaft OQ 1 ein. |
| D4 | An welchem Tag sind alle Senken gekauft? Wie hoch ist der mittlere Erlös je TEU? | Kaufzeitpunkte und Kasse im 14-Tage-Lauf, verlängert bis Tag 40 | Daten | Den Text in Investitionen anpassen und die Senke aus Fortschritt (Alpha) danach planen. |
| D7 | Entsteht im Test ein Kai-Engpass? | Anläufe je Hafen und Tag sowie Ereignisse „Bei Stau“ und „Am Kai“ bis Tag 14 | Kriterium | Ohne Engpass bis Tag 14 wählt der Nutzer zwischen (b) Ereignis senkt Kais, (c) zweite Wachstumsphase und (d) neuer Knopf für den Kai-Durchsatz. |
| G3 | Wie groß ist der Anteil der Maßnahmen am Erlöszuwachs? | Lauf mit und ohne Maßnahmen bei gleichen Investitionen | Daten | Säule 3 bewerten. Nötigenfalls die Wirkung der Maßnahmen nachschärfen. |

### An Prüfpunkt C und im Echtzeit-Test (0,5 h Auswertung)

| ID | Frage | Messung | Art | Folge |
|---|---|---|---|---|
| D6 | Wirkt die KI bis Tag 14 als Maßstab? (KI OQ 8) | Linien und Kasse der KI im 14-Tage-Lauf | Daten | Bleibt es bei „Kartenbelebung“, gilt Option (c) vom 2026-11-21 weiter. |
| P5 | Senkt `prognose_seed` die Trefferquote an Häfen, die mit der KI geteilt sind? | Trefferquote an geteilten und an anderen Häfen getrennt auswerten | Daten | Bei einem deutlichen Abstand bekommt die Test-Messung ein Kennzeichen. |
| G2 | Wie viele Fenster schneidet der Besuchstakt unter 6 h ab? | Auswertung der Test-Messung aus dem Echtzeit-Test | Daten | Prüfen, ob die Trefferquote verzerrt ist. |

## Verschobene Fristen

Die Messungen D1, D3, D4, D6, D7, G2, G3 und P5 standen auf „Prüfpunkt A“. Mit dieser Liste stehen sie auf B oder C, weil die Systeme vorher nicht gebaut sind. Das betrifft das akzeptierte Risiko 7 im Gate-Bericht vom 2026-11-23. Der Nutzer hat die neuen Fristen am 2026-11-23 bestätigt; der Gate-Bericht hat dazu einen Nachtrag.

**Folge für die Kern-ADR:** Der technical-director hatte die D5-Messung vor Accepted der Kern-ADR verlangt. Weil die Messung die Fachsysteme von A braucht, sollte die Kern-ADR nach der Entscheidung des Nutzers vom 2026-11-23 bis zur A-Messung Proposed bleiben. Diese Regel ist überholt: Die ADRs sind seit 2026-12-11/12 Accepted mit Revisionsklausel ‚Messung an Prüfpunkt A‘. Die D5-Messung an Prüfpunkt A bleibt Pflicht; ihr Ergebnis kann die Kern-ADR über die Revisionsklausel wieder öffnen.
