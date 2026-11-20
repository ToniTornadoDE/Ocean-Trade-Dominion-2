# Review-Log: Einstieg (19)

## Review — 2026-11-19 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M (Systemindex sagt S; bei rund 10 Abhängigkeiten, davon 5 hart, und einer offenen ADR-Frage (OQ-1) passt nach der Rubrik eher M. Producer prüft vor der Sprintplanung.)
Specialists: keine (Lean-Modus, Einzelanalyse)
Blocking items: 4 | Recommended: 11
Summary: Das GDD ist vollständig und gut verzahnt: 5 von 5 Pflichtabschnitten bei `standard`, alle Abhängigkeiten liegen auf der Platte, und die Nachzüge N1 bis N8 sind eingearbeitet. Vier Stellen lassen den Programmierer raten oder widersprechen einem Nachbar-GDD. AC-7 nennt die Rohzahl statt der Anzeige der Kasse. Der Auslöser von Teil 2 und der Vorrang des Nachweises stehen nur im Edge Case, nicht in Regel 9. Die Karte liefert keine Rechtecke für Rumpf und Frachtpunkte, und wer das Element ins Bild bringt, ist offen. Die Ergebnisse des Ladens sind nicht abschließend aufgezählt. Behebbar in der Autoren-Session, keine Grundsatzfrage.
Prior verdict resolved: First review

Vollständigkeit: 5/5 Pflichtabschnitte (Overview, Detailed Design, Edge Cases, Dependencies, Acceptance Criteria). Advisory bei `standard`:
- Player Fantasy fehlt; Overview Absatz 2 („Lotse an Bord“) trägt sie.
- Formulas fehlt. Das ist vertretbar: 82 %, 60° und die Dauern sind visuelle Konstanten, keine Balance-Regeln.
- Tuning Knobs fehlt (siehe E5).

Abhängigkeiten: Alle zehn genannten GDDs, die Art Bible und die Spike-Notiz liegen vor. Es fehlt `design/ux/einstieg.md`, die in den UI Requirements als UX-Spec genannt wird. Erwartet ist sie erst mit `/ux-design`.

Registry-Abgleich: Gesucht wurde mit allen 106 Registry-Namen (`_` als `[_ ]`), dazu nach den Zahlen 10 000 000, 82 %, 70 %, 60°. Die Namenssuche ergab 5 Zeilen, davon `teu_je_punkt`, `startkapital`, `eingriffe_nachweis_max` und `daumen_oben`. Werte deckungsgleich mit der Registry: `einstieg_abdeckung` 82, `fuehrungsring_luecke` 60 und Fokus 70 %. Ein Konflikt: Zeile 287 (B1).

Findings:

Blocker:

1. **[BLOCKING] Acceptance Criteria, AC-7 (Zeile 287): „Schritt 5 [nennt] die Kasse 10 000 000“.**
   - `startkapital` ist laut Registry eine Geld-Rohzahl mit `skala_geld` 100.
   - Wirtschaft (Formulas, Zeile 124 und UI Requirements Zeile 414) zeigt den Betrag mit `rund_div(roh, 100)` an. Der Spieler sieht also 100 000.
   - Das AC prüft damit die falsche Zahl, und Regel 7 („Kasse {Kasse}“) sagt nicht, dass der Anzeigebetrag gemeint ist.
   - Behebung: AC-7 auf 100 000 setzen und in Regel 7, Spalte „Quelle der Werte“, „Anzeigebetrag nach Wirtschaft (`rund_div(roh, 100)`)“ ergänzen. Das Währungszeichen bleibt offen (Wirtschaft, Open Questions).
