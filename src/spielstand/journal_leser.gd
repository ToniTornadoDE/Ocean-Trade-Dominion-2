## Wandelt die gelesenen Werte des Stores `journal` in Wiedergabe-Einträge für den Kern
## (Ladereihenfolge Schritt 6, ADR-0002 §9; Story spielstand/033).
##
## Ein Wert mit falscher Länge, Prüfsumme oder unlesbarem Wertbaum wird zu einem Eintrag mit
## [code]ok = false[/code]; die Auswahl des Kerns bricht dort ab (Regel 26).
class_name JournalLeser
extends RefCounted


## Wandelt [param werte] (Eintragswerte, wie [method Journal.eintrag_bauen] sie baut) in Einträge.
## Die Kommandoart bleibt Text (Befund K1); die Reihenfolge der Werte bleibt erhalten.
static func eintraege_lesen(werte: Array[PackedByteArray]) -> Array[JournalWiedergabe.Eintrag]:
	var liste: Array[JournalWiedergabe.Eintrag] = []
	for wert: PackedByteArray in werte:
		var gelesen: Journal.Eintrag = Journal.eintrag_lesen(wert)
		var eintrag: JournalWiedergabe.Eintrag = JournalWiedergabe.Eintrag.new()
		eintrag.ok = gelesen.ok
		eintrag.log_index = gelesen.log_index
		eintrag.generation = gelesen.generation
		eintrag.baum = gelesen.kommando
		liste.append(eintrag)
	return liste
