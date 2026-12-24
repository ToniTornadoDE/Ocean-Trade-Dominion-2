# Reederei-Identität

> **Status**: Approved (Re-Review vom 2026-11-18, Rest-Blocker danach behoben, vom Nutzer am 2026-11-18 freigegeben)
> **Author**: Nutzer + Claude (`/design-system`)
> **Last Updated**: 2026-12-24 (Nach dem Gründen: belebte Karte und Eröffnungsfahrt; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-10 (Nachzüge aus der UX-Spec `einstieg.md`: Titel „Deine Reederei“ (EI-UX-OQ-4), Namensfeld als Ausnahme vom Daumenbereich nach E7 und Tupfen unter `daumen_oben` (EI-UX-OQ-5); Entscheidung des Nutzers 2026-12-10); zuvor 2026-12-08 (Nachzüge aus der UX-Spec `spielstand.md`: SL4, SP4; Entscheidung des Nutzers 2026-12-08); zuvor 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: A1, I1); zuvor 2026-11-22 (veraltete Vorläufig-Vermerke bereinigt, Gate-Check Technical Setup Lauf 2); zuvor 2026-11-22 (Status-Zellen „Designed“ auf Approved; zuvor 2026-11-21)
> **Last Verified**: 2026-11-17
> **Implements Pillar**: Säule 5 (Meine Reederei)

## Summary

Reederei-Identität lässt den Spieler vor der ersten Welt seine Reederei gründen: einen eigenen Namen und eine von sieben Hausfarben. Der Heimathafen ist im MVP fest Hamburg. Die Werte stehen danach fest, liegen als kleiner Abschnitt im Simulationszustand und färben und benennen Netz, Bogenkopf und Logbuch.

> **Quick reference** — Layer: `Presentation` · Priority: `MVP` · Key deps: `Simulationskern, Weltdaten, Spielstand, Karte und Netzdarstellung`

## Overview

Reederei-Identität macht aus Besitzer 1 die Reederei des Spielers. Vor der neuen Welt legt der Spieler auf einem Gründungsblatt zwei Dinge fest: einen eigenen Reedereinamen und eine Hausfarbe aus den sieben Werten der Art Bible. Der Heimathafen ist im MVP fest Hamburg. Alle drei Werte stehen danach für diese Welt fest. Das System schreibt sie einmal bei der Anlage der Welt in einen eigenen Abschnitt des Simulationszustands. Danach bietet es nur noch eine Lesesicht an: Die Karte malt das eigene Netz in der Hausfarbe, Investitionen und Netzstile baut den Startzustand am Heimathafen, die KI-Reederei weicht der Heimatregion des Spielers aus, und Oberfläche und Logbuch zeigen den Namen. Es gibt keine Kommandos, keine Zufallszüge und keine Änderung im laufenden Spiel. Ohne dieses System wäre das Netz eine namenlose Minze-Linie; mit ihm sagt die Karte auf einen Blick: Das ist meine Reederei. Farbe und Name erfüllen Säule 5 nicht allein, das leistet das Netz selbst. Sie machen das Netz aber als meines lesbar.

## Detailed Design

### Core Rules

**Gründung**

1. Reederei-Identität gilt nur für Besitzer 1, den Spieler. Name und Flagge der KI-Reederei regelt deren GDD (`ki_name`).
2. Neu angelegt wird eine Welt nur über das Gründungsblatt; ein Import bringt eine fertige Welt ohne Blatt (Spielstand Regel 16). Den Platz im Ablauf legt Einstieg fest. Das Blatt öffnet in drei Fällen:
   - Spielstand meldet „leer“ (erster Start): Das Blatt folgt direkt, ohne Abbrechen. Unter „Reederei gründen“ steht der Link „Spielstand importieren“ (Einstieg, Edge Case Umzug).
   - Der Spieler wählt bei einer gültigen Welt „neue Welt“: Das Blatt folgt sofort, noch vor jeder Bestätigung.
   - Spielstand steht in „Laden gescheitert“ (beide Plätze ungültig, „Bitte aktualisieren“ oder Migration gescheitert): Einstieg zeigt zuerst die Meldung von Spielstand mit Export. Erst wenn der Spieler dort „neue Welt“ wählt, öffnet das Blatt.

   Weitere Wege gibt es nicht. Nach einem gescheiterten Schreiben öffnet das Blatt erst nach einem Neuladen wieder, und zwar über einen dieser drei Fälle (Edge Case „Schreiben scheitert“).

   Das Blatt zeigt drei Dinge:
   - ein Namensfeld, leer, mit dem Platzhalter „Name der Reederei“ und dem Zähler „n / 24“;
   - die sieben Farbtupfen der Liste `hausfarben`, Minze ist vorausgewählt;
   - den Heimathafen als Text, nicht wählbar, dazu den Satz „Name und Farbe gelten für diese Welt und lassen sich später nicht ändern.“
3. Name: Er wird nach der Formel `name_normalisiert` aufbereitet und ist gültig nach `name_gueltig` (Formulas): 1 bis 24 Zeichen, erlaubt sind lateinische Buchstaben, Ziffern, Leerzeichen und `. - & ' ’`, mindestens ein Buchstabe oder eine Ziffer, und er darf keinem `ki_name` gleichen. Unerlaubte Zeichen nimmt das Feld nicht an. Ab 24 Zeichen nimmt es nichts mehr an.
   - **Namensvergleich** (Nutzerentscheidung 2026-12-14): Jeder Vergleich eines Reedereinamens mit einem anderen Namen, auch mit `ki_name`, läuft über die Vergleichsform `name_vergleich` (Formulas). Sie gleicht Groß- und Kleinschreibung und ß/ss an und faltet den typografischen Apostroph `’` (U+2019) auf den geraden `'` (U+0027). „Nordlicht's“ und „Nordlicht’s“ gelten damit als gleich. Angezeigt und gespeichert wird der Name so, wie er eingegeben wurde; die Vergleichsform landet nie im Zustand.
