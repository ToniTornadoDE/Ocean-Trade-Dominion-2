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


## Wandelt die Antwort von [method SpeicherAdapter.lesen_alle] auf dem Store `journal`. Log-Index und Generation kommen
## aus dem Schlüssel, damit auch ein beschädigter Wert seine Stelle behält; weicht der Kopf des Werts davon ab, gilt der
## Eintrag als beschädigt. Text-Schlüssel (Wächter, `ersetzen_offen`, `import_geladen`) stehen nicht in den Einträgen.
static func aus_antwort(antwort: AdapterFormat.LesenAntwort) -> Array[JournalWiedergabe.Eintrag]:
	var liste: Array[JournalWiedergabe.Eintrag] = eintraege_lesen(antwort.werte)
	for i: int in liste.size():
		var log_index: int = AdapterFormat.bytes_zu_int(antwort.schluessel[i], 0)
		var generation: int = AdapterFormat.bytes_zu_int(antwort.schluessel[i], 8)
		var eintrag: JournalWiedergabe.Eintrag = liste[i]
		eintrag.ok = eintrag.ok and eintrag.log_index == log_index and eintrag.generation == generation
		eintrag.log_index = log_index
		eintrag.generation = generation
	return liste


## Schritt 6: die Einträge ab [param log_ende] mit einer Generation von mindestens [param journal_basis], aufsteigend, je
## Log-Index nur die höchste Generation. Der erste beschädigte Eintrag ist der letzte der Liste; der Kern endet dort.
## [br]Ein Eintrag mit kleinerer Generation als ein früherer Log-Index gehört zu einem abgeschnittenen Rest: Ein neuerer
## Tab hatte davor neu begonnen. Er entfällt, sonst käme der Rest mit dem nächsten Laden zurück (Kern Regel 26).
static func auswaehlen(eintraege: Array[JournalWiedergabe.Eintrag], log_ende: int,
		journal_basis: int) -> Array[JournalWiedergabe.Eintrag]:
	var je_index: Dictionary[int, JournalWiedergabe.Eintrag] = {}
	for eintrag: JournalWiedergabe.Eintrag in eintraege:
		if eintrag.log_index < log_ende or eintrag.generation < journal_basis:
			continue
		if not je_index.has(eintrag.log_index) or je_index[eintrag.log_index].generation < eintrag.generation:
			je_index[eintrag.log_index] = eintrag
	var indizes: Array[int] = je_index.keys()
	indizes.sort()
	var gewaehlt: Array[JournalWiedergabe.Eintrag] = []
	var generation: int = journal_basis
	for log_index: int in indizes:
		var eintrag: JournalWiedergabe.Eintrag = je_index[log_index]
		if eintrag.generation < generation:
			continue
		generation = eintrag.generation
		gewaehlt.append(eintrag)
		if not eintrag.ok:
			break
	return gewaehlt
