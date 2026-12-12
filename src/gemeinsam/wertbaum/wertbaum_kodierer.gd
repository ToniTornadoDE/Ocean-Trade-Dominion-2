## Kodiert einen Wertbaum aus fünf Arten in das kanonische Binärformat
## (ADR-0002 §7, Spielstand Regel 5). Hängt von keinem anderen Modul ab.
##
## Arten: Ganzzahl (Typmarke 0, int64 Little Endian), Text (1, Länge + UTF-8),
## Bytes (2, Länge + Inhalt), Liste (3, Anzahl + Werte), Tabelle (4, Anzahl +
## Paare aus Schlüssel und Wert). Längen und Anzahlen sind int64 in 8 Byte.
## Tabellen haben nur Ganzzahl- oder nur Text-Schlüssel; der Kodierer sortiert
## selbst (Ganzzahlen aufsteigend mit Vorzeichen, Texte nach UTF-8-Bytes), die
## Einfügefolge des Aufrufers spielt keine Rolle. Fließkomma, gemischte
## Schlüssel und jede andere Art lassen das Kodieren scheitern: ein
## Rückgabewert mit Pfad, kein Absturz.
class_name WertbaumKodierer
extends RefCounted

## Typmarke Ganzzahl.
const TYP_GANZZAHL: int = 0
## Typmarke Text.
const TYP_TEXT: int = 1
## Typmarke Bytes.
const TYP_BYTES: int = 2
## Typmarke Liste.
const TYP_LISTE: int = 3
## Typmarke Tabelle.
const TYP_TABELLE: int = 4
## Größte erlaubte Verschachtelungstiefe (Schutz vor Stapelüberlauf und Zyklen).
const MAX_TIEFE: int = 64


## Ergebnis des Kodierens.
class Ergebnis:
	extends RefCounted
	## true, wenn kodiert wurde.
	var ok: bool = false
	## Der kodierte Block; bei Fehler leer.
	var bytes: PackedByteArray = PackedByteArray()
	## Pfad des betroffenen Werts, zum Beispiel `$["a"][2]`; sonst "".
	var fehler_pfad: String = ""
	## Lesbare Ursache; nennt den betroffenen Schlüssel. Sonst "".
	var fehler_text: String = ""


var _puffer: PackedByteArray = PackedByteArray()
var _fehler_pfad: String = ""
var _fehler_text: String = ""


## Kodiert `wert`. Bei Fehler ist `ok` false und `fehler_pfad`/`fehler_text` sind gesetzt.
static func kodieren(wert: Variant) -> Ergebnis:
	var kodierer: WertbaumKodierer = WertbaumKodierer.new()
	var ergebnis: Ergebnis = Ergebnis.new()
	if kodierer._schreibe_wert(wert, "$", 0):
		ergebnis.ok = true
		ergebnis.bytes = kodierer._puffer
	else:
		ergebnis.fehler_pfad = kodierer._fehler_pfad
		ergebnis.fehler_text = kodierer._fehler_text
	return ergebnis


## Vergleicht zwei Byte-Folgen lexikographisch; wahr, wenn `a` vor `b` steht.
static func bytes_kleiner(a: PackedByteArray, b: PackedByteArray) -> bool:
	var n: int = mini(a.size(), b.size())
	for i: int in n:
		if a[i] != b[i]:
			return a[i] < b[i]
	return a.size() < b.size()


func _scheitern(pfad: String, text: String) -> bool:
	_fehler_pfad = pfad
	_fehler_text = "%s: %s" % [pfad, text]
	return false


func _schreibe_int64(wert: int) -> void:
	var o: int = _puffer.size()
	_puffer.resize(o + 8)
	_puffer.encode_s64(o, wert)


func _schreibe_wert(wert: Variant, pfad: String, tiefe: int) -> bool:
	if tiefe > MAX_TIEFE:
		return _scheitern(pfad, "Verschachtelung tiefer als %d" % MAX_TIEFE)
	match typeof(wert):
		TYPE_INT:
			_puffer.append(TYP_GANZZAHL)
			_schreibe_int64(wert)
		TYPE_STRING, TYPE_STRING_NAME:
			var utf8: PackedByteArray = String(wert).to_utf8_buffer()
			_puffer.append(TYP_TEXT)
			_schreibe_int64(utf8.size())
			_puffer.append_array(utf8)
		TYPE_PACKED_BYTE_ARRAY:
			var roh: PackedByteArray = wert
			_puffer.append(TYP_BYTES)
			_schreibe_int64(roh.size())
			_puffer.append_array(roh)
		TYPE_ARRAY:
			var liste: Array = wert
			_puffer.append(TYP_LISTE)
			_schreibe_int64(liste.size())
			for i: int in liste.size():
				if not _schreibe_wert(liste[i], "%s[%d]" % [pfad, i], tiefe + 1):
					return false
		TYPE_DICTIONARY:
			return _schreibe_tabelle(wert, pfad, tiefe)
		TYPE_FLOAT:
			return _scheitern(pfad, "Fließkommawert %s ist im Wertbaum nicht erlaubt" % str(wert))
		_:
			return _scheitern(pfad, "Art %d ist im Wertbaum nicht erlaubt" % typeof(wert))
	return true


func _schreibe_tabelle(tabelle: Dictionary, pfad: String, tiefe: int) -> bool:
	var ganze: Array[int] = []
	var texte: Array[String] = []
	var fremde: Array[String] = []
	for schluessel: Variant in tabelle.keys():
		match typeof(schluessel):
			TYPE_INT:
				ganze.append(schluessel)
			TYPE_STRING, TYPE_STRING_NAME:
				texte.append(String(schluessel))
			_:
				fremde.append(str(schluessel))
	if not fremde.is_empty():
		fremde.sort()
		return _scheitern("%s[%s]" % [pfad, fremde[0]], "Schlüssel %s hat keine erlaubte Art (nur Ganzzahl oder Text)" % fremde[0])
	if not ganze.is_empty() and not texte.is_empty():
		texte.sort_custom(func(a: String, b: String) -> bool: return bytes_kleiner(a.to_utf8_buffer(), b.to_utf8_buffer()))
		return _scheitern("%s[\"%s\"]" % [pfad, texte[0]], "Tabelle mischt Ganzzahl- und Text-Schlüssel; Text-Schlüssel \"%s\"" % texte[0])
	_puffer.append(TYP_TABELLE)
	_schreibe_int64(tabelle.size())
	if not ganze.is_empty():
		ganze.sort()
		for schluessel: int in ganze:
			var kind: String = "%s[%d]" % [pfad, schluessel]
			_puffer.append(TYP_GANZZAHL)
			_schreibe_int64(schluessel)
			if not _schreibe_wert(tabelle[schluessel], kind, tiefe + 1):
				return false
	else:
		texte.sort_custom(func(a: String, b: String) -> bool: return bytes_kleiner(a.to_utf8_buffer(), b.to_utf8_buffer()))
		for schluessel: String in texte:
			var kind: String = "%s[\"%s\"]" % [pfad, schluessel]
			var utf8: PackedByteArray = schluessel.to_utf8_buffer()
			_puffer.append(TYP_TEXT)
			_schreibe_int64(utf8.size())
			_puffer.append_array(utf8)
			if not _schreibe_wert(tabelle[schluessel], kind, tiefe + 1):
				return false
	return true
