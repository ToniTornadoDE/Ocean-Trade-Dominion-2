## UX-Review — 2026-12-10 — Lauf 1 — Verdict: NEEDS REVISION
Skill: `/ux-review` · Checkliste: 3A (Template UX Spec) · Workflow: standard · Review mode: lean
Dokument: `design/ux/einstieg.md`, Status In Design, Stand Commit 0317d7fd; Mockups `design/ux/mockups/einstieg-block1.png` bis `einstieg-block3.png`
Plattform: Web-Export iPhone Safari, Hochformat, nur Touch (Quelle: `.claude/docs/technical-preferences.md` § Input & Platform; `project.yaml` hat keinen `platform`-Block)
Accessibility-Tier: Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, BF1, committed)
Player Journey: `design/player-journey.md` geprüft (Phase 1, Phase 3, Critical Moments, OQ-PJ-1, OQ-PJ-6); Purpose und Kontext bei Ankunft stimmen mit ihr überein.
Reviewer: unabhängige Neben-Session, nur lesend, ohne Vorannahmen; jeder Blocker an der Quelle geprüft.
GDD-Abgleich: 19 (Einstieg) und 18 (Reederei-Identität) vollständig in den genannten Abschnitten; 17, S und 15 punktuell (Regel 21 und Zustand Einstieg in 17, Regel 18 und Meldungstabelle in S, Ebenen 13 und 14 und Zustand Einstieg in 15).
Dimensionen: Completeness 15/15 Abschnitte vorhanden (inhaltlich lückenhaft, siehe 1) · GDD Alignment GAPS · Accessibility COMPLIANT mit Hinweisen · Pattern Library INCONSISTENCIES (gering)
Blocking items: 3 | Advisory: 11

### Befunde

1. **[BLOCKING] Meldebildschirm und Uhr-Rückfrage fehlen.** Die Spec nennt beide als ihren Umfang (Einleitung: „Meldebildschirm und Uhr-Rückfrage in ihrer Form“; Navigation Position: L4 bis L9), legt aber weder Wireframe noch Component Inventory, Texte, Lage der Knöpfe, Interaktion noch Kriterien fest. 19 UI Requirements führt beide als Bildschirme von Einstieg (Titel, Grund aus Spielstand; Export oder Rohexport, „Neu laden“, „Neue Welt“ nur bei L4 bis L6; „Ja, stimmt“ und „Nein“, bei ungültiger Uhr keine) und nennt diese Spec als ihren Ort; S (UI Requirements, Meldungstabelle) zeigt die sechs Gründe „Ladebildschirm (Einstieg), mit dem Grund“. EI-UX-AC-21 nennt keine Belege für Meldung und Uhr-Rückfrage, die 19 AC-23 verlangt. Dazu ein Widerspruch der Quellen zur Form: 19 Visual/Audio nennt beide „Sheets von 17“, `interaction-patterns.md` (Gaps) führt die Uhr-Rückfrage als „Vollbild-Zustand ohne Sheet“. Quelle: Spec Z. 13 und 48; 19 Regel 2 (L4 bis L9), UI Requirements, Visual/Audio, AC-23; S UI Requirements; `interaction-patterns.md` Gaps. → Abschnitte für beide Bildschirme ergänzen (Wireframe REF und 320 × 568, Inventar, Zustände je L4 bis L9, Interaktion, ACs, Belege); die Form klären.