4. Solange der Name ungültig ist, ist „Reederei gründen“ gesperrt. Unter dem Feld steht genau ein Hinweis in dieser Reihenfolge: leer → „Gib deiner Reederei einen Namen.“; ohne Buchstabe oder Ziffer → „Der Name braucht mindestens einen Buchstaben oder eine Ziffer.“; gleich `ki_name` → „So heißt schon eine andere Reederei.“ Der leere Hinweis erscheint erst nach dem ersten Antippen des Felds.
5. Hausfarbe: Ein Tipp auf einen Tupfen wählt ihn, es ist immer genau einer gewählt. Gespeichert wird der Schlüssel (`minze`, `blattgruen`, `himmel`, `kornblume`, `violett`, `orchidee`, `rose`), nie der Hex-Wert. Die Hex-Werte stehen in den Darstellungsdaten nach der Art Bible.
6. Heimathafen: Im MVP gilt der Regeldaten-Wert `spieler_heimathafen` = 1 (Hamburg, Klasse A). Bei der Gründung kopiert das System ihn in den Zustand. Eine spätere Regeldaten-Version mit anderem Wert ändert eine bestehende Welt nicht.
7. „Reederei gründen“ prüft den Namen und hält Name, Schlüssel und Heimathafen als Gründungsparameter bereit. Danach gilt der Ablauf von Spielstand (Regel 1, AC-14):
   - Ersetzt die neue Welt eine bestehende oder steht Spielstand in „Laden gescheitert“, folgt der Bestätigungsstreifen „Neue Welt“ von Spielstand im Sheet, kein Dialog, mit Hinweis, dem Eintrag „Diese Welt zuerst exportieren“ und Bestätigung (Entscheidungs-Oberfläche Regel 7; UX-Spec `spielstand.md`, SP4, Entscheidung des Nutzers 2026-12-08). Erst die Bestätigung beansprucht die neue Generation und schreibt den Startzustand mit dem Abschnitt `identitaet` in beide Plätze. Bricht der Spieler im Streifen ab, kehrt er mit seinen Eingaben auf das Blatt zurück; beide Plätze bleiben bytegleich.
   - Bei leerem Speicher gilt der Tipp auf „Reederei gründen“ als Bestätigung, weil nichts ersetzt wird.
   - Abbrechen auf dem Blatt verwirft die Eingabe. Plätze und Generation bleiben unverändert, und der vorherige Zustand gilt wieder (Gegründet mit der alten Welt oder Laden gescheitert). Nach der Bestätigung gibt es kein Abbrechen mehr.
   - Scheitert das Schreiben nach der Bestätigung, gilt der Edge Case „Schreiben scheitert“.

**Zustand**

8. Bei der Anlage der Welt legt das System als Erstes den Abschnitt `identitaet` (Version 1) an, mit den Feldern `name` (Text), `hausfarbe` (Text) und `heimathafen` (Ganzzahl). Danach liest Investitionen und Netzstile den Heimathafen für Regel 15 und die KI-Reederei die Heimatregion für Regel 2.
9. Der Abschnitt ändert sich nach der Anlage nie. Es gibt kein Kommando, keinen Zufallszug und kein geplantes Ereignis. Er zählt zur Prüfsumme des Simulationszustands. Zwischenstand, Fork der Prognose und Kontrollverlauf kopieren ihn unverändert. Abschnitt und Lesesicht laufen headless und deterministisch, auch im Golden-Run; nur das Gründungsblatt ist UI.
10. Lesesicht `identitaet_lesen()` mit diesen Feldern: `name`, `hausfarbe_schluessel`, `hausfarbe_hex` (aus den Darstellungsdaten), `heimathafen`, `heimatregion` (aus den Weltdaten). Die Sicht liest nur und gibt nie eine veränderbare Referenz heraus.

### States and Transitions

| Zustand | Bedeutung | Übergang |
| ---- | ---- | ---- |
| Ohne Welt | Spielstand meldet „leer“; die Lesesicht ist leer | Einstieg öffnet das Blatt → Gründung; Import → Gegründet mit den Werten des Imports (Spielstand Regel 16) |
| Laden gescheitert | Zustand von Spielstand: Plätze ungültig, neuerer Stand oder Migration gescheitert. Die Lesesicht ist leer, nichts wird geschrieben, Export ist möglich (Spielstand AC-36) | „neue Welt“ in der Meldung von Spielstand → Gründung; Neuladen oder Update → Spielstand lädt erneut |
| Gründung | Blatt offen, Eingabe läuft | „Reederei gründen“ bei gültigem Namen → bei leerem Speicher sofort, sonst nach der Bestätigung im Bestätigungsstreifen von Spielstand → Gegründet, sobald beide Plätze bestätigt sind; Abbrechen im Streifen → Gründung; Abbrechen → vorheriger Zustand (Gegründet mit alter Welt oder Laden gescheitert; bei leerem Speicher gibt es kein Abbrechen); Schreibfehler nach der Bestätigung → Schreiben gescheitert. Bei L10 (IndexedDB fehlt, Einstieg Edge Cases) → Gegründet ohne Platzbestätigung; der Abschnitt lebt nur im Arbeitsspeicher. |
| Gegründet | Abschnitt steht, nur Lesen | „neue Welt“ → Gründung (Blatt vor der Bestätigung, Regel 2); Import → Gegründet mit den Werten des Imports |
| Schreiben gescheitert | Generation schon gestiegen; Sheet „Speichern nicht möglich“ von Spielstand (SP4), nach „Verstanden“ das Hinweisband beim Einstieg. Die Lesesicht ist leer, die Eingaben sind verworfen | Kein Bedienelement öffnet das Blatt. Neuladen → Spielstand lädt, und sein Ergebnis führt nach Ohne Welt, Gegründet oder Laden gescheitert |

### Interactions with Other Systems

