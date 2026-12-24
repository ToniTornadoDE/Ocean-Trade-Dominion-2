# Player Journey Map: Ocean Trade Dominion

> **Status**: Approved (vom Nutzer am 2026-12-09 freigegeben; OQ-PJ-6 und OQ-PJ-7 am 2026-12-10 erledigt, OQ-PJ-1 bis OQ-PJ-5 und OQ-PJ-8 bleiben offen)
> **Author**: ux-designer (Entwurf für den Nutzer; nicht von game-designer oder creative-director geprüft)
> **Last Updated**: 2026-12-24 (erstes Ziel „Dichterer Takt“: Phasen 1 und 2, Critical Moments, Progression, Prüffrage, OQ-PJ-9 entschieden; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-24 (neuer Einstieg: Phasen 1 und 2, Critical Moments, Progression, Anti-Patterns, Prüffragen, OQ-PJ-1, neu OQ-PJ-9; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-10 (OQ-PJ-6 und OQ-PJ-7 erledigt: UX-Spec Einstieg angelegt und freigegeben, die sechs UX-Specs verweisen jetzt auf die Phasen); zuvor 2026-12-09
> **Links To**: `design/gdd/game-concept.md` (Pillars stehen dort im Abschnitt Game Pillars; ein eigenes `design/gdd/game-pillars.md` gibt es nicht), `design/gdd/systems-index.md`, `design/art/art-bible.md` Abschnitt 2
> **Übersicht**: `design/ux/mockups/player-journey.png`
> **Anlass**: Die UX-Reviews vom 2026-12-09 haben vermerkt, dass die Journey-Map fehlt. Die sechs UX-Specs in `design/ux/` trugen deshalb die Annahme „keine Journey-Map“ (`hauptbildschirm.md`, HB-OQ-1); seit 2026-12-10 verweisen sie auf die Phasen dieser Map (OQ-PJ-7).

**Zur Zeitachse.** Die Vorlage misst die Reise in Minuten und Stunden am Stück. Dieses Spiel hat keine langen Sitzungen: 2 bis 4 Besuche täglich, je 3 bis 10 Minuten, während die Schiffe reale Stunden fahren (`game-concept.md`, Core Identity und Core Loop, Session-Level). Die Phasen dieser Map sind deshalb in **realen Tagen und Besuchen** angegeben. Sie werden durch Ereignisse im Spiel abgegrenzt, nicht durch Spielzeit. Tageszahlen, die aus dem Frühpfad von Investitionen und Netzstile oder dem Fahrplan der KI-Reederei stammen, sind dort ausdrücklich als Rechenbeispiel bezeichnet und hier ebenso gekennzeichnet („Rechenbeispiel, nicht normativ“). Bei 2 bis 4 Besuchen täglich entsprechen die 14 Tage des Echtzeit-Tests etwa 28 bis 56 Besuchen (`game-concept.md`, Session Length und Abbruchkriterium 4).

---

## Journey Overview

Der Spieler kommt als Planer, der auf dem Smartphone bisher keine echte Systemtiefe gefunden hat, und ist entsprechend skeptisch gegenüber Timern und Klickerei (`game-concept.md`, Core Fantasy, Target Player Profile). Beim ersten Öffnen führt ihn ein Lotse in einer halben Minute an Heimathafen, Linie, Schiff und wartender Fracht vorbei, ohne etwas abzufragen außer der Gründung (`einstieg.md`, Overview, Game Feel). Danach geschieht zunächst wenig, das er tun muss: Das Netz läuft, und die erste Rückkehr zeigt im Zeitraffer, was es ohne ihn getan hat (`zeitraffer-rueckkehr-logbuch.md`, Summary). Die Beziehung vertieft sich, wenn der erste echte Brennpunkt erscheint und er zum ersten Mal mit der Prognose abwägt, und sie erreicht ihren emotionalen Höhepunkt am Morgen danach, wenn sich die Messing-Strichelung vom Abend zum knochenweißen Nachweis schließt: „schwarz auf weiß“ (`nachweis.md`, Player Fantasy; `prognose.md`, Player Fantasy). Getragen wird die Reise danach von der Frage „Wohin mit dem Geld?“ nach jeder Abrechnung und von einem Netz, dessen Form nach zwei Wochen erkennbar seine eigene ist (`wirtschaft-und-abrechnung.md`, Player Fantasy; `investitionen-und-netzstile.md`, Player Fantasy). Die Grundstimmung bleibt über die ganze Reise ruhig: Abwesenheit kostet nie Substanz, und kein Besuch ist Pflicht (`game-concept.md`, Säule 4).

---

## Target Player Archetype

Ein Strategiespieler von Mid-core bis Hardcore, der Anno 1800, Satisfactory und Mini Metro kennt und mobil nur spielt, weil passende Spiele fehlen (`game-concept.md`, Target Player Profile). Er bringt die Erwartung mit, ein laufendes System schrittweise zu verbessern, und er sucht Planen und Vervollständigen (Quantic Foundry: Strategy), nicht Action und nicht sofortige Ergebnisse (`game-concept.md`, Player Type Appeal, Inspiration and References). Er hat mehrere kurze Pausen am Tag, spielt einhändig unterwegs und wendet sich ab, sobald Energie-Timer, Pay-to-win oder Einzelschiff-Klickerei auftauchen (`game-concept.md`, Target Player Profile, Anti-Pillars). Ob er Hilfetexte liest, ist nicht belegt; der Prototyp zeigt aber, dass ein Spieler ohne Vorwissen Zahlen zunächst falsch deutet und sich bei Entscheidungen an der höchsten sichtbaren Zahl orientiert (`prototypes/linienwerk-tiefe-concept/REPORT.md`, Result). *Offene Frage:* Das Alter von 25 bis 55 ist eine ungeprüfte Annahme (`game-concept.md`, Target Player Profile).

---

## Journey Phases

Die Vorlage sieht sechs Phasen vor. Für das MVP gelten fünf davon in angepasster Form; Phase 6 (Langzeit) trifft im MVP nicht zu und ist am Ende nur als Abgrenzung vermerkt.

---

### Phase 1: Erster Kontakt (Besuch 1, Tag 0, etwa 1 bis 3 Minuten)

**Emotional state on arrival**: Neugierig und vorsichtig skeptisch. Der Spieler kennt mobile Reedereispiele mit Einzeldisposition und Timern und will wissen, ob dieses anders ist (`game-concept.md`, Market Risks, Target Player Profile). Er öffnet eine Web-App ohne Store, meist zuerst im Safari-Tab (`game-concept.md`, Market Risks; `einstieg.md`, Regel 2, L3).

**Primary question the player is asking**: „Was ist das hier, und muss ich mich jetzt um etwas kümmern?“

**Key experience the game must deliver**: Die erste eigene Fahrt, sofort und ohne Prüfung (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Im Tab steht zuerst die Installationsanleitung mit dem Satz „Dein Spielstand ist nur in der App dauerhaft sicher.“ und genau einem Knopf „Im Browser probieren“ (`einstieg.md`, Regel 3). Dann folgt das Gründungsblatt mit Name und Hausfarbe; der Heimathafen ist im MVP fest Hamburg (`reederei-identitaet.md`, Summary). Danach wartet Hamburg: Der Spieler tippt „Leinen los“ und sieht in etwa 17 Sekunden Beladen, Fahrt nach Rotterdam und Ankunft mit den ersten Einnahmen (`einstieg.md`, Regel 7, Game Feel). Die Fahrt hat die Simulation wirklich gerechnet. Danach steht das erste Ziel da: der dichtere Takt, die erste eigene Entscheidung, die nichts kostet und sofort wirkt (`einstieg.md`, Regel 15). Der emotionale Kern ist der Satz „Das ist meine Reederei“: Das Netz erscheint in der eigenen Hausfarbe, und das eigene Schiff bringt die ersten Einnahmen (`reederei-identitaet.md`, Overview; `art-bible.md`, Abschnitt 2, Ruhiger Netzbetrieb). Ein Brennpunkt existiert in dieser Phase noch nicht, weil die Startwelt keinen hat (`einstieg.md`, Overview, Entscheidung des Nutzers 2026-11-18).

**Emotional state on exit**: Stolz auf die erste Ankunft, ein klares nächstes Ziel und leichte Neugier, was die Schiffe bis zum nächsten Öffnen tun.

**Risk if this phase fails**: Der Spieler bleibt im Tab, und Safari kann den Stand nach 7 Tagen Nutzung ohne Interaktion löschen; der Verlust ist dann nicht von einem ersten Start zu unterscheiden (`game-concept.md`, Technical Risks, Web-Speicher; `einstieg.md`, Edge Cases „Safari hat den Speicher gelöscht“). Oder das erste Ziel bringt nicht, was es verspricht, und der Spieler glaubt dem nächsten nicht mehr (OQ-PJ-9).

**Wichtigste Oberflächen**: Installationsanleitung, Gründungsblatt, Eröffnung mit Kopfzeile und Textkarte, Zielkarte, Hauptbildschirm in Ruhe (`einstieg.md`, UI Requirements; `design/ux/hauptbildschirm.md`).

---

### Phase 2: Orientierung (Tag 0 bis zum ersten echten Brennpunkt; etwa Besuch 2 bis zum Beginn von Einstieg Teil 2)

**Emotional state on arrival**: Interessiert und mit einem Ziel: Die Zielzeile nennt es bei jedem Besuch (`einstieg.md`, Regel 16) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Der Spieler kommt mit der Frage zurück, was in der Zwischenzeit geschah.

**Primary question the player is asking**: „Was hat mein Netz ohne mich getan, und was kann ich damit anfangen?“

**Key experience the game must deliver**: Der erste Zeitraffer der Rückkehr. Er ist nicht die Eröffnungsfahrt aus Phase 1, die Einstieg gehört (`zeitraffer-rueckkehr-logbuch.md`, Regel 1). Ein Lauf von 2 bis 5 Sekunden spielt die Abwesenheit auf dem Logstreifen ab, danach nennt die Rückkehr-Ansicht, was seither geschah (`zeitraffer-rueckkehr-logbuch.md`, Summary, Regeln 1 bis 13). Das Gefühl ist „den Fahrtenschreiber aus dem Kasten ziehen: Neugier mit Beleg“ (`art-bible.md`, Abschnitt 2, Zeitraffer und Rückkehr). Lag ein Stichtag um 06:00 oder 18:00 Weltzeit dazwischen, folgt der Abrechnungsbogen mit dem Saldo seit dem letzten Besuch (`wirtschaft-und-abrechnung.md`, Overview; `design/ux/kontor.md`, Player Context, Abrechnungsbogen). Damit entsteht die erste eigene Entscheidung: „Wohin mit dem Geld?“ (`wirtschaft-und-abrechnung.md`, Player Fantasy). Das dritte Ziel gibt eine Richtung vor: die erste Fernlinie mit eigenem Schiff (`einstieg.md`, Regel 15). Der Frühpfad in `investitionen-und-netzstile.md` rechnet noch mit einem zweiten Küstenfrachter an Tag 0; er ist ein Rechenbeispiel, nicht normativ. Die KI-Reederei belebt die Karte als benannter Nachbar (`ki-reederei.md`, Overview, Frühpfad).

**Emotional state on exit**: Der Spieler hat ein erstes Modell: Das Netz läuft von selbst, Geld kommt zweimal täglich, und Käufe verändern die Karte sofort (`game-concept.md`, Säule 1; `investitionen-und-netzstile.md`, Player Fantasy).

**Risk if this phase fails**: Nach dem dichteren Takt heißt das Ziel „Erster Brennpunkt“, und das Spiel sagt ehrlich, dass es gerade nirgends hakt. Dauert das zu lange, sieht der Spieler mehrere Besuche lang dasselbe Ziel ohne Fortschritt und schließt, das Spiel sei ein Zuschauen. Gemessen sind beim Starttakt 7:00 bis 34:50 Stunden; mit Takt 12 Stunden kam er in vier von acht Welten erst nach 33:50 bis 81:00 Stunden (`einstieg.md`, OQ-4). Das erste Ziel kann diese Wartezeit also verlängern; die Startlinie steht bis Stunde 48 in der Lage „wird_gemessen“ (`einstieg.md`, Cross-References, Liniennetz und Takt AC-87). Siehe OQ-PJ-1.

**Wichtigste Oberflächen**: Logstreifen und Rückkehr-Ansicht (16), Zielzeile und Zielkarte, Abrechnungsbogen, Kontor, Investieren-Blatt (`design/ux/kontor.md`, `design/ux/investieren.md`).

---

### Phase 3: Erste Meisterschaft (vom ersten Brennpunkt bis zum ersten Nachweis; erster Nachweis höchstens 48 Stunden nach der ersten Maßnahme)

**Emotional state on arrival**: Aufmerksam. Zum ersten Mal klemmt etwas im eigenen Netz.

**Primary question the player is asking**: „Was hilft hier, und was würde es bringen?“ (`design/ux/brennpunkt.md`, Purpose & Player Need)

**Key experience the game must deliver**: Zwei Momente, die zusammengehören. Erstens Einstieg Teil 2: Sobald der erste echte Brennpunkt mit annehmbarer Maßnahme besteht und die Oberfläche in Ruhe ist, zeigt der Lotse die Marke und dann die Prognose-Zeile der ersten Maßnahme; danach wählt der Spieler selbst oder schließt (`einstieg.md`, Regeln 9 bis 11). Das Gefühl ist „Abwägen mit der Hand am Hebel“ (`brennpunkte-und-massnahmen.md`, Overview; `art-bible.md`, Abschnitt 2, Brennpunkt mit Prognose). Die Prognose nennt Richtung, Stufe und Zeitpunkt, keine Summe („Plus · groß · lohnt ab morgen“), damit „höchste Zahl wählen“ keine Strategie wird (`prognose.md`, Summary, Player Fantasy; `game-concept.md`, Säule 3). Zweitens der erste Nachweis beim nächsten Öffnen nach Fensterende: Die Messing-Strichelung schließt sich zur knochenweißen Linie mit Kerbe, und eine Karte nennt Stufe, Ursache und Betrag (`nachweis.md`, Summary, Player Fantasy). Das ist der Schwellenmoment der Reise, an dem sich die eigene Wette als richtig oder falsch erweist.

**Emotional state on exit**: Stolz auf eine konkrete Entscheidung oder sachliches Verstehen bei einem negativen Ergebnis, „kein Tadel, sondern ein Beleg“ (`nachweis.md`, Player Fantasy). Der Spieler kennt jetzt den vollständigen Kreis: Brennpunkt, Prognose, Bestätigen, Nachweis (`game-concept.md`, Säule 3).

**Risk if this phase fails**: Die Nachweis-Zuordnung bleibt unverständlich, und das trifft die Kernschleife (`game-concept.md`, Design Risks). Oder der Spieler lehnt Maßnahmen ab, die kurzfristig ein Minus zeigen und sich später lohnen (`prototypes/linienwerk-tiefe-concept/REPORT.md`, Result, Lessons Learned; `prognose.md`, Player Fantasy). Oder ein Brennpunkt verschwindet, bevor der Spieler ihn antippen kann; das hat der Prototyp gezeigt, und das Design hält Brennpunkte deshalb, bis das Problem gelöst ist (`REPORT.md`, Konsequenzen; `brennpunkte-und-massnahmen.md`, Overview).

**Wichtigste Oberflächen**: Brennpunktliste und Brennpunkt-Sheet (`design/ux/brennpunkt.md`), Nachweis-Folge auf der Karte und Rückkehr-Ansicht (`nachweis.md`; `zeitraffer-rueckkehr-logbuch.md`, Regel 12).

---

### Phase 4: Tiefenentdeckung (etwa Tag 3 bis Tag 14; etwa Besuch 6 bis 56; Tagesangaben Rechenbeispiel, nicht normativ)

**Emotional state on arrival**: Der Spieler hat eine Arbeitsweise und beginnt, ihre Grenzen zu sehen. Die Heimatregion hat nur 2 Häfen; beide Netzstile brauchen deshalb früh eine weitere Region (`investitionen-und-netzstile.md`, Frühpfad).

**Primary question the player is asking**: „Wohin wächst mein Netz, und gibt es einen besseren Weg?“

**Key experience the game must deliver**: Das Netz wird erkennbar eigen. Im Frühpfad kommen an Tag 3 die erste Region und eine Linie, zwischen Tag 6 und 10 weitere Schiffe, zwischen Tag 11 und 14 die zweite Region (`investitionen-und-netzstile.md`, Frühpfad; Rechenbeispiel, nicht normativ). Einen Netzstil wählt niemand; Hub oder Direkt entsteht aus den Käufen, und nach zwei Wochen erkennt der Spieler an der Form seines Netzes, was er gebaut hat (`investitionen-und-netzstile.md`, Overview, Player Fantasy). Dazu kommen drei Quellen von Neuem: Ereignisse kündigen etwa einmal am Spieltag 49 Stunden vorher einen Anlass an einem Hafen an, gegen den der Spieler bei einem kurzen Besuch vorsorgen kann (`ereignisse.md`, Summary); die KI-Reederei wird nach den ersten Tagen vom Nachbarn zum Maßstab und Marktdruck (`ki-reederei.md`, Overview); und Reederei-Grundsätze, etwa „wertvolle Fracht zuerst“, steuern als Maßnahme mit Prognose, wie das Netz sich bei Stau verhält (`game-concept.md`, Core Mechanics 4; `design/ux/kontor.md`, Grundsätze-Blatt). Diese Grundsätze sind die Ebene, auf der Säule 1 („ein Engpass wird nur durch eine Regeländerung gelöst“) voll spürbar wird (`game-concept.md`, Säule 1).

**Emotional state on exit**: Der Spieler hat sein Netz mindestens einmal in eine Richtung gelenkt, kann sich einen zweiten Netzstil vorstellen und hat mindestens einmal auf ein angekündigtes Ereignis reagiert (`game-concept.md`, Key Dynamics; `ereignisse.md`, Overview).

**Risk if this phase fails**: Der Reiz lässt nach, weil „nicht mehr wirklich viel Neues passiert“ (`REPORT.md`, Result; `game-concept.md`, Design Risks). Oder alle Netze sehen gleich aus, weil Optimieren auf eine beste Lösung zuläuft; das MVP belegt für den zweiten Netzstil nur Spielbarkeit, nicht Gleichwertigkeit (`game-concept.md`, Design Risks, Säule 5). Siehe OQ-PJ-4.

**Wichtigste Oberflächen**: Investieren-Blatt mit Linie anlegen und Region erschließen, Hafen- und Linien-Panel, Grundsätze-Blatt, Logbuch (`design/ux/investieren.md`, `design/ux/panels.md`, `design/ux/kontor.md`).

---

### Phase 5: Gewohnheit (ab etwa Tag 14; Ende des Echtzeit-Tests im MVP)

**Emotional state on arrival**: Der Spieler ist kompetent, die Besuche sind Routine geworden. Der Besuch endet natürlich, wenn alle Brennpunkte bearbeitet sind: „Alles bearbeitet. Das Netz läuft.“ (`game-concept.md`, Session-Level; `design/ux/brennpunkt.md`, Purpose & Player Need).

**Primary question the player is asking**: „Was ist mein nächstes Ziel?“

**Key experience the game must deliver**: Im MVP liegt hier die Grenze des Entworfenen. Als langfristiges Ziel nennt das Konzept das runde Weltnetz über 12 Häfen in 6 Regionen und die eigene Chronik (`game-concept.md`, Long-Term Progression, MVP Definition). Die Chronik und das System Fortschritt kommen aber erst in Alpha (`systems-index.md`, Systeme 21 und 22). Nach der Sättigung tragen Regionen, Kais und Linien zusammen etwa 22 Tage Ertrag; danach wächst die Kasse ohne Senke (`investitionen-und-netzstile.md`, Frühpfad, Open Questions). Was diese Phase im MVP trägt, ist nach den Dokumenten nur: Auslastung steigern, einen zweiten Netzstil beherrschen, und die tägliche Neugier auf Nachweis und Abrechnung (`game-concept.md`, Retention Hooks, Mastery und Curiosity). Siehe OQ-PJ-2 und OQ-PJ-3.

**Emotional state on exit**: Nicht belegt. Ziel nach Konzept wäre ein Spieler, der über mehrere Besuche an einem selbst gewählten Ziel arbeitet; das Dokument nennt dafür im MVP kein System.

**Risk if this phase fails**: Der Spieler hält sein Netz für fertig und kommt nicht mehr. Das MVP prüft genau diesen Rückkehrwillen: Kommen in zwei Runden weniger als 3 von 5 Testenden an mindestens 10 von 14 Tagen unaufgefordert zurück, folgt Stopp oder Neuentwurf der Kernschleife (`game-concept.md`, Abbruchkriterium 4).

**Wichtigste Oberflächen**: Hauptbildschirm in Ruhe, Rückkehr-Ansicht, Abrechnungsbogen (`design/ux/hauptbildschirm.md`, `design/ux/kontor.md`).

---

### Phase 6: Langzeit (im MVP nicht zutreffend)

Diese Phase gilt für die Vision, nicht für das MVP. Gemeinsame Welten mit Menschen und KI über Server, Plakate, Flagge und Chronik liegen in Stufe 1 und 2 (`game-concept.md`, Scope Tiers; `systems-index.md`, Systeme 21 bis 29). Ob das Spiel ein Ende hat, ist nach dem MVP zu klären (`game-concept.md`, Open Questions). Die Phase wird ausgefüllt, wenn Fortschritt und Chronik entworfen sind.

---

## Critical Moments

| Moment | Phase | Emotional Target | If It Fails |
|--------|-------|-----------------|-------------|
| Installationsanleitung im Safari-Tab (`einstieg.md`, Regel 3) | Erster Kontakt | Vertrauen: „Mein Stand ist sicher, wenn ich installiere.“ | Spieler bleibt im Tab; Safari kann den Stand nach 7 Tagen löschen, ohne dass ein Hinweis möglich ist (`einstieg.md`, Edge Cases) |
| Gründung mit Name und Hausfarbe (`reederei-identitaet.md`, Summary) | Erster Kontakt | „Das ist meine Reederei.“ | Netz bleibt fremd; Säule 5 beginnt ohne Bindung |
| „Leinen los“ bis zur Ankunft mit Erlös (`einstieg.md`, Regel 7) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) | Erster Kontakt | „Mein Schiff ist angekommen und hat etwas verdient.“ | Spiel wirkt wie eine Erklärung; Spieler wartet drei Stunden auf die erste Wirkung |
| Erstes Ziel nach der Ankunft (`einstieg.md`, Regeln 15 und 16) | Erster Kontakt | „Ich weiß, was ich als Nächstes tue.“ | „Und jetzt?“; oder die Umstellung des Takts bleibt unbemerkt |
| Ziel „Erster Brennpunkt“ ohne Brennpunkt (`einstieg.md`, Regel 15, Z2) | Orientierung | Verstehen: „Ein Punkt sind so viele TEU; stockt etwas, steht es unten.“ | Wie im Prototyp bleibt unklar, was die Zeichen bedeuten (`REPORT.md`, Result) |
| Erster Zeitraffer bei der Rückkehr (`zeitraffer-rueckkehr-logbuch.md`, Regeln 1 bis 10) | Orientierung | Neugier mit Beleg (`art-bible.md`, Abschnitt 2) | Verändertes Netz ohne Geschichte; Säule 1 bleibt Behauptung (`zeitraffer-rueckkehr-logbuch.md`, Overview) |
| Erster Abrechnungsbogen (`design/ux/kontor.md`, Abrechnungsbogen) | Orientierung | Besonnener Stolz am Kontortisch (`art-bible.md`, Abschnitt 2) | Geld bleibt abstrakt; kein Anlass zum ersten Kauf |
| Erster Kauf (`investitionen-und-netzstile.md`, Player Fantasy) | Orientierung | „Jede Unterschrift ist sofort auf der Karte zu sehen.“ | Kauf fühlt sich folgenlos an |
| Einstieg Teil 2: erster echter Brennpunkt mit Prognose (`einstieg.md`, Regeln 9 bis 11) | Erste Meisterschaft | Abwägen mit der Hand am Hebel, ohne Druck | Kommt zu spät (OQ-PJ-1) oder wird als Pflichtaufgabe gelesen |
| Erste bestätigte Maßnahme mit kurzfristigem Minus (`prognose.md`, Player Fantasy) | Erste Meisterschaft | „Heute ein Minus, ab morgen lohnt es sich“ ist lesbar | Ablehnung wie im Prototyp: „Da würde ich immer ‚Nichts machen‘ auswählen.“ (`REPORT.md`, Result) |
| Erster Nachweis am Morgen (`nachweis.md`, Player Fantasy) | Erste Meisterschaft | „Schwarz auf weiß“: Die Wette vom Abend ist belegt | Zuordnung unverständlich; trifft die Kernschleife (`game-concept.md`, Design Risks) |
| Erster negativer Nachweis (`nachweis.md`, Player Fantasy) | Erste Meisterschaft | Beleg, kein Tadel | Spieler fühlt sich bestraft und experimentiert nicht mehr |
| Erste neue Region (`investitionen-und-netzstile.md`, Frühpfad) | Tiefenentdeckung | Die Karte wird größer, das Netz bekommt eine Richtung | Wachstum fühlt sich wie mehr vom Gleichen an |
| Erstes angekündigtes Ereignis, rechtzeitig vorgesorgt (`ereignisse.md`, Overview) | Tiefenentdeckung | Kurzer Besuch, volle Wirkung (Säule 4) | Ereignis wirkt wie Zufall ohne Handlungsraum |
| Erster Grundsatz-Wechsel als Maßnahme (`brennpunkte-und-massnahmen.md`, Overview) | Tiefenentdeckung | Das Netz mit einer Regel lenken statt mit Einzeleingriffen (Säule 1) | Spieler bleibt bei Takt und Schiffszahl und findet die Regel-Ebene nicht (OQ-PJ-5) |
| KI-Reederei wird Maßstab (`ki-reederei.md`, Overview) | Tiefenentdeckung | Ein anderes Netz zeigt, dass es mehr als einen Weg gibt | Rivale bleibt Kulisse oder wirkt wie Druck, der Anwesenheit belohnt |
| „Alles bearbeitet. Das Netz läuft.“ (`brennpunkte-und-massnahmen.md`, Regel 11) | jede Phase ab 3 | Natürlicher, zufriedener Stopp | Kein klares Ende des Besuchs; Spieler weiß nicht, ob er fertig ist |

---

## Retention Hooks

Die Vorlage nennt als Beispiele tägliche Belohnungen und zeitlich begrenzte Ereignisse. Beides widerspricht den Anti-Pillars: keine Login-Serien, keine täglichen Pflichtbelohnungen, kein ablaufendes Zeitfenster (`game-concept.md`, Anti-Pillars, Säule 4). Auf den Screens von Zeitraffer und Rückkehr stehen außerdem keine Zähler, Quoten oder Serien (`zeitraffer-rueckkehr-logbuch.md`, Interactions, Test-Messung AC-23). Alle Haken unten wirken deshalb über Neugier, nie über Pflicht.

| Hook Type | Hook Description | Systems That Deliver It |
|-----------|-----------------|------------------------|
| **Session Start** | Das Netz hat ohne den Spieler weitergearbeitet; der Zeitraffer zeigt, was geschah, und ein Nachweis kann bereitliegen (`zeitraffer-rueckkehr-logbuch.md`, Summary; `nachweis.md`, Overview) | Simulationskern (Nachholen), Zeitraffer, Rückkehr, Logbuch, Nachweis |
| **Session End** | Eine Messing-Strichelung steht auf der Karte und wartet auf ihren Nachweis; der Besuch endet bei „Alles bearbeitet“ (`prognose.md`, Summary; `brennpunkte-und-massnahmen.md`, Regel 11) | Prognose, Brennpunkte und Maßnahmen, Karte und Netzdarstellung |
| **Daily Return** | Die Prognose vom Abend wird zum Nachweis am Morgen; um 06:00 ist die Abrechnung schon gelaufen (`game-concept.md`, Session-Level; `wirtschaft-und-abrechnung.md`, Player Fantasy); ein Ereignis ist 49 Stunden vorher angekündigt (`ereignisse.md`, Summary) | Nachweis, Wirtschaft und Abrechnung, Ereignisse (klein) |
| **Long-Term** | Das eigene Netz wächst über Regionen zum Weltnetz, der Netzstil wird sichtbar (`game-concept.md`, Long-Term Progression; `investitionen-und-netzstile.md`, Player Fantasy). Chronik und Fortschritt fehlen im MVP (`systems-index.md`) | Investitionen und Netzstile, KI-Reederei; ab Alpha Fortschritt und Chronik |

*Hinweis:* Push-Benachrichtigungen sind nicht im MVP; der echte Besuchsrhythmus bleibt bis zum Test unbewiesen, Testende nutzen eine eigene Erinnerung (`game-concept.md`, Design Risks, MVP „Explicitly NOT“).

---

## Player Progression Feel

**Primäres Gefühl: Netz-Ausdehnung mit wachsendem Urteil.** Der Fortschritt soll sich anfühlen wie eine Firma, die aus einem einzelnen Frachter zur Weltreederei wird, während die eigenen Entscheidungen sichtbar besser werden (`game-concept.md`, Core Fantasy; Player Motivation Profile, Competence).

- **Anfang (Tag 0 bis etwa Tag 2):** Ein Frachter, eine Linie, eine Region. Der Spieler schickt sein Schiff los, lässt es öfter fahren, spart auf die erste Fernlinie und lernt lesen: Kasse und offene Einnahmen, Frachtpunkte, Logstreifen (`einstieg.md`, Regeln 7 und 15; `game-concept.md`, Long-Term Progression).
- **Mitte (etwa Tag 3 bis Tag 14):** Mehr Linien, neue Regionen, erste Grundsätze. Das Urteil wächst über den Vergleich von Prognose und Nachweis; ob eine Wette aufging, wird zur täglichen Frage (`prognose.md`, Player Fantasy; `investitionen-und-netzstile.md`, Frühpfad, Rechenbeispiel).
- **Ende (ab etwa Tag 14):** Das Netz hat eine erkennbare Form, Hub oder Direkt, ohne dass der Spieler sie gewählt hätte (`investitionen-und-netzstile.md`, Player Fantasy). Wie sich Fortschritt danach anfühlt, ist im MVP nicht entworfen (OQ-PJ-2).

Das Gefühl bleibt durchgehend ruhig: kein Hochzählen von Beträgen, keine Jubelform, kein Ton (`zeitraffer-rueckkehr-logbuch.md`, Game Feel; `nachweis.md`, Player Fantasy).

---

## Anti-Patterns to Avoid

- **Prognose ersetzt die Abwägung**: Im Prototyp wählte der Spieler „nur die höchsten Zahlen“. Die Prognose zeigt deshalb Richtung, Stufe und Zeitpunkt, nie eine Summe (`REPORT.md`, Result; `game-concept.md`, Säule 3; `prognose.md`, Player Fantasy).
- **Spätere Wirkung wird als Verlust gelesen**: Maßnahmen mit kurzfristigem Minus wurden im Prototyp abgelehnt. Die Prognose nennt den Zeitpunkt, ab dem sich eine Maßnahme lohnt, und soll so nicht abschrecken (`REPORT.md`, Lessons Learned; `prognose.md`, Player Fantasy).
- **Brennpunkte verschwinden, bevor man sie antippen kann**: Im Prototyp verschwanden rote Symbole zu schnell. Brennpunkte bleiben, bis das Problem gelöst ist (`REPORT.md`, Result, Konsequenzen; `brennpunkte-und-massnahmen.md`, Overview).
- **Abwesenheit wird bestraft**: Kein Verfall, kein ablaufendes Zeitfenster, kein Verlust, den nur Anwesenheit verhindert; ein Engpass bremst auf ein stabiles Niveau, und Abrechnungen können nicht verpasst werden (`game-concept.md`, Säule 4; `wirtschaft-und-abrechnung.md`, Overview).
- **Leere Besuche am Anfang**: Die Startwelt hat keinen Brennpunkt. Das jeweils nächste Ziel füllt die Lücke zwischen Eröffnung und Teil 2 (`einstieg.md`, Regeln 15 und 16); der erste Brennpunkt kommt nach 7:00 bis 34:50 Stunden (`einstieg.md`, OQ-4) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).
- **Vorgetäuschter Engpass**: Ein Ziel zeigt nie eine Marke, einen Ort oder eine Zeit, die die Simulation nicht hergibt (`einstieg.md`, Regel 15) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).
- **Ziele als Pflicht**: Kein Ziel hat eine Frist, eine Belohnung oder einen Zähler; es sperrt nichts und lässt sich einklappen (`einstieg.md`, Regel 16).
- **Stand geht im Tab verloren**: Dauerspiel nur nach Installation, der Tab gilt als Probe mit Warnung, Export und Import sind Pflicht (`game-concept.md`, Web-Speicher; `design/ux/spielstand.md`, Purpose & Player Need).
- **Content-Decke vor dem Ende des Bogens**: Nach der Sättigung fehlt eine Senke für Geld, und Fortschritt kommt erst in Alpha (`investitionen-und-netzstile.md`, Open Questions; `systems-index.md`). Das MVP darf nicht so wirken, als sei es damit „durchgespielt“ (OQ-PJ-2).
- **Der Zeitraffer wird zur Wartezeit**: Ein Tipp beendet den Lauf sofort, ohne Verlust; der Lauf dauert höchstens 5 Sekunden (`zeitraffer-rueckkehr-logbuch.md`, Regeln 3 und 7, Game Feel). Ob der Halt bei sehr langer Abwesenheit zumutbar ist, ist offen (`zeitraffer-rueckkehr-logbuch.md`, OQ 9).