2. **[BLOCKING] Detailed Design, Regel 9, gegen Edge Cases „Gleichzeitigkeit“ und Nachweis.**
   - Der Edge Case sagt: Erst läuft die Folge des Nachweises, danach beginnt Teil 2. Regel 9 nennt den Zustand des Nachweises aber nicht als Bedingung.
   - Die Interactions geben Einstieg keine Lesesicht auf den Nachweis, sondern nur die Richtung „wird gelesen“.
   - Nachweis (Zeilen 296, 365, 384) wartet seinerseits auf „kein Einstieg“. Gelten beide Bedingungen beim Eintritt in Ruhe, startet Teil 2 sofort und hält den Nachweis an. Das ist das Gegenteil des Edge Case.
   - Auslöser-Lücke: Regel 9 prüft nur beim Eintritt in Ruhe und bei Änderungen der Brennpunktliste.
     - Nach dem Ende von Teil 1 („Danach ist 17 in Ruhe“) bleibt 17 womöglich in Ruhe, ohne neu einzutreten. Dasselbe gilt nach der Nachweis-Folge.
     - Dann startet Teil 2 im Edge Case „während Teil 1 entsteht ein Brennpunkt“ erst bei der nächsten Listenänderung.
     - Bei „Einstieg wiederholen“ ist `teil1_fertig` schon true. Regel 9 schließt daher einen Start von Teil 2 mitten in Teil 1 nicht aus. Nur die States-Tabelle tut das.
   - Behebung:
     - In Regel 9 als Bedingung ergänzen: „kein Nachweis in Bereit“ und „Einstieg in Bereit, nicht in Teil 1“.
     - Als Prüfzeitpunkte ergänzen: Ende von Teil 1 und Nachweis → Gesehen.
     - In den Interactions eine Zeile „Nachweis (11) | liest | Zustand Bereit oder Gesehen“ ergänzen.
     - AC-9 um „Nachweis in Bereit“ erweitern.
3. **[BLOCKING] Detailed Design, Regeln 5 und 7, Edge Cases „Elemente“, gegen Karte.**
   - Karte, Pflichten (Zeile 486), liefert Element-Rechtecke nur für tippbare Ziele: Hafen, Linie, Brennpunkt. Die Schritte 3 (Rumpf) und 4 (Frachtpunkte eines Hafens) bekommen daher kein Rechteck.
   - Nach dem Edge Case „kein Rechteck“ würden beide Schritte still übersprungen. Das gilt auch für den leeren Frachtplatz mit Ersatztext.
   - Nachzug N4 hat OQ-3 der Karte geschlossen, die Pflichtenliste der Karte nennt Rumpf und Frachtpunkte aber nicht.
   - Ungeregelt ist auch, wer das Element ins Bild bringt. Die Karte hat für den Zustand Einstieg keinen Auto-Versatz und keinen Wechsel nach Nah. Ob ein Schritt erscheint, hängt deshalb davon ab, wohin der Spieler zuletzt geschoben hat.
   - In T2-1 führt das zum Fehler: Ohne Rechteck der Marke wird T2-1 übersprungen, aber nur „Weiter ›“ in T2-1 öffnet das Sheet. T2-2 hätte dann kein Sheet.
   - Behebung:
     - Die Karte verschiebt im Zustand Einstieg den Ausschnitt so, dass das Element frei liegt. Das ist ein Nachzug Karte, oder Einstieg ruft vorher „Nah“ mit dem Element.
     - Die Pflichtenliste der Karte um Rumpf und Frachtpunkte (auch leere) erweitern.
     - Für T2-1 ohne Rechteck festlegen: Das Sheet öffnet trotzdem und T2-2 folgt, oder Teil 2 wartet.
