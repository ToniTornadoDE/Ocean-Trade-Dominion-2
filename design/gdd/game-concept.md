# Game Concept: Linienwerk mit Hausflagge (Arbeitstitel)

*Created: 2026-11-08*
*Status: Draft (nach drei Konzept-Prototypen, Urteil PROCEED; siehe `prototypes/index.md`)*

**Stand der Prüfungen:** CD-PILLARS: CONCERNS, durch vier Entscheidungen des Nutzers geschärft, danach nicht erneut geprüft. AD-CONCEPT-VISUAL: CONCEPTS. TD-FEASIBILITY: CONCERNS (Web-App, MVP-Ziel). PR-SCOPE: REALISTIC, nur mit dem MVP-Deckel unten (geprüft vor der Änderung des Deckels).

---

## Elevator Pitch

> Ein Reederei-Aufbauspiel fürs Smartphone, in dem du unter deiner eigenen Flagge ein selbstlaufendes Liniennetz über die Ozeane spannst und es an seinen Brennpunkten verbesserst, in kurzen Besuchen, während deine Schiffe reale Stunden unterwegs sind.

---

## Core Identity

| Aspect | Detail |
| ---- | ---- |
| **Genre** | Wirtschafts- und Aufbausimulation, Logistik/Netzbau, asynchron |
| **Platform** | Mobile: Web-App im Handy-Browser und als Home-Screen-App, iOS und Android, nur Hochformat; im MVP wird nur das iPhone getestet, Android bleibt ungeprüft (Entscheidung des Nutzers 2026-11-21), einhändig. Keine Store-Builds |
| **Target Audience** | Planer und Optimierer, siehe Target Player Profile |
| **Player Count** | MVP: Einzelspieler gegen KI-Reederei. Vision: gemeinsame Welt mit Menschen und KI, nur indirekt über den Markt |
| **Session Length** | 2 bis 4 Besuche täglich, je 3 bis 10 Minuten |
| **Monetization** | Free-to-play ohne Druck (Kosmetik oder Unterstützer-Abo), erst nach dem MVP. Details offen |
| **Estimated Scope** | Large (2,5–4,5 Jahre für die Vollvision, solo, höchstens 10 Stunden pro Woche). Erstes Ziel ist nur das MVP: erwartet etwa 7,5 Monate Bau, Deckel 300 Stunden Bau, höchstens 90 Stunden Design, Stopp am 31. Oktober 2027 |
| **Comparable Titles** | Mini Metro, Factorio, Shipping Manager |

---

## Core Fantasy

Du bist der Reeder, dessen Netz läuft. Aus einem einzelnen Frachter wird eine Weltreederei, die Linien greifen ineinander, und wenn du morgens hineinschaust, siehst du deine eigene Arbeit im Takt laufen. Du greifst nicht in jede Fahrt ein, du stellst das System so ein, dass es ohne dich funktioniert, und die Chronik hält fest, wie es dazu kam.

Der Nutzer hat ein solches Spiel mit wirklicher Tiefe auf dem Smartphone bisher nicht gefunden.

---

## Unique Hook

Wie ein Fabrikbauspiel, und zugleich ist die Förderanlage eine Containerlinie zwischen Kontinenten, die reale Stunden fährt, während sich die Firmengeschichte aus deinen eigenen Netzdaten selbst schreibt.

Bewusst verworfene Alternativen aus dem Konzeptvergleich: *Frachtkontor* (Aufträge einzeln abwägen; näher an bestehenden mobilen Reedereispielen) und *Hausflagge* als eigenständiges Konzept (Kapitäne und erzählte Chronik; zu text- und grafikintensiv).

---

## Player Experience Analysis (MDA Framework)

### Target Aesthetics (What the player FEELS)

| Aesthetic | Priority | How We Deliver It |
| ---- | ---- | ---- |
| **Sensation** (sensory pleasure) | 7 | Ruhiges, klar lesbares Netzbild |
| **Fantasy** (make-believe, role-playing) | 4 | Reeder mit eigener Flagge und Heimathafen |
| **Narrative** (drama, story arc) | 6 | Automatische Chronik aus Spieldaten, keine geschriebene Handlung |
| **Challenge** (obstacle course, mastery) | 2 | Engpässe durch Wachstum und wandernde Nachfrage |
| **Fellowship** (social connection) | 8 | Vision: gemeinsame Welt, nur indirekt |
| **Discovery** (exploration, secrets) | 5 | Systeme durchschauen, neue Regionen erschließen |
| **Expression** (self-expression, creativity) | 3 | Gleichwertige Netzstile, Hausfarbe, Flagge |
| **Submission** (relaxation, comfort zone) | 1 | Selbstlaufendes Netz, kurze ruhige Besuche, nie Bestrafung |

### Key Dynamics (Emergent player behaviors)

- Spieler vergleichen an Brennpunkten die Maßnahmen und ihre Prognosen, bevor sie bestätigen.
- Spieler bilden erkennbare Netzstile aus, zum Beispiel wenige dichte Hauptlinien gegen viele verzweigte Nebenlinien.
- Spieler wählen vor der Nacht Reederei-Grundsätze, statt auf Anwesenheit zu setzen.
- Spieler schauen morgens zuerst, ob ihre Prognose vom Vorabend eingetroffen ist.