---

## Validation Questions

Die Fragen sind nach Besuchen und Tagen gegliedert, nicht nach Spielstunden. Wo ein Dokument schon ein Kriterium festlegt, ist es genannt.

**Erster Kontakt (Besuch 1)**
- [ ] „Ohne ins Menü zu schauen: Worum geht es in diesem Spiel?“
- [ ] „Wofür stehen die Punkte am Hafen und die Pille ‚Brennpunkte‘?“ Kriterium: mindestens 4 von 5 Personen ohne Hilfe nach Teil 1 (`einstieg.md`, AC-24).
- [ ] Nur im Tab: „Was passiert mit deinem Stand, wenn du im Browser bleibst?“ (`einstieg.md`, OQ-3)

**Orientierung (Tag 0 bis erster Brennpunkt)**
- [ ] „Was hat dein Netz getan, während du weg warst? Woran hast du das gesehen?“
- [ ] „Gab es einen Besuch, bei dem du nicht wusstest, was du tun sollst?“ (OQ-PJ-1)
- [ ] „Was hat sich geändert, seit du den Takt umgestellt hast?“ (`einstieg.md`, Regel 15, Z1)

**Erste Meisterschaft (erster Brennpunkt bis erster Nachweis)**
- [ ] „Was zeigt die Zeile unter der Maßnahme, bevor du bestätigst?“ Kriterium: mindestens 4 von 5 nach Teil 2 (`einstieg.md`, AC-24).
- [ ] „Warum hast du diese Maßnahme gewählt und nicht die andere?“ Prüft, ob die Wahl über das Abwägen läuft und nicht über „höchste Zahl“ (`REPORT.md`, Result).
- [ ] „Was hat deine Maßnahme gebracht, und woher weißt du das?“ Prüft die Nachweis-Zuordnung (`game-concept.md`, Design Risks).

