# Spielstand

> **Status**: Approved (Blocker des Re-Reviews vom 2026-11-13 behoben, vom Nutzer am 2026-11-13 freigegeben; Empfehlungen offen); Nachzug UX-Review 2026-12-09
> **Author**: Nutzer + Agenten
> **Last Updated**: 2026-12-24 (Regel 4, Edge Case und AC-46: Gründungszeit mit Vorlauf; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-23 (Formel `platz_frist_abgelaufen`: Die Frist zählt ab der Übergabe an den Speicher, Entscheidung des Nutzers, TD-001); zuvor 2026-12-22 (Folgeänderung aus ADR-Nachtrag 88ef0cfa, ADR-0002 §19: Satz zum geladenen Import in Regel 17; keine neue Regel); zuvor 2026-12-11 (Nachzug ADR-Ergänzungen vor Accepted, Entscheidungen des Nutzers 2026-12-11: Auslöser „Speichern nicht möglich“ um das zweimal gescheiterte Beanspruchen der Generation erweitert in Edge Case „IndexedDB nicht verfügbar“ und UI Requirements (ADR-0002 §17); Vorbehalt zum bytegleichen Block in Regel 5 und Test-Seam für die Fake-Uhr in AC-38; Meldung „Einträge fehlen“ in UI Requirements und AC-40 (ADR-0002 §18)); zuvor 2026-12-10 (Nachzug UX-Spec `einstieg.md`, Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14): Solange keine Welt angelegt oder geladen ist, bewirkt ein Tipp auf ein Hinweisband nichts; Ergänzung in Regel 18 und UI Requirements, Meldungen); zuvor 2026-12-09 (Sicherungszeit: gleiche Zeit ohne „älter“, Wert 0 nach Formatmigration als „unbekannt“, Ersetzen übernimmt die Sicherungszeit des Blocks, in Regeln 4, 16, 17, Edge Cases, Fixtures, AC-25, AC-29, AC-31 (SP-OQ-8); Neuladen und Meldung nach gescheitertem Ersetzen in Edge Cases und AC-32 (SP-OQ-11); Dateiname des Rohexports in Regel 15 und AC-27 (SP-OQ-12); keine Stand-Zeile ohne Speicher in UI Requirements, Sperre ohne Speicher in AC-34 (SP-OQ-9); Entscheidungen des Nutzers 2026-12-09); zuvor am selben Tag (Nachzug UX-Review `design/ux/spielstand.md`: Feld „Sicherungszeit“ im Platzkopf und „älter“ nach Sicherungszeit in Regeln 4 und 16, Edge Cases, AC-03, AC-29 (UR10, SP-OQ-8); Menü ohne Speicher mit gesperrtem Export, Import und Neue Welt in Edge Cases und UI Requirements (UR15, SP-OQ-9); Entscheidungen des Nutzers 2026-12-09); zuvor 2026-12-08 (Regel 2: Geräte-Einstellungen gehören nicht zum Spielstand, Entscheidungs-Oberfläche Regel 24; zuvor am selben Tag: Nachzüge aus den UX-Specs `spielstand.md` und `hauptbildschirm.md`: W1, SP1 bis SP4, SL1 bis SL3, SZ1, SP-OQ-3; Entscheidungen des Nutzers 2026-12-06 und 2026-12-08); zuvor 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-22 (Befund der 8-Tage-Nachprüfung aus Spike 3 nachgetragen; Status-Zellen „Designed“ auf Approved; zuvor 2026-11-21 (Nachzüge Zeitraffer, Prognose, Reederei-Identität; Cross-GDD-Review K2))
> **Last Verified**: 2026-11-13
> **Implements Pillar**: Säule 4 (Kurzer Besuch, volle Wirkung), Säule 3 (Jeder Eingriff zeigt sich)

## Summary

Spielstand legt die ganze Welt verlustfrei und versioniert auf dem Gerät ab: zwei abwechselnd geschriebene Plätze und ein Journal in IndexedDB, in einem eigenen Binärformat, das keine Zahl verfälscht. Der Spieler merkt davon nur, dass das Netz nach geschlossenem Tab, Neustart oder langer Pause dort weiterläuft, wo es war, dass der Nachweis ein Neuladen übersteht und dass der Stand per Export und Import vom Safari-Tab in die Home-Screen-App umzieht. Ohne Spielstand gäbe es keine Säule 4: Abwesenheit kostet nie Substanz.

> **Quick reference** — Layer: `Foundation` · Priority: `MVP` · Key deps: `Simulationskern`

## Overview

Spielstand ist die Speicherschicht von Ocean Trade Dominion. Es übernimmt die Zustandsabschnitte, die der Simulationskern von den Systemen sammelt, dazu Seed, Kommando-Log und Verwaltungsdaten, und legt sie verlustfrei und versioniert auf dem Gerät ab. Im Web-Build liegt alles in einer eigenen IndexedDB-Datenbank, headless und in Tests in einem Fake-Speicher. Den Aufbau aus zwei Plätzen, Journal und Generation gibt Simulationskern Regel 26 vor. Dieses GDD legt fest, wann gesichert wird, wie der Block kodiert ist, wie beim Laden geprüft und migriert wird, wie Export und Import als portabler Block funktionieren und über welche Bildschirme die Lade- und Speichermeldungen des Kerns den Spieler erreichen. Am Spielzustand rechnet Spielstand nichts; was ein System ablegt, bestimmt das System selbst.

Spieler bemerken den Spielstand kaum. Sie merken nur, dass das Netz nach einem geschlossenen Tab, einem Neustart oder einer langen Pause dort weiterläuft, wo es war, und dass der Nachweis eines Eingriffs ein Neuladen übersteht. Sichtbar wird er an drei Stellen: am Hinweis im Safari-Tab, dass Dauerspiel die Installation braucht, an Export und Import, mit denen der Stand vom Tab in die Home-Screen-App wandert, und an Meldungen, wenn das Sichern scheitert. Ohne ihn bräche Säule 4: Abwesenheit kostet nie Substanz.

## Detailed Design

### Core Rules

**Speicher**

1. Je Speicher gibt es eine Welt. Eine neue Welt ersetzt die alte nur nach ausdrücklicher Bestätigung. Wählt der Spieler „Neue Welt“, öffnet zuerst das Gründungsblatt von Reederei-Identität; danach folgt der Bestätigungsstreifen, über dem der Eintrag „Diese Welt zuerst exportieren“ den Export anbietet (Regel 15; UX-Spec `spielstand.md`, SP3, Entscheidung des Nutzers 2026-12-08). Die Abschnitte `messung` und `einstieg` werden in den ersten Platz der neuen Welt übernommen (Test-Messung, Edge Cases; Einstieg Regel 12).
2. Spielstand ist der Host-Speicher, den Simulationskern Regel 26 verlangt: zwei Plätze, ein Anhänge-Journal und die kleinen Einträge für Generation, `zuletzt_aktiv` und die Zielzeit eines endenden Fensters. Im Web-Build liegen sie in einer eigenen IndexedDB-Datenbank, getrennt von Godots `/userfs`; headless und in Tests tritt ein Fake-Speicher mit derselben Schnittstelle an ihre Stelle. Die Datenbank hat drei Stores: `klein` (Generation, `zuletzt_aktiv`, Zielzeit), `journal` und `plaetze`; `journal` und `plaetze` tragen je eine Wächterkopie der beanspruchten Generation. Das Beanspruchen der Generation beim Laden schreibt in einer Transaktion über alle drei Stores den Generationseintrag und beide Kopien; jede andere Transaktion umfasst genau einen Store. IndexedDB reiht Lese-Schreib-Transaktionen nur bei überlappendem Umfang ein (W3C IndexedDB 3.0, §2.7.2), ein Platzschreiben hält so nie einen Journal-Eintrag auf. Der Fake-Speicher kann jedes Schreiben verzögern, scheitern lassen oder nie beantworten und reiht Transaktionen ebenso ein. Wie Plätze, Journal und Generation zusammenwirken, regelt allein Regel 26; dieses GDD wiederholt es nicht. Geräte-Einstellungen gehören nicht zum Spielstand: Den Schalter Bewegung („Darstellung“) hält die Entscheidungs-Oberfläche in einem eigenen Geräte-Speicher (Entscheidungs-Oberfläche Regel 24). Er steht nicht im Export und nicht in der Welt-Datei, und „Neue Welt“ und Import lassen ihn unverändert.
3. Spielstand meldet ein Schreiben erst als bestätigt, wenn die Transaktion `oncomplete` meldet, und als gescheitert bei `onerror` oder `onabort`. Jeder Platz wird in einer eigenen Transaktion geschrieben. Jede Transaktion auf `plaetze` oder `journal` liest zuerst die Wächterkopie ihres Stores, jede Transaktion auf `klein` den Generationseintrag im selben Store; ist der gelesene Wert höher als die eigene Generation, bricht Spielstand ab, ohne zu schreiben, und geht nach Gesperrt mit „woanders geöffnet“. Das gilt für Plätze, Journal-Einträge, das Löschen nach Regel 9, `zuletzt_aktiv` und die Zielzeit eines endenden Fensters. Das Beanspruchen bleibt die einzige Transaktion über mehrere Stores.

**Format**