### Core Mechanics (Systems we build)

1. Lebendiges Liniennetz mit sichtbar fahrenden Schiffen, wartender Fracht und Stau; bleibende Brennpunkte bieten konkrete Maßnahmen (ersetzt die im Prototyp gescheiterten Regler). Reisen dauern reale Stunden; beim Öffnen spielt das Netz die Zeit seit dem letzten Besuch im Zeitraffer ab. An festen Abrechnungszeitpunkten, etwa zweimal täglich, kommt das verdiente Geld in die Kasse; investiert wird jederzeit aus der Kasse, darunter in neue Regionen, Linien und Kais, aus denen der Netzstil entsteht.
2. Deterministische Simulation über reale Stunden, die beim Öffnen nachholt.
3. Sofortprognose je Maßnahme, die Richtung und längerfristigen Nutzen zeigt, und späterer Nachweis je Maßnahme als Satz.
4. Engpässe mit Rückfallregeln, die auf ein stabiles Niveau bremsen. Der Spieler legt sie als zwei bis drei Reederei-Grundsätze fest, etwa „wertvolle Fracht zuerst“.
5. Identität: Hausfarbe, Flagge, Heimathafen, automatische Chronik.

---

## Player Motivation Profile

### Primary Psychological Needs Served

| Need | How This Game Satisfies It | Strength |
| ---- | ---- | ---- |
| **Autonomy** (freedom, meaningful choice) | Netzaufbau per Investition in neue Häfen und Linien, gleichwertige Netzstile | Core |
| **Competence** (mastery, skill growth) | Sichtbar steigende Auslastung, Prognose und Nachweis | Core |
| **Relatedness** (connection, belonging) | Benannte KI-Rivalen (im MVP zuerst Kartenbelebung und benannter Nachbar, Maßstab erst ab ihrer zweiten Linie; KI-Reederei, Cross-Review D6), eigene Chronik; später geteilte Häfen | Supporting |

### Player Type Appeal (Bartle Taxonomy)

- [x] **Achievers** (goal completion, collection, progression) — How: Netz vervollständigen, Regionen erschließen, Auslastung steigern. Primär; Quantic Foundry: Strategy (Planen, Vervollständigen).
- [x] **Explorers** (discovery, understanding systems, finding secrets) — How: Systeme durchschauen, Netzstile erkunden. Sekundär.
- [ ] **Socializers** (relationships, cooperation, community) — How: nicht bedient.
- [x] **Killers/Competitors** (domination, PvP, leaderboards) — How: nur indirekt, über Marktvergleich in der Vision. Sekundär.

Sekundär spricht das Spiel außerdem Creators an (Netzstile, Flagge, Chronik). Nicht gedacht ist es für Spieler, die Action, sofortige Ergebnisse oder eine erzählte Geschichte suchen.

### Flow State Design

- **Onboarding curve**: Ein kurzer Einstieg zeigt Schiffe, wartende Fracht und Brennpunkte. Ein Frachter, eine Linie, ein erster Brennpunkt mit Prognose. Weitere Maßnahmen erscheinen erst, wenn das Netz sie braucht. Auf dem iPhone führt das Onboarding zur Home-Screen-Installation.
- **Difficulty scaling**: Wachstum und wandernde Nachfrage erzeugen neue Engpässe; der Takt wird mit jeder Linie schwerer zu halten.
- **Feedback clarity**: Prognose vor dem Bestätigen, Nachweis je Maßnahme danach, Zeitraffer und Rückkehr-Ansicht beim Besuch.
- **Recovery from failure**: Ein Engpass kostet Wachstum, nie Substanz. Planen ist nie gesperrt, Fehler lassen sich beim nächsten Besuch korrigieren.

Zielkonflikt: Reale Stunden machen Besuche kurz, der Nutzer sucht aber Flow. Der Flow entsteht im unbegrenzten Planen mit Sofortprognose; nur Reisen brauchen Zeit.

---

## Core Loop

### Moment-to-Moment (30 seconds)

Der Spieler sieht das Netz laufen, tippt einen Brennpunkt an (Stau, Frachtberg, leere Linie) und wählt eine konkrete Maßnahme. Weil das echte Ergebnis erst später kommt, zeigt die Vorschau sofort Richtung und längerfristigen Nutzen. Laut Prototyp tragen das lebendige Netz und diese Maßnahmen das Spielgefühl.

### Short-Term (5-15 minutes)

Ein Besuch beginnt mit dem Zeitraffer der Zeit seit dem letzten Besuch. Rückkehr-Ansicht und Logbuch zeigen, was geschah. Höchstens drei Engpässe sind markiert. Der Spieler wählt an den Brennpunkten Maßnahmen, investiert den Gewinn und schickt alles los. Der Sog „noch ein Takt“ entsteht, weil Planen nie gesperrt ist.

### Session-Level (30-120 minutes)