| System | Richtung | Daten | Besitzer der Schnittstelle |
| ---- | ---- | ---- | ---- |
| Weltdaten | liest | Hafen 1, `name_key`, Region des Hafens | Weltdaten |
| Darstellungsdaten (Art Bible) | liest | Hex je Schlüssel in `hausfarben` | Reederei-Identität (Liste), Art Bible (Werte) |
| KI-Reederei | liest | `ki_name` für die Namensprüfung; liefert die Heimatregion von Besitzer 1 | KI-Reederei (`ki_name`), Reederei-Identität (Heimatregion) |
| Investitionen und Netzstile | liefert | Heimathafen bei der Anlage (Regel 15) | Reederei-Identität |
| Karte und Netzdarstellung | liefert | `hausfarbe_hex` für eigene Routen, Ringe, Marken; ohne Wert Minze | Reederei-Identität |
| Entscheidungs-Oberfläche | liefert | Name und Hausfarben-Kennung im Bogenkopf | Reederei-Identität |
| Zeitraffer, Rückkehr, Logbuch | liefert | Name, wo das Logbuch die Reederei nennt | Reederei-Identität |
| Spielstand | liefert | Abschnitt `identitaet` beim Sichern und Laden, Migration ab Version 1 | Spielstand (Format), Reederei-Identität (Inhalt) |
| Einstieg | liest / liefert | öffnet das Blatt im Ablauf und empfängt die Gründungsparameter | Einstieg (Ablauf), Reederei-Identität (Blatt) |
| Prognose, Nachweis | indirekt | kopieren den Abschnitt im Fork und im Kontrollverlauf | Simulationskern |

**Technisches Risiko:** Die Bildschirmtastatur für das Namensfeld im Godot-Web-Build ist auf iPhone und Android ungeprüft, und die Engine-Referenz deckt sie nicht ab. Vor dem Bau prüft ein kleiner Spike Eingabe, Umlaute und das automatische `’` von iOS.

**Abweichung von der Art Bible:** Zum Einstieg heißt es dort „Einer zeigt, nichts wird abgefragt.“ Das Gründungsblatt fragt trotzdem ab, laut Entscheidung des Nutzers vom 2026-11-17. Der Nachzug steht in Cross-References.

## Formulas

Alle Formeln laufen nur auf dem Gründungsblatt. Sie gehören nicht zu Klasse A und berühren den Zustand nicht. Den Zustand berührt nur ihr Ergebnis, der Name, und der wird einmal geschrieben (Regel 8).

### Eingabe beim Tippen

The `name_live` formula is defined as:

`name_live(alt, z) = alt + z`, wenn `erlaubt(z)` ∧ ¬(z = Leerzeichen ∧ (alt leer ∨ alt endet auf Leerzeichen)) ∧ `laenge(alt) < name_max`; sonst `alt`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| alt | Text | 0 bis `name_max` Zeichen | calculated | bisheriger Feldinhalt |
| z | Zeichen | ein Unicode-Codepunkt | Eingabe | neu getipptes Zeichen; ein Einfügen läuft Zeichen für Zeichen durch die Formel |
| erlaubt(z) | bool | — | constant | wahr für Buchstaben (Kategorie L*) aus Basis-Latein, Latin-1-Ergänzung und Latin Extended-A (U+0000 bis U+017F), für kombinierende Akzente U+0300 bis U+036F, für die Ziffern 0 bis 9, für das Leerzeichen U+0020 und für `. - & ' ’` (U+002E, U+002D, U+0026, U+0027, U+2019); nur lateinische Schrift, weil das MVP nur deutsch ist (Entscheidung des Nutzers) |
| laenge | int | 0 bis `name_max` | calculated | Unicode-Codepunkte nach NFC |
| name_max | int | 16 bis 32, Start 24 | data file | Höchstlänge |

**Output Range:** 0 bis `name_max` Zeichen. Es gibt kein führendes und kein doppeltes Leerzeichen. Ein Leerzeichen am Ende ist erlaubt, damit ein zweites Wort beginnen kann (Entscheidung des Nutzers).
**Example:** `alt` „Nordlicht“ und z = Leerzeichen ergibt „Nordlicht “ (10). Mit einem zweiten Leerzeichen bleibt „Nordlicht “. 30 eingefügte Zeichen ergeben die ersten 24 erlaubten.

### Normalisieren beim Gründen

The `name_normalisiert` formula is defined as:

`name_normalisiert(e) = rechts_kuerzen(NFC(e))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| e | Text | Ergebnis von `name_live` | calculated | Feldinhalt beim Tipp auf „Reederei gründen“ |

**Output Range:** 0 bis `name_max` Zeichen, ohne Leerzeichen am Rand. NFC macht eine Zeichenkette nie länger, als sie war.
**Example:** „Nordlicht “ wird „Nordlicht“ (9); e + U+0301 wird é (1).

### Gültigkeit

The `name_gueltig` formula is defined as:

`name_gueltig(n) = 1 ≤ laenge(n) ≤ name_max ∧ ∃ Buchstabe oder Ziffer im Sinne von erlaubt(z) in n ∧ ∀ k ∈ ki_namen: name_vergleich(n) ≠ name_vergleich(name_normalisiert(k))`

`name_vergleich(n) = casefold(apostroph_falten(n))` (Nutzerentscheidung 2026-12-14)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| n | Text | Ergebnis von `name_normalisiert` | calculated | Kandidat |
| ki_namen | Liste Text | MVP 1 Eintrag („Südkreuz“) | data file (KI-Reederei, `ki_name`) | Namen aller KI-Besitzer |
| casefold | Funktion | — | constant | volles Unicode-Casefolding; „SÜDKREUZ“ und „südkreuz“ sind gleich, ebenso „ß“ und „ss“ |
| apostroph_falten | Funktion | — | constant | ersetzt jedes `’` (U+2019) durch `'` (U+0027); alle anderen Zeichen bleiben (Nutzerentscheidung 2026-12-14) |
| name_vergleich | Text | — | calculated | Vergleichsform; nur für Vergleiche, nie gespeichert oder angezeigt (Nutzerentscheidung 2026-12-14) |