2. **[BLOCKING, Design-Frage] Band „Probe im Browser“ vor der Gründung.** S Regel 18 zeigt das Band im Safari-Tab „beim Start“ und „dauerhaft“, und 19 Regel 1 erlaubt Bänder über dem Ladebildschirm. Die Spec sagt dagegen in States & Variants (Zeile Tab), das Band stehe „ab der Gründung“, Wireframe 2 und Mockup Block 1, Bild 2 zeigen über der Anleitung kein Band, Wireframe 3 und Mockup Block 1, Bild 3 zeigen es aber schon über dem Gründungsblatt. Ungeregelt ist damit, ob das Band über Anleitung und Blatt steht und was ein Tipp darauf tut: Nach S und 17 Regel 21 öffnet er das Menü Spielstand, hier ohne Welt (Export ohne Platz, „Neue Welt“ über einem offenen Gründungsblatt, „In die App umziehen“ über der Anleitung). Quelle: Spec States & Variants (Tab), Wireframes 2 und 3, Interaction Map; S Regel 18 und Meldungstabelle; 17 Regel 21; 19 Regel 1. → Der Nutzer entscheidet, ob das Band vor der Gründung steht und, falls ja, ob ein Tipp darauf dort wirkt; danach Spec, Wireframes, Mockups und gegebenenfalls S nachziehen.

3. **[BLOCKING] Anleitung aus dem Menü ohne Speicher widerspricht UR15.** Im Tab ohne Speicher (L10) bleibt „In die App umziehen“ im Menü Spielstand frei; nur Export, Import und Neue Welt sind gesperrt (`spielstand.md`, Zustand Ohne Speicher, UR15). Die Variante Menü der Anleitung zeigt dann den Hinweis „Exportiere zuerst deinen Stand …“ und als Primärknopf „Exportieren“, obwohl der Export gesperrt ist und der Umzug ohne gesicherte Bytes nichts mitnehmen kann. Die Spec hat für diesen Fall keinen Zustand. Quelle: Spec Wireframe 2b, Component Inventory, States & Variants (Ohne Speicher), EI-UX-AC-3; `spielstand.md` States (Ohne Speicher), UR15; 19 Regel 3. → Zustand ergänzen (etwa „Exportieren“ gesperrt mit Grund nach L3 und anderer Hinweistext, oder Eintrag im Menü ohne Speicher sperren); bei einer Änderung am Menü `spielstand.md` und S nachziehen.

4. **[ADVISORY] Mockup Gründungsblatt zeigt den Hinweis vor dem Antippen.** Block 1, Bilder 3 und 3 (320) zeigen „Gib deiner Reederei einen Namen.“ bei leerem, unberührtem Feld. 18 Regel 4 und AC-1 verlangen, dass der leere Hinweis erst nach dem ersten Antippen erscheint; die Spec (Wireframe 3, „erst nach Antippen“) ist richtig. Quelle: `einstieg-block1.png`; 18 Regel 4, AC-1. → Mockup korrigieren.

5. **[ADVISORY] Mockup T2-2 dämpft das Sheet, die Spec nicht.** Block 3, Bilder T2-2 auf allen drei Fixtures zeigen Titel, Beleg und „Hafen ansehen“ des Brennpunkt-Sheets gedämpft; Wireframe 6 und Layout Zones sagen dazu nichts. Quelle: `einstieg-block3.png`; Spec Wireframe 6. → Entweder die Dämpfung in der Spec festlegen (mit Kontrast) oder das Mockup angleichen.

6. **[ADVISORY] Form des Rings im Mockup Teil 1.** Block 2 zeigt in Schritt 2 einen großen Kreis um die Startlinie und in Schritt 4 einen Kreis um Hamburg samt Punkten; 19 Visual/Audio verlangt um eine Linie und um Frachtpunkte ein Oval um das Rechteck, Wireframe 4 ebenso. Quelle: `einstieg-block2.png`; 19 Visual/Audio (Führungsring); Spec Wireframe 4. → Mockup korrigieren.

7. **[ADVISORY] „ein bis zwei Sätze“ gegen T2-1.** Die Accessibility-Tabelle (Kognitive Last) nennt „ein Satz bis zwei Sätze je Karte“, 19 UI Requirements „ein bis zwei Sätze“; jeder Text von T2-1 hat drei Sätze (Entscheidung des Nutzers 2026-12-10, EI-UX-OQ-1). Quelle: Spec Accessibility, Tabelle „T2-1 je Art“; 19 UI Requirements, Regel 10. → Obergrenze auf drei Sätze anheben oder die Ausnahme für T2-1 nennen; Nachzug in 19 UI Requirements.

