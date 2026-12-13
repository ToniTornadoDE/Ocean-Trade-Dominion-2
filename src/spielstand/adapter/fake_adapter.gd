## Speicher-Adapter im Arbeitsspeicher für headless, CI, Golden-Run und Tests
## (ADR-0002 §14). Läuft ohne Szenenbaum.
##
## Hält die drei Stores [code]klein[/code], [code]journal[/code], [code]plaetze[/code], bildet
## Wächter (§4) und die Marke ersetzen_offen (§18) nach und führt ein
## [method protokoll] aller Transaktionen. Hier läuft jede Transaktion sofort, gelingt
## und meldet [signal fertig] noch innerhalb des Aufrufs. Einreihung und
## Fehlerinjektion folgen in Story 005.
##
## Dies ist der IndexedDB-Fake unter dem [SpeicherAdapter]. Er ist nicht der
## [FakeSpeicher], der den SpeicherPort für Kern-Tests ersetzt.
class_name FakeAdapter
extends SpeicherAdapter

## Ergebnis eines Auftrags, der gelungen ist.
const OK: StringName = &"ok"
## Ergebnis, wenn der Wächter höher ist als die eigene Generation.
const WOANDERS_GEOEFFNET: StringName = &"woanders_geoeffnet"
## Ergebnis bei unbekanntem Store oder unzulässiger Art für den Store.
const GESCHEITERT: StringName = &"gescheitert"

## Store-Name im Protokoll des Beanspruchens, das alle drei Stores umfasst.
const STORE_ALLE: StringName = &"alle"

const ART_BEANSPRUCHEN: StringName = &"beanspruchen"
const ART_SCHREIBEN: StringName = &"schreiben"
const ART_LOESCHEN_BIS: StringName = &"loeschen_bis"
const ART_LESEN_ALLE: StringName = &"lesen_alle"


## Eine Zeile des Protokolls: eine Transaktion mit Store, Art und Ausgang.
class ProtokollEintrag:
	extends RefCounted
	var auftrag_id: int = 0
	var store: StringName = &""
	var art: StringName = &""
	var ausgang: StringName = &""


# Store-Name -> Dictionary (Hex-Schlüssel -> [schluessel: PackedByteArray, wert: PackedByteArray]).
var _stores: Dictionary = {
	AdapterFormat.STORE_KLEIN: {},
	AdapterFormat.STORE_JOURNAL: {},
	AdapterFormat.STORE_PLAETZE: {},
}
var _protokoll: Array[ProtokollEintrag] = []


## Alle bisherigen Transaktionen in Reihenfolge (Kopie der Liste).
func protokoll() -> Array[ProtokollEintrag]:
	return _protokoll.duplicate()


## Inhalt eines Schlüssels, oder ein leeres Feld, wenn er fehlt. Nur für Tests und Prüfung.
func wert_lesen(store: StringName, schluessel: PackedByteArray) -> PackedByteArray:
	var eintrag: Variant = (_stores.get(store, {}) as Dictionary).get(schluessel.hex_encode())
	if eintrag == null:
		return PackedByteArray()
	return (eintrag as Array)[1] as PackedByteArray


## Ob ein Schlüssel im Store liegt. Nur für Tests und Prüfung.
func hat_schluessel(store: StringName, schluessel: PackedByteArray) -> bool:
	return (_stores.get(store, {}) as Dictionary).has(schluessel.hex_encode())


func beanspruchen(auftrag_id: int, ersetzen_marke: bool) -> void:
	var neu: int = AdapterFormat.bytes_zu_int(
			wert_lesen(AdapterFormat.STORE_KLEIN, _text(AdapterFormat.SCHLUESSEL_GENERATION))) + 1
	var neu_bytes: PackedByteArray = AdapterFormat.int_zu_bytes(neu)
	var marke_schluessel: PackedByteArray = _text(AdapterFormat.SCHLUESSEL_ERSETZEN_OFFEN)
	var daten: PackedByteArray = neu_bytes.duplicate()
	if hat_schluessel(AdapterFormat.STORE_JOURNAL, marke_schluessel):
		daten.append_array(wert_lesen(AdapterFormat.STORE_JOURNAL, marke_schluessel))
		_entfernen(AdapterFormat.STORE_JOURNAL, marke_schluessel)
	_ablegen(AdapterFormat.STORE_KLEIN, _text(AdapterFormat.SCHLUESSEL_GENERATION), neu_bytes)
	_ablegen(AdapterFormat.STORE_JOURNAL, _text(AdapterFormat.SCHLUESSEL_WAECHTER), neu_bytes)
	_ablegen(AdapterFormat.STORE_PLAETZE, _text(AdapterFormat.SCHLUESSEL_WAECHTER), neu_bytes)
	if ersetzen_marke:
		_ablegen(AdapterFormat.STORE_JOURNAL, marke_schluessel, neu_bytes)
	_abschliessen(auftrag_id, STORE_ALLE, ART_BEANSPRUCHEN, OK, daten)


