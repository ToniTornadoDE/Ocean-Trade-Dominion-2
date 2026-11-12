# PROTOTYPE - NOT FOR PRODUCTION

# Spike-Notiz: Simulationskern-Spike 2, Budgets (2026-11-09)

## Frage

Erfüllt GDScript im Web-Build auf dem iPhone 18 Pro die Budgets aus `design/gdd/simulationskern.md`, und was kosten volle und begrenzte Kontrollverläufe?

## Ergebnis

**PARTIAL.** Mit künstlichen Ereignissen hält der Kern alle Budgets auf dem Referenzgerät ein und lässt bei 26 000 Ereignissen je Tag 30,6 µs je Ereignis für die Fachsysteme frei. Das ist eine Untergrenze: Ob das fertige Spiel die Budgets einhält, kann dieser Spike nicht zeigen, weil die Fachsysteme und das echte Rendering fehlen. Godot 4.7.2 mit GDScript bleibt für den Kern tragfähig.

| Kriterium | Ergebnis |
| ---- | ---- |
| AC-51 Nachholen 48 h unter 2 s, Nachholtempo über 1 | JA auf dem iPhone 18 Pro, künstliche Ereignisse: 414 ms, 212 285-fach |
| AC-52 erste Prognose-Anzeige unter 100 ms | JA, 7 ms (Maximum 8 ms), mit Einschränkung zur Messschwelle, siehe unten |
| AC-52 Scheiben innerhalb der Grenze | JA, längste Scheibe 9 ms bei Grenze 10,641 ms, 0 von 149 darüber, mit Einschränkung zur Messschwelle |
| AC-52 Scheiben ändern das Ergebnis nicht | JA (`scheiben_gleich`) |
| AC-54 Kosten je Bauart, gewählte Bauart | Dokumentiert: voll 1 683 ms, begrenzt auf 4 h 142 ms. Der Nutzer wählt **begrenzt mit Deckel 48 Stunden**. Kausal-Tags waren nicht Teil der Messung. |

**Einschränkung zur Messschwelle:** Der Timer auf dem iPhone löst 1000 µs auf. Werte unter dem Zehnfachen gelten nach dem Messverfahren als nicht gemessen, deshalb meldet die Seite `ac52_erstanzeige` und `ac52_scheibe` als `NICHT GEMESSEN`. Das JA oben ist meine Bewertung: 7 ms liegen auch mit ± 1 ms klar unter 100 ms. Bei der Scheibe ist der Abstand kleiner (9 ± 1 ms gegen 10,641 ms), die Zählung 0 von 149 stützt das Ergebnis aber zusätzlich.

### Messwerte

Bezug 26 000 Ereignisse je Tag, tatsächlich 25 903. Der Warmlauf zählt nicht zum Median; „kalt“ nennt seinen Wert.

| Messung | Headless | Chromium 157 (VM) | iPhone 18 Pro, Safari 27.2 |
| ---- | ---- | ---- | ---- |
| 48 h nachholen, Median | 618 ms | 844 ms | 414 ms (kalt 417, Maximum 414) |
| Kosten je Ereignis | 11,9 µs | 16,3 µs | 8,0 µs |
| Nachholtempo | nicht gemessen | 26 605-fach | 212 285-fach |
| Bildzeit | nicht gemessen | 34 ms | 16 641 µs (60 Hz), `scheiben_budget_us` 8641 |
| Erste Prognose, Median | nicht gemessen | 34,8 ms | 7 ms (Maximum 8) |
| Längste Scheibe / Grenze | nicht gemessen | 22,2 / 12 ms | 9 / 10,641 ms |
| Scheiben über der Grenze | nicht gemessen | 43 von 453 | 0 von 149 |
| Kopie 442 KB, `duplicate(true)` | 2,2 ms | 1,5 ms | 0,561 ms |
| Kontrollverlauf voll, 48 h, 3 Eingriffe, 4 Verläufe | 2,27 s | 2 922 ms | 1 683 ms (Maximum 1 711) |
| Kontrollverlauf begrenzt, 4 h | 186 ms | 258 ms | 142 ms (Maximum 145) |

Auf dem iPhone kostet außerdem der `var_to_bytes`-Rundweg 1,888 ms und eine flache Kopie 4 µs.