8. **[ADVISORY] Kriterium der Lage in T2-2 uneinheitlich.** Layout Zones verlangt mindestens 8 dp unter der hervorgehobenen Prognose-Zeile samt Umriss; EI-UX-AC-11 prüft auf REF genau das (618 + 8 = 626), auf SE und 320 × 568 aber „Unterkante von Feld 1 + 8 dp“. Quelle: Spec Layout Zones (T2-2), EI-UX-AC-11. → Ein Maß für alle Fixtures.

9. **[ADVISORY] Ohne Speicher: Übergang Blatt → Teil 1 ohne Auslöser.** Der Eingang „Gründungsblatt → Teil 1“ setzt die Bestätigung beider Plätze voraus (19 Regel 4); ohne Speicher wird nichts geschrieben (19 Edge Case „IndexedDB fehlt“), der Zustand Ohne Speicher sagt aber „danach Teil 1“. Quelle: Spec Entry & Exit Points, States & Variants (Ohne Speicher); 19 Regel 4, Edge Cases. → Auslöser ohne Speicher nennen (etwa Kern Live und Blatt abgeglitten); Nachzug in 19.

10. **[ADVISORY] Offene Punkte der Checkliste ohne eigene Open Question.** Die Touch-Checkliste lässt „Systemgeste Zurück“ offen und verweist auf HB-OQ-5; diese Frage steht nicht in den Open Questions der Spec. Quelle: Spec Input Method Completeness Checklist, Open Questions. → In die Open Questions aufnehmen oder ausdrücklich auf HB-OQ-5 als Besitzer verweisen.

11. **[ADVISORY] Musterbezüge.** Der Link „Spielstand importieren“ ist als E1 geführt, E1 ist aber ein Eintrag mit Pfeil; die Variante Start der Anleitung ist ein Sheet ohne Griff, R1 kennt nur die Variante ohne Knopfzeile; K9 (Knopftext bricht um) steht in `brennpunkt.md`, nicht in der Musterbibliothek. EI-UX-OQ-10 nennt keins davon. Quelle: Spec Component Inventory, States & Variants (130 %); `interaction-patterns.md` R1, E1. → In EI-UX-OQ-10 aufnehmen.

12. **[ADVISORY] Kontrast der Schrittanzeige ist erfüllt, aber nicht eingetragen.** Petrol-Grund mit 75 % auf Knochenweiß ergibt `#446065` und 5,35:1 (gemessen im Review nach WCAG), also ≥ 4,5:1. Die Spec lässt die Bedingung offen („muss … erreichen, sonst volle Deckkraft“). Kontrast von Ring und Umriss gegen die Abdeckung ist weiter nur als „Messung im Mockup“ genannt. Quelle: Spec Accessibility. → 5,35:1 eintragen; Ring gegen Abdeckung messen und eintragen.

13. **[ADVISORY] Höhe der Textkarte um 0,5 dp.** Aus dem Aufbau in Layout Zones (16 + 20 + 4 + 2 · 19,5 + 12 + 48 + 16) folgen 155 dp, die Tabelle nennt 155,5 (drei Zeilen: 174,5 statt 175). Die Folgewerte (Oberkante 574,5 und 555) erben die Abweichung. Quelle: Spec Layout Zones (Textkarte, Lage). → Aufbau oder Tabelle angleichen.

14. **[ADVISORY] Richtzahlen der Localization unvollständig.** Die Tabelle nennt Textkarte, Titel, Knöpfe und Anleitungsschritte, aber nicht den Export-Hinweis (92 Zeichen, Rolle Nebentext), die beiden Sätze der Anleitung und den Titel „Linienwerk installieren“. Quelle: Spec Localization Considerations. → Zeilen ergänzen.