func schreiben(auftrag_id: int, store: StringName, schluessel: PackedByteArray,
		daten: PackedByteArray, generation: int) -> void:
	if not _stores.has(store):
		_abschliessen(auftrag_id, store, ART_SCHREIBEN, GESCHEITERT)
		return
	if generation < _waechter(store):
		_abschliessen(auftrag_id, store, ART_SCHREIBEN, WOANDERS_GEOEFFNET)
		return
	_ablegen(store, schluessel, daten)
	_abschliessen(auftrag_id, store, ART_SCHREIBEN, OK)


func loeschen_bis(auftrag_id: int, store: StringName, schluessel_bis: PackedByteArray,
		generation: int) -> void:
	if store != AdapterFormat.STORE_JOURNAL:
		_abschliessen(auftrag_id, store, ART_LOESCHEN_BIS, GESCHEITERT)
		return
	if generation < _waechter(store):
		_abschliessen(auftrag_id, store, ART_LOESCHEN_BIS, WOANDERS_GEOEFFNET)
		return
	var grenze: String = schluessel_bis.hex_encode()
	var eintraege: Dictionary = _stores[store] as Dictionary
	for hex: String in eintraege.keys():
		var schluessel: PackedByteArray = (eintraege[hex] as Array)[0] as PackedByteArray
		if _ist_eintrag(store, schluessel) and hex <= grenze:
			eintraege.erase(hex)
	_abschliessen(auftrag_id, store, ART_LOESCHEN_BIS, OK)


func lesen_alle(auftrag_id: int, store: StringName) -> void:
	if not _stores.has(store):
		_abschliessen(auftrag_id, store, ART_LESEN_ALLE, GESCHEITERT)
		return
	var texte: Dictionary = {}
	var eintraege: Array = []
	var hexe: Array = (_stores[store] as Dictionary).keys()
	hexe.sort()
	for hex: String in hexe:
		var paar: Array = (_stores[store] as Dictionary)[hex] as Array
		if _ist_eintrag(store, paar[0] as PackedByteArray):
			eintraege.append(paar)
		else:
			texte[(paar[0] as PackedByteArray).get_string_from_utf8()] = paar[1]
	_abschliessen(auftrag_id, store, ART_LESEN_ALLE, OK, AdapterFormat.antwort_bauen(texte, eintraege))


# Im Store journal sind nur Schlüssel von 16 Byte Einträge; alles andere ist Text.
func _ist_eintrag(store: StringName, schluessel: PackedByteArray) -> bool:
	return store == AdapterFormat.STORE_JOURNAL \
			and schluessel.size() == AdapterFormat.JOURNAL_SCHLUESSEL_LAENGE


# Wächter des Stores: Generationseintrag in klein, Wächterkopie sonst; 0, wenn leer.
func _waechter(store: StringName) -> int:
	var schluessel: String = AdapterFormat.SCHLUESSEL_GENERATION \
			if store == AdapterFormat.STORE_KLEIN else AdapterFormat.SCHLUESSEL_WAECHTER
	return AdapterFormat.bytes_zu_int(wert_lesen(store, _text(schluessel)))


func _ablegen(store: StringName, schluessel: PackedByteArray, wert: PackedByteArray) -> void:
	(_stores[store] as Dictionary)[schluessel.hex_encode()] = [schluessel.duplicate(), wert.duplicate()]


func _entfernen(store: StringName, schluessel: PackedByteArray) -> void:
	(_stores[store] as Dictionary).erase(schluessel.hex_encode())


func _text(name: String) -> PackedByteArray:
	return AdapterFormat.text_schluessel(name)


func _abschliessen(auftrag_id: int, store: StringName, art: StringName, ausgang: StringName,
		daten: PackedByteArray = PackedByteArray()) -> void:
	var eintrag: ProtokollEintrag = ProtokollEintrag.new()
	eintrag.auftrag_id = auftrag_id
	eintrag.store = store
	eintrag.art = art
	eintrag.ausgang = ausgang
	_protokoll.append(eintrag)
	fertig.emit(auftrag_id, ausgang, daten)