**Output Range:** wahr oder falsch. Ist es falsch, ist „Reederei gründen“ gesperrt, und der Hinweis folgt Regel 4.
**Example:** „Müller & Söhne“ → wahr. „---“ → falsch (keine Buchstaben oder Ziffern). „SÜDKREUZ“ → falsch (gleicht der KI). `name_vergleich`(„Nordlicht's“) = `name_vergleich`(„Nordlicht’s“) = „nordlicht's“ (Nutzerentscheidung 2026-12-14).

**Grenzen geprüft:** Bei `name_max` 16 passen typische Namen gerade noch, bei 32 kürzt der Bogenkopf öfter (UI Requirements). Bei 0 wäre keine Gründung möglich, deshalb verlangt die Ladeprüfung der Regeldaten mindestens 16.

## Edge Cases

**Gründung**

- **If der Spieler zweimal schnell auf „Reederei gründen“ tippt**: Der erste Tipp sperrt den Knopf mit der Aufschrift „Wird gegründet …“, bis Spielstand beide Plätze bestätigt hat oder das Schreiben scheitert. Es entsteht genau eine Welt.
- **If das Schreiben der neuen Welt nach der Bestätigung scheitert** (Spielstand, Edge Case „neue Welt angelegt“, AC-15): Das Spiel zeigt beim Einstieg das Sheet „Speichern nicht möglich“ von Spielstand (Entscheidungs-Oberfläche Regel 7; UX-Spec `spielstand.md`, SP4, Entscheidung des Nutzers 2026-12-08), und das Journal hat 0 Einträge. Die Generation ist schon gestiegen; die alte Welt ist nicht mehr zurückzuholen, auch wenn nur ein Platz geschrieben wurde. Deshalb steht das Export-Angebot vor der Bestätigung. Nach „Verstanden“ bleibt das Hinweisband stehen (Spielstand, UI Requirements). Dieses System steht dann in „Schreiben gescheitert“: Die Lesesicht ist leer, die Eingaben sind verworfen, und es gibt keinen Weg zum Blatt, weil Spielstand dort nur „Verstanden“ anbietet. Erst ein Neuladen der App führt über das Ladeergebnis von Spielstand zu einem der drei Fälle aus Regel 2. Jeder neue bestätigte Versuch beansprucht eine neue Generation.
- **If die App schließt, während das Blatt offen ist** (vor der Bestätigung): Die Eingabe geht verloren. Beim nächsten Start gilt der vorherige Zustand: Ohne Welt zeigt ein leeres Blatt, eine alte Welt bleibt erhalten.
- **If ein eingefügter Text Zeilenumbrüche, Tabs, Emoji oder nicht-lateinische Buchstaben enthält**: `name_live` lässt diese Zeichen fallen. Der Rest kommt bis `name_max` an.
- **If die Bildschirmtastatur das Blatt verdecken würde**: Das Blatt rückt über die Tastatur, und „Reederei gründen“ bleibt sichtbar (UI Requirements).
- **If der Name nur aus Leerzeichen und Satzzeichen besteht**: `name_gueltig` ist falsch, es erscheint der zweite Hinweis aus Regel 4.
- **If ein Name sich von einem anderen nur im Apostroph unterscheidet** (Nutzerentscheidung 2026-12-14), etwa weil iOS beim Tippen `'` automatisch in `’` umwandelt: Der Vergleich nach `name_vergleich` wertet beide als gleich. Gleicht der Name so einem `ki_name`, ist `name_gueltig` falsch, und der dritte Hinweis aus Regel 4 erscheint. Ist der Name gültig, speichert der Abschnitt `identitaet` genau die eingegebene Form, und alle Leser zeigen sie unverändert, mit dem Apostroph, den der Spieler getippt hat.

**Laden und Versionen**

- **If ein geladener Platz keinen Abschnitt `identitaet` hat**: Das Laden scheitert nach Spielstand Regel 12, es gibt keine Migration (Entscheidung des Nutzers).
- **If der geladene Name leer ist oder mehr als 32 Codepunkte hat** (die Obergrenze der Spanne von `name_max`): Der Abschnitt gilt als beschädigt, und das Laden scheitert. Andere Abweichungen, etwa ein Name über einem später gesenkten `name_max` oder ein Name gleich einem später geänderten `ki_name`, nimmt das Laden an. Die Prüfung beim Laden ist bewusst lockerer als die beim Gründen, damit Regeldaten-Updates keine bestehende Welt brechen.
- **If `hausfarbe` einen Schlüssel trägt, den die Darstellungsdaten nicht mehr kennen**: Der Schlüssel bleibt im Zustand, sodass die Prüfsumme unverändert bleibt. Die Lesesicht liefert den Hex-Wert von Minze `#40D0B0`, ohne Hinweis, wie Karte AC-20.
- **If eine Regeldaten-Version den Hafen `heimathafen` entfernt** (Weltdaten, „entfernte Kennung“): Die Kennung bleibt im Zustand. Die Lesesicht liefert `heimatregion` leer und für den Heimathafen den Text „—“. Investitionen liest den Heimathafen nur bei der Anlage und ist nicht betroffen. Wie die KI mit leerer Heimatregion umgeht, regelt ihr GDD (KI-Reederei, Edge Cases).
- **If `spieler_heimathafen` in einer neuen Regeldaten-Version wechselt**: Bestehende Welten behalten ihren Heimathafen (Regel 6), nur neue Welten nehmen den neuen.
- **If eine importierte Welt eine andere Identität trägt**: Die Werte des Imports gelten vollständig. Nach Rückfrage ersetzt der Import die bisherige Welt, wie Spielstand es regelt.

**Zusammenspiel**

- **If `spieler_heimathafen` in der Region von `ki_heimathafen` läge**: Die Ersatzregel der KI greift (KI-Reederei Regel 2). Im MVP kommt das nicht vor, weil Hamburg in Region 1 liegt und Santos in Region 3.
- **If die Lesesicht vor der Anlage der Welt gelesen wird** (Zustand Ohne Welt): Sie ist leer. Die Karte zeichnet dann nichts Eigenes, und wo eine Farbe gebraucht wird, gilt Minze.

## Dependencies

**Upstream (dieses System liest)**

| System | Art | Schnittstelle | Status | Gegenseite nennt 18 |
| ---- | ---- | ---- | ---- | ---- |
| Simulationskern | hart | Anlage der Welt mit Gründungsparametern; Abschnitt `identitaet` im Zustand und in der Prüfsumme (Regel 26) | Approved | ja: Regel 26 nennt die Anlage von `identitaet` vor Investitionen, die Schnittstellentabelle nennt dieses System (Nachzug 2026-11-21 ausgeführt) |
| Weltdaten | hart | Hafen `spieler_heimathafen`, seine Region, `name_key` | Approved | ja |
| Spielstand | hart | Abschnitt `identitaet` sichern, laden, Regel 12 | Approved | ja |
| Karte und Netzdarstellung | hart | Kartenfläche hinter dem Gründungsblatt, Heimathafen hervorgehoben | Approved | ja |
| KI-Reederei | weich | `ki_name` für `name_gueltig`; ohne ihn entfällt die Prüfung auf Gleichheit | Approved | ja |

**Downstream (liest dieses System)**

| System | Art | Schnittstelle | Status |
| ---- | ---- | ---- | ---- |
| Karte und Netzdarstellung | weich | `hausfarbe_hex`; ohne ihn Minze | Approved |
| Investitionen und Netzstile | weich | `heimathafen` bei der Anlage (Regel 15, AC-22) | Approved |
| KI-Reederei | weich | `heimatregion` von Besitzer 1 (Regel 2, AC-42) | Approved; leere Heimatregion geregelt (K5) |
| Entscheidungs-Oberfläche | weich | `name`, Hausfarben-Kennung im Bogenkopf | Approved |
| Zeitraffer, Rückkehr, Logbuch | weich | `name` | Approved |
| Einstieg | hart | öffnet das Gründungsblatt im Ablauf, empfängt die Gründungsparameter | Approved |
| Flagge (23), Plakate (24), Monetarisierung (28) | hart | Erweiterungspunkt: weitere Felder im Abschnitt `identitaet` ab Version 2 | Alpha |

**Systemindex Zeile 18:** „Simulationskern, Weltdaten, Spielstand, Karte und Netzdarstellung; weich: KI-Reederei“.

## Visual/Audio Requirements

- **Blatt:** Das Gründungsblatt ist Knochenweiß `#ECE4D4` mit Petrol-Text, wie die Textkarte des Einstiegs (Art Bible, Abschnitt 2). Dahinter liegt die Karte, abgedeckt wie beim Einstieg. Hamburg trägt den offenen Knochenweiß-Führungsring.
- **Tupfen:** sieben Kreise mit 40 dp Durchmesser, jeder mit einem Petrol-Rand von 2 dp (Art Bible: kein direkter Kontakt zwischen Hausfarbe und Knochenweiß). Der gewählte Tupfen bekommt einen Knochenweiß-Ring von 3 dp und einen weiteren Petrol-Ring von 2 dp, dazu ein Petrol-Häkchen. Den Farbnamen zeigt die Zeile „Hausfarbe: Minze“. So ist die Auswahl nie allein an der Farbe erkennbar.
- **Hinweise unter dem Feld:** Petrol-Text mit einem Strich in Küstenlinie `#648084`. Zinnober und Messing kommen nie vor, beide sind laut Art Bible reserviert.
- **Hausfarben-Kennung** (für Leser wie den Bogenkopf): ein senkrechter Strich von 4 × 22 dp in Hausfarbe auf Petrol, mit Petrol-Rand. Eine Fläche in Hausfarbe gibt es im MVP nicht, sie bleibt dem Plakat vorbehalten.
- **Nach dem Gründen:** Die Karte zeigt die Startlinie sofort in Hausfarbe. Sie wird nicht gezeichnet, und es gibt weder Glühen noch Pulsieren (Karte und Netzdarstellung, Visual Requirements). Die Karte ist dabei belebt, und Einstieg beginnt von dort die Eröffnungsfahrt (Karte und Netzdarstellung, Regeln 17 bis 21) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).
- **Audio:** keines im MVP, Audio ist System 26 in Alpha.

