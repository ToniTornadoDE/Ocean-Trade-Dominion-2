# Fracht und Nachfrage

> **Status**: Approved (Re-Review vom 2026-11-12, vom Nutzer freigegeben; Empfehlungen des Re-Reviews eingearbeitet; Nachtrag T_min_s 1800 und Player Fantasy)
> **Author**: Nutzer + Agenten
> **Last Updated**: 2026-12-24 (Regel 16 `startladung`, Zustand Fährt, Startwerte und AC-77: Die Startschiffe legen beladen ab; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-23 (veraltete Vorläufig-Tags bereinigt, Gate-Check Lauf 3); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: W9, W19, A7, W7); zuvor 2026-11-22 (Status-Zellen „Designed“ und „nicht entworfen“ auf Approved; zuvor 2026-11-16 (Nachzug Karte und Netzdarstellung))
> **Last Verified**: 2026-11-12
> **Implements Pillar**: Säule 1 (Läuft von selbst), Säule 4 (Kurzer Besuch, volle Wirkung)

## Summary

Fracht und Nachfrage erzeugt an jedem der 12 Häfen in zufälligen Abständen Ladungen in TEU, jede mit Herkunft und Ziel nach einem Schwerkraftmodell, lässt sie ohne Verfall warten und führt sie über Umladen bis zum Ziel. Der Spieler steuert keine einzelne Ladung; er sieht Frachtberge und ungenutzte Nachfrage als Frachtpunkte und antwortet mit Netz, Takt und Schiffen. Das System liefert die Brennpunkte Frachtberg und leere Linie; die Nachfrage wächst bis etwa Tag 15 auf das Doppelte und wandert danach in Wellen weiter, sodass das Netz in Bewegung bleibt.

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Simulationskern, Weltdaten, Liniennetz und Takt, Schiffe und Reisen`

## Overview

Fracht und Nachfrage erzeugt die Container, die das Netz bewegt. Jeder der 12 Häfen hat zwei Gewichte: **Aufkommen** (wie viel Fracht er versendet) und **Anziehung** (wie viel Fracht ihn als Ziel wählt). Daraus rechnet das System die Nachfrage je Hafenpaar (Schwerkraftmodell, Entscheidung des Nutzers) und erzeugt in zufälligen Abständen Ladungen in TEU, jede mit Herkunft und Ziel. Ladungen warten am Hafen ohne Verfall, bis ein Schiff einer Linie sie über `ladung_holen` in Richtung Ziel mitnimmt. Am Ausstiegshafen entscheidet das System: Ziel erreicht, dann ist die Ladung abgeliefert und wird an Wirtschaft und Abrechnung gemeldet; sonst wartet sie dort auf die nächste passende Linie (Umladen). Den Weg über Linien wählt Fracht und Nachfrage selbst. Nachfrage wächst und wandert, indem sich die Gewichte deterministisch verschieben; so entstehen laufend neue Frachtberge und leere Linien. Das Wachstum endet bei `aufkommen_max`, mit den Startwerten etwa an Tag 15; danach verschieben nur noch die Wellen der Anziehung die Nachfrage (eine zweite Wachstumsphase steht in den Open Questions).

Der Spieler steuert keine einzelne Ladung (Säule 1). Er sieht wartende Fracht als Frachtpunkte am Hafen und antwortet mit Netz, Takt und Schiffen. Ohne dieses System hätten Schiffe nichts zu tragen, und die Brennpunkte Frachtberg und leere Linie gäbe es nicht. Weil nichts verfällt, kostet eine Abwesenheit keine Fracht, nur entgangene Lieferungen (Säule 4).

## Player Fantasy

„Ich sehe, wo die Welt auf mich wartet.“ Der Spieler ist Reeder, nicht Disponent: Er schiebt keine Kisten, er liest die Karte. Gefüllte Frachtpunkte sind Ladung, die sein Netz schon erreicht; Umriss-Punkte sind Märkte, zu denen noch keine Linie führt. Kommt er nach Stunden zurück, ist nichts verdorben. Die Fracht hat gewartet, und die Frage ist nur, wo eine Linie, ein Takt oder ein Schiff am meisten bewegt. Der Lohn ist der Moment „Der Berg schmilzt, weil meine Linie läuft“ (Game Feel): Wirkung durch Netzentscheidungen, nicht durch Einzelbefehle (Säule 1). Weil Nachfrage wächst und wandert, lohnt der Blick auf die Karte bei jedem kurzen Besuch neu (Säule 4).

## Detailed Design

### Core Rules

1. **Gewichte.** Jeder Hafen aus den Weltdaten hat bei Fracht und Nachfrage zwei Werte: `aufkommen` (TEU je Spieltag, die er versendet) und `anziehung` (Gewicht, mit dem er als Ziel gewählt wird). Die Startwerte stehen in der Regeldatei von Fracht und Nachfrage je Hafenkennung (Weltdaten führt keine Nachfragewerte). Der Zustand hält die aktuellen Werte, weil Wachstum und Wandern sie ändern.
2. **Ladung.** Eine Ladung ist ein Bewegungsobjekt (Simulationskern Regel 16) mit Kennung (`quelle` des Ursprungshafens, Zähler), `herkunft`, `ziel`, `menge` in TEU, `besitzer`, `hafen` (wo sie wartet, sonst 0), `warten_seit`, `lade_hafen` (wo sie zuletzt auf ein Schiff ging, sonst 0). Häfen sind Stammobjekte der Welt (Besitzer 0). Es gibt im MVP eine Frachtart.
3. **Entstehung (Entscheidung des Nutzers: einzeln per Zufall).** Jeder Hafen mit `aufkommen` > 0 hat genau ein geplantes Ereignis `fracht_entsteht` in Phase 10. Tritt es ein, zieht Fracht und Nachfrage drei Werte über `zufall_wert` mit der `quelle` des Hafens und dem zusammengesetzten Index 3n, 3n + 1, 3n + 2 (Simulationskern Regel 9): das Ziel, die Menge und den Abstand zum nächsten Ereignis (Formulas). Danach legt es die Ladung wartend am Hafen an, mit `besitzer` 0 und `warten_seit` = jetzt, und plant das nächste `fracht_entsteht`. Beim Anlegen der Welt setzt jeder Hafen mit `aufkommen` > 0 n = 0 und plant sein erstes `fracht_entsteht` zu `jetzt + abstand_s`; `w2` stammt dabei aus `zufall_wert(welt_seed, quelle_hafen, fracht_start, 0)`, sodass das erste eintretende Ereignis mit n = 0 zieht.
4. **Ziel.** Das Ziel wird gewichtet nach `anziehung` unter allen anderen Häfen gezogen; Ziele in derselben Region zählen mit `region_faktor` (Start 4, Entscheidung des Nutzers), damit kurze Linien tragen. Gezogen wird unter den Häfen, deren wartende Menge mit diesem Ziel am Ursprung unter `deckel_teu` liegt. Gibt es keinen solchen Hafen, entsteht keine Ladung; das nächste Ereignis wird trotzdem geplant.
5. **Deckel (Entscheidung des Nutzers).** Fracht entsteht auch ohne Weg zum Ziel; so bleibt ungenutzte Nachfrage sichtbar. Der Deckel je (Ursprung, Ziel) begrenzt nur die Entstehung. Umgeladene oder zurückgegebene Ladung zählt mit, wird aber nie abgewiesen. Nichts verfällt (Säule 4).
6. **Wachstum und Wandern.** Einmal je Spieltag (Weltzeit 00:00, Phase 5) wendet das Ereignis `nachfrage_wandel` das Wachstum auf alle `aufkommen` an und verschiebt nach festem Plan `anziehung` zwischen Häfen (Formulas). Ereignisse (klein) kann über `nachfrage_faktor` zeitweise einen Hafen verstärken oder schwächen.
7. **Besitz (Entscheidung des Nutzers: geteilt, wer zuerst lädt).** Wartende Ladung mit `besitzer` 0 kann jedes Schiff laden, dessen Besitzer einen Weg zum Ziel hat. Beim Laden erhält die Ladung den Besitzer des Schiffs und behält ihn. Hat dieser Besitzer vom aktuellen Hafen keinen Weg mehr zum Ziel, wird sie wieder Welt-Ladung (`besitzer` 0), und ihre `herkunft` wird der aktuelle Hafen. Ein späterer Träger erhält so nur den Erlös ab hier, nicht den der ganzen Direktstrecke (Entscheidung des Nutzers, 2026-11-22, Cross-Review W7). Der Deckel (Regel 5) zählt nach dem Hafen, an dem die Ladung wartet, und bleibt davon unberührt.
8. **Wegplan (Entscheidung des Nutzers: wenigste Umstiege).** Je Besitzer hält Fracht und Nachfrage einen Wegplan: für jeden Hafen und jedes Ziel die erste Linie, ihre Richtung und den Ausstiegshafen. Es zählen nur bediente Linien: aktive Linien des Besitzers mit mindestens einem zugeteilten Schiff (Regel 15; Entscheidung des Nutzers nach dem Review vom 2026-11-12). Eine Linie ohne Schiffe ist kein Weg. Kriterien in dieser Reihenfolge: wenigste Linien, dann kürzeste Summe der Distanzen entlang der Hafenfolgen der genutzten Abschnitte, dann kleinere `quelle` der ersten Linie, dann kleinere Kennung des Ausstiegshafens. Der Ausstiegshafen legt die Richtung fest, weil eine Pendellinie keinen Hafen zweimal anläuft. Der Ausstiegshafen ist das Ziel, wenn die Linie es anläuft, sonst der Umstieghafen. Der Plan hängt an der Menge der Linien des Besitzers, die bei Liniennetz aktiv und bei Fracht bedient sind. Er wird genau dann neu gerechnet, wenn `linie_angelegt`, `linie_aufgeloest` oder `linie_bedient` diese Menge ändert; ein Signal oder Ruf, der sie nicht ändert, rechnet nichts neu. Beim Auflösen einer bedienten Linie kommen `linie_aufgeloest` und `linie_bedient(nein)` im selben Kommando; gleich in welcher Reihenfolge, nur der erste ändert die Menge, der Plan rechnet also genau einmal. Ein Taktwechsel ändert den Plan nicht.
9. **`ladung_holen(hafen, linie, richtung, frei)`.** Kandidaten sind die wartenden Ladungen am Hafen mit `besitzer` 0 oder dem Besitzer des Schiffs, deren Wegplan dieses Besitzers genau diese Linie und Richtung nennt. Vor der Auswahl holt Fracht bei Engpass und Grundsätze `lade_regeln(besitzer, hafen)` ab (dort Regel 12): Es streicht Welt-Ladung, deren Weg über einen Umsteigehafen führt, an dem die Umsteige-Bremse greift (dort Regel 10), ordnet nach der Wahl Beim Laden des Besitzers (dort Regel 7; Standard `aelteste`: früheste `warten_seit`, dann kleinere Kennung) und füllt bis `min(frei, Höchstmenge)`; die Höchstmenge ist `kurz_teu` bei `kurz_laden`, sonst gilt `frei`. Passt die letzte Ladung nicht ganz, wird sie geteilt: Der fahrende Teil bekommt eine neue Kennung, der Rest behält Kennung und `warten_seit`. Die geladene Ladung behält `warten_seit` und setzt `lade_hafen` auf diesen Hafen; der fahrende Teil einer geteilten Ladung übernimmt `warten_seit` des Rests. Jede Ladung wird als Posten übergeben: Kennung, Menge, Ausstiegshafen.
10. **`ladung_abgeben(hafen, posten)`.** Ist `hafen` das Ziel, ist die Ladung abgeliefert: Fracht meldet `fracht_abgeliefert(besitzer, herkunft, ziel, menge)` an Wirtschaft und Abrechnung und entfernt sie. Sonst wartet sie am Hafen mit `warten_seit` = jetzt (Umladen).
11. **`ladung_zurueck(hafen, posten)`.** Wie `ladung_abgeben`: am Ziel abgeliefert, sonst wartend am Hafen. Ist `hafen` der `lade_hafen` der Ladung, behält sie ihr `warten_seit`, denn sie hat den Hafen nicht verlassen (Schiffe und Reisen Regel 10: der Ausstieg liegt immer in Fahrtrichtung voraus); sonst gilt `warten_seit` = jetzt (Entscheidung des Nutzers, 2026-11-12). Regel 7 gilt danach unverändert.
12. **Determinismus.** Alle Listen sind nach Kennung oder dem genannten Schlüssel geordnet. Alle Divisionen nutzen `rund_div`, außer den in Formulas mit `ab_div` genannten Stellen; es gibt kein Fließkomma (Simulationskern Regeln 7 und 8).
13. **Zustand.** Abschnitt `fracht`, Version 1: Gewichte, Faktoren, wartende und fahrende Ladungen, Zähler je Hafen, Index je Hafen, die Menge der bedienten Linien und die Zähler abgelieferter TEU (gesamt je Besitzer, heute je Besitzer und Zielhafen). Wegpläne gehören nicht zum Zustand; sie werden nach dem Laden eines Spielstands aus dem Liniennetz und den bedienten Linien neu gerechnet.
14. **Lesesicht.** Je Hafen wartende TEU gesamt, aufgeteilt in Welt-Ladung und Ladung je Besitzer, und je Ziel; je Besitzer, Hafen und Ziel die erste Linie des Wegplans oder „kein Weg“; je Linie und Richtung die wartenden TEU, deren Wegplan des Linienbesitzers diese Linie nennt (Welt-Ladung und eigene Ladung; sichtbare Nachfrage, Lehre aus dem Prototyp); je Besitzer und Hafenpaar, ob ein Weg besteht; abgelieferte TEU gesamt je Besitzer und heute je Besitzer und Zielhafen. `nachfrage_wandel` setzt die Tageszähler um 00:00 Weltzeit auf 0, bevor es das Wachstum anwendet.
15. **`linie_bedient(linie, bedient)`.** Schiffe und Reisen ruft es im selben Schritt, in dem `schiffe_zugeteilt` einer Linie von 0 auf mindestens 1 steigt (`bedient` ja) oder auf 0 fällt (nein). Fracht und Nachfrage führt die Menge der bedienten Linien im Zustand und rechnet den Wegplan des Linienbesitzers nach Regel 8 neu. Eigene wartende Ladung ohne Weg mehr wird nach Regel 7 Welt-Ladung; Posten auf Schiffen bleiben unberührt. Ein Ruf, der nichts ändert, rechnet nichts neu.
16. **`startladung(besitzer, hafen, ziel, menge)`** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Investitionen und Netzstile ruft es nur im Startzustand einer neuen Welt, je Startschiff höchstens einmal (dort Regel 15). Es legt eine fahrende Ladung an: `herkunft` und `lade_hafen` sind der Heimathafen, `ziel` ist der zweite Hafen der Startlinie, `besitzer` ist der Besitzer des Schiffs, `warten_seit` die Gründungssekunde. Die Kennung kommt aus dem Zähler des Heimathafens wie bei jeder Ladung. Zurück kommt der Posten mit Kennung, Menge und Ausstiegshafen. Es zieht keinen Zufall, erhöht keinen Ereigniszähler und zählt nicht zum Deckel, weil die Ladung nicht wartet. Die Ankunft läuft nach Regel 10 mit gewöhnlichem Erlös. Bei `menge` 0 entsteht nichts.

### States and Transitions

| Zustand | Bedeutung | Übergänge |
| ---- | ---- | ---- |
| Wartet (Welt) | am Hafen, `besitzer` 0 | → Fährt bei `ladung_holen` |
| Fährt | Posten auf einem Schiff; entsteht durch `ladung_holen`, bei der Gründung auch durch `startladung` (Regel 16) | → Abgeliefert bei `ladung_abgeben` oder `ladung_zurueck` am Ziel; → Wartet (Besitzer) sonst |
| Wartet (Besitzer) | am Umstieg- oder Rückgabehafen | → Fährt bei `ladung_holen` desselben Besitzers; → Wartet (Welt), wenn dessen Netz keinen Weg mehr hat |
| Abgeliefert | gemeldet und entfernt | Ende |

### Interactions with Other Systems

| System | Richtung | Daten |
| ---- | ---- | ---- |
| Simulationskern | Fracht nutzt | Ereignisse `fracht_entsteht` (Phase 10), `nachfrage_wandel` (Phase 5), `zufall_wert`, Zustand `fracht` |
| Weltdaten | Fracht liest | Häfen, Kennungen, Distanzen |
| Liniennetz und Takt | Fracht liest | Linien je Besitzer mit Hafenfolge; Signale `linie_angelegt` und `linie_aufgeloest` |
| Schiffe und Reisen | ruft Fracht | `ladung_holen`, `ladung_abgeben`, `ladung_zurueck`, `linie_bedient` |
| Investitionen und Netzstile | ruft Fracht | `startladung`, nur im Startzustand (Regel 16) |
| Wirtschaft und Abrechnung | Fracht meldet | `fracht_abgeliefert` |
| Engpass und Grundsätze | Fracht ruft | `lade_regeln(besitzer, hafen)` für Regel 9: Umsteige-Bremse, Ladefolge, Höchstmenge |
| Ereignisse (klein) | ruft Fracht | `nachfrage_faktor(hafen, faktor_pm, dauer_s)` |
| Karte, UI | lesen | Lesesicht Regel 14 |

## Formulas

Alle Formeln sind ganzzahlig und nutzen `rund_div` und `zufall_bereich(w, n) = (w · n) >> 32` aus dem Simulationskern. `ab_div(a, b)` ist die abrundende Ganzzahldivision für a ≥ 0 und b > 0; sie gilt nur an drei Stellen: Spieltag aus Sekunden (`anziehung`), Zahl der Stufen (`menge`) und Frachtpunkte der Karte (Visual/Audio). Alle anderen Divisionen nutzen `rund_div`. Die drei Ziehungen eines `fracht_entsteht` sind `w0`, `w1`, `w2` = `zufall_wert(welt_seed, quelle_hafen, fracht_entsteht, 3n / 3n + 1 / 3n + 2)`, n ist der Ereigniszähler des Hafens. Entsteht keine Ladung (Regel 4), bleiben `w0` und `w1` ungenutzt; der Index steigt trotzdem (Simulationskern Regel 9 verlangt nur streng steigend). `w2` bestimmt wie immer den Abstand.

The ziel formula is defined as:

`ziel = erstes j in K_i, aufsteigend nach Hafenkennung, mit kum_j > r`; `K_i = {j ≠ i : wartend_ij < deckel_teu}`; `gewicht_j = anz_eff_j · (region_faktor, wenn region_j = region_i, sonst 1)`; `kum_j = Σ gewicht_k für k in K_i, k ≤ j`; `W = Σ gewicht_j`; `r = zufall_bereich(w0, W)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| anz_eff_j | int | 6 bis 495 | calculated | Anziehung nach Welle und `nachfrage_faktor` |
| region_faktor | int | 1 bis 8, Start 4 | data file | Gewicht für Ziele in derselben Region (Entscheidung des Nutzers) |
| wartend_ij | int | 0 bis `deckel_teu` + Umladung | calculated | wartende TEU am Ursprung i mit Ziel j, jeder Besitzer |
| W | int | 0 bis 12 000 | calculated | Summe der zulässigen Gewichte |
| r | int | 0 bis W − 1 | calculated | gezogene Stelle |