Abweichend von dieser Vorlage gibt es keine langen Sitzungen: 2 bis 4 Besuche täglich, je 3 bis 10 Minuten. Der natürliche Stopp kommt, wenn alle Brennpunkte bearbeitet sind. Der Grund zurückzukommen: Schiffe sind über Nacht angekommen, die Prognose vom Abend wird zum Nachweis am Morgen.

### Long-Term Progression

Ein Frachter, eine Linie, eine Region, ein Weltnetz. Größere Schiffsklassen, Hafenausbau, neue Regionen. Langfristiges Ziel sind das runde Weltnetz und die eigene Chronik. Ob es ein Ende gibt, ist offen.

### Retention Hooks

- **Curiosity**: Ist die Prognose eingetroffen? Was wächst als Nächstes?
- **Investment**: Das eigene Netz, die eigene Chronik.
- **Social**: KI-Rivalen im MVP, in den ersten Tagen eher belebte Karte als Konkurrenz (Prüfung bei Prüfpunkt A, KI-Reederei Open Question 8); geteilte Häfen in der Vision.
- **Mastery**: Auslastung steigern, einen zweiten Netzstil beherrschen.

---

## Game Pillars

### Pillar 1: Läuft von selbst

Das Netz arbeitet ohne dich; du gibst die Regeln über Maßnahmen, Grundsätze und Investitionen vor. Wachstum und wandernde Nachfrage erzeugen laufend neue Engpässe, daraus kommt die Herausforderung.

*Design test*: Ein Engpass wird nur durch eine Regeländerung gelöst, nie an einem einzelnen Schiff oder einer einzelnen Ladung.

### Pillar 2: Tiefe in einfacher Hand

Komplexe Systeme, alles mit einem Daumen im Hochformat.

*Design test*: Pro Screen höchstens N Maßnahmen, alle einhändig erreichbar (N legt UX fest). Eine neue ersetzt oder bündelt eine alte, oder sie wird Teil einer Regel.

### Pillar 3: Jeder Eingriff zeigt sich

Vor dem Bestätigen die Prognose, danach der Nachweis.

*Design test*: Die Prognose zeigt Richtung und Zeitraum (Stufen wie klein, mittel, groß und ab wann es sich lohnt); sie nennt keine exakte Summe, die „höchste Zahl wählen“ zur besten Strategie macht. Der Nachweis ordnet das Ergebnis der einzelnen Maßnahme zu. (Geändert nach Prototyp `linienwerk-tiefe-concept`: Exakte Prognosen ersetzten die Abwägung.)

### Pillar 4: Kurzer Besuch, volle Wirkung

Abwesenheit kostet nie Substanz; entgangenes Wachstum ist erlaubt.

*Design test*: Kein Verfall, kein ablaufendes Zeitfenster, kein Verlust, den nur Anwesenheit verhindert. Ein Engpass bremst auf ein stabiles Niveau, gesteuert von Rückfallregeln des Spielers. Wettbewerb belohnt nie die Besuchshäufigkeit.

### Pillar 5: Meine Reederei

Netz und Geschichte sind unverkennbar deine; die Chronik entsteht aus deinen eigenen Netzdaten.

*Design test*: Mindestens zwei Netzstile sind wirtschaftlich gleichwertig. Zwei Spieler mit gleichem Start haben nach einigen Wochen auf einen Blick verschiedene Netze. Flagge und Anstrich allein erfüllen die Säule nicht.

### Anti-Pillars (What This Game Is NOT)

- **NOT Steuerung einzelner Schiffe**: Sie zerstört „Läuft von selbst“.
- **NOT Energie-Timer, bezahlte oder Werbe-Beschleunigung, Login-Serien, tägliche Pflichtbelohnungen**: Sie zerstören „Kurzer Besuch, volle Wirkung“.
- **NOT Kapitäne mit eigener Geschichte und frei geschriebene Chronikprosa**: Die Chronik entsteht aus Meilensteinen, Kartenständen, Kennzahlen und wenigen Textvorlagen, weil Textaufwand die Arbeit am Netz verdrängt.
- **NOT Kämpfe und Sabotage**: Mitspieler und KI wirken nur indirekt über den Markt. Preisunterbietung ist erlaubt, dauerhaftes Aussperren von Liegeplätzen nicht.

---

## Visual Identity Anchor

**Name:** Hausfarbe im Takt (Kombination aus den Richtungen Taktwerk und Hausplakat, vom Nutzer gewählt)

**Visuelle Regel:** Im Alltag steht der Takt als Abstand im Netz, und im stolzen Moment wird dieselbe Form in deiner Farbe zum Plakat.

**Aufteilung:** Karte und Arbeit am Netz sind Taktwerk. Meilenstein, Chronikblatt, Flagge und Startbild sind Plakate. Plakate kommen erst nach dem MVP.

**Prinzipien**