## Game Feel

- Ein Tipp auf einen Tupfen oder eine Zeicheneingabe zeigt seine Wirkung innerhalb von 100 ms. Ring, Häkchen, Zähler und Hinweis wechseln ohne Animation.
- Das Blatt gleitet in 200 ms von unten herein (ease-out). Bei offener Tastatur folgt es ihr ohne eigene Verzögerung.
- „Reederei gründen“: Der Knopf wechselt sofort zu „Wird gegründet …“. Nach der Bestätigung durch Spielstand gleitet das Blatt in 250 ms ab, und die Abdeckung blendet gleichzeitig aus. Danach übernimmt Einstieg.
- Gefühlsziel: ruhig und endgültig wie eine Unterschrift. Es gibt kein Konfetti und keinen Jubel.

## UI Requirements

- **Größe:** Das Blatt passt bei 390 × 844 ohne Scrollen. Bei offener Tastatur scrollt es, und der Knopf „Reederei gründen“ bleibt sichtbar über der Tastatur.
- **Reihenfolge von oben:** Titel „Deine Reederei“ (UX-Spec `einstieg.md`, EI-UX-OQ-4, Entscheidung des Nutzers 2026-12-10), Namensfeld mit Zähler, Hinweiszeile, Hausfarbe, Heimathafen, Satz zur Endgültigkeit, Knopf. Der Knopf liegt in der Daumenzone, 48 dp hoch, über die volle Breite; gibt es „Abbrechen“, teilen sich beide die Knopfzeile (siehe Abbrechen). Das Namensfeld liegt über `daumen_oben` und gilt als Ausnahme vom Daumenbereich (Entscheidungs-Oberfläche Regel 1), weil beim Tippen die Tastatur den Daumenbereich belegt (`interaction-patterns.md` E7; Entscheidungs-Oberfläche Regel 13); das Blatt ist so hoch, dass die Tupfenreihe unter `daumen_oben` liegt, mit Maßen je Gerät in der UX-Spec `einstieg.md`, Layout Zones (EI-UX-OQ-5, Entscheidung des Nutzers 2026-12-10).
- **Trefferflächen:** Jeder Tupfen hat mindestens 48 × 48 dp. Das Namensfeld öffnet die Tastatur mit Großschreibung am Wortanfang und ohne Autokorrektur.
- **Abbrechen:** als Knopf „Abbrechen“ links in der Knopfzeile unter `daumen_oben`, „Reederei gründen“ rechts, nicht oben rechts (UX-Spec `spielstand.md`, SL4, Entscheidung des Nutzers 2026-12-08). Er steht da, wenn es eine alte Welt gibt oder Spielstand in „Laden gescheitert“ steht. Bei leerem Speicher (erster Start) gibt es kein Abbrechen. Andere Fälle gibt es nicht; nach einem gescheiterten Schreiben öffnet das Blatt erst nach einem Neuladen.
- **Anzeige des Namens bei anderen Systemen:** einzeilig, bei Platzmangel am Ende mit „…“ gekürzt. Den vollen Namen zeigt das Spielstand-Menü als Kopfzeile. Wo genau, entscheiden Entscheidungs-Oberfläche und Logbuch.
- **Texte:** alle über Textschlüssel (Weltdaten Regel 7), etwa `identitaet.titel`.