4. Ein Platz ist ein Block im kanonischen Binärformat. Er beginnt mit einem Kopf: Kennung `LWSS` (4 Byte), danach Formatversion, Schema-Version, Regeldaten-Version, Generation, `journal_basis`, Sicherungsnummer, Spielzeit, Sicherungszeit, Gründungszeit, Länge, Datenprüfsumme und Anzahl der Abschnitte, jedes Feld als int64 in 8 Byte Little Endian. Die Sicherungszeit ist die Zeit, zu der der Platz gebaut wurde, in Unix-Sekunden nach der Geräteuhr; nur beim Ersetzen nach Regel 17 übernimmt der Platz die Sicherungszeit des Blocks. Sie dient nur dem Vergleich beim Import (Regel 16); welcher Platz beim Laden gilt, entscheidet weiter Regel 11 (UX-Spec `spielstand.md`, UR10, Entscheidung des Nutzers 2026-12-09). Das Feld steht direkt nach der Spielzeit. Ein Platz älterer Formatversion ohne dieses Feld erhält bei der Formatmigration die Sicherungszeit 0; das Spiel zeigt sie als „unbekannt“ an (Entscheidung des Nutzers 2026-12-09). Die Gründungszeit ist die Spielzeit, zu der die Welt gegründet wurde (Unix-Sekunden wie die Spielzeit); sie entsteht bei der Gründung, ändert sich danach nie und kommt beim Ersetzen nach Regel 17 aus dem Block. Sie ist die Gründungssekunde `t_g` der Welt und liegt um den Vorlauf vor dem Zeitpunkt der Bestätigung (Simulationskern, States and Transitions); die angezeigte Dauer zählt die erste Fahrt also mit und beginnt mit den Startwerten bei 2 h 42 min (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Angezeigt wird die Spielzeit immer als Dauer seit der Gründung, also Spielzeit minus Gründungszeit, zum Beispiel „3 Tage 4 h“. Ein Platz älterer Formatversion ohne dieses Feld erhält bei der Formatmigration die Gründungszeit 0; beim ersten Laden rechnet das Spiel sie einmal aus Welt-Seed und Ereignisplanung zurück und schreibt sie mit der nächsten Sicherung. Gelingt das nicht eindeutig, bleibt sie 0, und die Dauer steht als „unbekannt“ (Entscheidung des Nutzers 2026-12-22). Danach folgen die Abschnitte, aufsteigend nach Schlüssel in UTF-8-Byte-Reihenfolge, jeder mit Schlüssel (als Text-Wert), Version und Länge (je int64) und dem Inhalt als Wert nach Regel 5.
5. Systeme liefern ihren Abschnitt als Wertbaum aus fünf Arten. Spielstand kodiert jeden Wert als Typmarke von 1 Byte und Inhalt: 0 Ganzzahl (int64, 8 Byte Little Endian), 1 Text (Länge, dann UTF-8), 2 Bytes (Länge, dann Inhalt), 3 Liste (Anzahl, dann die Werte), 4 Tabelle (Anzahl, dann Paare aus Schlüssel und Wert). Längen und Anzahlen sind int64 in 8 Byte. Eine Tabelle hat entweder nur Ganzzahl- oder nur Text-Schlüssel; Ganzzahlen sortieren aufsteigend mit Vorzeichen, Texte nach UTF-8-Bytes. Gemischte Schlüssel oder ein Fließkommawert lassen das Kodieren scheitern; das gilt als gescheitertes Platzschreiben (Regel 10), und der Host protokolliert System und Schlüssel lokal. Fließkomma gibt es im Zustand nicht (Simulationskern Regel 7). Derselbe Zustand ergibt so auf jedem Gerät einen bytegleichen Block, sofern die Kopffelder einschließlich der Sicherungszeit gleich sind; die Kodierung von Wertbaum und Abschnitten hängt nicht von Gerät oder Uhr ab. Kein Wert verliert Bits, auch nicht über 2^53.
6. Neben den Abschnitten der Systeme enthält ein Platz fünf eigene: `log` (Regel 14), `verwaltung` mit den Verwaltungsdaten aus Regel 26, `messung` für die Test-Messung, `einstieg` für den Fortschritt des Einstiegs und `logbuch` für die Zeilen des Logbuchs. `verwaltung`, `messung`, `einstieg` und `logbuch` gehören nicht zur Prüfsumme des Simulationszustands, wohl aber zur Datenprüfsumme des Platzes. In `verwaltung` liegt unter dem Schlüssel `prognose` mit eigener Version die Ablage der Prognose. Den Inhalt von `messung` legt das GDD Test-Messung fest, den von `einstieg` das GDD Einstieg (Regel 12), den von `logbuch` das GDD Zeitraffer, Rückkehr, Logbuch (Regel 18) und den von `prognose` das GDD Prognose (Regel 13). Die Schlüssel `log`, `verwaltung`, `messung`, `einstieg` und `logbuch` sind reserviert; meldet ein System einen davon an, scheitert der Build (Nachzug Zeitraffer und Prognose, 2026-11-21).

**Sichern**

7. Ein voller Platz wird an diesen Sicherungspunkten geschrieben:
   - im Nachholen alle `nachhol_sicherung_s` Wanduhrsekunden (Simulationskern, Edge Cases) und am Ende des Nachholens;
   - in Live bei sichtbarem Tab, sobald seit der letzten bestätigten Platzsicherung `platz_takt_s` Wanduhrsekunden vergangen sind oder `journal_platz_max` Journal-Einträge noch in keinem bestätigten Platz stehen, je nachdem, was zuerst eintritt;
   - beim Verstecken des Tabs als zusätzlicher Versuch. Er wird nicht vorab als Sicherung gezählt, weil er auf dem Referenzgerät meist nicht ankommt (Spike 3: 8 von 74 bei `visibilitychange`, 0 von 68 bei `pagehide`). Wird er doch bestätigt, gilt er wie jeder bestätigte Platz: „nicht gesichert“ endet, `t_platz_ok` wird gesetzt, und er zählt für Regel 9.
8. Gesichert wird nur am Ereignisrand und nur, wenn kein Journal-Eintrag offen ist. Geschrieben wird immer der Platz mit der niedrigeren Sicherungsnummer, ein ungültiger Platz zuerst. Es ist höchstens eine Platztransaktion zur Zeit offen, auch nach Ablauf von `platz_frist_ms`. Ein Sicherungspunkt während einer offenen Platztransaktion kommt in keine Warteschlange; `platz_faellig` prüft am nächsten Ereignisrand erneut, im Nachholen ebenso. Die neue Sicherungsnummer ist die höchste gültige plus 1, ein ungültiger Platz zählt dabei als 0.
9. Journal-Einträge entfallen nach Regel 26 erst, wenn beide Plätze sie enthalten und beide Schreibvorgänge bestätigt sind.
10. Scheitert ein Platzschreiben, bleibt der andere Platz erhalten, das Spiel läuft weiter, und der Status „nicht gesichert“ gilt bis zum nächsten bestätigten Platz. Kommt nach `platz_frist_ms` sichtbarer Zeit keine Antwort (Formel `platz_frist_abgelaufen`), gilt ebenfalls „nicht gesichert“. Die Transaktion bleibt offen, und Spielstand öffnet keine zweite, weil IndexedDB sie ohnehin dahinter einreihen würde (W3C IndexedDB 3.0, §2.7.2). Meldet die alte Transaktion später `oncomplete`, ist der Platz vollständig und gültig, und „nicht gesichert“ endet; meldet sie `onerror` oder `onabort`, geht der nächste Versuch auf denselben Platz. Journal-Einträge laufen währenddessen weiter (Regel 2). Der nächste Versuch folgt am nächsten Sicherungspunkt nach Regel 7.

**Laden**

11. Laden läuft in dieser festen Reihenfolge (ADR-0002 Abschnitt 9): (1) Der Lader der Weltdaten prüft die Regeldaten der Klasse A und B gemeinsam. Ist Klasse A ungültig, endet das Laden; nichts wird geschrieben, auch keine Generation. (2) Generation beanspruchen (Regel 26). (3) Beide Plätze lesen, je Platz Kennung, Formatversion, Länge und Datenprüfsumme prüfen und den gültigen Platz mit der höchsten Sicherungsnummer wählen (bei gleicher Nummer gilt die höhere Generation, bei gleicher Generation Platz A). (4) Kopf und Kodierung migrieren (Formatmigration), vor allen Abschnitten. (5) Die Abschnitte nach Regel 12 auf einer Kopie prüfen und migrieren; scheitert einer, scheitert das Laden. (6) Die Journal-Einträge nach Regel 26 lesen und an den Kern anhängen. Sie wirken hier noch nicht. (7) Der Kern übernimmt den Zustand; was bei anderen Regeldaten als beim Sichern gilt, regelt der Simulationskern. (8) Fracht und Nachfrage rechnet den Wegplan je Besitzer neu. (9) Engpass und Grundsätze weist Kais zu, wenn `start_kais` gestiegen ist; das kommt nach dem Wegplan, weil ein Schiff am Kai über Fracht lädt. (10) Der Kern prüft die Invarianten über Systemgrenzen (ADR-0005). (11) Der Kern geht nach Nachholen. Erst jetzt wirken die angehängten Journal-Einträge, jeder an seinem Log-Index und Zeitstempel.
12. Für jeden Abschnitt gilt beim Laden:
    - Version kleiner als im Build: Die Migrationen des Systems laufen Schritt für Schritt von dieser Version bis zur aktuellen.
    - Version größer als im Build: Laden scheitert mit „Bitte aktualisieren“.
    - Abschnitt `messung`, `einstieg` oder `logbuch` fehlt: Er wird leer angelegt, weil er kein Simulationszustand ist. Was leer heißt, legt das besitzende GDD fest (Einstieg Regel 12: `teil1_fertig` und `teil2_fertig` false; Zeitraffer, Rückkehr, Logbuch: keine Zeile).
    - Für den Eintrag `prognose` in `verwaltung` gelten die ersten beiden Punkte wie für einen Abschnitt. Fehlt er, wird er leer angelegt, also ohne Einträge (Prognose Regel 13).
    - Abschnitt eines Systems fehlt: Das System legt seinen Startzustand nur an, wenn seine Migration das für die gespeicherte Schema-Version ausdrücklich vorsieht, etwa bei einem neu hinzugekommenen System; sonst scheitert die Migration. Für `identitaet` sieht Reederei-Identität das nicht vor; ein Platz ohne diesen Abschnitt lädt nicht (Reederei-Identität, Edge Cases).
    - Unbekannter Schlüssel: Laden scheitert wie bei einer größeren Version.
    Scheitert ein einziger Abschnitt, scheitert der ganze Ladevorgang (Simulationskern, Edge Cases).
13. Migrationen laufen auf einer Kopie. Beide Plätze bleiben bytegleich, bis der Kern läuft und die erste Sicherung nach Regel 8 den älteren Platz überschreibt; der ursprüngliche Stand übersteht so mindestens eine Sicherung.

**Log**

14. Im Spielerbetrieb enthält `log` nur die Einträge ab `log_beginn`, dem kleinsten Log-Index, den ein bestehender Zwischenstand oder ein offener Kontrollauftrag noch braucht. Ohne solche ist `log` leer. Mit dem Schalter `log_voll`, gesetzt im Golden-Run und in der CI, bleibt das Log ab Start vollständig. Das Log gehört nicht zur Prüfsumme des Simulationszustands (Simulationskern Regeln 10 und 26); Kürzen ändert sie nicht.

**Export und Import**

15. Export bündelt den neuesten gültigen Platz und genau die Journal-Einträge, die Simulationskern Regel 26 beim Laden wiedergäbe, zu einem Block mit Kennung `LWEX` und eigener Datenprüfsumme: Log-Index hinter dem Log-Ende des Platzes, Generation mindestens seine `journal_basis`, bei gleichem Log-Index nur die höhere Generation, aufsteigend und bis vor den ersten beschädigten Eintrag. Er arbeitet auf den gespeicherten Bytes, und zwar auf denen des zuletzt bestätigten oder geladenen Stands im Speicher des Tabs; so wartet er nie auf eine offene Transaktion. Er braucht weder Regeldaten noch einen laufenden Kern, damit er auch bei beschädigten Spieldaten oder gescheiterter Migration funktioniert. Der Spieler erhält ihn als Datei `otd-JJJJ-MM-TT.otd` (Datum in lokaler Zeit des Geräts) und zusätzlich als Text in Base64 zum Kopieren. Gibt es keinen gültigen Platz, bietet das Spiel einen Rohexport beider Plätze und des Journals an; er heißt `otd-roh-JJJJ-MM-TT.otd`, mit dem Datum wie beim Export (UX-Spec `spielstand.md`, SP-OQ-12, Entscheidung des Nutzers 2026-12-09).
16. Import prüft Kennung, Formatversion und Datenprüfsumme des Blocks und lädt ihn danach wie einen Spielstand (Regeln 11 bis 13) in eine Kopie. Scheitert eines davon, meldet das Spiel den Grund und ändert nichts. Ist der Speicher leer, geht es sofort weiter. Sonst zeigt das Spiel beide Stände mit Spielzeit und Sicherungszeit (Regel 4) und markiert den älteren; älter ist der Stand mit der früheren Sicherungszeit, die Spielzeit entscheidet nicht (UX-Spec `spielstand.md`, UR10, Entscheidung des Nutzers 2026-12-09). Tragen beide Stände dieselbe Sicherungszeit, markiert das Spiel keinen als älter; eine Sicherungszeit 0 zeigt es als „unbekannt“ (Regel 4, Entscheidung des Nutzers 2026-12-09). Das Spiel bietet zuerst den Export des vorhandenen an und ersetzt erst nach Bestätigung.
17. Ersetzen läuft so: Spielstand beansprucht eine neue Generation g und schreibt den Platz aus dem Block mit Generation g und `journal_basis` g nacheinander in beide Plätze, jeweils bestätigt, mit den Sicherungsnummern höchste lokale gültige plus 1 und plus 2 und neu berechneter Datenprüfsumme. Die Sicherungszeit übernehmen beide Plätze aus dem Block, nicht von der Geräteuhr (Regel 4, Entscheidung des Nutzers 2026-12-09). Danach ersetzt eine einzige Transaktion auf `journal` das alte Journal durch die Einträge des Blocks, neu gestempelt mit Generation g, mit unverändertem Log-Index und neu berechneter Datenprüfsumme. Dann lädt das Spiel neu, und Regel 11 gibt die Einträge wieder; so gehen beim Umzug keine Eingriffe verloren. Nach dem Neuladen meldet der Spielstand, dass ein Import geladen ist (Folgeänderung 2026-12-22 aus ADR-Nachtrag 88ef0cfa, ADR-0002 §19). Alte Journal-Einträge haben eine kleinere Generation und werden nach Regel 26 nicht wiedergegeben, auch wenn diese Transaktion scheitert. Ein anderer offener Tab sieht die höhere Generation und meldet „woanders geöffnet“.

**Tab und App**

18. Beim Start prüft Spielstand, ob das Spiel als Home-Screen-App läuft (`display-mode: standalone`). In der App fragt es bei jedem Start `persist()` an, bis die Antwort true ist. Im Safari-Tab zeigt es dauerhaft das Hinweisband „Probe im Browser“ mit dem Weg zu Export und Installation (Art Bible, Speicher-Warnung im Tab). Solange keine Welt angelegt oder geladen ist, bewirkt ein Tipp auf das Band nichts, wie bei jedem Band (UI Requirements, Meldungen; UX-Spec `einstieg.md`, Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14)). Spielen und Eingreifen sind in beiden erlaubt. Tab und App haben getrennte Speicher (Spike 3); der Umzug läuft nur über Export und Import.

**Meldungen**

19. Alle Lade- und Speichermeldungen des Kerns erreichen den Bildschirm über Spielstand. Welche Meldung wo erscheint, steht in UI Requirements; das Layout der Bildschirme beim Laden gehört dem GDD Einstieg.

### States and Transitions

Spielstand hat eigene Zustände neben denen des Kerns. Laden, Nachholen, Live und Pausiert gehören dem Kern; Spielstand bedient ihn darin.