1. **Eine Form, zwei Maßstäbe.** Plakate bestehen nur aus Schiffssilhouette (Draufsicht oder Profil), Netzbogen, Flagge, Farbmaske und der Schrift der Karte. *Test: neue Zeichnung oder vorhandene Form? Vorhandene Form gewinnt.*
2. **Die Karte zeigt Lage, das Plakat zeigt Erreichtes.** Zustand, Prognose und Engpass erscheinen nie auf einem Plakat. *Test: Muss der Spieler aus diesem Bild etwas ablesen, um zu entscheiden? Dann gehört es auf die Karte.*
3. **Stolz wartet auf die Arbeit.** Ein Plakat steht nie vor einem Engpass oder einer offenen Entscheidung und lässt sich sofort wegtippen. *Test: Kostet dieses Bild Zeit im Kurzbesuch? Dann weicht es.*

**Farbphilosophie**

- Drei Druckfarben, überall dieselben: Petrol, Knochenweiß, Hausfarbe.
- Hausfarbe: genau eine je Spieler, einzige satte Fläche der Karte, auf Routen. Schiffsrümpfe sind Knochenweiß, damit Abstand und Stau lesbar bleiben (geändert nach Mockup zu `/art-bible`). Unverwechselbarkeit kommt zusätzlich aus Flaggenmuster und Emblem.
- Nur auf der Karte: Messing gestrichelt für Prognose, Knochenweiß durchgezogen für Nachweis.
- Zinnober: nur als kleine Marke mit Kerbe am Engpass, nie als Fläche, nie auf Plakaten.
- Hausfarben-Palette: kuratiert, ohne Zinnober-Band, auf Petrol und neben Knochenweiß geprüft.

**Bedingungen und Regeln**

- Bewegung darf den Zustand zeigen und trägt laut Prototyp das Spielgefühl. Das Standbild muss denselben Zustand lesbar halten, als gleichmäßiger Schiffsabstand mit Stundenmarken. (Geändert nach Prototyp: Die frühere Regel „Animation ist nur Atmosphäre“ entfällt; Abstimmung in `/art-bible`.)
- Zustand nie nur über Farbe, nie nur über Bewegung.
- Schiffe: Draufsicht und Profil je Schiffsklasse als Vektorvorlage (Nutzerentscheidung; das Profil wird erst für Plakate gebraucht).
- Die schematische Karte wird für das Hochformat gebaut. Abgrenzung zum Netzplan-Look: dunkler Grund, weiche Bögen, kein 45-Grad-Raster, erkennbar vereinfachte Küsten. *Test: Erkennt man ohne Beschriftung die Weltkarte?*
- Das MVP legt Vektorvorlagen mit Farbmaske, die Hausfarbe als einen zentralen Wert und die geprüfte Palette bereits richtig an.

**Größtes Risiko:** Das MVP enthält keine Plakate, also fallen Formentscheidungen ohne sie. Braucht ein Plakat später eine neue Zeichnung, fallen die Bildwelten auseinander. Taktwerk wirkt zudem kühl; die Wärme muss aus Hausfarbe und Chronik kommen.

**Abweichung von der Startnotiz:** „Illustration und Cartoon“ gilt nicht für den Hauptbildschirm; „ruhig“ und „nicht fotorealistisch“ gelten weiter.

---

## Inspiration and References

| Reference | What We Take From It | What We Do Differently | Why It Matters |
| ---- | ---- | ---- | ---- |
| Satisfactory, Factorio | Stetiges Verbessern eines laufenden Systems | Reale Stunden, kurze Besuche, Sofortprognose | Bestätigt die Lust am Optimieren |
| Anno 1800 | Schrittweiser Aufbau, Kontrolle behalten | Nur Logistiknetz, einhändig | Geschmack des Nutzers |
| Age of Empires | Sog des Aufbaus über lange Zeit | Keine Kämpfe | Geschmack des Nutzers |
| Mini Metro | Netz als klares, ruhiges Bild | Reederei-Identität, asynchrone Besuche | Beleg für lesbare Netze auf kleinen Screens |
| Shipping Manager, Airline Manager 4 | Nächste mobile Vergleichstitel | Regeln statt Einzeldisposition, Prognose, Chronik | Hier muss sich das Spiel abgrenzen; Echtzeit und Monetarisierung dieser Titel sind nicht belastbar geprüft |

**Non-game inspirations**: Seekarten mit Tiefenlinien, grafische Bildfahrpläne, Uhrmacher-Skalen, Reederei-Werbeplakate aus der Blütezeit der Linienschifffahrt.

---

## Target Player Profile

| Attribute | Detail |
| ---- | ---- |
| **Age range** | Annahme: 25 bis 55, nicht geprüft |
| **Gaming experience** | Mid-core bis Hardcore in Strategie, spielt mobil nur mangels passender Spiele |
| **Time availability** | Mehrere kurze Pausen täglich |
| **Platform preference** | Smartphone, einhändig unterwegs |
| **Current games they play** | Anno 1800, Satisfactory, Mini Metro |
| **What they're looking for** | Echte Systemtiefe auf dem Smartphone, ohne Druck |
| **What would turn them away** | Energie-Timer, Pay-to-win, Action, Einzelschiff-Klickerei |

---

## Technical Considerations