## Cross-References

| Dieses GDD | Anderes Dokument | Stelle | Was | Status |
| ---- | ---- | ---- | ---- | ---- |
| Regel 6, 8 | `design/gdd/investitionen-und-netzstile.md` | Regel 15, Edge Case „keinen Heimathafen“, Dependencies, Cross-References, AC-22, Open Questions | Heimathafen endgültig aus `identitaet` (MVP Hamburg); „vorläufig“ und „nicht entworfen“ streichen | Nachzug eingetragen 2026-11-21 (Investitionen: Edge Case, Dependencies, Cross-References, AC-22, Open Questions) |
| Regel 8, Edge Cases | `design/gdd/ki-reederei.md` | Dependencies, Edge Case „Heimathafen des Spielers in der Region von `ki_heimathafen`“, AC-42 | Heimatregion endgültig; Status „vorhanden“; Verhalten bei leerer Heimatregion festlegen | eingetragen 2026-11-21 (KI-Reederei: Dependencies Approved, Edge Cases mit leerer Heimatregion, AC-42, AC-49) |
| Regel 3, Formel `name_gueltig` | `design/gdd/ki-reederei.md` | `ki_name` (Klasse B) | Ein Spielername darf `ki_name` nicht gleichen; KI weiß davon nichts | vorhanden |
| Regel 10 | `design/gdd/karte-und-netzdarstellung.md` | Interactions, Dependencies („kein GDD“), AC-20 | liest `hausfarbe_hex`; Status Approved | Nachzug eingetragen 2026-11-21 (Karte: Dependencies Approved, Abgleich-Satz; AC-20 bleibt als Rückfall Minze) |
| Regel 8, 9 | `design/gdd/simulationskern.md` | Regel 26, Anlage der Welt | Gründungsparameter an die Anlage; Identität legt ihren Abschnitt vor Investitionen an | Nachzug eingetragen 2026-11-21 (Kern Regel 26) |
| Regel 8, Edge Cases | `design/gdd/spielstand.md` | Regel 12, Interactions | Abschnitt `identitaet` Version 1; fehlender Abschnitt lässt das Laden scheitern | Nachzug eingetragen 2026-11-21 |
| Regel 2, 7, States and Transitions | `design/gdd/spielstand.md` | Regel 1 und 16, States „Laden gescheitert“, Edge Case „neue Welt angelegt“, AC-14, AC-15, AC-36 | Blatt vor der Bestätigung; erst die Bestätigung im Bestätigungsstreifen „Neue Welt“ beansprucht die Generation (SP4); Schreibfehler → „Speichern nicht möglich“ beim Einstieg, Zustand Schreiben gescheitert, danach nur Neuladen; aus „Laden gescheitert“ öffnet das Blatt nur über „neue Welt“; Import ohne Blatt | abgeglichen 2026-11-18, keine Änderung an Spielstand nötig: 18 verlangt nach dem Fehler keine Aktion außer „Verstanden“ und Neuladen |
| Regel 6 | `design/gdd/weltdaten.md` | Interactions, Cross-References („offen“) | liest Hafen und Region; Status wird „vorhanden“ | Nachzug eingetragen 2026-11-21 (Weltdaten: Cross-References) |
| Regel 5, Visual | `design/art/art-bible.md` | Hausfarben-Palette; Abschnitt 2, Einstieg | Schlüssel für die sieben Werte; das Blatt fragt ab, obwohl die Art Bible zum Einstieg „nichts wird abgefragt“ sagt (Entscheidung des Nutzers, 2026-11-17) | Nachzug: Satz um „außer der Gründung“ ergänzen |
| Regel 2, UI | Einstieg (19) | Ablauf | öffnet das Blatt bei leerem Speicher, nach „neue Welt“ bei gültiger Welt und aus der Meldung „Laden gescheitert“; nach einem gescheiterten Schreiben kein Blatt bis zum Neuladen | Approved |
| Interactions | Entscheidungs-Oberfläche (17) | Bogenkopf | Name und Kennung 4 × 22 dp | Approved |
| Interactions | Zeitraffer, Rückkehr, Logbuch (16) | Logbuch | Name | Approved |
| Overview | `design/gdd/game-concept.md` | Säule 5, MVP-Punkt Identität | Farbe, Name, Heimathafen; Flagge nach dem MVP | vorhanden |