4. **[BLOCKING] Detailed Design, Regeln 1 und 2, States, AC-2: Ladeergebnis nicht abgeschlossen.**
   - Regel 1 und der Overview nennen drei Ergebnisse („leer“, „gültig“, „gescheitert“). Die Tabelle in Regel 2 hat die Uhr-Rückfrage als vierte Zeile. Die States-Tabelle hat einen fünften Ausgang, „IndexedDB fehlt → Gesperrt“, der in Regel 2 fehlt.
   - AC-2 prüft „die sechs Gründe von ‚gescheitert‘, ‚Uhr unplausibel‘ und ‚ungültige Geräteuhr‘“.
     - Spielstand (UI Requirements, Zeile 335) zählt genau sechs Gründe für den Ladebildschirm, die beiden Uhr-Gründe eingeschlossen.
     - Ohne die Uhr bleiben vier: Bitte aktualisieren, Migration gescheitert, Beide Spielstandplätze ungültig, Spieldaten beschädigt.
     - „Speichern nicht möglich“ läuft als Dialog, nicht als Grund.
   - AC-2 ist so nicht eindeutig prüfbar.
   - Behebung: In Regel 2 alle Ergebnisse und Gründe als geschlossene Liste mit Bildschirm aufführen: 4 Gründe, 2 Uhr-Fälle, „Speichern nicht möglich“ → Gesperrt. AC-2 auf genau diese Liste setzen.

Empfehlungen:

1. **[RECOMMENDED] Dependencies und Cross-References: Statusspalten veraltet.**
   - Entscheidungs-Oberfläche ist seit 8a00447 Approved, steht aber in Zeile 166 als „Designed, Review läuft; nennt Einstieg vorläufig“ und in Zeile 258.
   - Diese Notizen sind nach N1 bis N8 überholt:
     - Spielstand: „nicht entworfen“.
     - Brennpunkte: „weich, nicht entworfen“.
     - 16: „nennt Einstieg nicht“.
     - Schiffe: „nennt nicht“.
     - Nachweis: „nicht in Dependencies“.
   - Nachweis führt Einstieg als „weich“ (Zeile 296), Einstieg sich selbst als „hart für die Folge“ (Zeile 179). Die Einstufung angleichen.
2. **[RECOMMENDED] UI Requirements, Barrierefreiheit (Zeile 245).**
   - Einstieg verspricht eine Screenreader-Ausgabe und eine Beschriftung des gezeigten Kartenelements.
   - Das widerspricht zwei Festlegungen: Entscheidungs-Oberfläche Zeile 471 („Screenreader im MVP nicht vorgesehen“, OQ-3) und Karte Zeile 495 (keine Textalternative im MVP, Entscheidung des Nutzers).
   - Den Satz an diese Festlegungen angleichen oder als Open Question führen.
3. **[RECOMMENDED] T2-2, Lage der Textkarte.** Die Karte liegt „bei offenem Sheet über dessen Primärknopf“ und kann so die hervorgehobene Prognose-Zeile verdecken. AC-6 prüft nur die Oberkante der Knöpfe. Ein Kriterium ergänzen: Hervorgehobenes Element und Textkarte überlappen nicht.
4. **[RECOMMENDED] States and Transitions.**
   - Der Übergang Bereit → Gründung fehlt, obwohl die Zeile Gründung „vorheriger Zustand bei Abbrechen (wenn es eine Welt gab)“ ihn voraussetzt (Identität Regel 2, Fall „neue Welt“ bei gültiger Welt).
   - Der Zustandsname „Gesperrt“ kollidiert mit dem Zustand „Gesperrt“ von Spielstand („woanders geöffnet“, „Sichern hängt“). Umbenennen, etwa in „Ohne Speicher“.