**Output Range:** eine Hafenkennung ungleich i. Ist W = 0, weil alle Ziele am Deckel sind, wird `zufall_bereich` nicht aufgerufen und keine Ladung angelegt.
**Example:** Hamburg, alle Wellen bei 0, kein Ziel am Deckel. Gewichte: Rotterdam 120 · 4 = 480, New York 110, Savannah 70, Santos 70, Buenos Aires 50, Dakar 40, Durban 60, Singapur 130, Schanghai 140, Sydney 70, Perth 40; W = 1260. `w0` = 2555591991 ergibt r = 749. Die Summe überschreitet 749 bei Buenos Aires (480, 590, 660, 730, 780). Im Mittel gehen 480/1260 = 38 % des Hamburger Aufkommens nach Rotterdam, 183 TEU am Tag.

The menge formula is defined as:

`menge = min(menge_min + schritt · zufall_bereich(w1, stufen), deckel_teu − wartend_ij)`; `stufen = ab_div(menge_max − menge_min, schritt) + 1`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| menge_min | int | 10 bis 100, Start 10 | data file | kleinste Ladung in TEU |
| menge_max | int | `menge_min` bis 200, Start 60 | data file | größte Ladung in TEU |
| schritt | int | 1 bis 50, Start 10 | data file | Stufe; muss die Spanne ohne Rest teilen, sonst werden die Regeldaten beim Laden abgewiesen |
| m_mittel | int | Start 35 | calculated | `rund_div(menge_min + menge_max, 2)`; bei ungerader Summe rundet die Hälfte nach oben |

**Output Range:** 1 bis `menge_max`. Die Kappung macht den Deckel hart; der Rest kann außerhalb der Stufen liegen.
**Example:** `w1` = 1234567890, 6 Stufen: `zufall_bereich` = 1, also 20 TEU. Bei 590 wartenden TEU wären es nur 10.

The abstand_s formula is defined as:

`T = clamp(rund_div(86400 · m_mittel, auf_eff), T_min_s, T_max_s)`; `T_lo = rund_div(T · (1000 − streu_pm), 1000)`; `T_hi = rund_div(T · (1000 + streu_pm), 1000)`; `abstand_s = T_lo + zufall_bereich(w2, T_hi − T_lo + 1)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| auf_eff | int | 0 bis 4200 | calculated | Aufkommen in TEU je Tag nach `nachfrage_faktor` |
| streu_pm | int | 0 bis 900, Start 500 | data file | halbe Breite der Gleichverteilung |
| T_min_s | int | 600 bis 7200, Start 1800 | data file | schützt das Ereignisbudget; 1800 lässt doppeltes Aufkommen ungeklemmt und Raum für einen Faktor (Entscheidung des Nutzers nach dem Re-Review vom 2026-11-12) |
| T_max_s | int | 43 200 bis 259 200, Start 172 800 | data file | begrenzt die Trägheit kleiner Häfen |

**Output Range:** 900 bis 259 200 s bei den Startwerten der Stellschrauben. Im Mittel liefert der Hafen `auf_eff` TEU je Tag (Mittel der Menge durch Mittel des Abstands). Die Klemme ist festgelegtes Verhalten, keine Ladeprüfung: Liegt `auf_eff` über `m_mittel · 86400 / T_min_s` (bei den Startwerten 1680 TEU je Tag), liefert der Hafen höchstens diese Rate; liegt es unter `m_mittel · 86400 / T_max_s` (17,5), liefert er etwas mehr als `auf_eff`. Doppeltes Aufkommen klemmt bei den Startwerten nie. Oben klemmt ein Hafen nur, wenn `auf_eff` über 1680 liegt, also bei f > 1 680 000 / `aufkommen`; bei doppeltem Aufkommen gilt das für Schanghai ab f 1200; Häfen mit doppeltem Aufkommen bis 560 TEU klemmen auch bei f 3000 nicht. Dann wirkt der Faktor dort schwächer. Das Band dient der Abstimmung der Stellschrauben. Ist `auf_eff` 0, wird kein Ereignis geplant.
**Example:** Hamburg 480 TEU je Tag: T = 6300, Spanne 3150 bis 9450 s; `w2` = 3000000000 ergibt 7551 s. Etwa 13,7 Ladungen am Tag.

The wachstum formula is defined as:

`aufkommen' = min(aufkommen_max, aufkommen + rund_div(aufkommen · wachstum_pm, 1000))`, einmal je Spieltag bei `nachfrage_wandel`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| aufkommen | int | Startwert bis `aufkommen_max` | calculated | TEU je Tag, im Zustand |
| wachstum_pm | int | 0 bis 150, Start 50 | data file | Zuwachs je Tag (Entscheidung des Nutzers: 5 %) |
| aufkommen_max | int | Start 2 × Startwert | data file | Obergrenze je Hafen |

**Output Range:** monoton steigend bis `aufkommen_max`, dann stabil. Welt: 4500 TEU je Tag an Tag 0, 8919 an Tag 14.
**Example:** Hamburg 480, dann 504, … , 960 an Tag 15.

The anziehung formula is defined as:

`anziehung_i(tag) = basis_i + Σ_p s_ip · welle_p(tag)`; `welle_p(tag) = rund_div(amp_p · (P_p − 2 · |2 · ((tag + phase_p) mod P_p) − P_p|), P_p)`; `tag = ab_div(jetzt, 86400)`; `s_ip` = +1 für Hafen a des Paars p, −1 für Hafen b, sonst 0; `phase_p = zufall_bereich(zufall_wert(welt_seed, quelle_a, nachfrage_phase, 0), P_p)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| basis_i | int | 40 bis 140, Summe 1000 | data file | Startanziehung |
| amp_p | int | 0 bis `min(basis_a, basis_b) − anz_min` | data file | Ausschlag des Paars |
| P_p | int | 2 bis 365, gerade | data file | Periode in Tagen |
| anz_min | int | Start 25 | data file | Boden je Hafen |

**Output Range:** `welle_p` läuft als Dreieck zwischen −amp und +amp. Weil ein Paar denselben Betrag verschiebt, bleibt die Summe 1000. Der Wert wird aus dem Tag gerechnet, nicht fortgeschrieben, und driftet darum nie. Beim Laden der Regeldaten wird `basis − amp ≥ anz_min` für beide Häfen jedes Paars geprüft. Jeder Hafen gehört zu genau einem Paar (Entscheidung des Nutzers: Wellen je Paar).
**Example:** Schanghai (140) und Sydney (70), amp 25, P 34, Phase 0: Tag 0 −25 (115 und 95), Tag 8 −1, Tag 9 +1, Tag 17 +25 (165 und 45), Tag 34 −25.

Start-Paare: Rotterdam–Dakar amp 15, P 24; Hamburg–Perth 15, 26; New York–Buenos Aires 20, 28; Savannah–Durban 20, 30; Singapur–Santos 25, 32; Schanghai–Sydney 25, 34.

The nachfrage_faktor formula is defined as:

`auf_eff = rund_div(aufkommen · f, 1000)`; `anz_eff = rund_div(anziehung · f, 1000)`; `f = faktor_pm`, wenn `jetzt < faktor_ende_s`, sonst 1000

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| faktor_pm | int | 250 bis 3000 | calculated | von Ereignisse (klein), auf diesen Bereich geklemmt |
| faktor_ende_s | int | ab jetzt | calculated | jetzt + `dauer_s` |

**Output Range:** 0,25- bis 3-fach. Je Hafen gilt höchstens ein Faktor; ein neuer ersetzt den alten. Das Ende wird beim Lesen geprüft, es braucht kein Ereignis. Auf das Aufkommen wirkt ein neuer Faktor ab dem nächsten `fracht_entsteht`.
**Example:** Hamburg 480 mit 1500 ergibt 720 TEU je Tag, T = 4200 s.

The deckel_teu value is defined as:

`deckel_teu = 600` je gerichtetem Hafenpaar (Entscheidung des Nutzers)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| deckel_teu | int | 120 bis 3000, Start 600 | data file | wartende TEU je (Ursprung, Ziel), ab denen keine Ladung für dieses Paar entsteht |

**Output Range:** je Hafen höchstens 11 · 600 = 6600 TEU aus Entstehung, Welt 79 200. Umgeladene Ladung kommt dazu (Open Questions). Das größte Startpaar Schanghai–Singapur (291 TEU je Tag) ist nach 2,1 Tagen voll, die Startlinie Rotterdam–Hamburg (210) nach 2,9 Tagen.
**Example:** Hamburg nach Rotterdam mit 590 wartenden TEU: Eine neue Ladung wird auf 10 TEU gekappt, danach wird Rotterdam bei der Zielwahl ausgelassen.

The fracht_ereignisse_tag formula is defined as:

`E_fracht = Σ_i rund_div(86400, T_i) + 1`, summiert über alle Häfen mit `aufkommen` > 0

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| T_i | int | `T_min_s` bis `T_max_s` | calculated | mittlerer Abstand des Hafens |

**Output Range:** etwa 130 am Tag beim Start, 257 bei doppeltem Aufkommen (keine Klemme), höchstens 12 · 48 + 1 = 577 bei allen Häfen an `T_min_s`. Das sind höchstens 7,4 % des Anteils von 7800, den sich Fracht mit KI, Abrechnung und Ereignissen teilt (26 000 `ereignisse_pro_tag` des Simulationskerns minus 700 ‰ für Schiffe nach Schiffe und Reisen, `flotte_grenze`). `ladung_holen`, `ladung_abgeben` und `ladung_zurueck` sind Aufrufe, keine Ereignisse.
**Example:** Summe 4500 TEU je Tag bei 35 TEU im Mittel: 129 Ladungen und 1 `nachfrage_wandel`.

**Startwerte** (economy-designer, Tuning-Annahme, Prüfung im Zeitraffer):

| Hafen | Region | aufkommen TEU/Tag | basis (Anziehung) |
| ---- | ---- | ---- | ---- |
| Hamburg | Europa | 480 | 100 |
| Rotterdam | Europa | 620 | 120 |
| New York | Nordamerika | 460 | 110 |
| Savannah | Nordamerika | 280 | 70 |
| Santos | Südamerika | 320 | 70 |
| Buenos Aires | Südamerika | 200 | 50 |
| Dakar | Afrika | 140 | 40 |
| Durban | Afrika | 240 | 60 |
| Singapur | Asien | 640 | 130 |
| Schanghai | Asien | 700 | 140 |
| Sydney | Ozeanien | 260 | 70 |
| Perth | Ozeanien | 160 | 40 |
| Summe | | 4500 | 1000 |

Rangfolge nach echten Häfen; jede Region hat einen starken und einen schwachen Hafen. Ein Küstenfrachter bietet auf der Startlinie Hamburg–Rotterdam (65 sm) etwa 420 TEU je Richtung und Tag: 86 400 / (2 · `reise_s` 9750 + 2 · `liegezeit_s` 2640) · 120, Werte aus Schiffe und Reisen. Die Ströme von 183 und 210 TEU füllen ihn zu 44 und 50 %; der Rest der Starthäfen will nach Übersee und bildet den ersten Frachtberg. An den Häfen gibt es keinen Startbestand; nur die Startschiffe haben eine Ladung an Bord (Regel 16).

## Edge Cases

**Entstehung**
- **If `aufkommen` eines Hafens in den Regeldaten 0 ist**: Für ihn wird kein `fracht_entsteht` geplant. Er bleibt Ziel, wenn seine Anziehung größer als 0 ist.
- **If alle Ziele eines Hafens am Deckel sind**: Das Ereignis legt keine Ladung an, der Zähler n steigt um 1, und das nächste `fracht_entsteht` wird mit `w2` geplant. Das ist das stabile Niveau (Säule 4).
- **If die gezogene Menge den Deckel überschreiten würde**: Sie wird auf `deckel_teu − wartend_ij` gekappt (Formulas `menge`).
- **If ein `nachfrage_faktor` während eines geplanten `fracht_entsteht` beginnt oder endet**: Das geplante Ereignis bleibt. Der neue Wert gilt ab der nächsten Ziehung.
- **If ein Spieltag mehrfach nachgeholt wird**: `nachfrage_wandel` läuft für jeden Spieltag einzeln, in Tagesreihenfolge. Nachholen und live rechnen gleich (Simulationskern Regel 20). Die Wellen der Anziehung werden aus dem Tag gerechnet und brauchen kein Nachholen.

**Warten und Deckel**
- **If eine Ladung für ein Ziel ohne Weg entsteht**: Sie wartet am Ursprung und zählt zum Deckel. Entsteht später ein Weg, ist sie die älteste und fährt zuerst.
- **If umgeladene oder zurückgegebene Ladung ein Paar über den Deckel hebt**: Sie wird angenommen. Für dieses Paar entsteht keine neue Ladung, bis der Bestand unter den Deckel fällt. Nach oben begrenzt das nichts (Open Questions).
- **If zwei Ladungen dieselbe `warten_seit` haben**: Die kleinere Kennung fährt zuerst.

**Laden**
- **If `ladung_holen` mit `frei` 0, einer unbekannten oder einer aufgelösten Linie kommt**: Ergebnis ist eine leere Liste, der Zustand bleibt unverändert.
- **If Schiffe zweier Besitzer in derselben Sekunde am selben Hafen laden**: Es gilt die Reihenfolge der Ereignisse im Simulationskern. Das erste Schiff bekommt die Welt-Ladung, das zweite nur, was übrig ist.
- **If eine Ladung geteilt wird**: Der fahrende Teil bekommt die nächste Kennung des Ursprungshafens. Der Rest behält Kennung, Menge minus Teil und `warten_seit`. Teile werden nie wieder zusammengeführt.
- **If sich der Wegplan ändert, während eine Ladung fährt**: Der Ausstiegshafen des Postens bleibt. Am Ausstieg entscheidet der dann gültige Wegplan.

**Ausstieg und Rückgabe**
- **If ein Schiff Ladung zurückgibt, ohne abgefahren zu sein** (Schiffe und Reisen: am Kai ausscheidend oder auf Reede unzugeteilt): Die Ladung behält `warten_seit` und damit ihren Platz in der Reihenfolge (Regel 11). Ein geteilter Teil behält seine neue Kennung; Teile werden nicht zusammengeführt.
- **If `ladung_abgeben` oder `ladung_zurueck` einen Posten an einem anderen Hafen als dem Ausstiegshafen liefert**: Maßgeblich ist der tatsächliche Hafen. Ist er das Ziel, ist die Ladung abgeliefert, sonst wartet sie dort.
- **If ein Posten eine unbekannte Kennung trägt**: Der Fehlerzähler von Fracht und Nachfrage steigt um 1, der Posten wird verworfen. Der Fall ist ein Programmfehler und wird im Test als Fehler gewertet.
- **If eine Linie aufgelöst wird**: War sie bedient, wird der Wegplan ihres Besitzers genau einmal neu gerechnet (Regel 8). Wartende Ladung eines Besitzers ohne Weg mehr zum Ziel wird Welt-Ladung (Regel 7). Posten auf Schiffen behandelt Schiffe und Reisen (Regel 19 dort).
- **If der Besitzer einer wartenden Ladung keine Linien mehr hat**: Sie wird Welt-Ladung.
- **If eine Linie ihr letztes zugeteiltes Schiff verliert**: Schiffe und Reisen ruft `linie_bedient(linie, nein)`, der Wegplan wird neu gerechnet. Eigene wartende Ladung, deren Weg nur über diese Linie führte, wird Welt-Ladung mit dem aktuellen Hafen als `herkunft` (Regel 7); die schon gefahrenen Abschnitte bringen dem Spieler keinen Erlös. Die KI kann sie laden, die Karte zeigt sie als Umriss. Posten auf ausscheidenden Schiffen bleiben an Bord.
- **If eine Linie angelegt ist, aber noch kein Schiff hat**: Sie ist kein Weg. Fracht für ihre Ziele bleibt Welt-Ladung und erscheint als Umriss, bis das erste Schiff zugeteilt ist.

**Faktoren und Wachstum**
- **If `nachfrage_faktor` außerhalb von 250 bis 3000 kommt**: Er wird auf diesen Bereich geklemmt.
- **If `nachfrage_faktor` mit `dauer_s` ≤ 0 oder für einen unbekannten Hafen kommt**: Er wird abgelehnt, der Zustand bleibt unverändert.
- **If ein zweiter Faktor für denselben Hafen kommt**: Er ersetzt den ersten mit eigenem Ende.
- **If `aufkommen_max` erreicht ist**: Das Wachstum ist 0, `aufkommen` bleibt.

**Laden eines Spielstands**
- **If ein Spielstand geladen wird**: Die Wegpläne werden aus dem Liniennetz neu gerechnet, bevor das erste Ereignis läuft. Fehlt der Abschnitt `fracht` oder hat er eine unbekannte Version, gilt die Regel des Simulationskerns für unbekannte Abschnitte.

## Dependencies

**Fracht und Nachfrage hängt ab von**

| System | Art | Schnittstelle | Gegenstück |
| ---- | ---- | ---- | ---- |
| Simulationskern | hart | Ereignisse `fracht_entsteht` (Phase 10) und `nachfrage_wandel` (Phase 5), `zufall_wert`, `rund_div`, Bewegungsobjekte, Zustand `fracht`, Nachholen, Fork | genannt |
| Weltdaten | hart | Häfen, Kennungen, Regionen, Distanzen; Prüfung der Kennungen beim Laden (Weltdaten Edge Cases) | genannt (Nachzug 2026-11-12) |
| Liniennetz und Takt | hart für den Wegplan | aktive Linien je Besitzer mit Hafenfolge; Signale `linie_angelegt` und `linie_aufgeloest` | genannt (Nachzug 2026-11-12) |

**Von Fracht und Nachfrage hängen ab**

| System | Art | Schnittstelle | Gegenstück |
| ---- | ---- | ---- | ---- |
| Schiffe und Reisen | hart | ruft `ladung_holen`, `ladung_abgeben`, `ladung_zurueck`; Posten mit Kennung, Menge, Ausstiegshafen; ruft `linie_bedient(linie, bedient)` | genannt (`linie_bedient` mit dieser Überarbeitung nachgezogen) |
| Wirtschaft und Abrechnung | hart | `fracht_abgeliefert(besitzer, herkunft, ziel, menge)` | Approved (Stand 2026-11-22) |
| Investitionen und Netzstile | hart | ruft `startladung` im Startzustand (Regel 16) | Approved (Nachzug 2026-12-24) |
| Engpass und Grundsätze | hart | `lade_regeln` für Regel 9 (Umsteige-Bremse, Ladefolge, Höchstmenge) | `design/gdd/engpass-und-grundsaetze.md`, Approved |
| Ereignisse (klein) | weich | `nachfrage_faktor(hafen, faktor_pm, dauer_s)` | Approved (`design/gdd/ereignisse.md`) |
| KI-Reederei | weich | Lesesicht; lädt Welt-Ladung wie der Spieler | Approved (`design/gdd/ki-reederei.md`) |
| Karte und Netzdarstellung, Entscheidungs-Oberfläche | weich, nur Lesen | Lesesicht Regel 14: wartende TEU je Hafen, je Ziel, je Linie und Richtung; Weg ja oder nein | Approved |
| Brennpunkte und Maßnahmen | hart, nur Lesen | Lesesicht Regel 14: wartende TEU je Hafen und Ziel, erste Linie des Wegplans je Besitzer, Hafen und Ziel (Frachtberg, leere Linie) | `design/gdd/brennpunkte-und-massnahmen.md` (Nachzug 2026-11-13) |
| Prognose, Nachweis | hart | Zustand `fracht` muss im Fork mitlaufen | Approved (Stand 2026-11-22) |
| Spielstand | hart für dieses System | Abschnitt `fracht` sichern und laden, Version 1, Migrationen (Spielstand Regeln 6 und 12) | Approved |

Liniennetz und Takt meldet `linie_angelegt` und `linie_aufgeloest`, Schiffe und Reisen ruft `linie_bedient`; nur dann rechnet Fracht seinen Wegplan neu, und nur, wenn sich die Menge der aktiven, bedienten Linien des Besitzers ändert (Regel 8), nie bei jeder Anfrage. Ein Taktwechsel braucht kein Signal, weil der Wegplan nur an Linien, Schiffszuteilung und Distanzen hängt. Die Kante Fracht und Nachfrage → Liniennetz und Takt steht im Systemindex. `linie_bedient` geht von Schiffe und Reisen zu Fracht, wie die übrigen Aufrufe; es entsteht keine neue Kante.

## Tuning Knobs

Alle Werte stehen in der Regeldatei von Fracht und Nachfrage. Die Bereiche sind die erlaubten Bereiche aus Formulas, keine geprüften. Gegen Budget und Deckel geprüft sind nur die Startwerte; das Spielgefühl prüft erst der Zeitraffer bei Prüfpunkt A.

| Stellschraube | Start | Erlaubter Bereich | Wirkung im Spiel | Hängt zusammen mit |
| ---- | ---- | ---- | ---- | ---- |
| `region_faktor` | 4 | 1 bis 8 | Anteil der Fracht in der eigenen Region; höher füllt kurze Startlinien, niedriger schickt mehr nach Übersee | Startlinie, erster Frachtberg |
| `deckel_teu` | 600 | 120 bis 3000 | Höhe der Frachtberge je Paar und wann die Entstehung ruht; höher macht Berge größer und Abwesenheit sichtbarer | Frachtpunkte (Zahl ab 720), Engpass und Grundsätze |
| `menge_min`, `menge_max`, `schritt` | 10, 60, 10 | 10 bis 100, bis 200, 1 bis 50 | Größe einzelner Ladungen; größere Ladungen bedeuten weniger Ereignisse und gröbere Teilung beim Laden | `m_mittel`, Ereignisbudget |
| `streu_pm` | 500 | 0 bis 900 | wie unregelmäßig Fracht entsteht; 0 ist ein fester Takt | `abstand_s` |
| `T_min_s` | 1800 | 600 bis 7200 | Obergrenze der Entstehungsrate je Hafen; niedriger kostet Ereignisse (bei 600 bis 1729 je Tag, etwa 22 % des Anteils von 7800), höher klemmt große Häfen (bei 7200 klemmen Hamburg, Rotterdam, New York, Singapur und Schanghai schon an Tag 0) | `fracht_ereignisse_tag` (höchstens 12 · 86 400 / `T_min_s` + 1) |
| `T_max_s` | 172 800 | 43 200 bis 259 200 | wie träge kleine Häfen sind | `abstand_s` |
| `wachstum_pm` | 50 | 0 bis 150 | Tempo bis zur Sättigung; bei 50 etwa Tag 15 | `aufkommen_max`, Prüfpunkt A (14 Tage) |
| `aufkommen_max` | 2 × Startwert | Startwert bis 2 × Startwert bei `T_min_s` 1800 | Endstand der Nachfrage; über 1680 TEU je Tag klemmt `T_min_s` | `T_min_s` |
| `amp_p`, `P_p` | 15 bis 25, 24 bis 34 Tage | 0 bis `min(basis_a, basis_b) − anz_min`, 2 bis 365 gerade | wie stark und wie schnell Nachfrage zwischen den Häfen eines Paars wandert | `anz_min` |
| `anz_min` | 25 | 0 bis 40 | kleinste Anziehung eines Hafens im Wellental | `amp_p` |
| `teu_je_punkt` | 120 | 60 bis 240 | Stellschraube der Karte: wie fein Frachtpunkte zählen | Küstenfrachter-Kapazität |

## Visual/Audio Requirements

`art-director` konsultiert. Alle dp-Werte sind Startwerte. Das Zeichnen gehört Karte und Netzdarstellung; dieses GDD legt die Bedeutung fest.

**Grundsatz** (Art Bible Abschnitte 1 bis 3): Frachtberg und leere Linie sind Brennpunkte ohne Engpass. Sie bekommen kein Warnzeichen und zeigen sich nur über abzählbare Frachtpunkte oder eine Lücke im Abstand. Dieses System nutzt weder Zinnober noch Messing noch Hausfarbe; es gibt kein Pulsieren und kein Glühen.

**Frachtpunkte am Hafen**

| Element | Zeigt | Regel |
| ---- | ---- | ---- |
| Punkt, gefüllt | wartende TEU mit Weg im eigenen Netz | Kreis 5 dp, Knochen-Zwei, 2 dp Abstand, mindestens 3 dp vom äußersten Ring, auf dem Bogen um den Hafen |
| Punkt, Umriss (Entscheidung des Nutzers) | wartende TEU ohne Weg im eigenen Netz (ungenutzte Nachfrage) | Kontur 1,5 dp in Knochen-Zwei, innen Petrol; gefüllte Punkte stehen zuerst |
| Zahl | Gesamtmenge, sobald 5 Punkte nicht reichen | Knochen-Zwei, TEU auf 10 gerundet (`rund_div(x, 10) · 10`), hinter dem fünften Punkt |

- **Skala (Entscheidung des Nutzers):** `punkte = min(5, ab_div(wartend, teu_je_punkt))`, `teu_je_punkt` 120 (eine Küstenfrachter-Ladung). Ab 720 TEU erscheint die Zahl. Unter 120 TEU zeigt der Hafen keinen Punkt; das ist der Ruhezustand. `teu_je_punkt` ist eine Stellschraube der Karte, nicht Zustand dieses Systems.
- **Aufteilung:** Umriss-Punkte sind anteilig, `umriss = rund_div(punkte · ohne_weg, wartend)`, nur bei `punkte` > 0, sonst 0; mindestens 1, wenn `ohne_weg` ≥ `teu_je_punkt`. So zeigt ein Hafen mit 1300 TEU, davon 120 ohne Weg, einen Umriss-Punkt.
- **Gezählt** wird alles Wartende am Hafen: Welt-Ladung und Ladung aller Besitzer. Besitz zeigt die Karte nicht, weil Hausfarbe nur auf Routen steht. Das Hafen-Panel teilt in Welt, eigen und fremd sowie je Ziel.
- **Am Deckel und darüber:** kein eigenes Zeichen. Ein Umsteigehafen über dem Deckel zeigt 5 Punkte und eine große Zahl. Eine Engpass-Marke bekommt er nur, wenn die eigene Ladung am Hafen `umstieg_grenze_teu` erreicht (Engpass und Grundsätze, Visual/Audio); fünf Punkte ohne Marke sind gewollt.
- **Platz** (Art Bible Abschnitt 3): Die Engpass-Marke wählt zuerst, dann die Frachtpunkte, zuletzt der Name. Bei Platzmangel zeigt der Hafen 1 Punkt und die Zahl.

**Nachfrage je Linie und Richtung** (Entscheidung des Nutzers): Im Ruhebetrieb nicht auf der Karte. Ist eine eigene Linie gewählt, zeigen ihre Häfen nur die Punkte, deren Wegplan diese Linie nennt (Wegplan des Linienbesitzers; gezählt werden Welt-Ladung und eigene Ladung, fremde nicht), getrennt nach Richtung; die übrigen Häfen sind abgedeckt wie beim Brennpunkt. Das Linien-Panel nennt die TEU je Richtung.

**Wechsel und Rückmeldungen**

| Moment | Sichtbar, live | Im Nachholen |
| ---- | ---- | ---- |
| Ladung entsteht | Punkt erscheint ohne Übergang, nur beim Stufenwechsel | nichts |
| Eigenes Schiff lädt | Punkte schwinden in 200 ms | nichts |
| Ablieferung | kein Akzent auf der Karte; Zähler im Panel und in der Abrechnung | Summe in der Rückkehr-Ansicht |
| Nachfrage wandert | kein eigenes Zeichen; sichtbar über wachsende und schrumpfende Frachtpunkte | nichts |

- **Kein Akzent je Ereignis:** Hamburg erzeugt etwa 14 Ladungen am Tag, die Welt 130 bis 260. Ein Akzent je Entstehung oder Ablieferung wäre Daueralarm. Aussagekräftig ist die Stufe, nicht das Ereignis.
- **Wandern** läuft in Perioden von 24 bis 34 Tagen. Ein Trendzeichen wäre eine Prognose und gehört Messing und dem System Prognose.
- **Zeitraffer:** Frachtpunkte sind aus und setzen in der Rückkehr-Ansicht mit dem Endstand ein, wie die Engpass-Marken.
- **Reduzierte Bewegung:** nur Stufenwechsel ohne Übergang.

**Audio.** Keine eigenen Töne; Entstehen und Abliefern sind Hintergrund. Hinweis an `audio-director`: kein Ton je Ladung oder Ablieferung. Töne gibt es nur bei Spielerbefehlen (Schiffe und Reisen).

**Geltende Grundsätze:** Art Bible Abschnitt 1 (Visuelle Regel, Prinzip 3), Abschnitt 2 (Brennpunkte ohne Engpass), Abschnitt 3 (Abzählen statt Färben, Beschriftung und Freiraum), Abschnitt 4 (volles Knochenweiß reserviert, Zinnober nur Engpass, Messing nur Prognose).

**Nur im Spieltest zu beurteilen:** ob Umriss-Punkte bei 5 dp lesbar sind; ob 12 Häfen voller Umriss-Punkte beim Start ruhig wirken; ob 120 TEU je Punkt bei doppeltem Aufkommen noch trennt.

## Game Feel

- **Ziel:** „Der Berg schmilzt, weil meine Linie läuft.“ Nicht: „Da passiert ständig etwas.“ Fracht und Nachfrage ist Hintergrund; das Gefühl entsteht über Stufenwechsel der Frachtpunkte, nicht über einzelne Ereignisse.
- **Antwortzeit:** Hafen-Panel und Linienfilter erscheinen nach einem Tipp in höchstens 100 ms.
- **Lohn:** Lädt ein eigenes Schiff, schwinden die betroffenen Frachtpunkte in 200 ms. Das ist die einzige Bewegung dieses Systems.
- **Ruhe:** kein Effekt und kein Ton je Ladung, Ablieferung oder Wandern (Visual/Audio Requirements).

## UI Requirements

| Ort | Inhalt | Regel |
| ---- | ---- | ---- |
| Hafen-Panel, Kopf | wartende TEU gesamt, Aufteilung eigen, Welt, fremd | Balken in drei Stufen, darunter die drei Zahlen |
| Hafen-Panel, Ziele | Ziele nach wartender Menge absteigend; je Ziel TEU und „über L…“ oder „kein Weg“ | höchstens 4 Ziele, der Rest als eine Zeile; gefülltes oder Umriss-Zeichen wie auf der Karte, dazu immer das Wort |
| Hafen-Panel, Fuß | heute abgelieferte eigene TEU | ab 00:00 Weltzeit; das ist in Deutschland 01:00 oder 02:00 Ortszeit, die Zählung liegt im Kern |
| Linien-Panel | wartende TEU je Richtung, deren Wegplan diese Linie nennt | Lehre aus dem Prototyp: Nachfrage je Linie sichtbar |

- Alle Mengen in TEU, auf 10 gerundet (`rund_div(x, 10) · 10`, 725 wird 730).
- Dieses System hat keine Spielerbefehle und daher keine Ablehnungstexte.
- „kein Weg“ steht als Wort, nicht nur als Umriss (Farbsehschwäche, Art Bible Abschnitt 4).

## Cross-References

| Stelle hier | Bezug | Inhalt | Status |
| ---- | ---- | ---- | ---- |
| Regeln 2, 3, 12 | `design/gdd/simulationskern.md` Regeln 7, 8, 9, 16 | Ganzzahl, Ordnung nach Kennung, `zufall_wert` mit zusammengesetztem Index, Bewegungsobjekte | vorhanden |
| Regel 13, Edge Cases „Laden eines Spielstands“ | `design/gdd/simulationskern.md` Regeln 20, 25, 26 | Nachholen wie live, Zustandsabschnitt, Fork | vorhanden |
| Regeln 1 und 4, Formulas `ziel` | `design/gdd/weltdaten.md` Häfen und Regionen | Kennungen, Regionen für `region_faktor`; beantwortet dort „Nachfragewerte je Kennung“ | vorhanden |
| Regel 8 | `design/gdd/liniennetz-und-takt.md` Lesesicht, Dependencies, Open Questions | Linien je Besitzer mit Hafenfolge, Signale `linie_angelegt` und `linie_aufgeloest`; beantwortet dort „Routing beim Umladen“: Fracht und Nachfrage besitzt den Wegplan | vorhanden |
| Regeln 9 bis 11, 15 | `design/gdd/schiffe-und-reisen.md` Regeln 4, 9, 10, 16 bis 19 | Vertrag `ladung_holen`, `ladung_abgeben`, `ladung_zurueck`, `linie_bedient`; das `FN-Double` dort wird durch dieses GDD ersetzt | vorhanden |
| Visual/Audio Requirements | `design/art/art-bible.md` Abschnitte 1 bis 4 | Frachtpunkte, Umriss, kein Zinnober, kein Messing | vorhanden |
| Formulas Startwerte | `design/gdd/game-concept.md` MVP | 12 Häfen, 6 Regionen, 1 Frachtart | vorhanden |
| Regel 10 | Wirtschaft und Abrechnung | `fracht_abgeliefert` | vorhanden (`design/gdd/wirtschaft-und-abrechnung.md`, Approved; Regel 5) |
| Regel 9, Edge Cases Deckel | `design/gdd/engpass-und-grundsaetze.md` Regeln 7, 10 bis 12 | Ladefolge, Umsteige-Bremse, Höchstmenge | Approved |
| Regel 6, Formulas `nachfrage_faktor` | Ereignisse (klein) | Faktor je Hafen | Approved (`design/gdd/ereignisse.md`) |

## Acceptance Criteria

`qa-lead` konsultiert; die Zahlen sind nachgerechnet, die Kriterien nicht ausgeführt, weil es noch keinen Code gibt.

**Testvoraussetzungen**

- **Fixture `FN-Welt12`** in `tests/fixtures/fracht_und_nachfrage/`: die 12 Häfen der Startwerte mit den Kennungen 1 bis 12 in Tabellenreihenfolge (1 Hamburg, 2 Rotterdam, 3 New York, 4 Savannah, 5 Santos, 6 Buenos Aires, 7 Dakar, 8 Durban, 9 Singapur, 10 Schanghai, 11 Sydney, 12 Perth), Regionen, `aufkommen` und `basis` wie in der Tabelle der Startwerte, Distanzen aus den echten Weltdaten.
- **Regeldaten `R0`** (Startwerte): `region_faktor` 4, `menge_min` 10, `menge_max` 60, `schritt` 10 (also 6 Stufen, `m_mittel` 35), `streu_pm` 500, `T_min_s` 1800, `T_max_s` 172 800, `wachstum_pm` 50, `aufkommen_max` 2 × Startwert, `anz_min` 25, `deckel_teu` 600, die sechs Start-Paare. Wo ein AC „alle Wellen bei 0“ sagt, sind alle `amp` 0.
- **Fixture `WP`** für Wegpläne und Integration: Häfen 1 bis 6 und Distanzen `W1` aus `tests/fixtures/schiffe-und-reisen/` (1–2 100, 1–3 300, 1–4 180, 1–5 150, 1–6 60, 2–3 200, 2–4 120, 2–5 100, 2–6 60, 3–4 150, 3–5 150, 3–6 240, 4–5 100, 4–6 120, 5–6 120 sm). Linien über das echte System Liniennetz und Takt, in dieser Reihenfolge angelegt, damit `quelle(L) < quelle(Q) < quelle(M)` gilt: Besitzer 1 L = [1, 2, 3], Q = [1, 3, 6, 5], M = [3, 4, 5]; Besitzer 2 N = [5, 6]. In Logic-ACs gilt jede Linie als bedient: `SR-Double` ruft nach jedem Anlegen `linie_bedient(linie, ja)`, solange nichts anderes genannt ist. In Integration-ACs mit dem echten System Schiffe und Reisen ist eine Linie nur bedient, wenn das AC ihr ein Schiff zuteilt. Richtung `hin` läuft in Listenreihenfolge, `rueck` dagegen.
- **Fixture `WG`** für Gleichstände im Wegplan: Häfen 1 bis 4, alle Distanzen 100 sm; Besitzer 1 legt in dieser Reihenfolge A = [2, 1, 3], B = [2, 4], C = [3, 4] an, alle bedient.
- **`ZW-Stub`** ersetzt `zufall_wert` in allen Logic-ACs. Er ist eine reine Funktion von (`quelle`, Ereignisart, Index): Zuerst gilt die Tabelle des ACs, sonst der feste Rückfallwert `w = (index · 2654435761 + quelle · 40503 + art_nr · 97) mod 2^32`. Der Stub darf nicht von der Aufrufreihenfolge abhängen, sonst können die ACs zu Nachholen und Fork nicht scheitern. Er protokolliert jeden Aufruf als (`quelle`, Art, Index). Echte Seeds kommen in keinem AC vor.
- **Test-Seams**, die das GDD nicht nennt und die die Implementierung bereitstellen muss: `ladung_anlegen(herkunft, ziel, menge, besitzer, hafen, warten_seit)` nur für Tests, wendet Regel 7 nicht an (Fixtures dürfen Ladung eines Besitzers ohne Weg setzen); ein Zähler `wegplan_rechnungen`; Lesezugriff auf den Index n je Hafen, den Kennungszähler je Hafen und den Fehlerzähler F von Fracht und Nachfrage.
- **Doubles:** `SR-Double` ersetzt Schiffe und Reisen in Logic-ACs und ruft `ladung_holen`, `ladung_abgeben`, `ladung_zurueck` und `linie_bedient` mit vorgegebenen Werten. `WA-Double` ersetzt Wirtschaft und Abrechnung und protokolliert `fracht_abgeliefert`. `nachfrage_faktor` wird direkt aufgerufen.
- `rund_div` ist die Definition des Simulationskerns: Halbe runden von null weg, symmetrisch für negative Werte. Für positive Werte ist das `(2a + b) div (2b)`; für negative Werte gilt diese Kurzform nicht (AC-15). `zufall_bereich(w, n) = (w · n) >> 32`.
- T ist 1794096000 und liegt auf 00:00 Weltzeit (T div 86400 = 20 765, Rest 0). P ist die Zustandsprüfsumme, F der Fehlerzähler von Fracht und Nachfrage, E der Fehlerzähler des Kerns. Zustände werden am Ende der genannten Sekunde gelesen.
- „vorläufig“ kennzeichnet nur noch Kriterien, die an einer offenen Frage, einer Messung oder einer noch fehlenden UX-Spezifikation hängen. Alle MVP-GDDs, auch der Simulationskern, sind Approved (Gate-Check Lauf 3, 2026-11-23).
- Logic liegt in `tests/unit/fracht_und_nachfrage/`, Integration in `tests/integration/fracht_und_nachfrage/`. UI und Visual belegen Screenshots in `production/qa/evidence/`. Web-Prüfungen laufen über `playwright@claude-plugins-official`. Zeitmessungen auf dem iPhone 18 Pro laufen über eine Messseite auf dem Gerät; ihre JSON-Ergebnisse liegen ebenfalls in `production/qa/evidence/`.

**Formel `ziel` (Regel 4)**

- **AC-1** (Logic) **GIVEN** `FN-Welt12`, `R0`, alle Wellen bei 0, kein `nachfrage_faktor`, Ursprung Hamburg, **WHEN** `ziel` mit dem gegebenen `w0` und den gegebenen Ausschlüssen rechnet, **THEN** gelten W, r und Ziel der Tabelle.

| w0 | region_faktor | am Deckel | W | r | Ziel | Prüfpunkt |
| ---- | ---- | ---- | ---- | ---- | ---- | ---- |
| 2555591991 | 4 | keiner | 1260 | 749 | 6 Buenos Aires | GDD-Beispiel (kum 480, 590, 660, 730, 780) |
| 0 | 4 | keiner | 1260 | 0 | 2 Rotterdam | Untergrenze, erstes Ziel |
| 2^32 − 1 | 4 | keiner | 1260 | 1259 | 12 Perth | Obergrenze, letztes Ziel |
| 2555591991 | 1 | keiner | 900 | 535 | 9 Singapur | ohne Regionsgewicht |
| 2555591991 | 4 | Rotterdam | 780 | 464 | 9 Singapur | Deckel nimmt Rotterdam aus |

- **AC-2** (Logic) **GIVEN** `FN-Welt12`, `R0`, Ursprung Hamburg, **WHEN** `ziel` rechnet, **THEN** ist Hamburg selbst nie das Ziel: Für alle w0 aus {0, 2^31, 2^32 − 1} und 1000 weitere Rückfallwerte des `ZW-Stub` ist das Ergebnis ungleich 1.
- **AC-3** (Logic) **GIVEN** `FN-Welt12`, `R0`, Ursprung Hamburg mit je 600 wartenden TEU für alle 11 Ziele, **WHEN** `fracht_entsteht` für Hamburg eintritt, **THEN** ist W = 0, `zufall_bereich` wird für das Ziel nicht aufgerufen, es entsteht keine Ladung, die Zahl der Ladungen und alle wartenden Mengen bleiben gleich, und genau ein neues `fracht_entsteht` für Hamburg ist geplant (Edge Case „alle Ziele am Deckel“).

**Formel `menge` und Deckel (Regeln 4 und 5)**

- **AC-4** (Logic) **GIVEN** `R0` (6 Stufen), **WHEN** `menge` mit `w1` und `wartend_ij` rechnet, **THEN** gilt die Tabelle.

| w1 | wartend_ij | Stufe | menge | Prüfpunkt |
| ---- | ---- | ---- | ---- | ---- |
| 1234567890 | 0 | 1 | 20 | GDD-Beispiel |
| 0 | 0 | 0 | 10 | `menge_min` |
| 2^32 − 1 | 0 | 5 | 60 | `menge_max` |
| 1234567890 | 590 | 1 | 10 | Kappung auf 600 − 590 (GDD-Beispiel) |
| 2^32 − 1 | 599 | 5 | 1 | kleinste Kappung, Rest außerhalb der Stufen |

- **AC-5** (Logic) **GIVEN** `FN-Welt12`, `R0`, Hamburg mit 590 wartenden TEU nach Rotterdam, `ZW-Stub` liefert für die nächste Ziehung `w0` = 0 und `w1` = 1234567890, **WHEN** `fracht_entsteht` für Hamburg eintritt, **THEN** entsteht eine Ladung Hamburg → Rotterdam mit 10 TEU, und Hamburg → Rotterdam hat 600 wartende TEU. **WHEN** danach das nächste `fracht_entsteht` mit `w0` = 0 eintritt, **THEN** ist das Ziel New York (Rotterdam ist ausgenommen, W = 780).
- **AC-6** (Logic) **GIVEN** Hamburg mit 590 wartenden TEU nach Rotterdam, **WHEN** über `ladung_abgeben` am Hafen Hamburg ein Posten von 40 TEU mit Ziel Rotterdam ankommt, **THEN** wird er angenommen, Hamburg → Rotterdam hat 630 wartende TEU, F bleibt 0, und bei den nächsten 20 `fracht_entsteht` von Hamburg mit Rückfallwerten des `ZW-Stub` entsteht keine Ladung nach Rotterdam. **WHEN** danach 40 TEU dieses Paars geladen werden (590 übrig), **THEN** ist Rotterdam wieder Ziel, und `w0` = 0 ergibt Rotterdam (Edge Case „über den Deckel“).
- **AC-7** (Logic) **GIVEN** `deckel_teu` 120 beziehungsweise 3000, **WHEN** die Regeldaten geladen werden, **THEN** werden beide angenommen; mit 120 ergibt AC-4 Zeile 1 bei `wartend_ij` 110 eine Menge von 10.

**Formel `abstand_s` (Regel 3)**

- **AC-8** (Logic) **GIVEN** `R0`, **WHEN** T aus `auf_eff` rechnet, **THEN** gilt die Tabelle.

| auf_eff | rund_div(3 024 000, auf_eff) | T | Prüfpunkt |
| ---- | ---- | ---- | ---- |
| 480 | 6300 | 6300 | Hamburg |
| 720 | 4200 | 4200 | Hamburg mit Faktor 1500 (GDD-Beispiel) |
| 140 | 21 600 | 21 600 | Dakar |
| 1260 | 2400 | 2400 | ohne Klemme |
| 1400 | 2160 | 2160 | Schanghai doppelt, ohne Klemme |
| 1680 | 1800 | 1800 | obere Grenze ohne Klemme, genau `T_min_s` |
| 2000 | 1512 | 1800 | Klemme unten (Faktor über 1000 ‰) |
| 18 | 168 000 | 168 000 | unterer Rand des Bands |
| 17 | 177 882 | 172 800 | unter dem Band, klemmt |
| 10 | 302 400 | 172 800 | Klemme oben |

- **AC-9** (Logic) **GIVEN** `R0`, `auf_eff` 480 (T 6300), **WHEN** `abstand_s` mit `w2` rechnet, **THEN** sind `T_lo` 3150 und `T_hi` 9450, und `abstand_s` ist 7551 bei `w2` = 3000000000 (GDD-Beispiel), 3150 bei `w2` = 0 und 9450 bei `w2` = 2^32 − 1.
- **AC-10** (Logic) **GIVEN** `FN-Welt12` mit Dakar `aufkommen` 0, **WHEN** das Spiel startet und 2 Spieltage rechnet, **THEN** gibt es für Dakar kein `fracht_entsteht`, und Dakar ist bei `w0`-Werten, deren r in seinen Bereich fällt, weiter Ziel anderer Häfen (Edge Case „`aufkommen` 0“). Für jeden der übrigen 11 Häfen ist zu jedem Zeitpunkt genau ein `fracht_entsteht` geplant.

**Entstehung (Regeln 2 und 3)**

- **AC-11** (Logic) **GIVEN** `FN-Welt12`, `R0`, alle Wellen bei 0, Hamburg mit Index n = 0 und Kennungszähler 0, `ZW-Stub` für Hamburg mit Index 0 → 2555591991, 1 → 1234567890, 2 → 3000000000, **WHEN** in Sekunde T + 100 das `fracht_entsteht` von Hamburg eintritt, **THEN** gibt es genau eine neue Ladung mit Kennung (`quelle` Hamburg, 0), `herkunft` 1, `ziel` 6, `menge` 20, `besitzer` 0, `hafen` 1, `warten_seit` T + 100; das nächste `fracht_entsteht` von Hamburg ist für T + 7651 in Phase 10 geplant; n ist 1, der Kennungszähler 1.
- **AC-12** (Logic) **GIVEN** AC-11, **WHEN** drei `fracht_entsteht` von Hamburg nacheinander eintreten, **THEN** zeigt das Protokoll des `ZW-Stub` für `quelle` Hamburg und Art `fracht_entsteht` genau die Indizes 0, 1, 2, 3, 4, 5, 6, 7, 8 in dieser Reihenfolge, und die Kennungen der Ladungen sind (Hamburg, 0), (Hamburg, 1), (Hamburg, 2) (Simulationskern Regel 9).
- **AC-13** (Logic) **GIVEN** Rotterdam mit n = 4 und allen Zielen am Deckel, `ZW-Stub` für Rotterdam Index 14 → 0, **WHEN** das `fracht_entsteht` von Rotterdam in Sekunde t eintritt, **THEN** entsteht keine Ladung, der Abstand stammt aus Index 14 (3n + 2) und ist `T_lo` von Rotterdam (T = rund_div(3 024 000, 620) = 4877, `T_lo` = 2439), das nächste Ereignis liegt bei t + 2439, n ist 5, und das nächste Ereignis zieht aus den Indizes 15, 16, 17. `w0` und `w1` (Indizes 12 und 13) bleiben ungenutzt.
- **AC-14** (Logic) **GIVEN** `FN-Welt12`, `R0`, Hamburg mit einem `fracht_entsteht` genau bei T + 86 400, **WHEN** der Spieltag wechselt, **THEN** läuft `nachfrage_wandel` (Phase 5) vor `fracht_entsteht` (Phase 10), Hamburgs `aufkommen` ist 504, und der neue Abstand nutzt T = 6000 (`T_lo` 3000, `T_hi` 9000).

**Formel `anziehung` und Welle (Regel 6)**

- **AC-15** (Logic) **GIVEN** amp 25, P 28, Phase 0, Hafen a Schanghai (`basis` 140), Hafen b Sydney (70), **WHEN** `welle` und `anziehung` für den Tag rechnen, **THEN** gilt die Tabelle.

| Tag | welle | Schanghai | Sydney | Prüfpunkt |
| ---- | ---- | ---- | ---- | ---- |
| 0 | −25 | 115 | 95 | Formelprüfung mit P 28 (das GDD-Beispiel nutzt P 34) |
| 1 | −21 | 119 | 91 | negatives `rund_div`: −600/28 = −21,43 ergibt −21 (Kurzform mit GDScript-Division ergäbe −20) |
| 7 | 0 | 140 | 70 | Nulldurchgang |
| 13 | 21 | 161 | 49 | positiv, symmetrisch zu Tag 1 |
| 14 | 25 | 165 | 45 | Scheitel |
| 21 | 0 | 140 | 70 | Nulldurchgang |
| 28 | −25 | 115 | 95 | Periode geschlossen |

- **AC-16** (Logic) **GIVEN** das Start-Paar Hamburg–Perth (amp 15, P 26), `ZW-Stub` für (`quelle` Hamburg, `nachfrage_phase`, 0) → 2555591991, **WHEN** die Phase und die Anziehung für den Tag rechnen, **THEN** ist `phase_p` 15 und gilt die Tabelle.

| Tag | welle | Hamburg | Perth |
| ---- | ---- | ---- | ---- |
| 0 | 10 | 110 | 30 |
| 1 | 8 | 108 | 32 |
| 11 | −15 | 85 | 55 |
| 24 | 15 | 115 | 25 |
| 26 | 10 | 110 | 30 |

- **AC-17** (Logic) **GIVEN** `R0` mit allen sechs Start-Paaren und Phasen aus dem `ZW-Stub`, **WHEN** `anziehung` für die Tage 0 bis 400 rechnet, **THEN** ist die Summe aller 12 Werte an jedem Tag 1000, kein Wert liegt unter 25, und der Wert für Tag d ist gleich, ob er direkt oder nach dem Durchrechnen aller Tage davor gelesen wird.
- **AC-18** (Logic) **GIVEN** Regeldaten mit Dakar `basis` 40 und Paar Rotterdam–Dakar amp 16, **WHEN** die Regeldaten geladen werden, **THEN** werden sie abgelehnt (40 − 16 < `anz_min` 25). Mit amp 15 werden sie angenommen. **GIVEN** ein Hafen in zwei Paaren oder in keinem, **THEN** werden die Regeldaten ebenfalls abgelehnt (Regel „jeder Hafen in genau einem Paar“). **GIVEN** `R0` (Regel 1), **WHEN** die Startwerte geladen werden, **THEN** stehen `aufkommen` und `anziehung` je Hafenkennung im Zustand wie in der Tabelle der Startwerte; eine Hafenkennung in der Regeldatei, die die Weltdaten nicht kennen, lässt das Laden scheitern (Weltdaten Edge Cases).

**Formel `wachstum` (Regel 6)**

- **AC-19** (Logic) **GIVEN** Hamburg `aufkommen` 480, `aufkommen_max` 960, `wachstum_pm` 50, **WHEN** `nachfrage_wandel` an den Tagen 1 bis 20 je einmal läuft, **THEN** ist `aufkommen` nach Tag d: 1 → 504, 2 → 529, 3 → 555, 4 → 583, 5 → 612, 10 → 781, 14 → 949, 15 → 960, 16 bis 20 → 960 (Edge Case „`aufkommen_max` erreicht“).
- **AC-20** (Logic) **GIVEN** `FN-Welt12`, `R0`, **WHEN** 14 beziehungsweise 15 `nachfrage_wandel` laufen, **THEN** ist die Summe aller `aufkommen` 8919 beziehungsweise 9000 (GDD: „etwa 8910“). **GIVEN** `wachstum_pm` 0, **THEN** bleibt jedes `aufkommen` unverändert.

**Formel `nachfrage_faktor` (Regel 6)**

- **AC-21** (Logic) **GIVEN** Hamburg `aufkommen` 480, `anziehung` 100, alle Wellen bei 0, **WHEN** in Sekunde T `nachfrage_faktor(1, faktor_pm, 3600)` kommt, **THEN** gilt bis T + 3599 die Tabelle; ab T + 3600 gilt wieder f = 1000 (`auf_eff` 480, `anz_eff` 100), ohne dass dafür ein Ereignis geplant wurde.

| faktor_pm gesendet | f | auf_eff | anz_eff | Gewicht als Ziel aus Rotterdam |
| ---- | ---- | ---- | ---- | ---- |
| 1500 | 1500 | 720 | 150 | 600 |
| 100 | 250 | 120 | 25 | 100 |
| 5000 | 3000 | 1440 | 300 | 1200 |

- **AC-22** (Logic) **GIVEN** Hamburg ohne Faktor, P vor dem Aufruf, **WHEN** `nachfrage_faktor` mit `dauer_s` 0, mit `dauer_s` −5 oder für Hafen 99 kommt, **THEN** wird jeder Aufruf abgelehnt, und P ist danach gleich.
- **AC-23** (Logic) **GIVEN** Hamburg mit Faktor 1500 bis T + 3600, **WHEN** in T + 100 `nachfrage_faktor(1, 500, 7200)` kommt, **THEN** gilt ab T + 100 f = 500 bis T + 7300, danach 1000; der Faktor 1500 wirkt nie wieder.
- **AC-24** (Logic) **GIVEN** Hamburg ohne Faktor mit einem `fracht_entsteht` geplant bei T + 5000, **WHEN** in T + 1000 Faktor 1500 beginnt, **THEN** bleibt das Ereignis bei T + 5000; dort wird der nächste Abstand mit T = 4200 gezogen (Edge Case „Faktor während eines geplanten Ereignisses“).

**Wegplan (Regel 8)**

- **AC-25** (Logic) **GIVEN** Netz `WP`, **WHEN** der Wegplan von Besitzer 1 rechnet, **THEN** gilt die Tabelle.

| von | nach | erste Linie | Richtung | Ausstieg | Weg (Linien, sm) | Prüfpunkt |
| ---- | ---- | ---- | ---- | ---- | ---- | ---- |
| 1 | 5 | Q | hin | 5 | 1 Linie, 660 | wenigste Linien schlagen kürzere Strecke (L + M: 2 Linien, 550) |
| 3 | 5 | M | hin | 5 | 1 Linie, 250 | kürzere Distanz bei gleicher Linienzahl (Q: 360) |
| 1 | 3 | L | hin | 3 | 1 Linie, 300 | Gleichstand 300 zu 300, kleinere `quelle` (L vor Q) |
| 2 | 5 | L | hin | 3 | 2 Linien, 450 | Umstieg; Ausstieg ist der Umstieghafen |
| 2 | 6 | L | hin | 3 | 2 Linien, 440 | Umstieg auf Q |
| 5 | 1 | Q | rueck | 1 | 1 Linie, 660 | Richtung `rueck` |
| 4 | 1 | M | rueck | 3 | 2 Linien, 450 | gleiche erste Linie in beiden besten Wegen |

- **AC-26** (Logic) **GIVEN** Netz `WP`, **WHEN** der Wegplan von Besitzer 2 rechnet, **THEN** führt 5 → 6 über N `hin` mit Ausstieg 6, und für 1 → 3 meldet die Lesesicht „kein Weg“. **GIVEN** `WP`, aber `SR-Double` ruft nach dem Anlegen `linie_bedient(M, nein)`, **WHEN** der Wegplan von Besitzer 1 rechnet, **THEN** führt 3 → 5 über Q `hin` mit Ausstieg 5 (1 Linie, 360 sm), und 4 → 1 meldet „kein Weg“, weil nur M Hafen 4 anläuft (Regel 8: nur bediente Linien).
- **AC-27** (Logic) **GIVEN** Netz `WP` und `wegplan_rechnungen` = k, **WHEN** 50 `ladung_holen`, 50 `ladung_abgeben` und 2 Spieltage mit Entstehung laufen, **THEN** ist `wegplan_rechnungen` weiter k. **WHEN** danach Liniennetz eine Linie S = [2, 4] von Besitzer 1 anlegt und `SR-Double` diesmal kein `linie_bedient` ruft, **THEN** bleibt der Zähler k (die Menge der aktiven, bedienten Linien ist gleich). **WHEN** danach `SR-Double` `linie_bedient(S, ja)` ruft, Liniennetz L auflöst und `SR-Double` `linie_bedient(M, nein)` ruft, **THEN** ist der Zähler k + 3. **WHEN** danach `takt_setzen` für Q angenommen wird, `SR-Double` noch einmal `linie_bedient(M, nein)` ruft und Liniennetz die unbediente Linie M auflöst, **THEN** bleibt der Zähler k + 3.

**Laden (Regel 9)**

- **AC-28** (Logic) **GIVEN** Netz `WP`, Hafen 1 mit den wartenden Ladungen der Tabelle, Kennungszähler von Hafen 1 bei 7, **WHEN** `SR-Double` in Sekunde T für ein Schiff von Besitzer 1 `ladung_holen(1, L, hin, 50)` ruft, **THEN** kommen genau zwei Posten in dieser Reihenfolge zurück: (Kennung A, 30 TEU, Ausstieg 3) und (Kennung (Hafen 1, 7), 20 TEU, Ausstieg 2). A und der fahrende Teil von B haben `besitzer` 1 und `hafen` 0. B bleibt mit 20 TEU, Kennung B, `besitzer` 0 und `warten_seit` T − 500 wartend. Der fahrende Teil von B hat `warten_seit` T − 500 und `lade_hafen` 1. C, D und E bleiben unverändert. Der Kennungszähler von Hafen 1 ist 8, der Index n von Hafen 1 bleibt gleich.

| Ladung | Kennung | Ziel | Menge | besitzer | warten_seit | Erwartung |
| ---- | ---- | ---- | ---- | ---- | ---- | ---- |
| A | (Hafen 1, 2) | 3 | 30 | 0 | T − 500 | lädt ganz (älteste, kleinere Kennung) |
| B | (Hafen 1, 3) | 2 | 40 | 0 | T − 500 | wird geteilt, 20 fahren |
| C | (Hafen 1, 1) | 5 | 20 | 0 | T − 1000 | nicht Kandidat: Wegplan nennt Q |
| D | (Hafen 1, 0) | 3 | 30 | 2 | T − 2000 | nicht Kandidat: fremder Besitzer |
| E | (Hafen 1, 4) | 3 | 10 | 0 | T − 100 | Kandidat, aber kein Platz mehr |

- **AC-29** (Logic) **GIVEN** eine Ladung mit `herkunft` 1, die an Hafen 3 wartet (Kennung (Hafen 1, 5), 50 TEU, Ziel 5, `besitzer` 1), Kennungszähler Hafen 1 bei 9 und Hafen 3 bei 4, **WHEN** `ladung_holen(3, M, hin, 30)` für Besitzer 1 ruft, **THEN** fährt ein Teil mit Kennung (Hafen 1, 9) und 30 TEU; die Zähler sind danach Hafen 1 bei 10 und Hafen 3 bei 4 (Edge Case „geteilt“: Zähler des Ursprungshafens). Die beiden Teile werden in keinem späteren Schritt wieder zusammengeführt.
- **AC-30** (Logic) **GIVEN** Netz `WP` mit wartender Ladung an Hafen 1 und P vor dem Aufruf, **WHEN** `ladung_holen` mit `frei` 0, mit Linie 99 (unbekannt) oder mit einer zuvor aufgelösten Linie kommt, **THEN** ist das Ergebnis jeweils eine leere Liste, und P ist gleich.

**Abgeben, Rückgabe, Besitz (Regeln 7, 10, 11)**

- **AC-31** (Logic) **GIVEN** ein Posten von Besitzer 1 (`herkunft` 1, `ziel` 3, 30 TEU), **WHEN** `ladung_abgeben(3, posten)` kommt, **THEN** protokolliert `WA-Double` genau einmal `fracht_abgeliefert(1, 1, 3, 30)`, die Ladung existiert nicht mehr, und der Zähler abgelieferter TEU von Besitzer 1 steigt um 30.
- **AC-32** (Logic) **GIVEN** ein Posten von Besitzer 1 mit Ziel 5 und Ausstieg 3, **WHEN** in Sekunde t `ladung_abgeben(3, posten)` kommt, **THEN** wartet die Ladung an Hafen 3 mit `besitzer` 1 und `warten_seit` t, `WA-Double` protokolliert nichts, und `ladung_holen(3, M, hin, 100)` von Besitzer 1 liefert sie.
- **AC-33** (Logic) **GIVEN** ein Posten von Besitzer 1 mit Ziel 3 und Ausstieg 3, **WHEN** er stattdessen an Hafen 2 über `ladung_abgeben` beziehungsweise in einem zweiten Lauf über `ladung_zurueck` ankommt, **THEN** wartet die Ladung an Hafen 2 mit `besitzer` 1 (maßgeblich ist der tatsächliche Hafen). **WHEN** derselbe Posten in einem dritten Lauf über `ladung_zurueck(3, posten)` kommt, **THEN** ist er abgeliefert wie in AC-31.
- **AC-34** (Logic) **GIVEN** ein Posten von Besitzer 2 mit Ziel 1, **WHEN** `ladung_abgeben(5, posten)` kommt, **THEN** wartet die Ladung an Hafen 5 mit `besitzer` 0 und `herkunft` 5, weil Besitzer 2 von Hafen 5 keinen Weg nach 1 hat (Regel 7). `ladung_holen(5, Q, rueck, 100)` von Besitzer 1 liefert sie danach; bei der Ablieferung in 1 meldet Fracht `fracht_abgeliefert(1, 5, 1, menge)`.
- **AC-35** (Logic) **GIVEN** ein Posten mit unbekannter Kennung, F = 0 und P vor dem Aufruf, **WHEN** `ladung_abgeben` beziehungsweise `ladung_zurueck` ihn liefert, **THEN** ist F danach 1 beziehungsweise 2, der Posten ist verworfen, sonst ist der Zustand unverändert. Im Test gilt F > 0 als Fehler; dieses AC prüft den Zähler ausdrücklich.
- **AC-36** (Logic) **GIVEN** Netz `WP` und an Hafen 3 eine wartende Ladung von Besitzer 1 mit Ziel 4, **WHEN** Liniennetz M auflöst, **THEN** ist sie danach Welt-Ladung (`besitzer` 0), Menge, Kennung und `warten_seit` bleiben. **GIVEN** zusätzlich eine wartende Ladung von Besitzer 1 mit Ziel 5 an Hafen 3, **THEN** behält sie `besitzer` 1, weil Q weiter nach 5 führt (Edge Case „Linie aufgelöst“).
- **AC-37** (Logic) **GIVEN** Besitzer 2 mit nur Linie N und einer wartenden eigenen Ladung an Hafen 5 mit Ziel 6, **WHEN** N aufgelöst wird, **THEN** wird sie Welt-Ladung (Edge Case „keine Linien mehr“).
- **AC-38** (Logic) **GIVEN** ein Posten unterwegs mit Ausstieg 3 und Ziel 5, **WHEN** während der Fahrt M aufgelöst und eine Linie R = [3, 5] von Besitzer 1 angelegt wird, **THEN** bleibt der Ausstieg des Postens 3. Bei `ladung_abgeben(3, posten)` wartet die Ladung mit `besitzer` 1, und ihr Wegplan nennt nach dem dann gültigen Plan R `hin` mit Ausstieg 5 (1 Linie, 150 sm, statt Q mit 360 sm).

**Warten ohne Weg (Regel 5)**

- **AC-39** (Logic) **GIVEN** `WP` ohne Linien, Hafen 2 mit einer Welt-Ladung nach 3 (`warten_seit` T − 5000, 40 TEU) und einer nach 3 (`warten_seit` T − 100, 20 TEU), **WHEN** zuerst geprüft wird, **THEN** zählen beide 60 TEU zum Deckel von 2 → 3 und die Lesesicht meldet für Besitzer 1 „kein Weg“. **WHEN** danach L angelegt wird und `ladung_holen(2, L, hin, 40)` kommt, **THEN** fährt die ältere Ladung ganz und die jüngere wartet.
- **AC-40** (Logic) **GIVEN** zwei Welt-Ladungen mit gleicher `warten_seit` und Kennungen (Hafen 2, 4) und (Hafen 2, 6), **WHEN** `ladung_holen` 10 TEU frei hat, **THEN** fährt ein Teil von (Hafen 2, 4) zuerst.

**Lesesicht (Regel 14)**

- **AC-41** (Logic) **GIVEN** Netz `WP`, an Hafen 2 Welt-Ladung nach 3 (40 TEU), nach 1 (20 TEU), nach 5 (30 TEU), eine Ladung von Besitzer 2 nach 3 (50 TEU), und Besitzer 1 hat insgesamt 120 TEU abgeliefert, **WHEN** die Lesesicht gelesen wird, **THEN** zeigt Hafen 2 gesamt 140 TEU, davon Welt 90 und Besitzer 2 50, je Ziel 3 → 90, 1 → 20, 5 → 30; die erste Linie für Besitzer 1 ist je Ziel 3 → L, 1 → L, 5 → L, für Besitzer 2 je Ziel „kein Weg“; Linie L zeigt an Hafen 2 `hin` 70 und `rueck` 20 (Welt-Ladung nach dem Wegplan von Besitzer 1, die Ladung von Besitzer 2 zählt nicht); Weg Besitzer 1, 2 → 6: ja, Besitzer 2, 2 → 6: nein; abgelieferte TEU von Besitzer 1: 120.

**Determinismus, Nachholen, Zustand, Fork (Regeln 12, 13)**

- **AC-77** (Logic, Regel 16; Entscheidung des Nutzers 2026-12-24, neuer Einstieg) **GIVEN** `FN-Welt12` im Startzustand, **WHEN** `startladung(1, 1, 2, 120)` läuft, **THEN** gibt es genau eine Ladung: fahrend, `herkunft` und `lade_hafen` 1, `ziel` 2, `besitzer` 1, `warten_seit` gleich der Gründungssekunde; die wartenden TEU aller Häfen bleiben 0, das Zufallsprotokoll zählt 0 Aufrufe, und die geplanten `fracht_entsteht` sind dieselben wie ohne den Ruf. **WHEN** der Posten an Hafen 2 abgegeben wird, **THEN** kommt genau einmal `fracht_abgeliefert(1, 1, 2, 120)`. Mit `menge` 0 entsteht keine Ladung. E bleibt 0.
- **AC-42** (Integration) **GIVEN** `FN-Welt12`, `R0`, Startlinie Hamburg–Rotterdam von Besitzer 1, `ZW-Stub` nur mit Rückfallwerten, **WHEN** derselbe Verlauf zweimal in getrennten Instanzen 7 Spieltage rechnet, **THEN** sind die Listen aller Ladungen (Kennung, herkunft, ziel, menge, besitzer, hafen, warten_seit) und P beider Läufe gleich.
- **AC-43** (Integration) **GIVEN** den Verlauf aus AC-42, **WHEN** einmal live in Sekundenschritten und einmal als Nachholen von 48 Stunden in einem Aufruf gerechnet wird, **THEN** sind Ladungsliste, alle `aufkommen`, n und Kennungszähler je Hafen sowie P gleich; `nachfrage_wandel` lief in beiden Läufen genau zweimal, in Tagesreihenfolge (Edge Case „Spieltag mehrfach nachgeholt“, Simulationskern Regel 20).
- **AC-44** (Logic) **GIVEN** eine Implementierung, **WHEN** der Quelltext von Fracht und Nachfrage geprüft wird, **THEN** enthält er keinen Typ `float`, keine Fließkomma-Literale und keinen `/`-Operator auf Ganzzahlen außerhalb von `rund_div` und `ab_div`, `ab_div` wird nur an den drei in Formulas genannten Stellen aufgerufen, und jede Iteration über Ladungen, Häfen oder Linien läuft über nach Kennung geordnete Listen (statische Prüfung per Skript in `tests/unit/fracht_und_nachfrage/`).
- **AC-45** (Integration) **GIVEN** den Verlauf aus AC-42 bis T + 43 200 mit wartenden und fahrenden Ladungen und aktivem Faktor an Hamburg, **WHEN** gespeichert, in einer frischen Instanz geladen und bis T + 216 000 weitergerechnet wird, **THEN** sind Ladungsliste und P gleich einem Lauf ohne Speichern. Der Abschnitt `fracht` hat Version 1 und enthält Gewichte, Faktoren mit Ende, wartende und fahrende Ladungen, Kennungszähler und Index je Hafen, die bedienten Linien und die Zähler abgelieferter TEU (gesamt und heute); er enthält keinen Wegplan.
- **AC-46** (Integration) **GIVEN** einen gespeicherten Stand mit Netz `WP`, **WHEN** er geladen wird, **THEN** ist `wegplan_rechnungen` vor dem ersten Ereignis nach dem Laden gestiegen, und `ladung_holen(2, L, hin, 100)` in der ersten Sekunde nach dem Laden liefert dieselben Posten wie im ungespeicherten Lauf.
- **AC-47** (Integration; Regel: Spielstand Regel 12) **GIVEN** ein Spielstand ohne Abschnitt `fracht` beziehungsweise mit `fracht` Version 2, **WHEN** er geladen wird, **THEN** verhält sich das Laden genau wie die Regel für fehlende oder unbekannte Abschnitte (Spielstand Regel 12) es vorschreibt, und F bleibt 0.
- **AC-48** (Integration) **GIVEN** den Verlauf aus AC-42 bei T + 43 200, P0 im Hauptverlauf, **WHEN** ein Fork 24 Stunden vorausrechnet und verworfen wird, **THEN** ist P im Hauptverlauf weiter P0, keine Ladung des Hauptverlaufs hat sich geändert, und der Stand `fracht` im Fork am Ende gleicht dem des Hauptverlaufs 24 Stunden später, wenn dort keine Kommandos kamen.

**Integration mit Schiffe und Reisen, Wirtschaft, Liniennetz**

- **AC-49** (Integration) **GIVEN** Netz `WP` mit dem echten System Schiffe und Reisen, ein Küstenfrachter K (`kapazitaet` 120) von Besitzer 1 auf L, an Hafen 1 eine Welt-Ladung nach 3 mit 150 TEU, **WHEN** K an Hafen 1 in Richtung `hin` lädt, **THEN** fährt ein Teil mit 120 TEU und neuer Kennung, 30 TEU warten mit alter Kennung und `warten_seit`, und K hat `ladung_teu` 120. **WHEN** K an Hafen 3 ankommt, **THEN** protokolliert `WA-Double` genau einmal `fracht_abgeliefert(1, 1, 3, 120)`.
- **AC-50** (Integration) **GIVEN** Netz `WP`, je ein K von Besitzer 1 auf L und auf M, an Hafen 2 eine Welt-Ladung nach 5 mit 40 TEU, **WHEN** die Simulation läuft, bis die Ladung abgeliefert ist, **THEN** fährt sie auf L bis 3, wartet dort mit `besitzer` 1, fährt auf M bis 5, und `WA-Double` protokolliert genau einmal `fracht_abgeliefert(1, 2, 5, 40)`; die Summe aller wartenden, fahrenden und abgelieferten TEU ist an jedem Zeitpunkt gleich der Summe aller erzeugten TEU.
- **AC-51** (Integration) **GIVEN** Netz `WP`, ein K von Besitzer 1 auf L mit 60 TEU Posten (Ziel 3), **WHEN** das Schiff an Hafen 2 unzugeteilt wird (Schiffe und Reisen Regel 19), **THEN** kommt `ladung_zurueck(2, posten)` genau einmal, die Ladung wartet an Hafen 2 mit `besitzer` 1, und ein anderes K von Besitzer 1 auf L lädt sie dort.
- **AC-52** (Integration) **GIVEN** Netz `WP`, an Hafen 5 Welt-Ladung nach 6: A 90 TEU (`warten_seit` T − 1000), B 60 TEU (T − 500), ein K von Besitzer 2 auf N und ein K von Besitzer 1 auf Q `rueck` (5 → 6), beide laden in Sekunde T, das Schiff von Besitzer 2 nach Ereignisreihenfolge des Kerns zuerst, **WHEN** beide `ladung_holen` mit `frei` 120 rufen, **THEN** bekommt Besitzer 2 A ganz und 30 TEU von B, Besitzer 1 die übrigen 30 TEU von B; an Hafen 5 wartet danach nichts nach 6.
- **AC-53** (Integration) **GIVEN** Netz `WP` über das echte System Liniennetz und Takt, alle Linien bedient über `SR-Double`, **WHEN** Liniennetz L auflöst, **THEN** rechnet Fracht und Nachfrage den Wegplan von Besitzer 1 genau einmal neu, bevor das nächste Ereignis läuft; 1 → 3 führt danach über Q `hin`, 2 → 5 meldet „kein Weg“.
- **AC-54** (Integration) **GIVEN** einen Verlauf über 2 Spieltage mit Entstehung, Laden, Umladen und Ablieferung, **WHEN** der Audio-Bus protokolliert wird, **THEN** spielt Fracht und Nachfrage keinen einzigen Ton.

- **AC-69** (Logic) **GIVEN** Netz `WP`, alle Linien bedient, an Hafen 3 eine wartende Ladung von Besitzer 1 nach 5 (Wegplan M `hin`) und eine nach 4, **WHEN** `SR-Double` `linie_bedient(M, nein)` ruft, **THEN** behält die Ladung nach 5 `besitzer` 1 und ihr Wegplan nennt Q `hin`; die Ladung nach 4 wird Welt-Ladung, und die Lesesicht meldet für Besitzer 1, 3 → 4 „kein Weg“. **WHEN** danach `linie_bedient(M, ja)` kommt, **THEN** nennt der Wegplan für 3 → 4 wieder M, und die Ladung nach 4 bleibt Welt-Ladung, bis ein Schiff sie lädt (Regel 7, Regel 15).
- **AC-70** (Integration) **GIVEN** Netz `WP` mit dem echten System Schiffe und Reisen, je ein K von Besitzer 1 auf L und auf M, an Hafen 3 eine wartende Ladung von Besitzer 1 nach 4, **WHEN** `schiffszahl_setzen(M, 0)` angenommen wird, **THEN** ruft Schiffe und Reisen im selben Schritt genau einmal `linie_bedient(M, nein)`, die Ladung ist Welt-Ladung, und die Lesesicht meldet für Besitzer 1, 3 → 4 „kein Weg“. **WHEN** danach `schiffszahl_setzen(M, 1)` angenommen wird, **THEN** kommt genau einmal `linie_bedient(M, ja)`.
- **AC-71** (Logic) **GIVEN** Fixture `WG`, **WHEN** der Wegplan von Besitzer 1 für 1 → 4 rechnet, **THEN** sind beide Wege gleich (2 Linien, 200 sm, erste Linie A); es gilt die kleinere Kennung des Ausstiegshafens: erste Linie A `rueck`, Ausstieg 2, danach B. Mit vertauschter Anlegereihenfolge von B und C ist das Ergebnis dasselbe.
- **AC-72** (Logic) **GIVEN** `ab_div` und `rund_div`, **WHEN** sie die Tabelle rechnen, **THEN** gilt sie.

| Ausdruck | Ergebnis | Prüfpunkt |
| ---- | ---- | ---- |
| `ab_div(T + 43 199, 86400)` | 20 765 | Tag wechselt nicht mittags |
| `ab_div(T + 86 399, 86400)` | 20 765 | letzte Sekunde des Tages |
| `ab_div(T + 86 400, 86400)` | 20 766 | Tageswechsel um 00:00 |
| `ab_div(119, 120)` | 0 | kein Frachtpunkt unter 120 TEU |
| `ab_div(60 − 10, 10) + 1` | 6 | `stufen` bei `R0` |
| `rund_div(10 + 60, 2)` | 35 | `m_mittel` bei `R0` |
| `rund_div(10 + 25, 2)` | 18 | `m_mittel` bei ungerader Summe, Hälfte nach oben |

- **AC-73** (Logic) **GIVEN** Besitzer 1 hat heute an Hafen 3 150 TEU und insgesamt 900 TEU abgeliefert, **WHEN** `nachfrage_wandel` um 00:00 Weltzeit läuft, **THEN** ist der Tageszähler für (1, 3) 0, der Gesamtzähler bleibt 900, und eine Ablieferung von 40 TEU in derselben Sekunde nach `nachfrage_wandel` setzt den Tageszähler auf 40.
- **AC-74** (Logic) **GIVEN** Netz `WP`, alle Linien bedient, an Hafen 3 eine wartende Ladung von Besitzer 1 nach 4 und `wegplan_rechnungen` = k, **WHEN** im selben Kommando Liniennetz M auflöst und `SR-Double` `linie_bedient(M, nein)` ruft, in einem ersten Lauf in dieser Reihenfolge und in einem zweiten Lauf umgekehrt, **THEN** ist der Zähler in beiden Läufen k + 1, die Ladung nach 4 ist Welt-Ladung, 3 → 5 führt über Q `hin`, und P ist am Ende beider Läufe gleich (Regel 8).
- **AC-75** (Integration) **GIVEN** Netz `WP` mit den echten Systemen Liniennetz und Takt sowie Schiffe und Reisen, je ein K von Besitzer 1 auf L, Q und M, an Hafen 3 eine wartende Ladung von Besitzer 1 nach 4 und `wegplan_rechnungen` = k, **WHEN** `linie_aufloesen(M)` angenommen wird, **THEN** kommen im selben Kommando `linie_aufgeloest` für M und genau ein `linie_bedient(M, nein)`, der Zähler ist k + 1, die Ladung nach 4 ist Welt-Ladung, und 3 → 5 führt über Q `hin`.
- **AC-76** (Logic) **GIVEN** Netz `WP`, an Hafen 1 Welt-Ladung A (Ziel 3, 30 TEU, `warten_seit` T − 500) und B (Ziel 3, 20 TEU, `warten_seit` T − 100), **WHEN** `ladung_holen(1, L, hin, 30)` in T für Besitzer 1 A lädt und in T + 600 `ladung_zurueck(1, posten A)` kommt, **THEN** wartet A an Hafen 1 mit `besitzer` 1 und `warten_seit` T − 500, und ein folgendes `ladung_holen(1, L, hin, 30)` liefert A vor B. **WHEN** derselbe Posten stattdessen in T + 600 über `ladung_zurueck(2, posten)` an Hafen 2 ankommt, **THEN** ist `warten_seit` T + 600 (Regel 11).

**Budget (Formel `fracht_ereignisse_tag`)**

- **AC-55** (Logic) **GIVEN** `FN-Welt12`, `R0`, **WHEN** `E_fracht` rechnet, **THEN** ist es 130 beim Start (Summanden in Tabellenreihenfolge 14, 18, 13, 8, 9, 6, 4, 7, 18, 20, 7, 5, dazu 1), 257 bei verdoppeltem `aufkommen` (keine Klemme) und 577 mit allen Häfen an `T_min_s` (12 · 48 + 1).
- **AC-56** (Integration) **GIVEN** `FN-Welt12`, `R0`, `ZW-Stub` mit Rückfallwerten, **WHEN** 30 Spieltage ohne Linien laufen, **THEN** liegt die Zahl der Ereignisse `fracht_entsteht` und `nachfrage_wandel` je Spieltag im Mittel höchstens 10 % über dem `E_fracht` des jeweiligen Tages, an keinem Tag über 1154 (2 · 577; Entscheidung des Nutzers: doppelter Höchstwert), und `ladung_holen`, `ladung_abgeben`, `ladung_zurueck` erzeugen keine Ereignisse.

**Visual**

- **AC-57** (Visual) **GIVEN** per Fixture gesetzte wartende Mengen ohne Umriss (alle mit Weg), **WHEN** der Screenshot `fn-punkte-stufen.png` entsteht, **THEN** zeigen die Häfen Punkte und Zahl nach der Tabelle. Gefüllte Punkte sind Kreise von 5 dp in Knochen-Zwei mit 2 dp Abstand auf dem Bogen, mindestens 3 dp vom äußersten Ring; die Zahl steht hinter dem fünften Punkt.

| wartend | Punkte | Zahl | Prüfpunkt |
| ---- | ---- | ---- | ---- |
| 119 | 0 | keine | Ruhezustand |
| 120 | 1 | keine | erste Stufe |
| 240 | 2 | keine | |
| 719 | 5 | keine | letzte Stufe ohne Zahl |
| 720 | 5 | 720 | Zahl ab 720 |
| 725 | 5 | 730 | Rundung auf 10, `rund_div(x, 10) · 10` |
| 3004 | 5 | 3000 | über dem Deckel, kein eigenes Zeichen |

- **AC-58** (Visual) **GIVEN** per Fixture gesetzte Mengen mit und ohne Weg im eigenen Netz, **WHEN** der Screenshot `fn-umriss.png` entsteht, **THEN** gilt die Tabelle. Umriss-Punkte haben eine Kontur von 1,5 dp in Knochen-Zwei und innen Petrol; gefüllte Punkte stehen zuerst. Im Bild kommen weder Zinnober noch Messing noch Hausfarbe vor, und kein Punkt pulsiert oder glüht.

| wartend | ohne Weg | Punkte | davon Umriss |
| ---- | ---- | ---- | ---- |
| 240 | 120 | 2 | 1 |
| 600 | 120 | 5 | 1 |
| 720 | 360 | 5 | 3 |
| 3000 | 600 | 5 | 1 |
| 719 | 0 | 5 | 0 |
| 1300 | 120 | 5 | 1 (Mindestens-1-Regel) |

- **AC-59** (Visual) **GIVEN** Welt-Ladung, eigene und fremde Ladung an einem Hafen (je 120 TEU), **WHEN** der Screenshot `fn-besitz-gezaehlt.png` entsteht, **THEN** zeigt der Hafen 3 Punkte; kein Punkt trägt eine Besitzfarbe.
- **AC-60** (Visual) **GIVEN** einen Hafen mit 720 TEU, einer Engpass-Marke und Namen bei erzwungenem Platzmangel, **WHEN** der Screenshot `fn-platzmangel.png` entsteht, **THEN** zeigt der Hafen die Engpass-Marke, 1 Punkt und die Zahl 720; der Name weicht zuerst.
- **AC-61** (Visual) **GIVEN** Netz `WP` mit wartender Ladung nach AC-41 und Linie L gewählt, **WHEN** der Screenshot `fn-linienfilter.png` entsteht, **THEN** zeigen die Häfen von L nur die Punkte, deren Wegplan L nennt, getrennt nach `hin` und `rueck`; alle übrigen Häfen sind abgedeckt wie beim Brennpunkt. Im Ruhebetrieb (`fn-linienfilter-aus.png`) zeigt die Karte keine Nachfrage je Linie.
- **AC-62** (Visual) **GIVEN** einen Hafen mit 600 TEU, von denen ein eigenes Schiff 240 lädt, **WHEN** die Bildfolge `fn-schwinden-000ms.png`, `fn-schwinden-100ms.png`, `fn-schwinden-200ms.png` (ab Ladebeginn) entsteht, **THEN** zeigt 000 ms 5 Punkte, 100 ms einen Zwischenstand, 200 ms 3 Punkte ohne Restbewegung. Lädt ein fremdes Schiff, wechselt die Stufe ohne Übergang. Eine neue Ladung, die eine Stufe überschreitet, lässt den Punkt ohne Übergang erscheinen.
- **AC-63** (Visual) **GIVEN** dieselbe Szene, **WHEN** bei reduzierter Bewegung (`fn-reduziert.png`) und im Zeitraffer (`fn-zeitraffer.png`, `fn-zeitraffer-rueckkehr.png`) aufgenommen wird, **THEN** wechselt bei reduzierter Bewegung die Stufe ohne Übergang; im Zeitraffer sind keine Frachtpunkte zu sehen, und in der Rückkehr-Ansicht stehen sie mit dem Endstand und die Summe abgelieferter TEU.
- **AC-64** (Visual) **GIVEN** einen Verlauf von 1 Spieltag bei 10-facher Geschwindigkeit, **WHEN** eine Bildschirmaufnahme `fn-ruhe.webm` mit Ereignisprotokoll entsteht, **THEN** gibt es bei Entstehung, Ablieferung und Wandern keinen Akzent, kein Symbol und keine Bewegung außer Stufenwechseln und dem 200-ms-Schwinden.

**UI**

- **AC-65** (UI) **GIVEN** an Hafen 2 eigene 124 TEU, Welt 236 TEU, fremd 45 TEU und Ziele mit 6 verschiedenen Mengen, eines davon ohne Weg, **WHEN** der Screenshot `fn-hafen-panel.png` entsteht, **THEN** zeigt der Kopf 410 TEU gesamt, einen Balken in drei Stufen und darunter 120, 240 und 50 (Rundung auf 10; die Teilsummen müssen nicht die gerundete Gesamtsumme ergeben). Die Ziele stehen nach Menge absteigend, höchstens 4 Zeilen und eine Restzeile; jede Zeile trägt „über L…“ mit der ersten Linie oder das Wort „kein Weg“ und das gefüllte beziehungsweise Umriss-Zeichen.
- **AC-66** (UI) **GIVEN** Besitzer 1 liefert an Hafen 3 an zwei aufeinanderfolgenden Tagen ab: 30 TEU um 23:59 Weltzeit des ersten Tages und 120 TEU um 00:01 des zweiten, **WHEN** die Screenshots `fn-hafen-fuss-vor.png` (23:59:30) und `fn-hafen-fuss-nach.png` (00:01:30) entstehen, **THEN** zeigt der Fuß zuerst 30 und dann 120 TEU.
- **AC-67** (UI) **GIVEN** Netz `WP` mit der Lage aus AC-41, **WHEN** der Screenshot `fn-linien-panel.png` für L entsteht, **THEN** nennt das Linien-Panel je Richtung die wartenden TEU, deren Wegplan L nennt: `hin` 70, `rueck` 20 an Hafen 2.
- **AC-68** (UI) **GIVEN** das Spiel im Web-Build auf dem iPhone 18 Pro, **WHEN** 20 Mal ein Hafen und 20 Mal eine Linie angetippt wird, **THEN** erscheint das Hafen-Panel beziehungsweise der Linienfilter in jedem Fall höchstens 100 ms nach dem Tipp (gemessen vom Touch-Ereignis bis zum ersten Frame mit sichtbarem Panel); die Messwerte liegen in `production/qa/evidence/fn-antwortzeit.json`.

**Nicht automatisierbar**

- Lesbarkeit der Umriss-Punkte bei 5 dp, Ruhe-Eindruck von 12 Häfen voller Umriss-Punkte beim Start, Trennschärfe von 120 TEU je Punkt bei doppeltem Aufkommen: Spieltest (GDD Visual/Audio).
- Ob das 200-ms-Schwinden als „Lohn“ wirkt und ob „der Berg schmilzt, weil meine Linie läuft“ (Game Feel): Spieltest. AC-62 belegt nur Dauer und Endstand.
- Farben, Konturen und Abstände in AC-57 bis AC-64: Screenshot und Sichtprüfung durch den Lead; automatisch höchstens Pixelvergleich gegen eine freigegebene Referenz.
- Die Antwortzeit (AC-68) wird automatisch gemessen, aber nur auf dem Zielgerät, nicht headless.

## Open Questions

| Frage | Verantwortlich | Ziel |
| ---- | ---- | ---- |
| Umsteigehafen kann ohne Grenze volllaufen, weil Umladen nie abgewiesen wird. Rückfallregel, zum Beispiel: Zubringer lädt nur, solange am Umstieghafen unter dem Deckel wartet | Engpass und Grundsätze | Beantwortet: Umsteige-Bremse, Engpass und Grundsätze Regeln 10 bis 12 |
| Grundsatz „wertvolle Fracht zuerst“ braucht einen Wert je Ladung; woher kommt er? | Engpass und Grundsätze, Wirtschaft und Abrechnung | Beantwortet: `wert_ersatz` = `erloes_je_teu` aus Wirtschaft und Abrechnung (umgestellt 2026-11-22, Cross-Review W9) |
| Erlös je abgelieferter TEU (Distanz, Umstiege, Wartezeit?) | Wirtschaft und Abrechnung | Beim GDD Wirtschaft und Abrechnung |
| KI darf die Häfen des Spielers nicht leerfressen (Startregion, Kaufschwelle, Kapazitätsanteil) | KI-Reederei | Beantwortet: Startregion fern vom Spieler (Heimathafen Santos, Ersatz Hamburg) und Kaufschwelle `offen(z)` ≥ `ki_schwelle_teu` je Hafenpaar (KI-Reederei Regeln 2 und 6) |
| Startwerte, `region_faktor`, Deckel 600 und Wachstum 5 % im Zeitraffer über 14 Tage prüfen; zweite Wachstumsphase für längere Partien | Spieltest | Prüfpunkt A |
| Lesbarkeit von Umriss-Punkten bei 5 dp; wirkt der Start ohne Startbestand leer? | Spieltest | Prüfpunkt A |
| Anteil der Fracht-Ereignisse am gemeinsamen Budget von 7800 je Tag messen | Spike oder Prüfpunkt A | Vor der Produktion |