## Acceptance Criteria

**Fixtures:** `RI-Daten` sind Regeldaten wie die Weltdaten, mit `spieler_heimathafen` 1, `name_max` 24, `hausfarben` [minze, blattgruen, himmel, kornblume, violett, orchidee, rose] und `ki_name` „Südkreuz“. `FS` ist der Fake-Speicher aus Spielstand.

### Logic (automatisiert, `tests/unit/reederei_identitaet/`)

- **AC-1** (Regel 2, 5) **GIVEN** `RI-Daten` und einen leeren `FS`, **WHEN** das Blatt öffnet, **THEN** ist das Namensfeld leer, der Zähler zeigt „0 / 24“, genau ein Tupfen ist gewählt (`minze`), der Heimathafen-Text lautet „Hamburg“, „Reederei gründen“ ist gesperrt, und es steht kein Hinweis da. Nach dem Antippen des Felds und einem Fokuswechsel ohne Eingabe steht „Gib deiner Reederei einen Namen.“ da.
- **AC-2** (Formel `name_live`) **GIVEN** `name_max` 24, **WHEN** die Formel rechnet, **THEN** gilt: "" + Leerzeichen → ""; "Nordlicht" + Leerzeichen → "Nordlicht "; "Nordlicht " + Leerzeichen → "Nordlicht "; "A" + 🚢 → "A"; "A" + Zeilenumbruch → "A"; "A" + „Ж“ → "A"; "A" + „ł“ → "Ał"; 24 Zeichen + „x“ → unverändert; 30 eingefügte „a“ → 24 „a“.
- **AC-3** (Formel `name_normalisiert`) **WHEN** sie rechnet, **THEN** gilt "Nordlicht " → "Nordlicht" (9) und „e“ + U+0301 → „é“ (Länge 1).
- **AC-4** (Formel `name_gueltig`) **WHEN** sie rechnet, **THEN** ist sie falsch für "", "---", „SÜDKREUZ“ und „südkreuz“ und wahr für „Müller & Söhne“ und einen Namen mit genau 24 Zeichen. Mit `name_max` 16 ist sie für einen Namen mit 17 Zeichen falsch.
- **AC-5** (Regel 4) **GIVEN** das offene Blatt, **WHEN** der Name „---“ und danach „südkreuz“ ist, **THEN** steht genau ein Hinweis da: zuerst „Der Name braucht mindestens einen Buchstaben oder eine Ziffer.“, danach „So heißt schon eine andere Reederei.“ Der Knopf ist in beiden Fällen gesperrt.
- **AC-8** (Regel 6) **GIVEN** eine Welt, gegründet mit Regeldaten-Version 1 (`spieler_heimathafen` 1), **WHEN** sie mit Version 2 und `spieler_heimathafen` 3 geladen wird, **THEN** ist `heimathafen` 1. Eine neue Welt unter Version 2 hat dagegen `heimathafen` 3.
- **AC-9** (Regel 10) **GIVEN** eine Welt mit `violett`, **WHEN** `identitaet_lesen()` gelesen wird, **THEN** gilt: `hausfarbe_hex` `#B884F0`, `heimathafen` 1, `heimatregion` 1. Ein Schreibversuch auf das Ergebnis lässt die Prüfsumme des Zustands unverändert.
- **AC-10** (Edge Case Farbe) **GIVEN** einen geladenen Abschnitt mit `hausfarbe` „gold“, **WHEN** gelesen wird, **THEN** gilt: `hausfarbe_hex` `#40D0B0`, im Zustand bleibt „gold“ stehen, und die Prüfsumme gleicht der vor dem Laden.
- **AC-11** (Edge Cases Laden) **GIVEN** drei Plätze in `FS`, **WHEN** jeder geladen wird, **THEN** scheitert das Laden ohne Abschnitt `identitaet` und mit leerem Namen oder einem Namen von 33 Codepunkten; mit einem Namen von 30 Codepunkten lädt die Welt.
- **AC-22** (Regel 3 Namensvergleich, Formel `name_vergleich`, Edge Case Apostroph; Nutzerentscheidung 2026-12-14) **GIVEN** `RI-Daten` mit `ki_name` „Nordlicht's“ (gerader Apostroph U+0027), **WHEN** `name_gueltig` für „Nordlicht’s“ (U+2019) und für „NORDLICHT’S“ rechnet, **THEN** ist sie in beiden Fällen falsch. **GIVEN** `RI-Daten` mit `ki_name` „Südkreuz“ und die Gründung mit „Nordlicht’s“ (U+2019), **WHEN** die Welt entsteht und `identitaet_lesen()` gelesen wird, **THEN** enthalten Abschnitt und Lesesicht „Nordlicht’s“ mit U+2019, nicht mit U+0027. Außerdem gilt `name_vergleich`(„Straße“) = `name_vergleich`(„STRASSE“).
- **AC-12** (Edge Case Hafen entfernt) **GIVEN** eine Welt mit `heimathafen` 1 und eine Regeldaten-Version ohne Hafen 1, **WHEN** gelesen wird, **THEN** gilt: `heimatregion` leer, der Heimathafen-Text ist „—“, und `heimathafen` im Zustand bleibt 1.

### Integration (automatisiert, `tests/integration/reederei_identitaet/`)