| Zustand | Bedeutung | Übergang |
| ---- | ---- | ---- |
| Lädt | Generation beanspruchen, Plätze lesen, prüfen, migrieren (Regeln 11 bis 13) | → Bereit, wenn der Kern den Stand übernommen hat; → Laden gescheitert bei ungültigen Plätzen, neuerem Stand oder gescheiterter Migration |
| Laden gescheitert | Nichts wird geschrieben, beide Plätze bleiben bytegleich | → Lädt nach Neuladen oder Update; → Bereit nach bestätigter neuer Welt; Export ist möglich |
| Bereit | Wartet auf einen Sicherungspunkt oder einen Auftrag | → Schreibt bei einem Sicherungspunkt (Regel 7); → Exportiert; → Importiert |
| Schreibt | Eine Platztransaktion ist offen (Regel 8) | → Bereit nach Bestätigung oder Scheitern; Scheitern setzt „nicht gesichert“. Ablauf von `platz_frist_ms` setzt „nicht gesichert“, der Zustand bleibt, bis die Transaktion endet (Regel 10); Export und Journal-Einträge bleiben möglich |
| Exportiert | Block aus gespeicherten Bytes bauen und übergeben | → vorheriger Zustand |
| Importiert | Block prüfen, in eine Kopie laden, nach Bestätigung ersetzen (Regeln 16, 17) | → Lädt nach dem Ersetzen; → Bereit ohne Änderung bei Abbruch oder Fehler |
| Gesperrt | „Woanders geöffnet“ (auch nach einem Wächter mit höherer Generation, Regel 3) oder „Sichern hängt“: Spielstand schreibt nichts mehr | → Lädt nur durch Neuladen; Export bleibt möglich |

Journal-Einträge schreibt Spielstand in jedem Zustand außer Laden gescheitert und Gesperrt, sobald der Kern einen verlangt; sie warten nie auf ein laufendes Platzschreiben, weil Plätze und Journal in getrennten Stores liegen (Regel 2).

### Interactions with Other Systems

| System | Bekommt von Spielstand | Gibt an Spielstand |
| ---- | ---- | ---- |
| Simulationskern | Geladener Zustand je Schlüssel, Seed, Log, Journal-Einträge; Bestätigung oder Scheitern jedes Schreibens; Generation | Abschnitte je Schlüssel, Seed, Log ab `log_beginn`, Verwaltungsdaten, Journal-Einträge und kleine Einträge zum Schreiben; Ereignisrand und Zustand; Meldungen (Regel 19) |
| Fachsysteme (Liniennetz und Takt, Fracht und Nachfrage, Schiffe und Reisen, Engpass und Grundsätze, Wirtschaft und Abrechnung, Reederei-Identität, später alle weiteren) | ihren Abschnitt als Wertbaum beim Laden | ihren Abschnitt als Wertbaum mit Version, ihre Migrationen; über den Kern |
| Weltdaten | nichts | Ergebnis der Regeldaten-Prüfung vor dem Laden; bei beschädigten Spieldaten bleibt der Export erreichbar |
| Einstieg | Ladezustand, Meldungen, Tab oder App | Wahl „neue Welt“, Import-Auftrag, Antwort auf die Uhr-Rückfrage |
| Test-Messung | Abschnitt `messung` beim Laden; Ereignisse „neue Welt bereit“ (Bereit nach bestätigter neuer Welt) und „Import geladen“ als Besuchsbeginn (Test-Messung Regel 3) | Abschnitt `messung` zum Sichern |
| Prognose | Eintrag `prognose` in `verwaltung` beim Laden | Ablage mit Version zum Sichern (Prognose Regel 13) |
| Zeitraffer, Rückkehr, Logbuch | Abschnitt `logbuch` beim Laden; Status „nicht gesichert“ | Abschnitt `logbuch` zum Sichern (Zeitraffer Regel 18) |
| Push (Alpha) | offen | offen |

## Formulas

Alle Formeln rechnen in Ganzzahlen. Werte mit der Markierung „vorläufig“ sind nicht gemessen; „Messgröße“ heißt, dass eine Zahl erst mit echten Systemen entsteht und hier bewusst nicht geschätzt wird. Weil dieses GDD keinen Abschnitt Tuning Knobs hat (`workflow: standard`), stehen sichere Spannen und die Folgen falscher Werte bei den Variablen. Werte aus `data file` sind Klasse B im Sinne des Simulationskerns: Sie liegen außerhalb der Regeldaten-Version und ändern weder Zustand noch Prüfsumme. Formeln vorgeschlagen von `systems-designer`, Entscheidungen des Nutzers vom 2026-11-13.

Die Formel `platz_faellig` lautet:

`platz_faellig = sichtbar ∧ live ∧ ¬eintrag_offen ∧ ¬schreibt ∧ ( max(0, t_uhr − t_platz_ok) ≥ platz_takt_s ∨ journal_ungesichert ≥ journal_platz_max )`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `sichtbar`, `live`, `eintrag_offen`, `schreibt` | bool | 0 oder 1 | calculated | Tab sichtbar, Kern in Live, ein Journal-Eintrag ist offen, eine Platztransaktion ist offen (Regel 8) |
| `t_uhr` | int | 0 bis 2^33−1 | calculated | Wanduhr des Hosts in Sekunden |
| `t_platz_ok` | int | 0 bis 2^33−1 | calculated | Wanduhr bei der Bestätigung der letzten Platzsicherung; versteckte Zeit zählt mit, damit nach der Rückkehr sofort gesichert wird |
| `platz_takt_s` | int | 120, vorläufig; sichere Spanne 30 bis 300 | data file | Takt der Platzsicherung in Live. Zu hoch: Ein Absturz kostet mehr Nachrechnen, Zwischenstände müssen öfter aus dem Journal neu entstehen. Zu niedrig: Schreiblast, jeder Platz wird ganz geschrieben. Untergrenze `nachhol_sicherung_s` (30), Obergrenze `besuch_pause_s` (300), beide geschätzt |
| `journal_platz_max` | int | 8, vorläufig; sichere Spanne 2 bis 64 | data file | Spielerkommandos ohne bestätigten Platz bis zur Sicherung. Zu hoch: längere Wiedergabe beim Laden, Einträge bleiben länger liegen (Regel 9). Zu niedrig: fast ein Platz je Kommando, bei 1 genau einer |
| `journal_ungesichert` | int | 0 bis `journal_platz_max` + `k_schreiben` | calculated | Angenommene Spielerkommandos mit Log-Index über dem Log-Ende des zuletzt bestätigten Platzes |

**Output Range:** wahr oder falsch. Die Prüfung läuft an jedem Ereignisrand in Live; ein nach Regel 8 entfallener Sicherungspunkt wird so am nächsten Rand erneut geprüft. Springt die Wanduhr zurück, liefert `max(0, …)` 0, und nur das Journal löst aus. Eingriffe gehen bei einem Absturz nie verloren, weil sie im Journal stehen; ein Absturz kostet nur Nachrechnen ab dem Platz und Fortschritt von Kontrollverläufen.
**Example:** 130 s seit dem letzten Platz und 3 offene Kommandos: wahr durch den Takt. 20 s und 8 Kommandos: wahr durch das Journal. 20 s und 3 Kommandos: falsch.

Die Formel `log_beginn` lautet:

`log_beginn = 0`, wenn `log_voll`; sonst `log_beginn = min(log_ende, min_z(z.log_start), min_a(a.log_start))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `log_voll` | bool | 0 oder 1 | data file | Schalter für Golden-Run und CI, im Spielerbetrieb 0 |
| `log_ende` | int | 0 bis 2^63−1 | calculated | Nächster freier Log-Index |
| `z.log_start` | int | 0 bis `log_ende` | calculated | Log-Index beim Anlegen eines bestehenden Zwischenstands, höchstens `zwischenstand_max` Stück (Simulationskern) |
| `a.log_start` | int | 0 bis `log_ende` | calculated | Kleinster Log-Index, den ein offener Kontrollauftrag braucht |

**Output Range:** 0 bis `log_ende`. Leere Mengen ergeben `log_ende`, also ein leeres `log`. Kommandos vor `log_beginn` stecken bereits im Zustand des Platzes; beim Laden wird nur das Journal dahinter wiedergegeben. Die Länge des Logs hängt auch von den KI-Kommandos ab, die laut Simulationskern ebenfalls im Log stehen; ihre Zahl über ein Fenster von bis zu `fenster_max_s` ist eine Messgröße.
**Example:** Zwischenstände mit Start 40 und 95, ein Auftrag mit Start 95, `log_ende` 130: `log_beginn` ist 40, im Platz stehen 90 Einträge. Ohne Zwischenstand und Auftrag: 130, `log` ist leer.

Die Formel `daten_pruefsumme` lautet:

`daten_pruefsumme = pruefsumme(w)` mit `w = [laenge_lo, laenge_hi] ++ vierbyte_woerter(bytes)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `bytes` | Bytes | 0 bis Blockgröße | calculated | Der ganze Block; die 8 Bytes des Prüfsummenfelds im Kopf zählen als Nullen |
| `laenge_lo`, `laenge_hi` | int | 0 bis 2^32−1 | calculated | Bytelänge n als zwei 32-Bit-Wörter, das niederwertige zuerst, wie beim `int` in der Kernformel |
| `vierbyte_woerter` | int-Liste | je 0 bis 2^32−1 | calculated | Je 4 Bytes in Little Endian ein Wort, das letzte mit Nullbytes aufgefüllt; ⌈n/4⌉ Wörter |
| `P_1`, `P_2`, `B_1`, `B_2` | int | wie im Simulationskern | constant | Module und Basen der Formel `pruefsumme` des Simulationskerns |

**Output Range:** 0 bis unter 2^62, gespeichert als int64 im Kopf. Kein Überlauf, weil jedes Zwischenprodukt unter 2^51 bleibt. Das vorangestellte Längenwort trennt aufgefüllte von echten Nullbytes. Ein leerer Block ergibt einen gültigen Wert. Platz (`LWSS`) und Exportblock (`LWEX`) rechnen dieselbe Formel über ihre eigenen Bytes; der Platz im Export behält seine eigene Prüfsumme. Die Rechnung ist dieselbe wie im Kern, der Wert ist aber nicht die Prüfsumme des Simulationszustands (Simulationskern, Formel `pruefsumme`). Laufzeit für einen echten Platz: Messgröße.
**Example:** n = 5, Bytes `01 00 00 00 FF`: w = [5, 0, 1, 255]. Mit `P_1` und `B_1` ist h(1) = (1 · 1000003 + 5) mod 2147483647 = 1000008; die weiteren Schritte folgen der Kernformel.

Die Formel `wiedergabe_max` lautet:

`wiedergabe_max = journal_platz_max + k_schreiben`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `journal_platz_max` | int | 2 bis 64 | data file | wie oben |
| `k_schreiben` | int | 0 bis Messgröße | Messgröße | Spielerkommandos, die während eines laufenden Platzschreibens angenommen werden; sie laufen einzeln, je im Mittel 2,44 ms bis zur Bestätigung (Spike 3), die Schreibdauer eines Platzes ist nicht gemessen |

**Output Range:** 0 bis `journal_platz_max` + `k_schreiben` Journal-Einträge, die beim Laden wiedergegeben werden, solange Platzschreiben gelingen. Scheitern sie dauerhaft, wächst das Journal ohne Grenze (Open Questions); das Spiel zeigt dann „nicht gesichert“. Die Wiedergabezeit je Eintrag ist eine Messgröße.
**Example:** 8 + 3 = 11 Einträge.

Die Formel `platz_frist_abgelaufen` lautet:

