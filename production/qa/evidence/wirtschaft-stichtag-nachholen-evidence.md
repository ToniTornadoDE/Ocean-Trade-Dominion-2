# Messprotokoll: nachgeholte Stichtage (Story wirtschaft/029, TR-wirtschaft-004)

Stand: 2026-12-19. Status: **Gerätemessung nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.** Der Headless-Teil liegt vor; die Tabelle für das Zielgerät (iPhone, Web-Build, Messbau-Preset) bleibt leer, es gibt keine Gerätewerte.

Regeln: ADR-0008 §7 (Werte unter 10 ms im Safari-Tab sind „nicht gemessen“; Headless-Zeiten sind nur Regressionshinweise, Desktop-Werte sind kein Beleg), ADR-0001 Entscheidung 3 und Revisionsklausel „Messung an Prüfpunkt A“. Dieser Bericht nennt **keinen Grenzwert** für Stichtage, weil keine ADR einen setzt; `c_max_us` (Klasse B, 2000 µs) ist die Schranke je Ereignis des Kerns.

## 1. Headless-Vorversuch (Regressionshinweis, kein Abnahmewert)

Test: `tests/integration/wirtschaft/wirtschaft_messung_stichtage_nachholen_test.gd`, Zeile `MESSUNG stichtag 101 Tage`.

Aufbau: echter Kern mit den produktiven Fachsystemen (Spielstart-Weg über `HostSysteme` und `HostStart`), Messbau an, Sonde `EreignisKostenSonde` mit der Wanduhr (`Time.get_ticks_usec`) als Uhr, Klasse-B-Werte aus Datei. Zwei Konten (Besitzer 1 und 2), je eine Linie und ein Schiff. Die Fake-Uhr springt 101 Tage (8 726 400 s), die Rückfrage wird mit „Ja“ beantwortet, der Kern rechnet bis Live.

| Lauf | Ereignisse `stichtag` | Summe `stichtag` | Maximum `stichtag` | Wanduhr Nachholen gesamt | Bilder |
|---|---|---|---|---|---|
| 1 | 404 (202 je Konto) | 165 866 µs | 2 006 µs | 42 924 731 µs | 4 484 |
| 2 | 404 (202 je Konto) | 162 780 µs | 677 µs | 41 555 844 µs | 4 371 |

Einordnung:
- Die Maxima streuen stark (2 006 µs gegen 677 µs, ein Ausreißer über `c_max_us` = 2 000 µs im ersten Lauf). Das ist ein Desktop-Wert ohne Aussagekraft für das Gerät; es gibt keinen Befund und keinen Teilungsvorschlag.
- Die Wanduhr von rund 42 s umfasst **alle** Ereignisarten der Fachsysteme in 101 Tagen (Fracht, Abfahrten, Ankünfte), nicht nur `stichtag`. Die „reine Rechenzeit der Stichtage“ ist die Summe der Art `stichtag` (rund 0,16 s auf diesem Rechner).
- Einzelne Ereignisse unter 10 ms gelten im Safari-Tab als nicht gemessen; nur das Aggregat (Anzahl, Summe, Maximum) wird berichtet.
- Abweichung zu „Flotten aus `SZ`“: Der Vorversuch nutzt je Konto eine Linie mit einem Schiff aus den echten Systemen, nicht die `SZ`-Dichte. Die Dichte für die Gerätemessung steht in D5 der Messliste.
- Maschine und Last: Godot 4.7.2 headless, Linux-Entwicklungsrechner, nicht als Referenz erfasst.

## 2. Messung am Zielgerät (offen)

Vorbedingung: Messbau-Preset (Feature-Tag `messbau`, `testbau` aus), Messbau-Steuerung des Hosts liefert die Ausgabe der Sonde; Gerät in derselben Sitzung wie `simulationskern/044`.

| Feld | Wert |
|---|---|
| Gerät | offen |
| Build | offen |
| Datum | offen |
| Zahl der Stichtage (Soll 202 je Konto, Konten 1 und 2) | offen |
| Summe der Kosten `stichtag` | offen |
| Maximum der Kosten je `stichtag` (Soll unter `c_max_us`) | offen |
| Reine Rechenzeit insgesamt | offen |

## 3. Vorschlag an den technical-director

Offen bis zur Gerätemessung. Der Bericht schlägt nach der Messung einen Wert zur Entscheidung vor; vorher gibt es keine Datengrundlage. Überschreitet ein Stichtag `c_max_us`, teilt Wirtschaft nicht auf Verdacht; der Befund geht an den technical-director (Revisionsklausel ADR-0001).