| Consideration | Assessment |
| ---- | ---- |
| **Recommended Engine** | Godot 4.7.2 mit GDScript, Web-Export (vom Nutzer gewählt). Kurztest am 2026-11-08 auf einem iPhone im Safari-Tab bestanden (die Angabe iOS 18.7 stammt aus dem eingefrorenen User-Agent und ist nicht verlässlich), siehe `prototypes/netz-web-spike-2026-11-08/SPIKE-NOTE.md`. Die Home-Screen-App lief am 2026-11-09 auf dem iPhone 18 Pro; Android und Spielstand über 8 Tage sind ungeprüft. Der Web-Build braucht HTTPS. TypeScript bleibt Rückweg, hätte in der Vorlage aber keine Specialist-Agents und keine Engine-Referenz |
| **Key Technical Challenges** | Deterministische Simulation über reale Stunden, Zuordnung des Nachweises, Web-Speicher, einhändige Netzbedienung |
| **Art Style** | 2D-Vektor, Taktwerk mit Plakatmomenten |
| **Art Pipeline Complexity** | Low: Karte prozedural, Vektorvorlagen mit Farbmasken |
| **Audio Needs** | Minimal, Details offen |
| **Networking** | MVP: keins, statisches Hosting. Öffentliche Monetarisierung braucht einen dünnen, nicht-autoritativen Dienst (Webhook, Berechtigung, eventuell Push und Cloud-Save). Vision: autoritativer Simulationsserver |
| **Content Volume** | MVP: 1 Weltkarte, 12 Häfen in 6 Regionen, 2 Schiffsklassen. Stufe 1: dieselbe Weltkarte, 25 Häfen, 4 Schiffsklassen, 3 KI-Reedereien |
| **Procedural Systems** | Kartendarstellung, Routen, Taktringe, Chronik aus Vorlagen |

**Welt:** reale Hafennamen auf schematischer Karte, Distanzen frei gesetzt, fiktive Firmen. Kein Seewege-Graph. Marken und Hafenbehörden-Logos meiden. Abweichende Namen (Genua/Genoa) brauchen beide Sprachfassungen.

**Kriterien für die Technik-Wahl (TD, keine Empfehlung):** Stabilität auf iPhone Safari und als Home-Screen-App; Kaltstart-Download gemessen, Vorschlag unter 10 MB Brotli; Render-on-Demand im Leerlauf; Linienqualität und Slot-Umfärbung; Hochformat-UI mit viel Text in DE/EN; Zugriff auf Service Worker, Push, Storage und Web Share; Ganzzahl-Determinismus über Browser und headless lauffähiger Simulationskern; Anzahl zu lernender Sprachen und Schichten; Studio-Unterstützung.

**Bedingungen ab dem ersten MVP-Commit (TD), damit ein späterer Server kein Neubau wird:**

1. Simulationskern getrennt von Engine, Rendering und UI, headless lauffähig.
2. Zeit nur über eine injizierte Uhr, ganzzahlige Spielzeit ab UTC-Epoche; Zeitraffer nutzt denselben Codepfad. Versteckte Tabs pausieren, Catch-up läuft bei jeder Rückkehr.
3. Ereignisgetriebene Simulation mit fester Marktabrechnung und stabiler Reihenfolge; Catch-up nicht blockierend, Budget auf iPhone Safari messen.
4. Jede Änderung ist ein Kommando in einem zeitgestempelten Log; KI-Reedereien nutzen dieselbe Kommando-API.
5. Determinismus: Seed-PRNG im Zustand, Geld und Wirtschaftswerte als Ganzzahl oder Festkomma, keine transzendenten Funktionen im Kern, keine Iteration über ungeordnete Container; Golden-Run über Safari und Chrome.
6. Zustand trennen in geteilte Welt und Spielerbesitz, nur als billige Naht.
7. UI liest nur Snapshot plus Prognose, nur als billige Naht.
8. Zuordnung über Eingriffs-ID im Kommando-Log und Kontrollverlauf.
9. Rückfallregeln und Stabilisierung sind Teil der Simulation, nicht der UI.
10. Save- und Zustandsschema ab Tag 1 versioniert, Migration beim Laden Pflicht, portabler Speicherblock für Export und Import.
11. Der Kernzustand ist vollständig und billig kopierbar, ohne Engine-Objekte; Kopie und Original rechnen bitgleich weiter.

Budget-Vorschläge auf dem Referenzgerät iPhone 18 Pro: Prognose unter 100 ms bis zur ersten Anzeige, Catch-up für 48 Stunden unter 2 Sekunden reine Rechenzeit. Risiko: Die Leistung auf schwächeren Geräten ist nicht gemessen.

---

## Risks and Open Questions

### Design Risks