`platz_frist_abgelaufen = schreibt ∧ (t_sichtbar_ms − t_start_ms ≥ platz_frist_ms)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `t_sichtbar_ms`, `t_start_ms` | int | 0 bis 2^63−1 | calculated | Wanduhr des Hosts in Millisekunden, gezählt nur bei sichtbarem Tab und je Bild mit höchstens `frist_bild_max_ms` (Simulationskern, Tuning Knobs; Entscheidung des Nutzers 2026-12-22); `t_start_ms` ist die Übergabe des Platzes an den Speicher, das Kodieren in Scheiben davor zählt nicht (Entscheidung des Nutzers 2026-12-23) |
| `platz_frist_ms` | int | 5000, vorläufig; mindestens `journal_frist_ms` (2000), Wert nach Messung der Schreibdauer | data file | Frist für ein Platzschreiben. Zu niedrig: Ein langsames, aber erfolgreiches Schreiben gilt als gescheitert, „nicht gesichert“ erscheint ohne Grund. Zu hoch: „nicht gesichert“ erscheint später |

**Output Range:** wahr oder falsch. Bei wahr gilt „nicht gesichert“ (Regel 10); die Transaktion bleibt offen, und kein zweites Platzschreiben beginnt. Kommt die Bestätigung später doch, ist dieser Platz vollständig und gültig, weil jedes Platzschreiben eine eigene Transaktion ist (Regel 3).
**Example:** Schreiben gestartet, 5000 ms sichtbare Zeit ohne Antwort: wahr; „nicht gesichert“ erscheint.

Die Formel `export_text_laenge` lautet:

`export_text_laenge = 4 · ((n + 2) / 3)` (ganzzahlige Division)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `n` | int | 0 bis Messgröße | Messgröße | Bytes des Exportblocks: Kopf, Platz und gültige Journal-Einträge |

**Output Range:** 0 bis 4 · ⌈n/3⌉ Zeichen Base64 mit Auffüllung und ohne Zeilenumbrüche, also rund ein Drittel mehr als die Datei. Ob Godots Base64 so auffüllt und wie viel Text die Zwischenablage auf dem iPhone aufnimmt, ist NOT SOURCEABLE.
**Example:** n = 1000 ergibt 4 · (1002 / 3) = 1336 Zeichen.

Die Formel `speicher_bytes` lautet:

`speicher_bytes = 2 · platz_bytes + Σ_j (eintrag_bytes_j + o_eintrag) + klein_bytes + o_idb`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `platz_bytes` | int | Messgröße | Messgröße | Größe eines echten Platzes, nicht gemessen |
| `eintrag_bytes_j`, `o_eintrag` | int | Messgröße | Messgröße | Größe eines Journal-Eintrags und Zusatz der Datenbank je Eintrag |
| `klein_bytes` | int | Messgröße | Messgröße | Generation, `zuletzt_aktiv`, Zielzeit |
| `o_idb` | int | Messgröße | Messgröße | Grundkosten der Datenbank; Spike 3 maß 320 Byte belegt in der leeren App |

**Output Range:** ab 0. Grenze ist `speicher_frei = quota − belegt` aus `navigator.storage.estimate` (Spike 3: Quota 41 231 686 042 Byte auf dem Referenzgerät). Ist `speicher_frei` kleiner als `platz_bytes` plus die Journal-Bytes, gilt Speichermangel (Edge Cases). Solange `platz_bytes` nicht gemessen ist, hält das GDD nur diese Beziehung fest und keine Zahl.
**Example:** keine Zahlen bis zur Messung.

Keine Formeln sind die Wahl des Platzes und die Sicherungsnummer: Die neue Sicherungsnummer ist die höchste gültige plus 1, ein ungültiger Platz zählt dabei als 0; das ergänzt Regel 8.

## Edge Cases

Fälle, die der Simulationskern bereits regelt (zweiter Tab, ausbleibende Journal-Bestätigung, gescheiterte Migration, beide Plätze ungültig, andere Regeldaten), stehen dort; hier steht nur, was Spielstand dabei zusätzlich tut.

**Erster Start und neue Welt**

- **If der Speicher leer ist (keine Datenbank, kein Platz, kein Journal)**: Das ist ein erster Start, keine Beschädigung. Spielstand meldet „leer“ an den Einstieg; es gibt keine Fehlermeldung.
- **If eine neue Welt angelegt wird**: Spielstand beansprucht eine neue Generation und schreibt den Startzustand nacheinander bestätigt in beide Plätze, bevor der Kern nach Live geht; so kann ein später ungültiger Platz nie still die alte Welt zurückbringen. Erst danach nimmt der Kern Spielerkommandos an, damit jeder Journal-Eintrag einen Platz als Grundlage hat. Scheitert dieses Schreiben, bleibt das Spiel beim Einstieg und meldet „Speichern nicht möglich“.
- **If eine neue Welt eine bestehende ersetzt**: Vorher wird der Export angeboten (Regel 1). Das alte Journal trägt eine kleinere Generation und wird nicht wiedergegeben, auch wenn sein Löschen ausbleibt.

**Sichern**

- **If der Speicher voll ist und ein Platzschreiben scheitert**: Es gilt Regel 10, der andere Platz bleibt. Das Hinweisband zeigt „Speicher voll“, weil es Vorrang vor „Nicht gesichert“ hat (UX-Spec `hauptbildschirm.md`, W1); ein Tipp öffnet das Menü Spielstand mit dem Export. Scheitert auch ein Journal-Eintrag, lehnt der Kern das Kommando mit `nicht_gesichert` ab. Eine Vorabprüfung des freien Speichers gibt es im MVP nicht; erkannt wird Speichermangel erst am Scheitern. Das Verhalten bei Speichermangel ist auf dem Referenzgerät nicht gemessen (Open Questions).
- **If Platzschreiben dauerhaft scheitern**: Das Spiel läuft weiter, „nicht gesichert“ bleibt stehen, und das Journal wächst ohne Grenze (Formel `wiedergabe_max`). Eingriffe bleiben gültig, solange ihre Journal-Einträge gelingen. Eine harte Grenze gibt es im MVP nicht (Entscheidung des Nutzers, Open Questions).
- **If der Tab während eines Platzschreibens versteckt oder geschlossen wird**: Die Transaktion läuft weiter oder bricht ab. Bricht sie ab, bleibt der Platz in seinem alten Zustand oder ist ungültig, weil seine Datenprüfsumme nicht stimmt; der andere Platz gilt. Die Frist `platz_frist_ms` ruht im versteckten Tab. Eine abgebrochene Transaktion wird vollständig zurückgerollt (W3C IndexedDB 3.0, §2.7.1); ob WebKit sich daran hält, ist NOT SOURCEABLE, und die Datenprüfsumme fängt auch einen halb geschriebenen Platz ab.
- **If ein System einen Wertbaum mit gemischten Tabellenschlüsseln oder einem Fließkommawert liefert**: Das Kodieren scheitert, das Platzschreiben gilt als gescheitert (Regel 10), „nicht gesichert“ erscheint, und der Host protokolliert System und Schlüssel. Der Fall ist ein Programmfehler; im Golden-Run und in der CI gilt er als Fehlschlag.
- **If ein veralteter Tab einen Platz, einen Journal-Eintrag, `zuletzt_aktiv` oder die Zielzeit schreiben will, nachdem ein neuer Tab die Generation beansprucht hat**: Seine Transaktion liest den höheren Wächter beziehungsweise Generationseintrag, bricht ohne Schreiben ab, und der Tab geht nach Gesperrt mit „woanders geöffnet“ (Regel 3). Er kann so weder einen Platz des neuen Tabs überschreiben noch Einträge zurückbringen, die dieser nach Regel 9 gelöscht hat, noch über `zuletzt_aktiv` oder die Zielzeit verschieben, ob die nächste Rückkehr des neuen Tabs als Öffnen gilt und wann ein Fenster endet (Simulationskern, Edge Case „zweiter Tab“).
- **If ein neuer Tab die Generation beanspruchen will, während im alten Tab eine Platztransaktion hängt**: Das Beanspruchen umfasst `plaetze` und wartet hinter ihr (W3C IndexedDB 3.0, §2.7.2); bis dahin zeigt der neue Tab den Ladebildschirm. Ob und wann WebKit eine solche Transaktion beendet, ist NOT SOURCEABLE (Open Questions).
- **If die Wanduhr zurückspringt**: Liegt `t_uhr` unter `t_platz_ok`, setzt Spielstand `t_platz_ok` auf `t_uhr`. Sonst würde der Takt erst wieder auslösen, wenn die Uhr den alten Wert eingeholt hat. Bis dahin löst nur das Journal aus.
- **If die Seite unter iOS eingefroren wird, ohne dass ein Signal ankommt**: Spike 3 sah `freeze` und `resume` nie. Läuft in diesem Moment ein Platzschreiben, kann die eingefrorene Zeit als sichtbare Zeit zählen, und die Frist läuft ab. Dann gilt „nicht gesichert“, bis die Transaktion endet; ein später bestätigter Platz ist gültig. Das Einfrieren selbst wurde nicht isoliert geprüft (Open Questions).
- **If ein Platz größer wird, als die Frist erlaubt**: Dauert jedes Schreiben länger als `platz_frist_ms`, bleibt „nicht gesichert“ stehen, obwohl die Plätze später gelingen. Erkennbar ist das daran, dass verspätete Bestätigungen eintreffen; dann ist `platz_frist_ms` nach der Messung anzuheben (Open Questions).

**Laden**

- **If genau ein Platz ungültig ist**: Der andere gilt (Simulationskern, Edge Cases). Die nächste Sicherung überschreibt nach Regel 8 zuerst den ungültigen Platz.
- **If die Kennung nicht `LWSS` ist oder die Länge nicht zum Block passt**: Der Platz gilt als ungültig, ohne dass seine Abschnitte gelesen werden.
- **If das Spiel nach dem Schreiben der neuen Welt, aber vor der ersten Sicherung nach dem Vorlauf schließt**: Beide Plätze tragen den Startzustand bei `t_g`. Der nächste Start holt von dort bis zur Uhr nach; der Vorlauf ist darin enthalten und ergibt denselben Zustand wie ohne Unterbrechung, auch denselben ersten Zug der KI. Das Zeitfenster ist kurz: Der Vorlauf ist ein Nachholen, an dessen Ende ein Platz geschrieben wird (Regel 7) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).
- **If die Formatversion eines Platzes älter ist als der Build**: Spielstand selbst migriert das Format vor den Abschnitten. Die Formatversion betrifft nur Kopf und Kodierung (Regeln 4 und 5) und ist unabhängig von der Schema-Version der Systeme. Fehlt dem älteren Kopf das Feld Sicherungszeit, setzt die Formatmigration es auf 0, und das Spiel zeigt es als „unbekannt“ (Regel 4, Entscheidung des Nutzers 2026-12-09). Fehlt das Feld Gründungszeit, gilt 0 bis zur einmaligen Rückrechnung beim Laden (Regel 4, Entscheidung des Nutzers 2026-12-22).
- **If die Formatversion neuer ist als der Build**: Es gilt „Bitte aktualisieren“ wie bei einer neueren Schema-Version; beide Plätze bleiben bytegleich.
- **If IndexedDB nicht verfügbar ist** (etwa in einem privaten Fenster oder bei blockiertem Speicher) **oder das Beanspruchen der Generation auch beim zweiten Versuch scheitert** (Datenbank dafür neu geöffnet; ADR-0002 §17): Das Beanspruchen der Generation scheitert, Spielstand schreibt bis zum Neuladen nie, und der Kern lehnt jedes Spielerkommando mit `nicht_gesichert` ab (Simulationskern Regel 26). Spielstand zeigt dauerhaft „Speichern nicht möglich“ mit dem Hinweis, dass in diesem Fenster nichts gesichert wird. Zuschauen bleibt möglich. Im Menü Spielstand sind „Exportieren“, „Importieren“ und „Neue Welt“ gesperrt, jeweils mit dem Grund „In diesem Fenster wird nichts gesichert.“, und der Kopf des Menüs nennt diesen Grund; der Link „Spielstand importieren“ auf dem Gründungsblatt ist ebenso gesperrt. Ohne gesicherte Bytes hat der Export nach Regel 15 keine Quelle (UX-Spec `spielstand.md`, UR15, Entscheidung des Nutzers 2026-12-09).
- **If ein Stand mit gekürztem Log in einem Build mit `log_voll` geladen wird**: Das Log beginnt bei `log_beginn` des Platzes; ab dann bleibt es vollständig. Der Golden-Run beginnt immer mit einer neuen Welt und braucht diesen Fall nicht.

**Export und Import**

- **If der Spieler exportiert, während ein Platzschreiben läuft**: Der Export nimmt den neuesten bestätigten gültigen Platz und das Journal dahinter aus dem Speicher des Tabs, ohne auf die offene Transaktion zu warten; das laufende Schreiben fließt nicht ein.
- **If der Importblock beschädigt oder abgeschnitten ist**: Kennung, Länge oder Datenprüfsumme stimmen nicht. Das Spiel meldet „Datei beschädigt“ und ändert nichts. Das gilt auch für unvollständig eingefügten Base64-Text.
- **If der Importblock aus einem neueren Build stammt**: Es gilt „Bitte aktualisieren“, nichts wird geändert.
- **If der Importblock älter ist als der Stand auf dem Gerät**, sein Platz also die frühere Sicherungszeit trägt (Regeln 4 und 16): Der Vergleich (Regel 16) zeigt das ausdrücklich an. Ersetzen ist nach Bestätigung trotzdem erlaubt, denn Zurückgehen auf einen älteren Stand kann gewollt sein.
- **If Importblock und Stand auf dem Gerät dieselbe Sicherungszeit tragen**: Der Vergleich markiert keinen der beiden als älter; Ersetzen ist nach Bestätigung erlaubt (Regel 16, Entscheidung des Nutzers 2026-12-09).
- **If der Importblock bytegleich zu dem Exportblock ist, den das Gerät jetzt erzeugen würde (Platz und Journal)**: Das Spiel meldet, dass dieser Stand schon geladen ist, und ändert nichts.
- **If beim Bestätigen des Imports ein Journal-Eintrag offen ist**: Ersetzen wartet auf dessen Bestätigung, Scheitern oder Fristablauf. Danach nimmt der Kern bis zum Neuladen keine Spielerkommandos mehr an.
- **If das Ersetzen nach dem ersten Platz abbricht**: Ein Platz trägt den importierten Stand mit der höheren Sicherungsnummer und gilt beim nächsten Laden. Der andere trägt noch den alten Stand und wird bei der nächsten Sicherung überschrieben. Die Einträge des Blocks fehlen; ein erneuter Import desselben Blocks holt sie nach. Das Spiel lädt danach automatisch neu und meldet nach dem Neuladen, dass Einträge fehlen und ein erneuter Import sie nachholt; den Text liefert `writer` (UX-Spec `spielstand.md`, SP-OQ-11, Entscheidung des Nutzers 2026-12-09).
- **If beim Ersetzen die Journal-Transaktion scheitert**: Beide Plätze tragen den importierten Stand, das alte Journal bleibt und wird wegen seiner kleineren Generation nicht wiedergegeben. Die Einträge des Blocks fehlen; ein erneuter Import desselben Blocks holt sie nach. Wie beim Abbruch nach dem ersten Platz lädt das Spiel automatisch neu und meldet danach, dass Einträge fehlen und ein erneuter Import sie nachholt; den Text liefert `writer` (SP-OQ-11, Entscheidung des Nutzers 2026-12-09).
- **If nach dem Export im Tab weitergespielt wird**: Tab und App haben getrennte Speicher, beide Stände laufen getrennt weiter. Spielstand verhindert das nicht. Das Hinweisband im Tab nennt nach einem Export die App als Ort zum Weiterspielen.

**Tab und App**

- **If `persist()` in der App false liefert**: Spielstand fragt beim nächsten Start erneut an und zeigt kein Band, weil die App laut Konzept von der 7-Tage-Löschung ausgenommen ist.
- **If Safari den Speicher eines Tabs gelöscht hat**: Beim nächsten Start ist der Speicher leer, und Spielstand kann das nicht von einem ersten Start unterscheiden. Davor schützt nur das Hinweisband mit dem Weg zu Export und Installation. Die 8-Tage-Nachprüfung sah nach 13 Tagen keine Löschung, auch im Tab ohne `persist()` und bei Safari-Nutzung an 7 oder mehr Tagen (Spike 3, Nachprüfung 2026-11-22). Das ist eine einzelne Beobachtung; der Fall bleibt möglich, und das Band bleibt nötig.
- **If das Spiel als installierte App auf einem anderen System als iOS läuft**: Erkannt wird es ebenfalls über `display-mode: standalone`. Android ist nicht geprüft (Open Questions).

## Dependencies

Spielstand hängt hart nur vom Simulationskern ab. Die Fachsysteme erreicht es ausschließlich über den Kern: Sie legen ihren Abschnitt unter eigenem Schlüssel mit eigener Version ab (Simulationskern Regel 26) und liefern die Migrationen dazu. Den Inhalt eines Abschnitts kennt Spielstand nicht.

**Eingänge von außen (kein eigenes System)**

| Eingang | Liefert | Art |
| ---- | ---- | ---- |
| Host: IndexedDB über `JavaScriptBridge` | Lesen und Schreiben von Plätzen, Journal und kleinen Einträgen mit `oncomplete`, `onerror`, `onabort`; im Web-Build Pflicht. drei Stores nach Regel 2. Transaktionsverhalten nach W3C IndexedDB 3.0 §2.7.1 und §2.7.2; ob WebKit sich daran hält, ist NOT SOURCEABLE und nur durch Spike 3 gestützt | hart |
| Host: Fake-Speicher | dieselbe Schnittstelle headless und in Tests, steuerbar für Verzögern, Scheitern und Schweigen | hart in Tests |
| Host: Wanduhr und Sichtbarkeit | `t_uhr`, sichtbare Zeit für Takt und Frist | hart |
| Host: Browser-Speicher-API | `display-mode: standalone`, `persist()`, `navigator.storage.estimate` | weich; fehlt sie, gilt das Spiel als Tab, und das Band bleibt |
| Host: Datei und Zwischenablage | Datei speichern und öffnen, Text kopieren und einfügen für Export und Import | weich; ohne sie bleibt der Text-Weg oder umgekehrt |
| Build-Schalter `log_voll` | vollständiges Log für Golden-Run und CI | weich |

**Upstream**

| System | Nutzt Spielstand | Art | Status |
| ---- | ---- | ---- | ---- |
| Simulationskern | Regel 26 (Plätze, Journal, Generation, `journal_basis`, Verwaltungsdaten), Regeln 11 und 17 (Journal-Einträge, `zuletzt_aktiv`, Zielzeit), Zustände, Meldungen, Formel `pruefsumme` | hart | Approved |
| Weltdaten | Ergebnis der Regeldaten-Prüfung vor dem Laden; bei beschädigten Spieldaten bleibt der Export erreichbar (Weltdaten, UI Requirements) | hart für das Laden, nicht für den Export | Approved |

**Downstream und Abschnitte**

| System | Bekommt von Spielstand | Gibt | Art | Status |
| ---- | ---- | ---- | ---- | ---- |
| Liniennetz und Takt | Abschnitt `liniennetz` beim Laden | Abschnitt, Version 1, Migrationen | hart für sie | Approved |
| Fracht und Nachfrage | Abschnitt `fracht`; Regel 12 beantwortet AC-47 (fehlender oder unbekannter Abschnitt) | Abschnitt, Version 1, Migrationen | hart für sie | Approved |
| Schiffe und Reisen | Abschnitt `schiffe` | Abschnitt, Version 1, Migrationen | hart für sie | Approved |
| Engpass und Grundsätze | Abschnitt `engpass` | Abschnitt, Version 1, Migrationen | hart für sie | Approved |
| Wirtschaft und Abrechnung | Abschnitt `wirtschaft` | Abschnitt, Version 1, Migrationen | hart für sie | Approved |
| KI-Reederei | Abschnitt `ki`, Version 1 (`grundsatz_seit`); fehlt er, setzt die Migration 0 (KI-Reederei Regel 11) | Abschnitt, Version 1, Migrationen | hart für sie | Approved |
| Brennpunkte und Maßnahmen, Prognose, Nachweis, Investitionen und Netzstile | eigener Abschnitt, falls sie Zustand halten; Nachweis-Ergebnisse und die Prognose-Ablage (Eintrag `prognose`) liegen in `verwaltung` (Simulationskern Regel 26) | Abschnitt mit Version und Migrationen | hart für sie | Approved |
| Ereignisse (klein) | Abschnitt `ereignisse`, Version 1 (Ereignisse Regel 12) | Abschnitt, Version 1, Migrationen | hart für sie | Approved |
| Reederei-Identität | Abschnitt `identitaet`, Version 1; fehlt er, scheitert das Laden (Regel 12) | Abschnitt, Version 1, Migrationen | hart für sie | Approved |
| Einstieg | Ladezustand „leer“, „gültig“, „gescheitert“ mit Grund, Meldungen, Tab oder App, Export und Import als Aktionen | neue Welt, Import-Auftrag, Antwort auf die Uhr-Rückfrage | hart für ihn | Approved |
| Test-Messung | Abschnitt `messung` beim Laden, Export | Inhalt von `messung` | hart für sie | Approved |
| Zeitraffer, Rückkehr, Logbuch | Abschnitt `logbuch` (Regel 6), Status „nicht gesichert“ zur Anzeige während des Besuchs | Inhalt von `logbuch` | hart für ihn | Approved |
| Push (Alpha) | offen | offen | weich | nicht entworfen |

**Bidirektionalität.** Simulationskern, Wirtschaft und Abrechnung, Liniennetz und Takt, Fracht und Nachfrage, Schiffe und Reisen, Engpass und Grundsätze sowie Weltdaten nennen Spielstand in ihren Dependencies. Dieses GDD ändert die anderen GDDs nicht.

## Visual/Audio Requirements

Spielstand hat kein eigenes Bild und keinen Ton. Es braucht drei Umriss-Icons: Speicher-Hinweis, Export und Import; ihren Stil legt Art Bible Abschnitt 7 fest, der noch nicht ausgearbeitet ist. Alle Hinweise folgen der Speicher-Warnung im Tab (Art Bible, Abschnitt 2): Petrol-Hoch `#184C58` mit Knochenweiß-Text `#ECE4D4` und Umriss-Icon, sachlich, ohne Schuldton, nie Zinnober, weil Zinnober allein den Engpass markiert. Destruktive Aktionen (Neue Welt, Ersetzen beim Import) tragen Umriss-Button, Icon und eine Bestätigung, ebenfalls ohne Zinnober (Art Bible, Abschnitt 4). Hinweise bewegen sich nicht und pulsieren nicht; das Netz bleibt das Einzige, was sich bewegt.