### Geprüft ohne Befund
- Maße des Gründungsblatts (REF, SE, 320 × 568, auch mit „Abbrechen“) rechnen sich aus den genannten Höhen nach; die Tupfen liegen auf allen Fixtures unter `daumen_oben` des Blatts.
- Knöpfe der Textkarte liegen auf allen Fixtures unter `daumen_oben`, auch in T2-2 (Luft 17 / 53 / 53 dp).
- Texte von Teil 1, T2-1 je Art und T2-2 stimmen wörtlich mit 19 Regeln 7 und 10 überein; Titel „Deine Reederei“ mit 18 UI Requirements.
- Purpose, Kontext bei Ankunft und Critical Moments stimmen mit `design/player-journey.md` überein.
- Leistungskriterium (EI-UX-AC-13), Auflösungskriterien (Fixtures), Kein Selbstlauf, Reduzierte Bewegung und 130 % sind als Kriterien vorhanden.

## UX-Review — 2026-12-10 — Lauf 2 (Re-Review) — Verdict: NEEDS REVISION
Skill: `/ux-review` · Checkliste: 3A (Template UX Spec) · Workflow: standard · Review mode: lean
Dokument: `design/ux/einstieg.md`, Status In Design, Stand Commit 6510b9dd; Mockups `design/ux/mockups/einstieg-block1.png` bis `einstieg-block4.png`
Plattform: Web-Export iPhone Safari, Hochformat, nur Touch (Quelle wie Lauf 1: `.claude/docs/technical-preferences.md` § Input & Platform; Spec-Kopf stimmt damit überein)
Accessibility-Tier: Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, BF1, committed)
Reviewer: unabhängige Neben-Session, nur lesend, ohne Vorannahmen. Dies ist das einzige erlaubte Re-Review; was danach blockiert, behebt die Hauptsession ohne weiteren Lauf.
Abgleich: 19 (Regeln 1 bis 6, States, Interactions, Edge Cases, Visual/Audio, UI Requirements), Simulationskern (Edge Cases Uhr, UI Requirements), Weltdaten (Edge Case Regeldaten, AC-22), S (Regel 18, UI Requirements Meldungen), 18 (States), 17 (Regeln 5, 6, 21), `spielstand.md` (UR15, Zustand 5, SP1), `hauptbildschirm.md` (W1), `interaction-patterns.md` (R1, Gaps). Alle Maße der neuen Abschnitte und alle Kontraste der Accessibility-Tabelle nachgerechnet (WCAG).
Dimensionen: Completeness 15/15 Abschnitte, inhaltlich vollständig · GDD Alignment GAPS (gering, Nachzüge) · Accessibility COMPLIANT mit einem Hinweis · Pattern Library CONSISTENT (Abweichungen in EI-UX-OQ-10 geführt)
Blocking items: 1 | Advisory: 6

### Stand der Befunde aus Lauf 1