- Die Nachweis-Zuordnung bleibt für Testspieler unverständlich; das trifft die Kernschleife.
- Exakte Prognose plus unbegrenztes Planen nimmt die Herausforderung; deshalb zeigt die Prognose nur Richtung und Zeitraum.
- Der Zeitraffer beim Besuch ist ungetestet: Die Prototypen liefen ohne reale Pausen.
- Optimieren läuft auf eine beste Lösung zu, alle Netze sehen gleich aus (Säule 5). Der zweite Netzstil im MVP belegt nur Spielbarkeit, nicht Gleichwertigkeit. Säule 5 ist nicht Gegenstand des MVP-Tests; die Gleichwertigkeit misst der Zeitraffer-Spike (Wirtschaft und Abrechnung, Open Questions) (Entscheidung des Nutzers, 2026-11-22, Cross-Review D3).
- Ohne Push im MVP bleibt der echte Besuchsrhythmus unbewiesen; Testende nutzen eine eigene Erinnerung.
- Nach einigen Runden passiert laut Prototyp „nicht mehr wirklich viel Neues“; ohne Ereignisse und Fortschritt lässt der Reiz nach.
- Maßnahmen, die sich erst später lohnen, werden abgelehnt, wenn die Prognose kurzfristig ein Minus zeigt.

### Technical Risks

- **HIGH — Zuordnung (R4):** „Ergebnis je Eingriff“ ist vor dem Code zu definieren, zum Beispiel als Differenz zum Kontrollverlauf ohne den Eingriff bei gleichem Seed; der Rest wird offen als „Zusammenspiel/Markt“ ausgewiesen. Prognose-Kalibrierung messen.
- **HIGH — Kapazität:** 10 Stunden pro Woche. TD-Schätzung, nicht belegt: Die Spikes für Bedienung, Simulation und Zuordnung allein brauchen 5 bis 7 Wochen.
- **MITTEL — Bedienung (R1):** Netz in Stufe-1-Dichte einhändig, ohne Pinch, im Browser. Wird im Geräte-Prototyp geprüft.
- **Web-Speicher:** Im Safari-Tab kann WebKit Daten nach 7 Tagen Safari-Nutzung ohne Interaktion mit der Seite löschen. Die Home-Screen-App ist ausgenommen. Deshalb: Dauerspiel nur nach Installation, Tab als Probe mit Warnung, Export und Import im MVP. Gemessen am 2026-11-09 (Spike 3): `persist()` ergibt im Tab false, in der App true.
- **Web-Laufzeit:** Godot-Web hat laut Doku WebGL-2-Probleme in Safari; Unity-Grenzen auf iPhones sind nur aus Foren belegt. Muss auf echten Geräten geprüft werden.
- **Web-Deploy** trifft alle Spieler sofort.
- **Chronik:** Deutsche Vorlagen brauchen Kasus, Genus und Plural; „wenige Vorlagen“ kann teurer werden als geplant.

### Market Risks

- Mobile Reederei-Spiele existieren bereits; die Abgrenzung liegt in Regeln statt Einzeldisposition, Prognose und Chronik.
- Web-App ohne Store: keine Store-Sichtbarkeit, Installation auf iOS ist eine Einstiegshürde.
- Einnahmen aus Kosmetik sind ungewiss; laufende Dienste kosten dauerhaft.

### Scope Risks

- Erstes Spiel, eine Person, höchstens 10 Stunden pro Woche; effektiv eher 8.
- Mehrspieler bleibt ein Mehrjahresziel mit dauerhaftem Betrieb.
- Echtzeit-Tests dauern ihre Kalenderzeit, unabhängig von Agenten.

### Open Questions

- Taugt Godot auch auf Android, als Home-Screen-App und über längere Laufzeit? Belegt sind Safari-Tab und Home-Screen-App auf dem iPhone 18 Pro (Spikes vom 2026-11-09); Die längere Laufzeit bleibt offen bis Prüfpunkt A. Android wird im MVP nicht getestet (Entscheidung des Nutzers 2026-11-21).
- Definition der Nachweis-Zuordnung: Headless-Spike vor dem MVP.
- Genaue Abrechnungszeitpunkte (festgelegt: etwa zweimal täglich, damit Wettbewerb Besuchshäufigkeit nicht belohnt): game-designer.
- Onboarding zur Home-Screen-Installation auf iOS: UX. Install-Aufforderung auf iOS: NOT SOURCEABLE.
- `persist()` und getrennter Speicher von Safari-Tab und Home-Screen-App: gemessen in Spike 3. `persist()` ergibt im Tab false und in der App true, die Speicher sind getrennt. Beim Installieren ist der Spielstand also nicht in der App, Export und Import sind Pflicht. Die 7-Tage-Regel wurde einmal geprüft: Nach 13 Tagen mit Safari-Nutzung an 7 oder mehr Tagen waren Tab und App noch vollständig, der Tab ohne `persist()` (Spike 3, Nachprüfung 2026-11-22). Eine Beobachtung auf einem Gerät; Band, Export und Import bleiben.
- Ladezeit, Akku und Touch-Konflikte (Pull-to-Refresh, Zurück-Wischen, Doppeltipp-Zoom) je Stack: NOT SOURCEABLE, auf Geräten messen.
- Impressum, Datenschutz, Kündigungspflichten und Zahlungsanbieter vor jeder Monetarisierung: NOT SOURCEABLE, prüfen.
- Kosmetik oder Unterstützer-Abo: nach dem MVP.
- Welche Ereignisse und welcher Fortschritt halten das Spiel über Tage frisch? In den GDDs zu klären.
- Hat das Spiel ein Ende? Nach dem MVP.