5. **[RECOMMENDED] Tuning Knobs (advisory bei `standard`).** Das GDD besitzt zwei Registry-Werte (`einstieg_abdeckung`, `fuehrungsring_luecke`) und mehrere Dauern (200/150 ms), Ringabstand 6 dp und Linienstärke 2 dp. Eine kurze Tabelle mit sicheren Bereichen und Ablageort (data file) fehlt.
6. **[RECOMMENDED] Acceptance Criteria, AC-17 Teil 2.** „GIVEN am Heimathafen warten 0 TEU, THEN …“ hat kein WHEN.
7. **[RECOMMENDED] Game Feel, „Teil 1 Dauer“.** Die Zeile verweist zur Messung auf AC-24, AC-24 misst aber keine Dauer. Entweder AC-24 um die Zeitnahme ergänzen oder die Zeile als Richtwert ohne AC kennzeichnen.
8. **[RECOMMENDED] AC-3 hängt an OQ-1.** Ob der Godot-Web-Export iOS erkennt, ist offen. Das automatische Kriterium für den „allgemeinen Text“ mit Nicht-iOS-User-Agent setzt die Erkennung voraus. Vermerken, dass AC-3 erst nach der ADR zu OQ-1 gilt.
9. **[RECOMMENDED] Regel 2, Meldebildschirm „Neue Welt“ bei „Bitte aktualisieren“.**
   - Das ist durch Identität Regel 2 gedeckt, aber riskant. Ein veralteter PWA-Cache lädt einen intakten, neueren Stand, und „Neue Welt“ würde ihn ersetzen.
   - Prüfen, ob „Neu laden“ dort Primäraktion sein muss und „Neue Welt“ erst nach einem Export steht.
10. **[RECOMMENDED] Regel 6 gegen Hinweisbänder mit Aktion.** Während eines Schritts sind Tipps auf das Band wirkungslos. Bei „nicht gesichert“ oder „Speicher voll“ bleibt der Spieler dann bis zum Ende des Teils ohne Zugriff auf den Export. Klären, ob ein solches Band den Schritt beendet, wie die Sperre von Spielstand.
11. **[RECOMMENDED] Regel 12, Stand ohne Abschnitt `einstieg`.** Ein importierter oder migrierter alter Stand mit reifem Netz bekommt false/false und damit Teil 1 samt „Dein erster Brennpunkt“ in T2-1. Prüfen, ob ein fehlender Abschnitt bei einem Stand mit gespielter Zeit als true/true gelten soll.

Hinweis zum Ablauf: Das ist das Erst-Review für GDD 19. Die Autoren-Session behebt die 4 Blocker, danach ist höchstens ein Re-Review vorgesehen. Nicht geändert: das GDD, der Systemindex und die anderen GDDs. Kein Approved gesetzt, nichts committet.

Reviewed-Content-Hash: design/gdd/einstieg.md 0729ef46094e532b272b981b3cda113342efdd84
Reviewed-Content-Hash: design/registry/entities.yaml 99bc355e4a390507277640c22c6af49c3368ada6
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/spielstand.md 36da1e5fbeb7f9ef575774b817072cbc7fa678c8
Reviewed-Content-Hash: design/gdd/karte-und-netzdarstellung.md 6c7ec6aa3d73a0dd251a8461d3e5b13a96a6d1ad
Reviewed-Content-Hash: design/gdd/entscheidungs-oberflaeche.md fcba07bde985453100d134cfdd0e12664de74c6c
Reviewed-Content-Hash: design/gdd/nachweis.md b60af9266004e3cbe9819ebc899b50dc6faceebc
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md 8abee053e91ccf01f7a964b6e481fae86ba1ef28
Reviewed-Content-Hash: design/gdd/reederei-identitaet.md 9f3374bc3ccace4978dfed38409eef7cd00d4024
Reviewed-Content-Hash: design/gdd/systems-index.md cc16d8dd6768ca54816335a16e65f3e3e9ebfbaa
Reviewed-Content-Hash: design/gdd/game-concept.md 0abbf5c38bcd7dadff88697f320ff1fa41dc8e63

## Behebung der Blocker — 2026-11-19 (Autoren-Session)