| Nr | Befund | Stand | Beleg |
| ---- | ---- | ---- | ---- |
| 1 | Meldebildschirm und Uhr-Rückfrage fehlen | erledigt | Wireframes 7, 8, 8b; Layout Zones mit Tabelle je Fixture; Inventar und Tabelle „Meldung und Uhr-Rückfrage je Grund“; States L4 bis L9 und nach „Nein“; Interaction Map; EI-UX-AC-23 bis -26; Belege in EI-UX-AC-21. Formfrage gelöst: Sheets von 17 nach 19 Visual/Audio, `interaction-patterns.md` Gaps nachgezogen. Texte geprüft: Grund-Zeilen wörtlich nach Kern und S, L7 zusammen wörtlich Weltdaten AC-22. Mockup Block 4 stimmt mit den Maßen überein |
| 2 | Band „Probe im Browser“ vor der Gründung | teilweise erledigt | Entscheidung des Nutzers umgesetzt (Wireframes 1 bis 4 und 7, States Tab, Interaction Map, EI-UX-AC-27, Mockup Block 1 und 4). Offen: Der Nachzug in S und 17 fehlt und hat keine Open Question (neuer Hinweis 2); die anderen Bänder ohne Welt sind ungeklärt (neuer Blocker 1) |
| 3 | Anleitung aus dem Menü ohne Speicher | erledigt | Wireframe 2c, Layout Zones, Inventar, States, Interaction Map, EI-UX-AC-28, Mockup Block 4; der Menü-Eintrag bleibt nach UR15 frei |
| 4 | Mockup Gründungsblatt zeigt Hinweis vor dem Antippen | erledigt | Block 1, Bilder 3 und 3 (320): Hinweiszeile leer bis zum ersten Antippen |
| 5 | T2-2 dämpft das Sheet nur im Mockup | erledigt | Layout Zones „Sheet in T2-2 gedämpft“ mit Kontrast; Transitions; EI-UX-AC-11 |
| 6 | Form des Rings im Mockup Teil 1 | erledigt | Block 2: Oval um die Startlinie (Schritt 2) und um die Frachtpunkte (Schritt 4), Kreis um Hamburg (Schritt 1) |
| 7 | „ein bis zwei Sätze“ gegen T2-1 | erledigt | Accessibility „höchstens drei Sätze“; 19 UI Requirements nachgezogen |
| 8 | Kriterium der Lage in T2-2 uneinheitlich | erledigt | ein Maß 626 / 447 / 348 dp in Layout Zones und EI-UX-AC-11; nachgerechnet |
| 9 | Ohne Speicher: Übergang ohne Auslöser | erledigt | Entry & Exit, States, EI-UX-AC-29; GDD-Nachzug als EI-UX-OQ-13 geführt (vor `/create-epics`) |
| 10 | Offene Checklistenpunkte ohne Open Question | erledigt | Checkliste und Interaction Map nennen HB-OQ-5 als Besitzer |
| 11 | Musterbezüge | erledigt | in EI-UX-OQ-10 aufgenommen, dazu die neuen Abweichungen (Grund-Zeile über der Knopfzeile, unumkehrbare Antwort, Grund-Zeile halbfett) |
| 12 | Kontrast Schrittanzeige und Ring nicht eingetragen | teilweise erledigt | 5,35:1, 6,48:1, 9,96:1 und 10,51:1 eingetragen und nachgerechnet; der Kontrast im weichen Rand bleibt offen (neuer Hinweis 6) |
| 13 | Höhe der Textkarte um 0,5 dp | erledigt | 155 / 174,5 dp; Folgewerte 575 / 555,5 und alle Knopflagen nachgerechnet |
| 14 | Richtzahlen der Localization unvollständig | erledigt | Export-Hinweis, Satz zur Sicherheit, Haltbarkeit, Titel und die neuen Texte ergänzt |

### Neue Befunde

1. **[BLOCKING, Design-Frage] EI-UX-OQ-14 ist offen, die Spec selbst verlangt die Klärung vor ihrer Freigabe.** Ohne Welt stehen auch andere Bänder als „Probe im Browser“: nach L10 „Speichern nicht möglich“ über dem Gründungsblatt (States, Ohne Speicher) und nach einem Schreibfehler der neuen Welt dasselbe Band über dem Ladebildschirm (19 Regel 4; `spielstand.md` Zustand 5). Nach S (UI Requirements, Meldungen) und 17 Regel 21 öffnet ein Tipp darauf das Menü Spielstand, das dort keine Welt hat; über einem offenen Gründungsblatt wäre der Stapel ungeregelt, und im Zustand 5 böte das Menü „Neue Welt“ an, obwohl bis zum Neuladen nichts das Blatt öffnen darf. Die Spec weitet die Regel bewusst nicht aus und setzt als Frist „vor der Freigabe dieser Spec“; der Besitzer ist der Nutzer. Dazu passt EI-UX-AC-27 nicht ganz: „In der App steht vor der Gründung kein Band“ gilt nur bei leerem Speicher, nach L10 steht auch in der App „Speichern nicht möglich“. Quelle: Spec EI-UX-OQ-14, States (Ohne Speicher, Schreiben der neuen Welt scheitert), EI-UX-AC-27; S UI Requirements; 17 Regel 21; `spielstand.md` Zustand 5. → Der Nutzer entscheidet, ob ein Tipp auf jedes Band ohne Welt wirkungslos ist (Empfehlung der Spec); danach States, Interaction Map und EI-UX-AC-27 (auf „bei leerem Speicher“ eingrenzen, L10 ergänzen) nachziehen und den Nachzug mit Hinweis 2 bündeln.

