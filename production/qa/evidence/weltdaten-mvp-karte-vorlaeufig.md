# Nachweis: vorläufiger MVP-Quelldatenbestand der Weltdaten (Story weltdaten/027)

**VORLÄUFIG — Vom Nutzer freigegeben am 2026-12-14**

Kartenbild: `production/qa/evidence/weltdaten-mvp-karte-vorlaeufig.png` (1170 x 2532 px, Maßstab 3 zum Referenzraum 390 x 844 dp).
Das Bild zeigt Küsten, zwölf Häfen mit Kennung und Name und alle Bögen der 66 Paare. Paare mit zwei Bögen sind rot, ihr Verbindungspunkt ist ein roter Punkt.

## Erzeugungsweg

Die Quelldaten stehen unter `assets/data/regeldaten/quelle/` (`regeldaten_quelle.json`, `weltkarte.json`, `kuesten.json`). Das Bild entsteht aus ihnen, nicht von Hand:

    python3 -I tools/weltdaten/kartenbild.py

Das Skript nutzt nur die Python-Standardbibliothek (PIL ist nicht installiert) und ist deterministisch: Zwei Läufe liefern byte-gleiche PNG-Dateien. Es zeichnet die Bézier-Bögen mit denselben 64 Teilstücken wie das Bauwerkzeug.

Die Quelldaten wurden mit einer Entwurfshilfe (nicht im Repository) erzeugt: Hafenlagen und Land-Stützpunkte von Hand gesetzt, je Paar der kürzeste landfreie Bogen gesucht, Distanzen aus den GDD-Beispielwerten beziehungsweise der Kartenlänge (auf 5 gerundet) und danach nach der Dreiecksregel gesenkt. Maßgeblich sind die drei Quelldateien.

## Werkzeuglauf (AC-4)

    .godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --headless --path . --script res://tools/weltdaten/bauen.gd -- --nur-pruefen

Exit-Code 0. Ausgabe:

```
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org

dreiecke_geprueft: 660
NICHT GELAUFEN: Stufe 1 (Klasse A: Abdruck je Abschnitt, nur im Lader)
NICHT GELAUFEN: Stufe 2 (Klasse A: Inhalt je Abschnitt, nur im Lader; andere Abschnitte als welt: Epics der Systeme)
NICHT GELAUFEN: Stufe 3 (Querbedingungen der Klasse A: Epics der Systeme)
NICHT GELAUFEN: Stufe 4 (Vorgabe-Datei der Klasse B: Epics der Stellschrauben)
NICHT GELAUFEN: Stufe 5 (aktive Klasse-B-Datei: Epics der Stellschrauben)
Build bestanden, nichts geschrieben (--nur-pruefen).
```

Keine Verstöße, keine Warnungen (kein Überlauf, kein Knick über `knick_max`, kein Bogen über Land, `dreiecke_geprueft` 660).

## Kennzahlen

- 6 Regionen, 12 Häfen, 66 Distanzen, 2 Schiffsklassen (Werte nach GDD Weltdaten, `Wertebereiche`).
- Bögen: 16 gerade, 28 mit einem gekrümmten Bogen, 22 mit zwei Bögen.
- Distanzen 65 bis 855 `sm`. Das liegt über dem „etwa 670“ des GDD: Weil Afrika im Bild den Weg versperrt, führen die Strecken zwischen Europa/Nordamerika und Asien/Ozeanien um das Kap. Längste Paare: Hamburg–Schanghai 855, Rotterdam–Schanghai 795, Hamburg–Sydney 795. Alles liegt im erlaubten Bereich 30 bis 1000.

## Abweichungen und Hinweise

- Die Beispielkarte vom 2026-11-08 liegt nicht im Repository (nur elf Distanzen im GDD und in `tests/fixtures/fracht_und_nachfrage/fn_welt12.gd`). Die elf Werte dienten als Zielwerte; nicht erreichte Werte sind durch das Toleranzband begrenzt (zum Beispiel Durban–Singapur).
- Statt 9 Paaren mit zwei Bögen (Probelauf) sind es 22. Das Werkzeug erlaubt es; der Nutzer kann die Bögen bei der Freigabe straffen lassen.
- Die Küstenumrisse sind grobe, geglättete Landmassen. Europa, Afrika und Asien berühren sich (Mittelmeer und Rotes Meer sind zu), damit es keine Abkürzung durch das Mittelmeer gibt.
- Die Häfen tragen die Namen und Kennungen aus dem GDD; Lage und Küsten sind frei gesetzt und bilden keine bestehende Spielkarte nach.

## Offen

- **Freigabe durch den Nutzer anhand dieses Bildes.** Änderungen an Lagen, Küsten oder Bögen ergeben eine Folge-Story; das Bauwerkzeug erhöht dann die Regeldaten-Version.
