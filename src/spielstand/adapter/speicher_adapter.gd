## Interne Schnittstelle des Spielstands zum rohen Speicher (ADR-0002 §1, Key Interfaces).
##
## Zwei Implementierungen: [FakeAdapter] für headless, CI und Tests, und der
## IdbAdapter für den Web-Build (Story 027). Jeder Auftrag trägt eine Auftrags-ID;
## das Ergebnis kommt über [signal fertig]. Ein Schreiben gilt erst als bestätigt,
## wenn [signal fertig] mit &"ok" meldet (ADR-0002 §3).
##
## Ergebniswerte: &"ok", &"gescheitert", &"speicher_voll" (Quota-Fehler, nichts geschrieben),
## &"woanders_geoeffnet" (Wächter höher als die eigene Generation, es wurde nichts
## geschrieben, ADR-0002 §4).
@abstract
class_name SpeicherAdapter
extends RefCounted

## Ein Auftrag ist beendet. [param daten] trägt bei [method beanspruchen] und
## [method lesen_alle] die Antwort (Format: [AdapterFormat]), sonst nichts.
signal fertig(auftrag_id: int, ergebnis: StringName, daten: PackedByteArray)


## (ADR-0002 V8) Öffnet die Datenbank mit den drei Stores, vor jedem anderen Auftrag, einmal je
## Verbindung; nach dem Schließen im Wiederholungsweg von §17 ist genau ein erneutes Öffnen
## zulässig. Asynchron wie alle Aufträge: das Ergebnis kommt über [signal fertig] mit leerem
## [code]daten[/code], nur &"ok" oder &"gescheitert" (fehlende Datenbank, scheiterndes Öffnen;
## onblocked ist kein Fehler). Danach scheitert jeder Auftrag mit &"gescheitert", ohne
## Transaktion (Spielstand AC-34).
@abstract func oeffnen(auftrag_id: int) -> void


## (ADR-0002 §17, Story 022) Schließt die Verbindung zur Datenbank, synchron und ohne Antwort.
## Die Ladepipeline ruft es im Wiederholungsweg nach einem gescheiterten Beanspruchen; danach ist
## genau ein erneutes [method oeffnen] zulässig. Ohne offene Verbindung tut es nichts.
@abstract func schliessen() -> void


## Beansprucht die nächste Generation über alle drei Stores, liest und löscht die Marke
## ersetzen_offen. [param ersetzen_marke] true: schreibt die Marke mit der neuen
## Generation (§18). [code]daten[/code]: neue Generation (8 Byte BE), danach der Wert der
## gelesenen Marke (8 Byte BE) oder nichts. Besteht die Marke import_geladen (§19), liest und löscht der
## Auftrag auch sie: dann 24 Byte (Generation, ersetzen_offen oder −1, import_geladen).
@abstract func beanspruchen(auftrag_id: int, ersetzen_marke: bool) -> void


## Schreibt einen Wert in einen Store. Bricht ab, wenn [param generation] kleiner ist
## als der Wächter des Stores.
@abstract func schreiben(auftrag_id: int, store: StringName, schluessel: PackedByteArray,
		daten: PackedByteArray, generation: int) -> void


## (ADR-0015, Story spielstand/049) Löscht den Schlüssel [param schluessel] im Store [param store] in einer
## Transaktion; Wächterprüfung wie bei [method schreiben]. Ohne den Schlüssel gelingt der Auftrag ohne Wirkung
## (&"ok"). Ergebnis nur über [signal fertig], ohne Daten. Journal-Einträge (16-Byte-Schlüssel) löscht der Weg nicht.
@abstract func loeschen(auftrag_id: int, store: StringName, schluessel: PackedByteArray,
		generation: int) -> void


## Entfernt Journal-Einträge bis einschließlich [param schluessel_bis]. Text-Schlüssel
## bleiben unberührt (Architektur-Review E10).
@abstract func loeschen_bis(auftrag_id: int, store: StringName, schluessel_bis: PackedByteArray,
		generation: int) -> void


## (Story 019, Spielstand Regel 17) Ersetzt in einer einzigen Transaktion auf dem Store
## `journal` alle Einträge durch die Paare aus [param schluessel] und [param werte] (gleiche
## Länge, Schlüssel nach [method AdapterFormat.journal_schluessel]) und löscht die Marke
## ersetzen_offen. Sie schreibt die Marke import_geladen mit [param generation] (§19, Story 050).
## Andere Text-Schlüssel bleiben. Scheitert sie, rollt alles zurück
## (alte Einträge und Marke bleiben). Wächterprüfung wie bei [method schreiben]; Ergebnis nur
## über [signal fertig], ohne Daten.
@abstract func journal_ersetzen(auftrag_id: int, schluessel: Array[PackedByteArray],
		werte: Array[PackedByteArray], generation: int) -> void


## Liest alle Einträge eines Stores. Beim Journal liefert die Antwort die Text-Schlüssel
## getrennt von den Einträgen (Format: [AdapterFormat]).
@abstract func lesen_alle(auftrag_id: int, store: StringName) -> void


## (Story 028, GDD Regel 18) Fragt, ob das Spiel als Home-Screen-App läuft
## ([code]display-mode: standalone[/code]). Das Ergebnis kommt über [signal fertig] als &"ok";
## [code]daten[/code] trägt ein Byte: 1 App, 0 Tab. Fehlt die Browser-Speicher-API, ist die
## Antwort 0 (das Spiel gilt als Tab).
@abstract func anzeigeart_abfragen(auftrag_id: int) -> void


## (Story 028, GDD Regel 18) Ruft [code]navigator.storage.persist()[/code]. Ergebnis &"ok";
## [code]daten[/code] trägt ein Byte: 1 gewährt, 0 nicht gewährt oder nicht verfügbar.
@abstract func persist_anfragen(auftrag_id: int) -> void


## (Story 028, TR-spielstand-014) Ruft [code]navigator.storage.estimate()[/code]. Ergebnis &"ok";
## [code]daten[/code] trägt 16 Byte: Quota und belegte Bytes, je 8 Byte BE (nie als JS-Zahl über die
## Brücke). Fehlt die Browser-Speicher-API oder scheitert der Aufruf, kommt &"gescheitert".
@abstract func speicher_schaetzen(auftrag_id: int) -> void