- **Blocker 1, behoben.** AC-7 nennt jetzt die Kasse 100 000. In Regel 7, Spalte „Quelle der Werte“, steht der Anzeigebetrag `rund_div(roh, 100)` nach Wirtschaft. Das Währungszeichen bleibt offen.
- **Blocker 2, behoben, nur in GDD 19.**
  - Regel 9 hat zwei neue Bedingungen: „Einstieg in Bereit (nicht in Teil 1)“ und „kein Nachweis in Bereit“.
  - Es gibt jetzt vier Prüfzeitpunkte: Eintritt in Ruhe, Änderung der Liste, Ende von Teil 1 und Nachweis → Gesehen.
  - Die States-Zeile „Bereit“ ist angeglichen.
  - Interactions: Einstieg liest den Zustand des Nachweises.
  - Dependencies: Nachweis steht in beiden Richtungen als „weich“.
  - AC-9 ist erweitert, ebenso die Edge Cases zur Gleichzeitigkeit.
  - Nachweis selbst ist unverändert.
- **Blocker 4, behoben.**
  - Regel 2 enthält jetzt die geschlossene Liste L1 bis L10: gültig, leer in App und Tab, 4 Gründe, 2 Uhr-Fälle und „Speichern nicht möglich“ → „Ohne Speicher“.
  - „Neue Welt“ gibt es nur bei L4 bis L6.
  - Regel 1, Overview, die States-Zeile „Laden“ und AC-2 sind auf die Liste gesetzt.
- **Blocker 3, teilweise.**
  - In GDD 19 gelöst: Einstieg ruft vor dem ersten Schritt eines Teils „Welt“, wenn die Karte in der Nahsicht steht (Regel 5). Die Karte hat keinen „Nah“-Ruf mit Element; „Nah“ zentriert nur auf den zuletzt angetippten Hafen.
  - T2-1 ohne Rechteck: Die Textkarte steht ohne Ring, und das Sheet öffnet trotzdem (Regel 10).
  - Offen: Für Rumpf und Frachtpunkte liefert die Karte keine Rechtecke. Dafür ist Nachzug N9 an der Karte vorgeschlagen, aber nicht geschrieben, weil die Karte Approved ist.
  - Der Wortlaut steht in der Notiz `einstieg-karte-n9-vorschlag-2026-11-19.md` im Notizordner der Session-Gruppe.
  - Bei Ablehnung entfallen die Schritte 3 und 4 (Regel 7, OQ-7).
- **Empfehlungen übernommen:** 1 (Statusspalten, 17 auf Approved), 2 (kein Screenreader im MVP), 4 (Übergang Bereit → Gründung; „Gesperrt“ heißt jetzt „Ohne Speicher“), 6 (AC-17 mit WHEN), 7 (Teil-1-Dauer ist Richtwert), 8 (AC-3 gilt nach der ADR zu OQ-1).
- **Als Open Questions geführt:** Empfehlung 11 als OQ-8, Empfehlung 10 als OQ-9.
- **Offen:** Empfehlungen 3, 5 und 9.
- Mockup: `.playwright-mcp/ei-review-fix.png`. Nichts committet.

### Nachtrag 2026-11-20 — Blocker 3 abgeschlossen

- Der Nutzer hat N9 freigegeben („Ja, N9 eintragen“, über die Elternsession). Eingetragen in `design/gdd/karte-und-netzdarstellung.md` wie im Vorschlag:
  - Pflichten, Element-Rechtecke: zusätzlich Rumpf und Frachtpunkte eines Hafens, auch ein leerer Platz; beides sind keine Tipp-Ziele.
  - Zustandstabelle, Zeile „Einstieg“: frei bleibt nur das gerufene Element samt Führungsring.
  - Interactions: 19 ruft vor einem Teil „Welt“.
- GDD 19:
  - Regel 7: Die Schritte 3 und 4 bekommen ihr Rechteck von der Karte; der Rückfall bei Ablehnung ist gestrichen.
  - Ebenso angeglichen: States, Interactions, Dependencies (N9 eingearbeitet), Cross-References, AC-7 und OQ-7 (erledigt).
- Registry: keine Änderung nötig, denn N9 bringt keinen neuen Wert.
- Damit sind alle 4 Blocker behoben. Nichts committet.