- **AC-6** (Regel 1, 6, 8; erfüllt Investitionen und Netzstile AC-22 für Besitzer 1) **GIVEN** `RI-Daten` und die Gründung mit „Nordlicht“ und `violett`, **WHEN** die Welt bei +0 entsteht, **THEN** ist der Abschnitt `identitaet` (Version 1) {name „Nordlicht“, hausfarbe „violett“, heimathafen 1}. Besitzer 1 hat Region 1 erschlossen und die Linie [1, 2], Besitzer 2 den Heimathafen 5. Die Lesesicht kennt keine Identität für Besitzer 2.
- **AC-7** (Regel 9) **GIVEN** die Welt aus AC-6 nach 7 Spieltagen mit Eingriffen, **WHEN** Zwischenstand, Fork der Prognose und ein Kontrollverlauf gelesen werden, **THEN** ist der Abschnitt in allen dreien bytegleich zu dem bei +0. Kein Kommando im Log berührt ihn.
- **AC-13** (Regel 7, Edge Cases Gründung) **GIVEN** eine Welt in `FS`, **WHEN** der Spieler „neue Welt“ wählt und auf dem Blatt abbricht, **THEN** sind beide Plätze bytegleich und die Generation unverändert. **WHEN** er gründet und im Bestätigungsstreifen „Neue Welt“ von Spielstand abbricht, **THEN** steht das Blatt mit seinen Eingaben wieder da, beide Plätze sind bytegleich, und die Generation ist unverändert. **WHEN** er zweimal innerhalb von 50 ms auf „Reederei gründen“ tippt und dann bestätigt, **THEN** erscheint der Bestätigungsstreifen genau einmal, und die Generation steigt genau um 1. **WHEN** `FS` das Schreiben nach der Bestätigung scheitern lässt, **THEN** zeigt der Einstieg „Speichern nicht möglich“, und das Journal hat 0 Einträge. Nach „Verstanden“ ist die Lesesicht leer, und kein Bedienelement öffnet das Blatt. Nach dem Neuladen öffnet das Blatt nur so, wie es das Ladeergebnis von Spielstand nach Regel 2 vorgibt.
- **AC-14** (Edge Case Import) **GIVEN** eine Welt „Nordlicht“ und einen Import „Südwind“ mit `himmel`, **WHEN** der Import bestätigt wird, **THEN** liefert die Lesesicht „Südwind“ und `#58B0F0`.

### Visual und UI (Screenshot in `production/qa/evidence/`, Web-Build bei 390 × 844)

- **AC-15** (Visual) **GIVEN** das offene Blatt, **WHEN** ein Screenshot entsteht, **THEN** sind alle Elemente ohne Scrollen sichtbar. Zwischen jedem Tupfen und dem Knochenweiß liegt ein Ring aus `#0C3440` von mindestens 2 dp. Der gewählte Tupfen trägt einen Häkchen-Pixel in `#0C3440`, und die Zeile zeigt den Farbnamen. Auf dem Blatt kommt kein Pixel in Zinnober oder Messing vor.
- **AC-16** (Visual, mit Karte) **GIVEN** die Gründung mit `violett`, **WHEN** die Karte erscheint, **THEN** hat der Mittelpixel der Startlinie [1, 2] den Wert `#B884F0`.
- **AC-17** (UI, manuell auf dem Referenzgerät) **GIVEN** das Blatt auf iPhone und Android, **WHEN** das Namensfeld angetippt wird, **THEN** öffnet sich die Tastatur, Umlaute und `’` kommen an, und „Reederei gründen“ liegt vollständig über der Tastatur.
- **AC-18** (Game Feel, Frame-Protokoll) **WHEN** ein Tupfen angetippt wird, **THEN** wechselt der Ring nach höchstens 100 ms. Das Blatt braucht zum Hereingleiten 200 ms und zum Abgleiten 250 ms, je ±1 Frame.
- **AC-19** (UI) **GIVEN** einen leeren `FS`, **WHEN** das Blatt offen ist, **THEN** fehlt „Abbrechen“. **GIVEN** eine bestehende Welt nach „neue Welt“ oder einen Stand in „Laden gescheitert“ nach „neue Welt“, **THEN** steht „Abbrechen“ links in der Knopfzeile, „Reederei gründen“ rechts (SL4).
- **AC-20** (Integration, Regel 2, States „Laden gescheitert“; erfüllt Spielstand AC-36 für dieses System) **GIVEN** `FS` mit zwei ungültigen Plätzen, und in einem zweiten Lauf mit einem Platz, dessen Abschnitt `identitaet` eine höhere Version als der Build trägt, **WHEN** das Spiel startet, **THEN** öffnet das Blatt nicht, Einstieg zeigt die Meldung von Spielstand, der Export gelingt, die Lesesicht ist leer, und beide Plätze bleiben bytegleich. **WHEN** der Spieler dort „neue Welt“ wählt, **THEN** öffnet das Blatt mit „Abbrechen“; Abbrechen führt zur Meldung zurück, und beide Plätze bleiben bytegleich.
- **AC-21** (Integration, Regel 2, Ohne Welt) **GIVEN** einen leeren `FS`, **WHEN** ein gültiger Block mit „Südwind“ und `himmel` importiert wird, **THEN** öffnet kein Blatt, und die Lesesicht liefert „Südwind“ und `#58B0F0`.

## Open Questions

| # | Frage | Wer | Bis wann |
| ---- | ---- | ---- | ---- |
| 1 | Funktioniert die Bildschirmtastatur im Godot-Web-Build auf iPhone und Android, mit Eingabe, Umlauten und `’`? Wenn nicht: Ersatz über ein HTML-Eingabefeld per JavaScriptBridge? | technical-director, godot-specialist | Spike vor dem Bau des Blatts |
| 2 | Heimathafen-Wahl ab Alpha: Welche Häfen stehen zur Wahl, und wie werden die Regionen ausgeglichen? | game-designer, economy-designer | Alpha-Entscheidung nach dem MVP-Test |
| 3 | Flagge und Emblem als Felder ab Version 2 des Abschnitts | art-director (Flagge, 23) | GDD Flagge |
| 4 | Name im Export: Testende teilen Spielstände, also sehen Auswertende den Namen. Braucht es einen Hinweis? | producer | vor dem 14-Tage-Test |
| 5 | ~~Wie verhält sich die KI, wenn die Heimatregion von Besitzer 1 leer ist?~~ — erledigt 2026-11-21 (KI-Reederei, Edge Cases) | KI-Reederei-GDD | erledigt |