---

## MVP Definition

**Core hypothesis**: Spieler kommen ohne Aufforderung täglich zurück, um im Zeitraffer zu sehen, was ihr Netz getan hat, und an seinen Brennpunkten Maßnahmen zu wählen, weil das lebendige Netz, Prognose und Nachweis das befriedigend machen.

**Required for MVP**:

1. Schematische Karte im Hochformat: Weltkarte, 12 Häfen in 6 Regionen.
2. Lebendiges Netz mit bleibenden Brennpunkten und konkreten Maßnahmen; 1 Frachtart, 2 Schiffsklassen.
3. Deterministische Simulation mit Nachholen und Zeitraffer zum Testen.
4. Sofortprognose (Richtung und längerfristiger Nutzen) und Nachweis je Maßnahme.
5. Engpass mit Rückfallregel, gewählt als Reederei-Grundsatz.
6. Zeitraffer beim Besuch, Logbuch und Rückkehr-Ansicht.
7. 2 Netzstile spielbar über Investitionen in neue Linien (etwa Hub gegen Direkt), noch unbalanciert.
8. 1 KI-Reederei über dieselbe Kommando-API.
9. Spielstand: Installation als Home-Screen-App für Dauerspiel, Tab als Probe mit Warnung, Export und Import.
10. Kurzer Einstieg, der Schiffe, wartende Fracht und Brennpunkte zeigt.
11. Investitionen jederzeit aus der Kasse, zwischen denen abgewogen werden muss; der Stichtag zweimal täglich bringt das Geld (Nachzug 2026-11-14, Investitionen und Netzstile).
12. Kleine Ereignisse, etwa Nachfrage-Verschiebungen, damit die 14 Tage Echtzeit-Test nicht eintönig werden.
13. Test-Messung: Protokoll von Rückkehr-Tagen und Prognose-Trefferquote im Spielstand, von Testenden exportierbar, damit die Abbruchkriterien ohne Server messbar sind.

Die Punkte 12 und 13 kamen mit `/map-systems` dazu. Die Neuschätzung vom 2026-11-21 (`production/estimates/mvp-estimate-2026-11-21.md`) erwartet etwa 200 Bau-Stunden (Spanne 100 bis 385); der Deckel von 300 Bau-Stunden bleibt.

**Explicitly NOT in MVP** (defer to later):

- Server, Mehrspieler, Konten, Cloud-Save
- Push-Benachrichtigungen
- Zahlungen und Kosmetik
- Plakate, Chronik, Flaggen-Baukasten
- Englisch (Vorschlag: Texte von Anfang an extern, MVP nur auf Deutsch)
- Balancing der Netzstile

**Deckel:** 300 Stunden Bau, Spikes eingerechnet. Design zählt zusätzlich, grob 45 bis 90 Stunden, höchstens 90 Stunden; ist die Grenze erreicht, bekommen offene Systeme weniger Tiefe. Harter Stopp am 31. Oktober 2027, unabhängig vom Stundenstand. Erwartetes Ende etwa Mitte September bis Ende Oktober 2027 statt Anfang August. Design und Bau werden ab der ersten Stunde getrennt mitgeschrieben, in `production/hours.md`. Die Stunden der Prüfpunkte sind Bau-Stunden. Technical Setup zählt als Bau gegen die 300 Stunden; die 40 Stunden von Prüfpunkt A zählen erst ab dem Ende von Technical Setup. Design-Verbrauch bis 2026-11-21: etwa 15 von 90 Stunden, der Konzepttag vor dem Gate zählt nicht. (Entscheidungen des Nutzers beim Gate Systems Design und bei der Neuschätzung vom 2026-11-21.)

| Prüfpunkt | Stand | Muss erfüllt sein |
| ---- | ---- | ---- |
| A | 40 Stunden Bau nach Technical Setup | Simulation und Prognose laufen im Handybrowser auf dem iPhone; Spielstand übersteht eine Pause; belegt mit 13 Tagen in Spike 3, eine eigene 8-Tage-Pause mit dem echten Build entfällt (Entscheidung des Nutzers, 2026-11-23) |
| B | 150 Stunden Bau | Kernschleife mit beiden Netzstilen im Zeitraffer spielbar |
| C | 230 Stunden Bau | Feature-Stopp, Echtzeit-Test startet |

**Überschreiten von Prüfpunkt A:** Sind 40 Bau-Stunden verbraucht und A ist nicht erfüllt, entscheidet der Nutzer anhand der Messwerte, ob es weitergeht. Das ist kein automatischer Abbruch.

**Kürzungsfolge vor einem Abbruch:** Logbuch in die Rückkehr-Ansicht ziehen, KI-Reederei vereinfachen. Nicht kürzen: Prognose, Nachweis, Engpass mit Rückfallregel, zweiter Netzstil.

