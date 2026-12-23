# Prüfung Abrechnungsbogen gegen AC-37 (EO-Story 024)

Datum: 2026-12-23. Grundlage: `design/ux/kontor.md` (Bogen), `design/art/art-bible.md` Abschnitte 2, 3 und 4.

Geprüfte Bilder in `production/qa/evidence/story-024-eo-bogen-kaeufe/`: `eo-bogen.png` (390 × 844), `eo-bogen-320.png` (320 × 568), `eo-bogen-ebene-2.png` (aus dem Kontor), `eo-bogen-schuld.png` (Szene ohne Karte und Safe Area, Faktor 2). `eo-bogen-ist.png` diente nur zum Vergleich mit dem alten Stand.

Messweise: Maße sind am Bild abgelesen, Genauigkeit etwa ± 1 dp. Farben sind nach Augenschein geprüft, nicht mit einer Pipette gemessen; die Hexwerte stammen aus `assets/data/darstellung/abrechnungsbogen.json` und stimmen mit der Art Bible überein. Kontraste wurden nicht neu gerechnet.

## Befund je Teil von AC-37

| Teil | Befund |
|---|---|
| Knochenweiß mit Petrol-Text | Erfüllt. Fläche Knochenweiß (`#ECE4D4`), Text Petrol (`#0C3440`), „nächster Stichtag“ und Unterzeilen sichtbar leiser (75 % Deckkraft laut Daten). Keine Farbe für Gewinn oder Verlust. |
| Petrol-Kopf | Erfüllt. Band über die ganze Breite, 44 dp hoch (231 bis 275; auf 320: 204 bis 248), Titel links, Stichtag rechts, auf Ebene 2 „‹ Zurück“. |
| Hausfarben-Kennung | Erfüllt. Streifen am linken Rand des Kopfs, 8 dp breit, Minze, dem Augenschein nach derselbe Ton wie die eigene Route. Minze (`#40D0B0`) ist zugleich der Rückfallwert; ob die Farbe aus der Identität kommt, zeigt das Bild nicht. Unten stößt der Streifen auf 8 dp an Knochenweiß; das deckt die Art Bible, weil die Hausfarbe auf einem Petrol-Band steht. Empfehlung zu KO-OQ-5: diese Form in Hausfarbe beibehalten, die Spec ist noch nachzuziehen. |
| Karte 160 dp als Einsatz | Erfüllt. 390: von 71 bis 231 dp; 320: von 44 bis 204 dp. Echte Karte mit Route und Häfen sichtbar. In `eo-bogen-schuld.png` stimmt nur das Maß (0 bis 160 dp), eine Karte fehlt dort. |
| Messing nur im Einsatz | Erfüllt: Auf keinem Bogen ist Messing zu sehen, auch kein Zinnober. Im Einsatz lag bei der Aufnahme keine Prognose, dort ist Messing also nicht belegt, nur nicht verletzt. |

Auch die feste Oberkante, die Einträge zu 48 dp ab `daumen_oben` (rund 556 und 385 dp) und die Petrol-Pille „Weiter“ (48 dp, nur in der Folge) entsprechen der UX-Spec.

## Abweichungen von UX-Spec und Art Bible, nach Schwere

1. **Mittel: „Weiter“ ohne Druckzustand.** Die Spec verlangt ihn (Interaction Map, KO-15). Im Code haben Ruhe und Druck dieselbe Fläche und Textfarbe. Die Bilder können das nicht zeigen, am laufenden Spiel ist es nicht geprüft.
2. **Mittel: Rechte Kante auf 320 × 568.** Der Scrollbalken schiebt die Beträge rund 9 dp nach links; sie fluchten nicht mehr mit Stichtag und Pfeilen. Der Balken selbst ist richtig, aber er wirkt neutralgrau und nicht wie ein Ton der Palette.
3. **Gering: Hinweis „scrollt“ fehlt auf 320 × 568.** „Offene Schuld“ und der Verlauf liegen verdeckt, „Tilgung“ ist angeschnitten. `panels.md` (Kopf, UR6) verlangt den Hinweis, `kontor.md` übernimmt von dort den scrollenden Kopf.
4. **Gering: Nulllinie des Verlaufs in Petrol.** Wirtschaft und Abrechnung (Visual/Audio) verlangt den Küstenlinie-Ton (`#648084`).
5. **Gering: Dispo-Band ohne Luft.** Die Zeile „Kasse“ schließt direkt an den Umriss an, und der Satz ist größer als die übrigen Zeilen (13 dp). Etwa 8 dp Abstand genügen.

Nicht belegt: drei Einträge mit „Weiter“ auf 320 × 568, Schrift × 1,3 (KO-14) und die Graustufen-Probe (KO-11).

## Urteil

**Freigegeben mit Auflagen.** AC-37 ist in allen Teilen erfüllt; die Auflagen betreffen UX-Spec und GDD und sperren AC-37 nicht. Auflagen: Punkte 1 und 2 beheben und mit neuem Bild belegen; Punkte 3 bis 5 beim nächsten Eingriff am Bogen mitnehmen.

Gezeichnet: art-director (Agent). Das ist keine Freigabe durch den Nutzer.

## Nachprüfung 2026-12-23

Geprüft sind die nach 2f457cf1 neu aufgenommenen fünf Bilder, darunter `eo-bogen-druck.png` (320 × 568, „Weiter“ gedrückt). Der Text oben beschreibt den Stand davor. Messweise wie oben; AC-37 bleibt erfüllt.

1. **Druckzustand: erfüllt.** „Weiter“ wird gedrückt zur Fläche Knochen-Zwei mit Petrol-Text. Für die Einträge steht der Druckzustand im Code, ein Bild davon fehlt.
2. **Rechte Kante auf 320: erfüllt.** Beträge, Stichtag und Pfeile fluchten bei etwa 304 dp; der Balken steht in Küstenlinie auf Knochen-Zwei.
3. **Hinweis „scrollt“: erfüllt.** Gering: Er endet etwa 4 dp rechts der gemeinsamen Kante.
4. **Nulllinie: erfüllt.** Sie steht in Küstenlinie und tritt hinter die Balken zurück.
5. **Dispo-Band: Abstand erfüllt, Schriftgröße offen (gering).** 8 dp Luft sind da. Der Satz ist weiter größer als 13 dp; die UX-Spec nennt für ihn keine eigene Größe.

**Gedrückte Einträge:** Sie nutzen auf dem hellen Bogen die volle Fläche Knochen-Zwei statt der 25 % der UX-Spec (UR7). Ich halte das für richtig: 25 % ergäben gegen Knochenweiß überschlägig nur 1,1:1, voll sind es 1,4:1, und der Name bleibt mit 7,35:1 lesbar. Die Unterzeile fällt gedrückt auf rund 4,3:1, für die Dauer des Tipps vertretbar. UR7 ist eine Entscheidung des Nutzers; er muss die Ausnahme bestätigen, dann zieht die Spec nach.

**Neues Urteil: freigegeben**, ohne sperrende Auflagen. Gezeichnet: art-director (Agent). Das ist keine Freigabe durch den Nutzer.