**Tiefenentdeckung (etwa Tag 3 bis 14)**
- [ ] „Wie würdest du dein Netz beschreiben? Wie sieht das Netz des Nachbarn aus?“ (Säule 5)
- [ ] „Hat dich etwas überrascht? Was ist neu passiert seit gestern?“ Prüft das Risiko „nicht mehr wirklich viel Neues“ (`REPORT.md`, Result).

**Gewohnheit (ab etwa Tag 14)**
- [ ] „Was ist gerade dein Ziel? Seit wann arbeitest du daran?“
- [ ] Rückkehr ohne Aufforderung: Kriterium mindestens 3 von 5 an mindestens 10 von 14 Tagen (`game-concept.md`, Abbruchkriterium 4); gemessen über das Protokoll der Rückkehr-Tage (`game-concept.md`, MVP-Punkt 13).

**Allgemein (jede Phase)**
- [ ] „Wenn du jetzt aufhören müsstest: Worauf wärst du beim nächsten Öffnen am meisten gespannt?“
- [ ] „Hattest du je das Gefühl, du müsstest das Spiel öffnen, um etwas nicht zu verlieren?“ Prüft Säule 4.

---

## Open Questions

| Nr | Question | Owner | Deadline | Resolution |
|----|----------|-------|----------|-----------|
| OQ-PJ-1 | Wie viele Besuche liegen zwischen Gründung und erstem echtem Brennpunkt? Die Startlinie steht bis Stunde 48 in „wird_gemessen“. Sind es mehr als ein bis zwei Besuche, erlebt der Spieler die Orientierung ohne Aufgabe. Hängt an `einstieg.md` OQ-4. *Empfehlung:* erst die Golden-Run-Messung abwarten; liegt der Wert über einem Tag, mit game-designer klären, ob ein früher Brennpunkt in der Startwelt gewollt ist. Keine neue Mechanik in dieser Map. Seit 2026-12-24 überbrückt das Ziel „Erster Brennpunkt“ die Zeit mit einem ehrlichen Wartetext. Gemessen am 2026-12-24: 7:00 bis 34:50 Stunden nach der Gründung, bei 2 bis 4 Besuchen täglich also etwa im zweiten bis vierten Besuch. | `systems-designer` (Messung), `game-designer` | vor Prüfpunkt A | Resolved (2026-12-24, Messung der Startwelt) |
| OQ-PJ-2 | Was trägt die Gewohnheit nach etwa Tag 14 im MVP? Nach der Sättigung fehlt eine Senke, Fortschritt und Chronik sind Alpha (`investitionen-und-netzstile.md`, Open Questions; `systems-index.md`). *Empfehlung:* Für das MVP genügt die Antwort „Der Echtzeit-Test endet nach 14 Tagen“; die Phase bleibt bewusst offen und wird mit dem Fortschritt-GDD gefüllt. | `game-designer`, `economy-designer` | Fortschritt-GDD (Alpha) | Unresolved |
| OQ-PJ-3 | Hat das Spiel ein Ende? Bestimmt, ob Phase 6 je zutrifft (`game-concept.md`, Open Questions). | `creative-director` | nach dem MVP | Unresolved |
| OQ-PJ-4 | Ohne Push ist der echte Besuchsrhythmus unbewiesen, und Säule 5 ist kein Gegenstand des MVP-Tests (`game-concept.md`, Design Risks). Gelten die Tagesangaben dieser Map überhaupt für Testende mit eigener Erinnerung? *Empfehlung:* Die Tagesangaben nach dem Echtzeit-Test mit dem Protokoll der Rückkehr-Tage nachziehen. | `ux-designer`, `qa-lead` | nach Prüfpunkt C | Unresolved |
| OQ-PJ-5 | Wann und wie entdeckt der Spieler Reederei-Grundsätze als eigene Ebene? Einstieg führt nur zu einer Maßnahme; das Grundsätze-Blatt erreicht man frei über Kontor oder Hafen-Panel (`einstieg.md`, Regel 10; `design/ux/kontor.md`, Player Context). Die Dokumente sagen nicht, ob Grundsätze im Brennpunkt-Sheet früh genug angeboten werden. | `game-designer`, `ux-designer` | vor `/create-epics` | Unresolved |
| OQ-PJ-6 | Die UX-Spec `design/ux/einstieg.md` ist im Einstieg-GDD als Ort der Texte und Bildschirme genannt (`einstieg.md`, UI Requirements), liegt aber nicht in `design/ux/`. Sie trägt Phase 1 und den Beginn von Phase 3. *Empfehlung:* vor `/gate-check` Pre-Production mit `/ux-design` anlegen. | `ux-designer` | vor `/gate-check` Pre-Production | Resolved (2026-12-10: `design/ux/einstieg.md` angelegt und vom Nutzer freigegeben) |
| OQ-PJ-7 | Nach Freigabe dieser Map: HB-OQ-1 in `design/ux/hauptbildschirm.md` schließen und die Annahme „keine Journey-Map“ in allen sechs UX-Specs durch einen Verweis auf die Phase ersetzen. | `ux-designer`, Freigabe Nutzer | nach Freigabe | Resolved (2026-12-10: HB-OQ-1 und PB-OQ-5 geschlossen; die sechs UX-Specs verweisen in Journey Phase(s) und Player Context auf die Phasen; neue Fragen aus dem Abgleich: HB-OQ-12, BP-OQ-12) |
| OQ-PJ-8 | Wie viele Tab-Spieler installieren nach der Anleitung? Nicht automatisch messbar (`einstieg.md`, OQ-3). | `qa-lead` (Playtest-Frage) | Prüfpunkt C | Unresolved |
| OQ-PJ-9 | Bringt das erste Ziel dem Spieler spürbar etwas? Das zweite Schiff tat es mit dem Starttakt nicht (Kasse nach vier Tagen −5 180 bis 7 644). *Entscheidung:* zuerst „Dichterer Takt“ (ein Schiff, Kasse nach vier Tagen 137 408 bis 159 558), das zweite Schiff erst mit der Fernlinie (Messung 2026-12-24; `einstieg.md`, OQ-10). | Nutzer | – | Resolved (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) |