**Abbruchkriterien (Vorschläge, vor dem Test festlegen):**

1. Prüfpunkt A scheitert auch mit einem zweiten Technikansatz: Stopp.
2. Der Anteil der Prognosen mit richtiger Richtung bleibt nach 2 Korrekturrunden unter der Schwelle (legt technical-director fest): Stopp oder Kernumbau.
3. Deckel oder Stopp-Datum erreicht ohne laufenden Echtzeit-Test: hart kürzen und testen oder Stopp, keine stille Verlängerung.
4. 5 externe Testende, 14 Tage Echtzeit: Kommen in zwei Runden weniger als 3 von 5 an mindestens 10 Tagen unaufgefordert zurück, dann Stopp oder Neuentwurf der Kernschleife. Da das MVP keinen Push hat, kann game-designer den Wert vorab senken.
5. 6 Wochen in Folge unter 5 Stunden: neu planen, kein Abbruch.

### Scope Tiers (if budget/time shrinks)

Zeiten gesamt ab Start, Solo, höchstens 10 Stunden pro Woche; die MVP-Zeile ist nur Bau, Design kommt hinzu. Konfidenz niedrig, bei Stufe 1 und 2 sehr niedrig. Stufe 1 und 2 werden erst nach dem MVP entschieden.

| Tier | Content | Features | Timeline |
| ---- | ---- | ---- | ---- |
| **MVP** | 1 Weltkarte, 12 Häfen in 6 Regionen, 2 Schiffsklassen, 1 KI | Kernschleife, solo, serverfrei | erwartet etwa 7,5 Monate Bau (4 bis 13), plus Design |
| **Vertical Slice** | Wird mit dem MVP zu einem Build zusammengelegt | wie MVP | wie MVP |
| **Stufe 1 (Web-Release)** | Dieselbe Weltkarte, 25 Häfen, 4 Schiffsklassen, 3 KI | Chronik, Flagge, Plakate, DE/EN | etwa 15 bis 20 Monate |
| **Full Vision (Stufe 2)** | Ganze Welt | Gemeinsame Welten mit Menschen und KI über Server, Netzstile voll ausbalanciert | etwa 2,5 bis 4,5 Jahre |

Mögliche Kürzungsfolge für Stufe 1: Plakatblätter reduzieren, dann etwa 15 Häfen, 2 KI-Reedereien, 3 Schiffsklassen. Nie kürzen: Prognose, Nachweis, Engpass, Rückkehr-Ansicht.

Solo-Spielstände wandern nicht in gemeinsame Welten; Stufe 2 bedeutet dort Neustart und darf in Stufe 1 nicht öffentlich zugesagt werden.

---

## Next Steps

- [x] Prozesstiefe umstellen: `modes.rigor: standard`
- [x] Technik wählen (`/setup-engine`): Godot 4.7.2 mit GDScript
- [x] Kurztest: Godot-Web-Build mit Dummy-Netz auf echtem iPhone (bestanden; Android ungeprüft)
- [x] **Prototype core idea** (`/prototype`, drei Durchgänge, siehe `prototypes/index.md`); Netzbedienung einhändig auf echtem iPhone in Stufe-1-Dichte
- [x] Headless-Spike für Determinismus, Nachholen und Zuordnung (drei Spikes vom 2026-11-09, jeweils PARTIAL; geprüft mit künstlichen Ereignissen, die Zuordnung am echten Kern steht noch aus; die 8-Tage-Pause ist am 2026-11-22 nachgeprüft)
- [x] If prototype PROCEEDS: Art Bible (`/art-bible`, Abschnitte 1 bis 4), dann Systeme zerlegen (`/map-systems`)
- [x] Nach `/map-systems`: Simulationskern, Prognose und Nachweis unter `workflow_overrides.system_overrides` auf `full` gesetzt, mit den echten GDD-Namen
- [ ] Design each system (`/design-system [system-name]`)
- [ ] Architektur (`/create-architecture`, `/architecture-decision`, `/architecture-review`)
- [ ] Vertical Slice und MVP als einen Build bauen
- [ ] Validate core loop with playtest (`/playtest-report`)

---

## Belege der Machbarkeitsprüfung

- Chrome, Notification Triggers: https://developer.chrome.com/docs/web-platform/notification-triggers
- WebKit, Web Push für Home-Screen-Apps: https://webkit.org/blog/13878/web-push-for-web-apps-on-ios-and-ipados/
- WebKit, Tracking Prevention (7-Tage-Regel): https://webkit.org/tracking-prevention/
- MDN, Storage-Quoten und Löschung: https://developer.mozilla.org/en-US/docs/Web/API/Storage_API/Storage_quotas_and_eviction_criteria
- Godot 4.7, Web-Export: https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_web.html
- Unity, Browser-Kompatibilität: https://docs.unity3d.com/Manual/webgl-browsercompatibility.html
- ECMAScript, Number- und Math-Spezifikation: https://tc39.es/ecma262/multipage/numbers-and-dates.html
- Stripe, Auslieferung nach Zahlung: https://docs.stripe.com/payment-links/post-payment