## Game Feel

Spielstand hat kein eigenes Spielgefühl. Es darf das Spiel an zwei Stellen nicht spürbar machen:

- **Sichern ist unsichtbar.** Ein Platzschreiben läuft asynchron und hält weder Karte noch Eingriffe an. Das Kodieren eines Platzes läuft am Ereignisrand im Hauptthread; seine Dauer ist eine Messgröße (AC-42). Überschreitet es `c_max_us` des Simulationskerns, muss es in Scheiben laufen (Open Questions).
- **Ein Eingriff wartet nur auf sein Journal.** Die Wartezeit nach einem Eingriff bestimmt allein die Bestätigung des Journal-Eintrags (Simulationskern, Game Feel: im Mittel 2,44 ms), nie ein Platzschreiben (Regel 8); Journal und Plätze liegen in getrennten Stores (Regel 2).

## UI Requirements

Spielstand besitzt keinen eigenen Bildschirm außer dem Menü Spielstand und den Sheets für Export und Import. Export, Import, „Text einfügen“, „Speichern nicht möglich“ und Neue Welt sind Sheets beziehungsweise Bestätigungsstreifen im Sheet, keine Dialoge (Entscheidungs-Oberfläche Regel 7; UX-Spec `spielstand.md`, SP4, Entscheidung des Nutzers 2026-12-08). Wo das Menü erreichbar ist, legt die Entscheidungs-Oberfläche fest; das Layout der Bildschirme beim Laden gehört dem GDD Einstieg. Texte sind vorläufig und gehören in die UX-Spezifikation. Alle Bedienelemente liegen im unteren Drittel, damit sie einhändig erreichbar sind (Säule 2).

**Menü Spielstand**

| Element | Inhalt | Aktion |
| ---- | ---- | ---- |
| Grund | nur wenn das Menü aus einem Hinweisband geöffnet wurde: erste Lesezeile im Kopf mit dem Grund des Bands (UX-Spec `spielstand.md`, SP1, Entscheidung des Nutzers 2026-12-08) | keine |
| Stand | Lesezeile im Kopf, kein Eintrag: Zeit der letzten bestätigten Sicherung; bei „nicht gesichert“ steht statt der Zeit „Nicht gesichert“ (UX-Spec `spielstand.md`, SP2, SP-OQ-3); ohne Speicher entfällt die Zeile | keine |
| Exportieren | Sheet mit Stand und Dateiname `otd-JJJJ-MM-TT.otd` im Kopf | zwei Einträge: „Datei sichern / teilen“ (Download bzw. Teilen-Menü) und „Als Text kopieren“ (Kopie); ein Tipp löst die Aktion direkt aus (UX-Spec `spielstand.md`, SL1, Entscheidung des Nutzers 2026-12-08) |
| Importieren | Sheet mit den Einträgen „Datei wählen“ und „Text einfügen“; „Text einfügen“ öffnet ein eigenes Sheet mit Textfeld und Knopfzeile direkt über der Tastatur (SL2). Danach Vergleich (Regel 16): beide Stände als Lesezeilen im Kopf | über dem Bestätigungsstreifen der Eintrag „Diese Welt zuerst exportieren“, darunter die Knopfzeile „Abbrechen“ / „Ersetzen“ (UX-Spec `spielstand.md`, SL2, SL3, Entscheidung des Nutzers 2026-12-08) |
| In die App umziehen | nur im Browser-Tab sichtbar; öffnet die Installationsanleitung von Einstieg | „Exportieren“, „Schließen“ |
| Messung teilen | Untertitel „Für die Testauswertung“; nur sichtbar, wenn `messung_aktiv` true ist (Test-Messung Regel 12) | öffnet das Sheet „Messung teilen“ |
| Neue Welt | zuerst das Gründungsblatt von Reederei-Identität; danach Kopf „Neue Welt“ mit Name, Farbe und Hafen der neuen Reederei und Hinweis, dass die Welt ersetzt wird | über dem Bestätigungsstreifen der Eintrag „Diese Welt zuerst exportieren“, darunter die Knopfzeile „Abbrechen“ / „Neue Welt“ (Umriss-Button) (UX-Spec `spielstand.md`, SP3, SP4, Entscheidung des Nutzers 2026-12-08) |

Ohne Speicher (IndexedDB fehlt, Edge Case „IndexedDB nicht verfügbar“) nennt der Kopf des Menüs den Grund „In diesem Fenster wird nichts gesichert.“ als Grund-Zeile. „Exportieren“, „Importieren“ und „Neue Welt“ bleiben sichtbar, sind aber gesperrt und tragen denselben Grund im Eintrag; der Link „Spielstand importieren“ auf dem Gründungsblatt ist ebenso gesperrt (UX-Spec `spielstand.md`, UR15, Entscheidung des Nutzers 2026-12-09). Eine Stand-Zeile gibt es dann nicht, weil nichts gesichert ist; die Grund-Zeile genügt (UX-Spec `spielstand.md`, SP-OQ-9, Entscheidung des Nutzers 2026-12-09). Der Text ist vorläufig wie alle Texte dieses Abschnitts.