2. **[ADVISORY] Nachzug für „Tipp ohne Wirkung vor der Welt“ ohne Open Question.** Die Spec schreibt „kein GDD geändert“, führt aber keine Frage für den Nachzug, obwohl S (Regel 18: „mit dem Weg zu Export und Installation“; UI Requirements, Meldungen: „Jeder Tipp auf ein Hinweisband öffnet das Menü Spielstand“), 17 Regel 21 („Ein Tipp auf jedes Band öffnet das Menü Spielstand“), `hauptbildschirm.md` (Layout Zones, Interaction Map, HB-2, HB-5) und `spielstand.md` (Entry, Interaction Map, SP-1: „im Zustand Einstieg wirkt der Tipp nicht“) die Ausnahme nicht kennen. Das widerspricht der eigenen Kennzeichnungsregel (Spec Z. 15). → Eine Open Question mit diesen Stellen anlegen (Besitzer `game-designer`, `ux-designer`), zusammen mit der Antwort auf Blocker 1.

3. **[ADVISORY] Zeilenzahl des Satzes der Meldung auf 320 × 568.** Der L4-Satz (87 Zeichen) bricht bei etwa 44 Zeichen je Zeile nach ganzen Wörtern in 3 Zeilen um („… neueren / Version von Linienwerk. Er bleibt / unverändert.“); Mockup Block 4, Bild L4 320 × 568, zeigt ebenfalls 3 Zeilen. Layout Zones rechnet für 320 × 568 aber mit 2 Zeilen (`sheet_oben` 328 statt 321,5), und Localization nennt „L4, 87 (2 Zeilen)“. Die Lage von Eintrag und Knöpfen ändert sich nicht (unten verankert), die ACs bleiben gültig. Quelle: Spec Layout Zones (Tabelle Meldung), Localization (Satz der Meldung); `einstieg-block4.png`. → Je Grund die Zeilenzahl auf 320 × 568 angeben oder die Zeile „Satz 3 Zeilen“ ausdrücklich für L4 auf 320 × 568 gelten lassen.

4. **[ADVISORY] 19 Interactions nennt einen Import aus der Meldung, Regel 2 nicht.** 19 Interactions (Zeile Spielstand) sagt „gibt … Import-Auftrag aus der Meldung“; Regel 2 nennt ihre Liste abschließend und gibt dem Meldebildschirm keinen Import, ebenso 19 UI Requirements. Die Spec folgt richtig der Regel. Für den Spieler fehlt damit nach L5 oder L6 ein direkter Weg, eine gesicherte `.lws` zurückzuholen: Das Blatt über „Neue Welt“ hat keinen Import-Link, weil der Speicher nicht leer ist. Quelle: 19 Interactions with Other Systems, Regel 2, UI Requirements; 18 Regel 2. → Open Question an `game-designer`: Satz in 19 Interactions streichen oder „Importieren“ in die Meldung aufnehmen (mindestens bei L6).

5. **[ADVISORY] Kleinigkeiten in Daten und Localization.** Data Requirements nennt für Datum und Uhrzeit zwei Quellen („Kern bzw. Host über Spielstand“); der Kern liefert das angezeigte Datum (Simulationskern, UI Requirements: „Angezeigtes Datum“), also ihn als Quelle nennen. Localization führt die Sätze von L8 und L9, aber nicht den Satz nach „Nein“ („Stell die Uhr deines Geräts richtig und öffne Linienwerk neu. Bis dahin rechnet das Netz nicht.“, 95 Zeichen). Quelle: Spec Data Requirements, Localization. → Quelle eindeutig machen, Zeile ergänzen.

