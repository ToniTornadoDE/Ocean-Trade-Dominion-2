# Evidence: Zeitraffer im echten Spiel (Stories 011 bis 014 und 016)

Stand 2026-12-23. Web-Bau „Spieler“ aus Commit 0d2bd4e2, Chromium headless über Playwright, 390 × 844, Faktor 1,
Software-Grafik. Neue Welt mit der Linie Hamburg – Rotterdam, 14 h Abwesenheit durch eine vorgestellte Uhr. Kein iPhone.
Während der Aufnahmen liefen fremde Testläufe auf demselben Rechner (Last 4 bis 12 bei 4 Kernen).

| Datei in `zeitraffer-host-2026-12-23/` | Story, Kriterium | Inhalt |
|---|---|---|
| `zr-lauf.png` | 011, AC-16 | Lauf bei 15:24 (Mitte: 15:21): Streifen 56 dp, „14 h“, Etikett am Läufer, zwei Ankunftspunkte nur über dem Läufer, Karte ohne Namen, Marken, Frachtpunkte und Prognose |
| `zr-bildzeiten.json` | 011, AC-35 | Bildzeiten über 12 s ab Spielstart, je zwei Läufe bei Faktor 1 und 3 |
| `zr-012-ziehen-zoomen-tippen.png` | 012, AC-14 | Oben: Zoomen mit zwei Fingern im Lauf, die Übersicht bleibt. Unten: Tipp auf den Ort der Leiste beendet den Lauf |
| `zr-012-reduzierte-bewegung.png` | 012, AC-15 | Alle gezeigten Bilder vom Ende des Ladens bis zum Halbblatt: kein Streifen |
| `zr-013-ende-folge.png`, `zr-013-zeitstempel.json` | 013, AC-17 | Ende des Laufs bis zum Halbblatt, ms ab dem letzten Bild des Laufs |
| `zr-013-nach-3000-ms.png` | 013, AC-17; 014, AC-18 | Etwa 3 s nach dem Lauf-Ende: Kerbe, Eintrag und Knopf |
| `zr-014-hochgezogen-logbuch-neu.png` | 014, AC-21 | Halbblatt hochgezogen: Logbuch mit „Neu“ |
| `zr-016-logbuch-alle.png`, `zr-016-logbuch-karte-getippt.png` | 016, AC-26 | Aus der Nahsicht geöffnetes Logbuch; nach dem Tipp auf die Ergebniskarte steht es halb hoch, die Karte zeigt die Bahn in der Übersicht |

## Nachtrag vom selben Tag: Tippen und Scrollen, Nahsicht, erstes Bild

Web-Bau „Spieler“ aus Commit 6214c030 mit den Änderungen, die den Commits dieses Nachtrags entsprechen; Last 20 bis 24.

| Datei in `zeitraffer-host-2026-12-23/` | Story, Kriterium | Inhalt |
|---|---|---|
| `zr-016-scrollen-ab-der-karte.png` | 016, AC-26 | 390 × 568, Touch: Beide Wischer beginnen auf der Ergebniskarte. Die Liste scrollt, das Logbuch bleibt in voller Höhe (Griff bei 98). Ein kurzer Tipp stellt es halb hoch (Griff bei 320) |
| `zr-016-nahsicht-nach-der-bahn.png` | 016, AC-26 | Nahsicht, Bahn, volles Logbuch, nach dem Schließen wieder dieselbe Nahsicht |
| `zr-011-erstes-bild-des-laufs.png` | 011, AC-16 | Zwei Aufnahmen vom Laden bis in den Lauf: Schon das erste Bild des Laufs hat keine Hafennamen |

Nur im Test belegt (`blatt_wischen_test.gd`, `bahn_zeigen_test.gd`): Ziehen am Halbblatt meldet keine Bahn, und ein Fenster, das
hinter dem vollen Logbuch fertig wird, zeigt seine Folge erst nach dem Schließen.

## Zeiten am Ende des Laufs (AC-17)

| Lauf | Streifen weg, spätestens | Halbblatt steht |
|---|---|---|
| Stand 0d2bd4e2 | 133 ms | 1 983 ms |
| Stand vor 0d2bd4e2, geringere Last | 150 ms | 1 817 ms |
| derselbe Stand, Last 11 | 517 ms | 3 100 ms |

Gemessen ab dem letzten Bild, das den Lauf noch zeigt; die Werte sind auf den Abstand der Bilder genau (100 bis 330 ms). In
den ersten beiden Läufen ging der Lauf über „Netz holt auf“ zu Ende (Regel 10). Der dritte Lauf ist überlastet: Zwischen
zwei Bildern lagen bis zu 780 ms.

## Bildzeiten (AC-35, nur Teilbeleg)

Kein Lauf hält 33 ms je Bild. Bei Faktor 1 lag der Median bei 24 und 53 ms, das längste Bild bei 368 und 815 ms; bei Faktor 3
lag der Median über 360 ms. Software-Grafik und fremde Last bestimmen diese Werte. Sie sagen nichts über das Referenzgerät;
das ist nicht gemessen.

## Grenzen

- AC-16 nennt acht Ankünfte und ein Ereignis. Die Welt hatte zwei Ankünfte bis zur Mitte. Acht Ankünfte mit Klammer zeigt die
  Belegszene `story-011-lauf-streifen-und-karte-im-lauf/zr-lauf-web.png`, dort ohne echte Karte.
- Nicht geprüft: Vorleser, iPhone.

## Nachprüfung der Belege von 013, 014 und 016 (2026-12-23)

Neuer Web-Bau mit dem Stand von `b6472966`, im Browser neben die Bilder dieses Tages gelegt: Rückkehr-Halbblatt, hochgezogenes
Logbuch, gezeigte Bahn, volles Logbuch und die wiederhergestellte Nahansicht sehen unverändert aus. Die Belege gelten weiter,
nichts wurde neu aufgenommen.