**Meldungen**

| Meldung | Auslöser | Ort | Aktion |
| ---- | ---- | ---- | ---- |
| Probe im Browser | Start im Safari-Tab (Regel 18) | Hinweisband oben, dauerhaft | Tippen öffnet das Menü Spielstand; dort liegen Export und „In die App umziehen“ |
| Exportiert, weiter in der App | Export im Tab | Hinweisband ersetzt „Probe im Browser“ bis zum nächsten Start | Tippen öffnet das Menü Spielstand |
| Nicht gesichert | Regel 10 | Hinweisband oben, bis zum nächsten bestätigten Platz | Tippen öffnet das Menü Spielstand |
| Speicher voll | Platzschreiben scheitert mit Quota-Fehler | Hinweisband oben | Tippen öffnet das Menü Spielstand; dort liegt Exportieren |
| Speichern nicht möglich | IndexedDB fehlt, das Beanspruchen der Generation scheitert auch beim zweiten Versuch (Datenbank neu geöffnet; danach schreibt Spielstand bis zum Neuladen nie, ADR-0002 §17), oder die neue Welt lässt sich nicht schreiben | Sheet beim Einstieg (SP4), danach Hinweisband | „Verstanden“; ein Tipp auf das Band öffnet das Menü Spielstand, ohne Welt nichts (Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14)) |
| Uhr unplausibel, Ungültige Geräteuhr, Bitte aktualisieren, Migration gescheitert, Beide Spielstandplätze ungültig, Spieldaten beschädigt | Simulationskern und Weltdaten, UI Requirements | Ladebildschirm (Einstieg), mit dem Grund | wie im Kern bzw. in den Weltdaten; Export überall, wo Plätze vorhanden sind, bei beiden ungültig als Rohexport |
| Woanders geöffnet, Sichern hängt | Simulationskern | Sperre über der Karte | Neu laden; Exportieren |
| Einträge fehlen | Ersetzen scheitert nach dem ersten Platz oder in der Journal-Transaktion; gemeldet nach dem automatischen Neuladen (Edge Cases, AC-32; ADR-0002 §18) | Sheet nach dem Neuladen über der Karte, analog zum Sheet „Speichern nicht möglich“ (die UX-Spec `spielstand.md` nennt Ort und Aktion nicht; kein Hinweisband, damit der Vorrang der fünf Bänder gleich bleibt) | „Verstanden“; der Text sagt, dass ein erneuter Import desselben Blocks die Einträge nachholt; Wortlaut von `writer` (SP-OQ-2) |
| Datei beschädigt, Bitte aktualisieren, Schon geladen | Import (Regel 16, Edge Cases) | Grund-Zeile im Kopf des Import-Sheets, keine eigene Meldung (UX-Spec `spielstand.md`, SZ1, Entscheidung des Nutzers 2026-12-08) | keine; das Import-Sheet bleibt offen |

Jeder Tipp auf ein Hinweisband öffnet das Menü Spielstand; der Kopf des Menüs nennt den Grund des Bands (Entscheidungs-Oberfläche Regel 21; UX-Spec `spielstand.md`, SP1; UX-Spec `hauptbildschirm.md`, W1). Ausnahme: Solange keine Welt angelegt oder geladen ist (Ladebildschirm, Installationsanleitung beim Start, Gründungsblatt vor dem Gründen, Meldebildschirm, Uhr-Rückfrage und Ladebildschirm nach gescheitertem Schreiben der neuen Welt bis zum Neuladen), bewirkt ein Tipp auf irgendein Band nichts (UX-Spec `einstieg.md`, Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14)). Es steht immer nur ein Band, nach Vorrang: Speichern nicht möglich > Speicher voll > Nicht gesichert > Exportiert, weiter in der App > Probe im Browser (UX-Spec `hauptbildschirm.md`, W1, Entscheidung des Nutzers 2026-12-06).

Ablehnungen von Kommandos (`nicht_gesichert`, `wartet_auf_sicherung`, `nicht_live`) zeigt das System, das das Kommando gab, nicht Spielstand (Simulationskern, UI Requirements).

## Cross-References

| Dieses GDD | Bezieht sich auf | Inhalt | Status |
| ---- | ---- | ---- | ---- |
| Regeln 2, 3, 9, 11, 17; Zustände | `design/gdd/simulationskern.md` Regel 26 | Zwei Plätze, Journal, Generation, `journal_basis`, Verwaltungsdaten, Bestätigung über `oncomplete` | vorhanden, Approved |
| Regel 7, Formel `platz_faellig` | `design/gdd/simulationskern.md` Edge Cases, Tuning Knobs | `nachhol_sicherung_s` 30, `besuch_pause_s` 300, „Takt aus dem Spielstand-GDD“ | vorhanden; der Takt ist hiermit `platz_takt_s` |
| Formel `daten_pruefsumme` | `design/gdd/simulationskern.md` Formel `pruefsumme` | Rechnung und Konstanten wiederverwendet, Wert getrennt von der Prüfsumme des Simulationszustands | vorhanden |
| Regel 12 | `design/gdd/simulationskern.md` Edge Cases „Spielstand und Regeldaten“ | Scheitert ein Abschnitt, scheitert alles; Migration auf einer Kopie | vorhanden |
| Regel 12 | `design/gdd/fracht-und-nachfrage.md` AC-47 | Regel für fehlende oder unbekannte Abschnitte, dort als vorläufig markiert | beantwortet durch Regel 12 |
| Regel 14 | `design/gdd/simulationskern.md` Open Questions | „Darf das Log im Spielerbetrieb gekürzt werden?“ | beantwortet: ja, ab `log_beginn`, `log_voll` für Golden-Run und CI |
| Regel 11, Regel 15 | `design/gdd/weltdaten.md` Regel 13, UI Requirements | Regeldaten-Prüfung vor dem Laden; Export der Plätze auch ohne gültige Regeldaten | beantwortet durch Regel 15 |
| Dependencies | `design/gdd/liniennetz-und-takt.md`, `fracht-und-nachfrage.md`, `schiffe-und-reisen.md`, `engpass-und-grundsaetze.md`, `wirtschaft-und-abrechnung.md` | Abschnitte `liniennetz`, `fracht`, `schiffe`, `engpass`, `wirtschaft`, je Version 1 | vorhanden |
| Regel 18, UI Requirements | `design/gdd/game-concept.md` MVP-Punkt 9, TD-Bedingung 10, Technical Risks „Web-Speicher“ | Dauerspiel in der App, Tab als Probe mit Warnung, Export und Import, versioniertes Schema | vorhanden |
| Visual/Audio, UI Requirements | `design/art/art-bible.md` Abschnitt 2 (Speicher-Warnung im Tab), Abschnitt 4 (Destruktive Aktionen, Palette) | Petrol-Hoch, Knochenweiß, kein Zinnober, Umriss-Button mit Bestätigung | vorhanden |
| Regeln 2, 3, 10; Edge Cases | W3C IndexedDB 3.0, §2.7.1 und §2.7.2 (zitiert im Review-Log `design/gdd/reviews/spielstand-review-log.md`) | Zurückrollen bei Abbruch, Einreihung bei überlappendem Umfang | extern; Einhaltung durch WebKit NOT SOURCEABLE |
| Regeln 2, 7, 18; Edge Cases | `prototypes/simulationskern-spike3-2026-11-09/SPIKE-NOTE.md` | IndexedDB direkt, 2,44 ms, Signale beim Verlassen, getrennte Speicher, `persist()` | vorhanden |
| Regel 6, Abschnitt `messung` | Test-Messung | Inhalt des Abschnitts | geregelt, Approved |
| Regel 6, Abschnitt `einstieg` | Einstieg | Inhalt des Abschnitts | geregelt, Approved |
| Regel 6, Abschnitt `logbuch` | Zeitraffer, Rückkehr, Logbuch | Inhalt des Abschnitts (Regel 18), leer beim Fehlen | geregelt, Approved |
| Regel 6, Eintrag `prognose` in `verwaltung` | Prognose | Inhalt der Ablage (Regel 13), leer beim Fehlen | geregelt, Approved |
| Regel 12 | Reederei-Identität | Abschnitt `identitaet` Version 1; ohne ihn scheitert das Laden | geregelt, Approved |
| Regel 19, UI Requirements | Einstieg | Layout der Ladebildschirme, neue Welt, Uhr-Rückfrage | geregelt in Einstieg Regel 2 und UI Requirements, Approved |
| UI Requirements | Entscheidungs-Oberfläche | Ort des Menüs Spielstand: Kontor → Spielstand und Tipp auf das Hinweisband (Entscheidungs-Oberfläche Regeln 8 und 21) | Approved, beantwortet |


## Acceptance Criteria

Kriterien von `qa-lead`, angepasst an die danach eingearbeiteten Korrekturen. Was der Simulationskern schon prüft (Kern AC-17, AC-41 bis AC-46, AC-53, AC-60 bis AC-75), wird nicht wiederholt. Fixtures liegen in `tests/fixtures/spielstand/`:

- `ST` ist der Standardstand aus den Stub-Systemen `alpha` (Version 2, mit Migration 1→2) und `beta` (Version 1) sowie den Abschnitten `log`, `verwaltung` und `messung`.
- `FS` ist der Fake-Speicher. Er kann verzögern, scheitern lassen, schweigen und abbrechen und führt ein Protokoll aller Transaktionen.
- `U` ist die Fake-Uhr, `V` die Fake-Sichtbarkeit.
- Byte-Fixtures: `platz_st.bin` (goldener Block von `ST`), `export_st.lws` und `pruefsumme_ref.txt`. Die Werte in `pruefsumme_ref.txt` stammen aus einer unabhängigen Referenzimplementierung.
- Mit dem Feld Sicherungszeit im Kopf (Regel 4, Entscheidung des Nutzers 2026-12-09) entsteht `platz_st.bin` neu (AC-02, AC-38), ebenso `export_st.lws`, das den Platz bytegleich enthält. `ST` wird dafür mit einem festen Wert der Fake-Uhr `U` gebaut, damit die Sicherungszeit und damit der Block bei jedem Lauf gleich sind. `pruefsumme_ref.txt` bleibt, weil seine Werte nicht vom Platz abhängen.

Schwellen wie `platz_takt_s` liest jeder Test aus der Datendatei.

### Logik-Einheitstests: `tests/unit/spielstand/` (deterministisch)

- **AC-01** (Logic) **GIVEN** die Tabelle {"b": 2^62+1, "a": −1}, **WHEN** sie kodiert und wieder dekodiert wird, **THEN** steht "a" vor "b", 2^62+1 steht als Typmarke `00` und `01 00 00 00 00 00 00 40` und kommt bitgleich zurück, und −1 steht als `00` und achtmal `FF` (Regel 5).
- **AC-02** (Logic) **GIVEN** derselbe Zustand mit umgekehrter Einfügefolge von Abschnitten und Tabellenpaaren, **WHEN** kodiert wird, **THEN** sind beide Blöcke byteweise gleich `platz_st.bin` (Regel 5).
- **AC-03** (Logic) **GIVEN** die Abschnittsschlüssel "ä", "a" und "Z" sowie eine Tabelle mit den Ganzzahlschlüsseln 3, −2 und 0, **WHEN** ein Platz gebaut wird, **THEN** beginnt er mit `4C 57 53 53`, gefolgt von elf int64-Feldern und der Abschnittsanzahl als zwölftem, der Kopf ist also 100 Byte lang; die Abschnitte stehen in der Reihenfolge "Z", "a", "ä" (Bytes 5A, 61, C3 A4), die Tabellenschlüssel in der Reihenfolge −2, 0, 3 (Regel 4).
- **AC-04** (Logic) **GIVEN** ein Wertbaum mit einer Tabelle aus Ganzzahl- und Text-Schlüsseln beziehungsweise mit einem Fließkommawert, **WHEN** kodiert wird, **THEN** scheitert das Kodieren, das Platzschreiben gilt als gescheitert, „nicht gesichert“ ist gesetzt, und das Protokoll nennt System und Schlüssel (Regel 5, Edge Cases).
- **AC-05** (Logic) **GIVEN** zwei Plätze, die sich nur in `verwaltung` oder `messung` unterscheiden, **WHEN** beide Prüfsummen rechnen, **THEN** ist die Prüfsumme des Simulationszustands gleich und die Datenprüfsumme verschieden (Regel 6).
- **AC-06** (Logic) **GIVEN** die Bytes `01 00 00 00 FF` mit n = 5, **WHEN** `daten_pruefsumme` rechnet, **THEN** gilt:
  - w ist [5, 0, 1, 255], h1(1) ist 1000008, und das Ergebnis gleicht dem Wert in `pruefsumme_ref.txt`.
  - `01 00 00 00` (n = 4) und `01 00 00 00 00` (n = 5) ergeben verschiedene Werte.
  - Der leere Block ergibt den Referenzwert für [0, 0].
  - Jede Änderung eines einzelnen Bytes von `platz_st.bin` ändert den Wert; ein gefülltes Prüfsummenfeld ändert ihn nicht.