6. **[ADVISORY] Kontrast des Rings im weichen Rand bleibt offen.** Die Spec nennt die Einschränkung selbst („Die Rechnung für den Rand folgt mit dem Mockup“): Der Ring liegt mit 6 dp Abstand im weichen Rand von 16 dp, wo die Abdeckung unter 82 % fällt. Ein Wert fehlt. Quelle: Spec Accessibility (Ring und Umriss). → Kontrast an der Stelle des Rings (6 dp im Rand) über dem hellsten Kartengrund rechnen und eintragen, oder den Ring außerhalb des weichen Rands festlegen.

### Geprüft ohne Befund
- Maße der neuen Abschnitte: Meldung 227 → 240 dp, `sheet_oben` 570 / 427 / 328; Eintrag 698–746 / 555–603 / 456–504; Knöpfe 746–794 / 603–651 / 504–552; drei Satzzeilen 246,5 dp (563,5 / 420,5 / 321,5); Uhr-Rückfrage 222,5 → 240; L9 und nach „Nein“ 142,5 → 240; Anleitung ohne Speicher Grund 722–746 / 579–603 / 480–504. Alle Ziele liegen unter `daumen_oben`.
- Textkarte und T2-2 nach der Korrektur: 575 / 432 / 333 und 555,5 / 412,5 / 313,5; T2-2 635,5 / 492,5 / 393,5 mit Luft 17,5 / 53,5 / 53,5 dp.
- Kontraste nachgerechnet: Abdeckung über Knochenweiß `#34545B` 6,48:1, über Petrol-Hoch `#0E3844` 9,96:1, Petrol-Grund 10,51:1, Schrittanzeige `#446065` 5,35:1, Knochenweiß auf Petrol-Hoch 7,51:1.
- Texte der Meldung: Grund-Zeilen wörtlich nach Simulationskern und S; L7 zusammen wörtlich Weltdaten AC-22; Aktionen je Grund nach 19 Regel 2 (L7 ohne „Neue Welt“, L6 Rohexport nach S Regel 15); „Neue Welt“ bei L6 mit dem Bestätigungsstreifen nach Kern („nur nach Bestätigung“).
- Uhr-Rückfrage: L8 mit „Nein“ / „Ja, stimmt“, L9 ohne Aktion nach Kern; Verhalten nach „Nein“ und mitten im Besuch als Spec-Entscheidung mit Nachzug EI-UX-OQ-15 geführt.
- Mockups: Block 1 (Band ab dem Start, Hinweiszeile leer), Block 2 (Ovale), Block 3 (Dämpfung wie Spec), Block 4 (Lagen von Sheet, Eintrag und Knöpfen auf REF und 320 × 568 wie Layout Zones; „Ja, stimmt“ als Umriss ohne Zinnober; 2c mit gesperrtem „Exportieren“ und Grund darüber). `sheet_oben` von 2c liegt im Mockup tiefer als der Richtwert 396; die Spec nennt ihn ausdrücklich Richtwert.
- Ohne Speicher: Anleitung aus dem Menü passt zu UR15 (Eintrag frei, Export gesperrt); Übergang Blatt → Teil 1 passt zu 18 States „Gegründet ohne Platzbestätigung“.

### Verdikt
NEEDS REVISION mit einem Blocker: die Entscheidung des Nutzers zu EI-UX-OQ-14 und ihr Nachzug. Alle drei Blocker aus Lauf 1 sind in der Sache behoben. Nach diesem einzigen Re-Review behebt die Hauptsession den Blocker ohne weiteren Lauf; die sechs Hinweise sind nicht blockierend.
