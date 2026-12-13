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


## Beansprucht die nächste Generation über alle drei Stores, liest und löscht die Marke
## ersetzen_offen. [param ersetzen_marke] true: schreibt die Marke mit der neuen
## Generation (§18). [code]daten[/code]: neue Generation (8 Byte BE), danach der Wert der
## gelesenen Marke (8 Byte BE) oder nichts.
@abstract func beanspruchen(auftrag_id: int, ersetzen_marke: bool) -> void


## Schreibt einen Wert in einen Store. Bricht ab, wenn [param generation] kleiner ist
## als der Wächter des Stores.
@abstract func schreiben(auftrag_id: int, store: StringName, schluessel: PackedByteArray,
		daten: PackedByteArray, generation: int) -> void


## Entfernt Journal-Einträge bis einschließlich [param schluessel_bis]. Text-Schlüssel
## bleiben unberührt (Architektur-Review E10).
@abstract func loeschen_bis(auftrag_id: int, store: StringName, schluessel_bis: PackedByteArray,
		generation: int) -> void


## Liest alle Einträge eines Stores. Beim Journal liefert die Antwort die Text-Schlüssel
## getrennt von den Einträgen (Format: [AdapterFormat]).
@abstract func lesen_alle(auftrag_id: int, store: StringName) -> void