- **AC-07** (Logic) **GIVEN** `platz_takt_s` 120 und `journal_platz_max` 8, **WHEN** `platz_faellig` rechnet, **THEN** gilt:
  - (130 s, 3) ist wahr, (20 s, 8) ist wahr, (20 s, 3) ist falsch.
  - (119 s, 7) ist falsch, (120 s, 0) ist wahr.
  - Ist `sichtbar` oder `live` falsch, oder ist `eintrag_offen` oder `schreibt` wahr, ist das Ergebnis falsch.
- **AC-08** (Logic) **GIVEN** `t_platz_ok` 10000 und `U` springt auf 9000, **WHEN** geprüft wird, **THEN** ist `t_platz_ok` 9000; bei 9119 ist `platz_faellig` ohne Journal-Auslöser falsch, bei 9120 wahr (Edge Cases, Uhr).
- **AC-09** (Logic) **GIVEN** Zwischenstände mit Start 40 und 95, ein Auftrag mit Start 95 und `log_ende` 130, **WHEN** `log_beginn` rechnet, **THEN** gilt:
  - Das Ergebnis ist 40, und `log` hat 90 Einträge.
  - Ohne Zwischenstand und Auftrag ist das Ergebnis 130, und `log` ist leer.
  - Mit `log_voll` ist das Ergebnis 0.
  - Die Prüfsumme des Simulationszustands ist in allen drei Fällen gleich (Regel 14).
- **AC-10** (Logic) **GIVEN** ein Schreiben, das bei `t_start_ms` 0 beginnt, **WHEN** 4999 beziehungsweise 5000 ms sichtbare Zeit vergehen, **THEN** ist `platz_frist_abgelaufen` falsch beziehungsweise wahr; weitere 60 000 ms bei verstecktem Tab ändern den Wert nicht.
- **AC-11** (Logic) **GIVEN** Blöcke mit n = 0, 1, 2, 3, 4 und 1000 Byte, **WHEN** sie als Base64 kodiert werden, **THEN** ist die Länge 0, 4, 4, 4, 8 beziehungsweise 1336 Zeichen, gleich `export_text_laenge`; die Ausgabe enthält keine Zeilenumbrüche, und n = 1000 endet auf „=“.
- **AC-12** (Logic) **GIVEN** Plätze mit den Sicherungsnummern (7, 8) beziehungsweise (ungültig, 5), **WHEN** gesichert wird, **THEN** geht das Schreiben auf den Platz mit Nummer 7 und trägt Nummer 9, beziehungsweise auf den ungültigen Platz und trägt Nummer 6 (Regel 8).
- **AC-13** (Logic) **GIVEN** ein Stub-System, das den Schlüssel `log`, `verwaltung`, `messung`, `einstieg` beziehungsweise `logbuch` anmeldet, **WHEN** der Build die Systeme prüft, **THEN** scheitert er mit Nennung des Schlüssels (Regel 6).

### Integration: `tests/integration/spielstand/` (FS, U, V, Stub-Systeme; deterministisch)

- **AC-14** (Integration) **GIVEN** ein Stand in `FS`, **WHEN** „neue Welt“ gewählt wird, **THEN** öffnet zuerst das Gründungsblatt und danach der Bestätigungsstreifen mit dem Eintrag „Diese Welt zuerst exportieren“ (Regel 1, SP3); bricht der Spieler im Gründungsblatt oder im Streifen ab, bleiben beide Plätze bytegleich. Mit Bestätigung steigt die Generation, beide Plätze tragen den Startzustand, und alte Journal-Einträge werden nicht wiedergegeben, auch wenn `FS` ihr Löschen unterdrückt (Regel 1, Edge Cases).
- **AC-46** (Integration, Regel 4 und Edge Case; Entscheidung des Nutzers 2026-12-24, neuer Einstieg) **GIVEN** eine Gründung bei Uhr U mit `vorlauf_s` 9 750, **WHEN** beide Plätze bestätigt sind, **THEN** tragen beide die Spielzeit und die Gründungszeit U − 9 750. **WHEN** das Spiel jetzt ohne weitere Sicherung schließt und bei U + 7 200 neu startet, **THEN** ist die Prüfsumme bei U + 7 200 gleich der eines Laufs ohne Unterbrechung, und die Gründungszeit bleibt U − 9 750. **GIVEN** dieselbe Gründung ohne Schließen, **WHEN** der Vorlauf fertig gerechnet ist, **THEN** wird ohne weiteren Anlass genau ein Platz mit der Spielzeit U geschrieben.
- **AC-15** (Integration) **GIVEN** eine neue Welt und ein verzögertes Schreiben der beiden ersten Plätze, **WHEN** vorher ein Spielerkommando eintrifft, **THEN** wird es abgelehnt; erst nach zwei Bestätigungen geht der Kern nach Live. Scheitert ein Schreiben, bleibt das Spiel beim Einstieg mit „Speichern nicht möglich“, und das Journal hat 0 Einträge. Wird danach einer der beiden Plätze beschädigt, lädt die neue Welt aus dem anderen.
- **AC-16** (Integration) **GIVEN** `FS` meldet `oncomplete`, `onerror` beziehungsweise `onabort`, **WHEN** ein Platz geschrieben wird, **THEN** lautet der Status bestätigt, gescheitert beziehungsweise gescheitert; vor `oncomplete` wechselt er nie auf gesichert, und das Protokoll zeigt eine Transaktion je Platz; außer dem Beanspruchen umfasst jede Transaktion genau einen Store (Regeln 2, 3).
- **AC-17** (Integration) **GIVEN** `ST` im Nachholen über 10 · `nachhol_sicherung_s` Wanduhrsekunden, **WHEN** `U` läuft, **THEN** gibt es genau 10 Platzschreiben und ein weiteres am Ende des Nachholens (Regel 7).
- **AC-18** (Integration) **GIVEN** Live mit sichtbarem Tab, **WHEN** `V` den Tab versteckt, **THEN** startet ein zusätzlicher Versuch, und `t_platz_ok` bleibt bis zu seiner Bestätigung unverändert. Bestätigt `FS` ihn, endet „nicht gesichert“, `t_platz_ok` ist gesetzt, und die enthaltenen Journal-Einträge zählen für Regel 9. Bestätigt `FS` ihn nicht, schreibt das Spiel nach dem Wiedersichtbarwerden am ersten Ereignisrand (Regel 7).
- **AC-19** (Integration) **GIVEN** ein offener Journal-Eintrag beziehungsweise ein laufendes Platzschreiben innerhalb der Frist, **WHEN** `platz_faellig` sonst wahr wäre, **THEN** beginnt kein Schreiben; am ersten Ereignisrand nach dem Ende des Hindernisses beginnt es, und das Protokoll zeigt nie zwei gleichzeitig offene Platztransaktionen (Regel 8).
- **AC-20** (Integration) **GIVEN** ein bestätigtes Schreiben des ersten Platzes und ein offenes Schreiben des zweiten, **WHEN** das zweite scheitert, **THEN** stehen alle Einträge noch im Journal; erst nach zwei Bestätigungen fehlen die Einträge bis zum Log-Ende (Regel 9, ergänzt Kern AC-75).
- **AC-21** (Integration) **GIVEN** ein `FS`, der Lese-Schreib-Transaktionen mit überlappendem Umfang wie IndexedDB nacheinander startet (W3C §2.7.2), und ein Platzschreiben, auf das er nicht antwortet, **WHEN** `platz_frist_ms` sichtbare Zeit vergeht, **THEN** gilt „nicht gesichert“, der Kern rechnet weiter, das Protokoll zeigt keine zweite Platztransaktion, und ein Spielerkommando in dieser Zeit wird im Journal bestätigt. Bestätigt `FS` danach die alte Transaktion, endet „nicht gesichert“, und der Platz lädt als gültig; meldet `FS` stattdessen `onabort`, geht der nächste Versuch auf denselben Platz (Regel 10, ergänzt Kern AC-41).
- **AC-22** (Integration) **GIVEN** ein Platz mit falscher Kennung und einer mit falscher Länge, **WHEN** geladen wird, **THEN** zeigt das Protokoll das Beanspruchen der Generation vor dem ersten Lesen, und die Stub-Systeme erhalten für beide Plätze 0 Aufrufe (Regel 11).
- **AC-23** (Integration) **GIVEN** ein Platz mit `alpha` Version 1, mit `alpha` Version 3, ohne `beta` mit beziehungsweise ohne vorgesehene Migration, ohne `messung`, ohne `logbuch`, ohne Eintrag `prognose` in `verwaltung` oder mit dem unbekannten Schlüssel `gamma`, **WHEN** geladen wird, **THEN** gilt:
  - `alpha` Version 1: Die Migration 1→2 läuft genau einmal.
  - `alpha` Version 3: „Bitte aktualisieren“.
  - `beta` fehlt mit vorgesehener Migration: Es lädt mit dem Startzustand von `beta`.
  - `beta` fehlt ohne vorgesehene Migration: Laden scheitert.
  - `messung` fehlt: Es lädt mit leerem `messung`.
  - `logbuch` fehlt: Es lädt mit leerem `logbuch`.
  - `prognose` fehlt: Es lädt mit leerer Ablage.
  - `gamma`: „Bitte aktualisieren“.
  In jedem Fall des Scheiterns ist kein System teilweise geladen (Regel 12, Kern AC-46).
- **AC-24** (Integration) **GIVEN** ein migrierter Stand, **WHEN** der Kern läuft, **THEN** sind beide Plätze bis zur ersten Sicherung bytegleich zum Zustand vor dem Laden, und die erste Sicherung überschreibt nur den Platz mit der niedrigeren Nummer (Regel 13).
- **AC-25** (Integration) **GIVEN** eine ältere beziehungsweise neuere Formatversion bei gleicher Schema-Version, **WHEN** geladen wird, **THEN** läuft im ersten Fall die Formatmigration vor allen Abschnittsmigrationen, und fehlt dem älteren Kopf die Sicherungszeit, trägt der migrierte Platz 0, angezeigt als „unbekannt“; fehlt die Gründungszeit, wird sie beim Laden einmal zurückgerechnet und stimmt mit der Gründung der Fixture überein, ohne eindeutiges Ergebnis steht die Spielzeit als „unbekannt“; im zweiten erscheint „Bitte aktualisieren“, und beide Plätze bleiben bytegleich (Edge Cases).
- **AC-26** (Integration) **GIVEN** ein Platz mit gekürztem Log plus Journal, **WHEN** neu geladen und weitergerechnet wird, **THEN** gleicht die Prüfsumme des Simulationszustands dem ununterbrochenen Lauf; in einem Build mit `log_voll` beginnt das Log bei `log_beginn` des Platzes (Regel 14).
- **AC-27** (Integration) **GIVEN** die Plätze 5 und 6, dahinter die Journal-Einträge 101 und 102 (gültig), 103 (beschädigt) und 104 (gültig) mit Generation ab der `journal_basis` von Platz 6, einen weiteren Eintrag 102 mit kleinerer Generation, einen scheiternden Weltdaten-Lader und keinen Kern, **WHEN** exportiert wird, **THEN** gilt:
  - Der Block beginnt mit `LWEX` und enthält Platz 6 bytegleich und genau die Einträge 101 und 102 mit gültiger Generation; 103, 104 und der ältere Eintrag 102 fehlen.
  - Die Datei heißt bei Fake-Datum 2026-11-13 (lokale Zeit) `otd-2026-11-13.otd`, und der Base64-Text dekodiert zur selben Datei.
  - Ohne gültigen Platz entsteht ein Rohexport beider Plätze und des Journals; er heißt bei Fake-Datum 2026-11-13 `otd-roh-2026-11-13.otd`.
  - Während eines Platzschreibens, auf das `FS` nicht antwortet, gelingt der Export ohne Warten und nimmt den neuesten bestätigten Platz (Regel 15).