| Soll je Tag | Tatsächlich | Budget je Ereignis | Kern (iPhone) | Bleibt für Fachsysteme |
| ---- | ---- | ---- | ---- | ---- |
| 26 000 | 25 903 | 38,6 µs | 8,0 µs | 30,6 µs |
| 8 700 | 8 658 | 115,5 µs | 7,4 µs | 108,1 µs |
| 2 900 | 2 825 | 354,0 µs | 6,9 µs | 347,1 µs |

Das Ergebnisbild `ergebnis-3-ziele.png` rundet die unterste Zeile auf 2 800.

Die Differenzen Hauptverlauf minus Kontrollverlauf sind auf Chromium und iPhone identisch (voll `88057432,173371183,254695598,516124120`; begrenzt `7590499,12049468,11955304,31595236`).

**Scheiben-Überzüge:** Sie traten nur in Chromium in der VM auf (34 ms Bildzeit). Auf dem iPhone lag keine Scheibe über der Grenze.

**Messverfahren:** Ein Warmlauf, dann 5 Läufe beim Nachholen und bei der Prognose, 3 Läufe beim Kontrollverlauf und beim Lauf in Scheiben; berichtet werden Median und Maximum. Web-Build mit `variant/thread_support=false`.

**Belege:** `ergebnisse/20261109-124102-580276.json` (iPhone), `ergebnisse/20261109-123927-685169.json` (Chromium), `ergebnis-3-ziele.png`, `chromium-390x844.png`. Nicht gewertet werden `ergebnisse/20261109-124024-503200.json` und `ergebnisse/20261109-124026-478278.json` (Spike-1-Format aus dem Safari-Cache) sowie `ergebnisse/20261109-123646-369003.json` (Chromium vor dem Warmlauf-Fix).

## Befunde für die Produktion

- **Kontrollverlauf:** Gewählt ist die begrenzte Bauart mit Deckel 48 Stunden, also `fenster_max_s` 172 800 s. Der Wert steht noch nicht im GDD; das Nachweis-GDD legt ihn mit eigener Freigabe fest.
- **Wartezeit im Spiel, gerechnet:** Bei einem Scheibenbudget von 8,641 ms je 16,641 ms Bild dauern 1 683 ms Rechenzeit rund 3,2 Sekunden bis zum Ergebnis.
- **Hochrechnung, nicht gemessen:** Schöpfen die Fachsysteme das Budget von 38,6 µs je Ereignis aus, wachsen die Kosten um den Faktor 4,8 auf rund 8,1 s Rechenzeit und rund 15,6 s Wartezeit. Der Nachweis muss eine solche Wartezeit tragen oder die Kosten beim Bau neu messen.
- **Kopie:** `duplicate(true)` ist auf dem iPhone rund dreimal schneller als der `var_to_bytes`-Rundweg. Beide sind bei 442 KB klein gegenüber dem Bildbudget.
- **Copy-on-Write:** Eine flache Kopie eines Packed Arrays kostet ohne Schreibzugriff nichts Messbares. Wer die Kopie messen will, muss einen Schreibzugriff erzwingen.
- **Safari-Cache:** Safari lieferte nach dem Wechsel von Spike 1 zu Spike 2 zunächst den alten Build. Spätere iPhone-Messungen brauchen eine Build-Kennung auf der Seite und im Ergebnis.
- **VM ist kein Maßstab für Scheiben:** Chromium in der VM überzieht wegen der Bildzeit von 34 ms; Budget-Urteile zu Scheiben gelten nur auf dem Referenzgerät.

## Nicht geprüft

Echte Fachsysteme, echtes Rendering (`render_us` bleibt der Platzhalter 6000), Kausal-Tags, Spielstand und Journal (Spike 3), Android und schwächere iPhones, längere Dauerlast oder Wärme. Annahmen im Prüfaufbau: Ballast von 3000 Ladungen und 5000 Buchungen; die 26 000 Ereignisse je Tag entsprechen 120 Schiffen mit dreifacher Ereignisdichte, der Faktor ist eine Annahme. Der Kontrollverlauf „begrenzt“ wurde nur mit 4 Stunden gemessen; der gewählte Deckel entspricht der Messung „voll, 48 h“.

## Bau-Zeit

Rund 17 Minuten laut Zeitstempeln von der Freigabe bis zum iPhone-Ergebnis. Zählt als Bau gegen Prüfpunkt A.

## Nächster Schritt

Investigate further: Spike 3 zum Spielstand. Er braucht zuerst Quellen zu `user://` und IndexedDB. Werte im GDD und der Haken im Konzept werden erst mit eigener Freigabe geändert.
