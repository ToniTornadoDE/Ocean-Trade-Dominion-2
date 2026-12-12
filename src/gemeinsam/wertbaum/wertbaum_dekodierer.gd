## Liest einen mit `WertbaumKodierer` erzeugten Block zurück in einen Wertbaum
## (ADR-0002 §7). Streng: ein Block, der der Kodierung nicht entspricht,
## scheitert mit einem Fehler, statt teilweise gelesen zu werden. Hängt von
## keinem anderen Modul ab.
class_name WertbaumDekodierer
extends RefCounted


## Ergebnis des Dekodierens.
class Ergebnis:
	extends RefCounted
	## true, wenn der ganze Block gelesen wurde.
	var ok: bool = false
	## Der gelesene Wert (Ganzzahl, String, PackedByteArray, Array oder Dictionary); bei Fehler null.
	var wert: Variant = null
	## Lesbare Ursache mit Byte-Position; sonst "".
	var fehler_text: String = ""


var _daten: PackedByteArray = PackedByteArray()
var _pos: int = 0
var _fehler: String = ""


## Dekodiert `daten` vollständig. Übrige Bytes nach dem Wert sind ein Fehler.
## Tabellen kommen als Dictionary in aufsteigender Schlüsselfolge zurück.
static func dekodieren(daten: PackedByteArray) -> Ergebnis:
	var leser: WertbaumDekodierer = WertbaumDekodierer.new()
	leser._daten = daten
	var ergebnis: Ergebnis = Ergebnis.new()
	var wert: Variant = leser._lies_wert(0)
	if leser._fehler.is_empty() and leser._pos != daten.size():
		leser._fehler = "Byte %d: %d Bytes nach dem Wert" % [leser._pos, daten.size() - leser._pos]
	if leser._fehler.is_empty():
		ergebnis.ok = true
		ergebnis.wert = wert
	else:
		ergebnis.fehler_text = leser._fehler
	return ergebnis


func _scheitern(text: String) -> Variant:
	if _fehler.is_empty():
		_fehler = "Byte %d: %s" % [_pos, text]
	return null


func _lies_int64() -> int:
	if _daten.size() - _pos < 8:
		_scheitern("Block endet vor einer Ganzzahl")
		return 0
	var wert: int = _daten.decode_s64(_pos)
	_pos += 8
	return wert


## Liest eine Länge oder Anzahl; sie muss in die restlichen Bytes passen.
func _lies_laenge() -> int:
	var n: int = _lies_int64()
	if not _fehler.is_empty():
		return 0
	if n < 0 or n > _daten.size() - _pos:
		_scheitern("Länge oder Anzahl %d passt nicht in den Block" % n)
		return 0
	return n


func _lies_wert(tiefe: int) -> Variant:
	if tiefe > WertbaumKodierer.MAX_TIEFE:
		return _scheitern("Verschachtelung tiefer als %d" % WertbaumKodierer.MAX_TIEFE)
	if _pos >= _daten.size():
		return _scheitern("Block endet vor einer Typmarke")
	var typ: int = _daten[_pos]
	_pos += 1
	match typ:
		WertbaumKodierer.TYP_GANZZAHL:
			var wert: int = _lies_int64()
			return wert if _fehler.is_empty() else null
		WertbaumKodierer.TYP_TEXT:
			return _lies_text()
		WertbaumKodierer.TYP_BYTES:
			var n: int = _lies_laenge()
			if not _fehler.is_empty():
				return null
			var roh: PackedByteArray = _daten.slice(_pos, _pos + n)
			_pos += n
			return roh
		WertbaumKodierer.TYP_LISTE:
			var anzahl: int = _lies_laenge()
			if not _fehler.is_empty():
				return null
			var liste: Array = []
			for i: int in anzahl:
				var element: Variant = _lies_wert(tiefe + 1)
				if not _fehler.is_empty():
					return null
				liste.append(element)
			return liste
		WertbaumKodierer.TYP_TABELLE:
			return _lies_tabelle(tiefe)
	_pos -= 1
	return _scheitern("unbekannte Typmarke %d" % typ)


func _lies_text() -> Variant:
	var n: int = _lies_laenge()
	if not _fehler.is_empty():
		return null
	var roh: PackedByteArray = _daten.slice(_pos, _pos + n)
	var text: String = roh.get_string_from_utf8()
	if text.to_utf8_buffer() != roh:
		return _scheitern("Text ist kein gültiges UTF-8")
	_pos += n
	return text


func _lies_tabelle(tiefe: int) -> Variant:
	var anzahl: int = _lies_laenge()
	if not _fehler.is_empty():
		return null
	var tabelle: Dictionary = {}
	var art: int = -1
	var letzter: Variant = null
	for i: int in anzahl:
		if _pos >= _daten.size():
			return _scheitern("Block endet vor einem Schlüssel")
		var schluessel_art: int = _daten[_pos]
		if schluessel_art != WertbaumKodierer.TYP_GANZZAHL and schluessel_art != WertbaumKodierer.TYP_TEXT:
			return _scheitern("Tabellenschlüssel mit Typmarke %d" % schluessel_art)
		if art != -1 and schluessel_art != art:
			return _scheitern("Tabelle mischt Ganzzahl- und Text-Schlüssel")
		art = schluessel_art
		var schluessel: Variant = _lies_wert(tiefe + 1)
		if not _fehler.is_empty():
			return null
		if letzter != null and not _aufsteigend(letzter, schluessel):
			return _scheitern("Tabellenschlüssel nicht streng aufsteigend")
		letzter = schluessel
		var wert: Variant = _lies_wert(tiefe + 1)
		if not _fehler.is_empty():
			return null
		tabelle[schluessel] = wert
	return tabelle


func _aufsteigend(davor: Variant, danach: Variant) -> bool:
	if typeof(davor) == TYPE_INT:
		return int(davor) < int(danach)
	return WertbaumKodierer.bytes_kleiner(String(davor).to_utf8_buffer(), String(danach).to_utf8_buffer())