- **AC-28** (Integration) **GIVEN** `export_st.lws` mit einem gekippten Byte, abgeschnitten, als halber Base64-Text beziehungsweise aus neuerem Format, **WHEN** importiert wird, **THEN** erscheint „Datei beschädigt“ beziehungsweise „Bitte aktualisieren“, und das Protokoll enthält 0 Schreibvorgänge (Regel 16).
- **AC-29** (Integration) **GIVEN** ein leerer `FS`, **WHEN** importiert wird, **THEN** lädt der Stand ohne Rückfrage. Bei vorhandenem Stand zeigt der Vergleich Spielzeit (Dauer seit der Gründung, Regel 4) und Sicherungszeit beider Stände, markiert den Stand mit der früheren Sicherungszeit als älter und bietet zuerst den Export an; ein Abbruch ändert nichts. Tragen beide Stände dieselbe Sicherungszeit, trägt keiner „älter“ (Regel 16).
- **AC-30** (Integration) **GIVEN** ein älterer Importblock beziehungsweise einer, der bytegleich zu dem Exportblock ist, den das Gerät jetzt erzeugen würde, **WHEN** importiert wird, **THEN** markiert der Vergleich den älteren Block, und Ersetzen ist erlaubt; beim bytegleichen erscheint „Schon geladen“ mit 0 Schreibvorgängen (Edge Cases).
- **AC-31** (Integration) **GIVEN** eine bestätigte Ersetzung bei lokalen Plätzen mit den Nummern 7 und 8, **WHEN** sie läuft, **THEN** ist die Reihenfolge im Protokoll: Generation, Platz A bestätigt mit Nummer 9, Platz B bestätigt mit Nummer 10, eine Journal-Transaktion, die das alte Journal löscht und die Einträge des Blocks mit der neuen Generation schreibt, Neuladen. Beide Plätze tragen die Sicherungszeit des Blocks, auch wenn `U` eine andere Zeit zeigt. Nach dem Neuladen gleicht die Prüfsumme des Simulationszustands der des Quellgeräts nach Wiedergabe seines Journals. Scheitert die Journal-Transaktion, werden alte Einträge nicht wiedergegeben, und eine zweite Kern-Instanz meldet „woanders geöffnet“ (Regel 17).
- **AC-32** (Integration) **GIVEN** `FS` bricht die Ersetzung nach dem ersten Platz ab beziehungsweise lässt die Journal-Transaktion scheitern, **WHEN** ersetzt wird, **THEN** lädt das Spiel ohne Zutun des Spielers neu. Danach gilt der importierte Stand, auch wenn er älter ist, ohne die Einträge des Blocks, und eine Meldung sagt, dass Einträge fehlen und ein erneuter Import sie nachholt (geprüft wird, dass sie erscheint, nicht ihr Wortlaut). Im ersten Fall überschreibt die nächste Sicherung den alten Platz. Ein erneuter Import desselben Blocks bringt die Einträge zurück (Edge Cases).
- **AC-33** (Integration) **GIVEN** ein offener Journal-Eintrag beim Bestätigen des Imports, **WHEN** ersetzt wird, **THEN** beginnt das Ersetzen erst nach Bestätigung, Scheitern oder Fristablauf des Eintrags, und danach wird jedes Spielerkommando bis zum Neuladen abgelehnt (Edge Cases).
- **AC-34** (Integration) **GIVEN** ein leerer `FS` beziehungsweise ein `FS` ohne Datenbank, **WHEN** gestartet wird, **THEN** meldet Spielstand im ersten Fall „leer“ ohne Fehlermeldung; im zweiten lehnt der Kern jedes Kommando mit `nicht_gesichert` ab, „Speichern nicht möglich“ bleibt stehen, und der Kern rechnet weiter. Im Menü Spielstand nennt der Kopf dann den Grund „In diesem Fenster wird nichts gesichert.“ ohne Stand-Zeile; „Exportieren“, „Importieren“ und „Neue Welt“ sind gesperrt und tragen denselben Grund im Eintrag, ein Tipp darauf öffnet nichts, es entsteht kein Download, und das Protokoll enthält 0 Schreibvorgänge. Der Link „Spielstand importieren“ auf dem Gründungsblatt ist gesperrt (Edge Cases, UI Requirements; UX-Spec `spielstand.md`, SP-13).
- **AC-35** (Integration) **GIVEN** `FS` scheitert beim Platzschreiben mit einem Quota-Fehler, **WHEN** ein Platz geschrieben wird, **THEN** zeigt das Hinweisband „Speicher voll“ statt „Nicht gesichert“ (Vorrang, W1), und ein Tipp darauf öffnet das Menü Spielstand mit dem Export (Edge Cases).
- **AC-36** (Integration) **GIVEN** die Zustände Gesperrt und Laden gescheitert, **WHEN** der Kern Plätze oder Journal-Einträge verlangt, **THEN** zeigt das Protokoll 0 Schreibvorgänge, und der Export gelingt (States and Transitions).
- **AC-37** (Integration) **GIVEN** ein Platzschreiben, das `FS` beim Verstecken abbricht beziehungsweise nur halb schreibt, **WHEN** geladen wird, **THEN** gilt der andere Platz (Edge Cases).
- **AC-44** (Integration) **GIVEN** zwei Kern-Instanzen auf `FS`, Tab 1 mit Generation 5 und Tab 2, der Generation 6 beansprucht, Journal-Einträge nach Regel 9 löscht und einen Platz schreibt, **WHEN** Tab 1 danach einen Platz, einen Journal-Eintrag beziehungsweise `zuletzt_aktiv` schreiben will, **THEN** bricht seine Transaktion ohne Schreiben ab, Tab 1 ist Gesperrt mit „woanders geöffnet“, Plätze und Journal sind bytegleich zum Stand vor dem Versuch, und `klein` enthält nur die Einträge von Tab 2 (Regel 3, ergänzt Kern AC-45 und AC-66).
- **AC-45** (Integration) **GIVEN** zwei gültige Plätze mit gleicher Sicherungsnummer und den Generationen 5 und 6 beziehungsweise mit gleicher Generation, **WHEN** geladen wird, **THEN** gilt der Platz mit Generation 6 beziehungsweise Platz A (Regel 11).

### Web-Build: Playwright (`playwright@claude-plugins-official`) in Chromium, Handprüfung auf dem iPhone 18 Pro

- **AC-38** (Integration) **GIVEN** der IndexedDB-Adapter im Web-Build, **WHEN** die Prüfungen aus AC-16, AC-21, AC-37 und AC-44 gegen ihn laufen, **THEN** bestehen alle; der Web-Testbau baut `ST` über einen Test-Seam mit der Fake-Uhr `U`, und der Block von `ST` gleicht `platz_st.bin` voll byteweise, 2^62+1 kommt bitgleich zurück, und die Datenbank ist eine andere als `/userfs` (Regel 2).
- **AC-39** (UI) **GIVEN** Chromium ohne beziehungsweise mit Emulation von `display-mode: standalone`, **WHEN** gestartet wird, **THEN** steht ohne Emulation das Band „Probe im Browser“, mit Emulation fehlt es, und `persist()` wird aufgerufen. Auf dem iPhone wird dasselbe im Safari-Tab und in der App von Hand geprüft. Je Fall liegt ein Screenshot in `production/qa/evidence/` (Regel 18).
- **AC-40** (UI) **GIVEN** jede Meldung, ausgelöst über Test-Schalter, **WHEN** sie erscheint, **THEN** liegt je Meldung ein Screenshot in `production/qa/evidence/`, und Ort und Aktion entsprechen UI Requirements. Die Meldungen sind „Nicht gesichert“, „Speicher voll“, „Speichern nicht möglich“, „Bitte aktualisieren“, „Datei beschädigt“, „Woanders geöffnet“, „Sichern hängt“, „Schon geladen“, „Einträge fehlen“ und der Import-Vergleich (Regel 19) (UX-Spec `spielstand.md`, SP-OQ-3, Entscheidung des Nutzers 2026-12-08: Anzeigetexte groß, der Status im Fließtext klein).

### Messung auf dem Referenzgerät iPhone 18 Pro

- **AC-41** (Messung) **GIVEN** das iPhone, **WHEN** im Safari-Tab als Datei und als Text exportiert und in der Home-Screen-App importiert wird, **THEN** ist die Prüfsumme des Simulationszustands in beiden gleich, und der Text kommt nach Kopieren und Einfügen vollständig an.
- **AC-42** (Messung) **GIVEN** echte Systeme auf dem iPhone, **WHEN** 100 Platzschreiben laufen, **THEN** dokumentiert das Protokoll `platz_bytes`, Median und Maximum der Schreibdauer und `k_schreiben`; liegt das Maximum über `platz_frist_ms`, ist das Kriterium nicht bestanden.
- **AC-43** (Messung) **GIVEN** `navigator.storage.estimate` vor und nach dem Anlegen einer Welt sowie nach N Journal-Einträgen, **WHEN** gemessen wird, **THEN** sind `o_idb`, `o_eintrag` und `klein_bytes` dokumentiert, und `speicher_bytes` ist gegen den gemessenen Zuwachs geprüft.

Nicht automatisch prüfbar: Einfrieren unter iOS, die 7-Tage-Löschung im Safari-Tab (einmal von Hand geprüft: nach 13 Tagen keine Löschung, Spike 3, Nachprüfung 2026-11-22), Android, und ob WebKit eine abgebrochene Transaktion vollständig zurückrollt (W3C §2.7.1; Einhaltung NOT SOURCEABLE; AC-37 stützt sich deshalb auf die Datenprüfsumme).

## Open Questions

| Frage | Verantwortlich | Ziel |
| ---- | ---- | ---- |
| Größe eines echten Platzes und Schreibdauer eines vollen Platzes; daraus `platz_frist_ms`, Prüfung von `platz_takt_s` (AC-42) | Messung mit echten Systemen | vor der ADR zum Speicher, spätestens vor dem ersten Sprint mit Spielstand (Entscheidung des Nutzers, 2026-11-13; Vorbehalt des Simulationskerns verschoben, dort entsprechend geändert) |
| Dauer des Kodierens am Ereignisrand; liegt sie über `c_max_us`, Kodieren in Scheiben | Messung, danach `gameplay-programmer` | mit AC-42 |
| Wiedergabezeit je Journal-Eintrag, `k_schreiben`, Zahl der KI-Kommandos im Log über `fenster_max_s` | Messung | mit AC-42 |
| Braucht das Journal eine harte Grenze bei dauerhaft scheiternden Plätzen? Im MVP nicht (Entscheidung des Nutzers, 2026-11-13) | Nutzer nach Messung von Speichermangel | Prüfpunkt A |
| Verhalten bei Speichermangel auf dem Referenzgerät; Vorabprüfung über `speicher_frei` | Messung | Prüfpunkt A |
| Löscht Safari den Tab-Speicher nach 7 Tagen? Bleibt der App-Speicher? Beantwortet für das Referenzgerät: nach 13 Tagen blieben beide, der Tab ohne `persist()` (Spike 3, Nachprüfung 2026-11-22). Offen bleibt, ob spätere WebKit-Versionen löschen; das Band bleibt deshalb. | 8-Tage-Nachprüfung aus Spike 3 | erledigt am 2026-11-22 |
| Einfrieren unter iOS ohne `freeze`-Signal: Folgen für Frist und Platzschreiben | Spike oder Messung | Prüfpunkt A |
| Android: `standalone`-Erkennung, `persist()`, IndexedDB | Spike | Prüfpunkt A |
| Hält WebKit das Zurückrollen (W3C IndexedDB 3.0, §2.7.1) und die Einreihung (§2.7.2) ein, und beendet es eine hängende Platztransaktion, hinter der ein neuer Tab beim Beanspruchen wartet? NOT SOURCEABLE | `engine-programmer`, Quellen oder Messung | vor der ADR zum Speicher |
| Base64-Auffüllung in Godot und Textgrenze der Zwischenablage auf dem iPhone (NOT SOURCEABLE) | Messung (AC-11, AC-41) | vor dem ersten Sprint mit Spielstand |
| Speicherweg IndexedDB über `JavaScriptBridge` und Ersatz für andere Ziele | `/architecture-decision` | ADR vor dem Bau |
| ~~Sicherungszeit (Regel 4, UR10): Was gilt im Vergleich bei gleicher Sicherungszeit? Welchen Wert erhält ein Platz älterer Formatversion ohne das Feld bei der Formatmigration? Übernimmt das Ersetzen (Regel 17) die Sicherungszeit des Blocks oder die Geräteuhr beim Schreiben? Die Lage des Felds im Kopf nach der Spielzeit ist ein Vorschlag; mit ihr entsteht `platz_st.bin` neu (AC-02, AC-38)~~ | Nutzer, `game-designer` (UX-Spec `spielstand.md`, SP-OQ-8) | Erledigt 2026-12-09 (Entscheidung des Nutzers 2026-12-09): Bei gleicher Sicherungszeit trägt kein Stand „älter“; ein Platz ohne das Feld erhält bei der Formatmigration 0, angezeigt als „unbekannt“; das Ersetzen übernimmt die Sicherungszeit des Blocks; das Feld bleibt direkt nach der Spielzeit. Nachgezogen in Regeln 4, 16, 17, Edge Cases, Fixtures, AC-25, AC-29, AC-31 |
| ~~Nachtrag: Fracht und Nachfrage, Schiffe und Reisen, Engpass und Grundsätze und Weltdaten nennen Spielstand nicht in ihren Dependencies~~ | jeweiliges GDD | Erledigt 2026-11-24: Fracht, Schiffe und Engpass sind nachgezogen, Weltdaten mit D7 |
| Inhalt von `messung` | GDD Test-Messung | erledigt (Test-Messung Approved, 2026-11-17) |
