## Byte-Formate zwischen Spielstand und [SpeicherAdapter] (ADR-0002 §2, §5).
##
## Alle int64-Werte gehen als 8 Byte Big Endian. Die Antwort von
## [method SpeicherAdapter.lesen_alle] ist eine Folge von Sätzen:
## [code][Art u8][Schlüssellänge u32 BE][Schlüssel][Wertlänge u32 BE][Wert][/code].
## Art 0 ist ein Text-Schlüssel, Art 1 ein Journal-Eintrag. Text-Schlüssel stehen
## vor allen Einträgen, die Einträge in Schlüsselreihenfolge.
class_name AdapterFormat
extends RefCounted

## Store für Generationseintrag, zuletzt_aktiv und Zielzeit.
const STORE_KLEIN: StringName = &"klein"
## Store für Wächterkopie, Marke und Journal-Einträge.
const STORE_JOURNAL: StringName = &"journal"
## Store für Wächterkopie und die Plätze A und B.
const STORE_PLAETZE: StringName = &"plaetze"

## Text-Schlüssel der Wächterkopie in `journal` und `plaetze`.
const SCHLUESSEL_WAECHTER: String = "waechter"
## Text-Schlüssel der Marke eines offenen Ersetzens (§18) in `journal`.
const SCHLUESSEL_ERSETZEN_OFFEN: String = "ersetzen_offen"
## Text-Schlüssel der Marke eines geladenen Imports (§19) in `journal`: die Generation des Ersetzens, 8 Byte Big Endian.
## Antwort von `SpeicherAdapter.beanspruchen`: 8 Byte Generation; 16 Byte mit `ersetzen_offen`; 24 Byte mit
## `ersetzen_offen` (−1, wenn sie fehlt) und `import_geladen`.
const SCHLUESSEL_IMPORT_GELADEN: String = "import_geladen"
## Text-Schlüssel des Generationseintrags in `klein`.
const SCHLUESSEL_GENERATION: String = "generation"

## Länge eines Journal-Schlüssels: Log-Index und Generation, je 8 Byte.
const JOURNAL_SCHLUESSEL_LAENGE: int = 16

const ART_TEXT: int = 0
const ART_EINTRAG: int = 1


## Entpackte Antwort von lesen_alle.
class LesenAntwort:
	extends RefCounted
	## Text-Schlüssel (String) auf Wert (PackedByteArray).
	var texte: Dictionary = {}
	## Schlüssel der Journal-Einträge in Reihenfolge.
	var schluessel: Array[PackedByteArray] = []
	## Werte der Journal-Einträge, parallel zu [member schluessel].
	var werte: Array[PackedByteArray] = []


## int64 als 8 Byte Big Endian.
static func int_zu_bytes(wert: int) -> PackedByteArray:
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(8)
	for i: int in 8:
		bytes[7 - i] = (wert >> (8 * i)) & 0xFF
	return bytes


## 8 Byte Big Endian als int64 ab [param start]; 0, wenn zu wenig Bytes da sind.
static func bytes_zu_int(bytes: PackedByteArray, start: int = 0) -> int:
	if bytes.size() < start + 8:
		return 0
	var wert: int = 0
	for i: int in 8:
		wert = (wert << 8) | bytes[start + i]
	return wert


## Journal-Schlüssel: Log-Index, dann Generation, je 8 Byte Big Endian.
static func journal_schluessel(log_index: int, generation: int) -> PackedByteArray:
	var bytes: PackedByteArray = int_zu_bytes(log_index)
	bytes.append_array(int_zu_bytes(generation))
	return bytes


## Text-Schlüssel als UTF-8-Bytes.
static func text_schluessel(text: String) -> PackedByteArray:
	return text.to_utf8_buffer()


## Bündelt Schlüssel-Wert-Paare für die Brücke (Story 019): u32 Anzahl, je Paar u32 Länge und
## Bytes des Schlüssels, u32 Länge und Bytes des Werts, alles Big Endian. Die Brücke teilt den
## Puffer wieder auf.
static func paare_buendeln(schluessel: Array[PackedByteArray], werte: Array[PackedByteArray]) -> PackedByteArray:
	var aus: PackedByteArray = _u32_bytes(schluessel.size())
	for i: int in schluessel.size():
		aus.append_array(_u32_bytes(schluessel[i].size()))
		aus.append_array(schluessel[i])
		aus.append_array(_u32_bytes(werte[i].size()))
		aus.append_array(werte[i])
	return aus


## Baut die Antwort von lesen_alle aus Text-Einträgen und Journal-Einträgen.
## [param eintraege] bildet den Hex-Schlüssel auf [code][schluessel, wert][/code] ab und
## ist bereits sortiert.
static func antwort_bauen(texte: Dictionary, eintraege: Array) -> PackedByteArray:
	var aus: PackedByteArray = PackedByteArray()
	for name: String in texte:
		_satz_anhaengen(aus, ART_TEXT, name.to_utf8_buffer(), texte[name] as PackedByteArray)
	for eintrag: Array in eintraege:
		_satz_anhaengen(aus, ART_EINTRAG, eintrag[0] as PackedByteArray, eintrag[1] as PackedByteArray)
	return aus


## Entpackt die Antwort von lesen_alle. Prüft jede Grenze: Ein gekürzter oder beschädigter
## Puffer, eine unbekannte Art oder Bytes nach dem letzten Satz ergeben null statt eines
## Indexfehlers.
static func antwort_lesen(daten: PackedByteArray) -> LesenAntwort:
	var antwort: LesenAntwort = LesenAntwort.new()
	var pos: int = 0
	var ende: int = daten.size()
	while pos < ende:
		# Art (1) und Schlüssellänge (4)
		if ende - pos < 5:
			return null
		var art: int = daten[pos]
		if art != ART_TEXT and art != ART_EINTRAG:
			return null
		var schluessel_laenge: int = _u32(daten, pos + 1)
		pos += 5
		if schluessel_laenge > ende - pos:
			return null
		var schluessel: PackedByteArray = daten.slice(pos, pos + schluessel_laenge)
		pos += schluessel_laenge
		# Wertlänge (4)
		if ende - pos < 4:
			return null
		var wert_laenge: int = _u32(daten, pos)
		pos += 4
		if wert_laenge > ende - pos:
			return null
		var wert: PackedByteArray = daten.slice(pos, pos + wert_laenge)
		pos += wert_laenge
		if art == ART_TEXT:
			antwort.texte[schluessel.get_string_from_utf8()] = wert
		else:
			antwort.schluessel.append(schluessel)
			antwort.werte.append(wert)
	return antwort


static func _satz_anhaengen(aus: PackedByteArray, art: int, schluessel: PackedByteArray,
		wert: PackedByteArray) -> void:
	aus.append(art)
	aus.append_array(_u32_bytes(schluessel.size()))
	aus.append_array(schluessel)
	aus.append_array(_u32_bytes(wert.size()))
	aus.append_array(wert)


static func _u32_bytes(wert: int) -> PackedByteArray:
	return PackedByteArray([(wert >> 24) & 0xFF, (wert >> 16) & 0xFF, (wert >> 8) & 0xFF, wert & 0xFF])


static func _u32(bytes: PackedByteArray, pos: int) -> int:
	return (bytes[pos] << 24) | (bytes[pos + 1] << 16) | (bytes[pos + 2] << 8) | bytes[pos + 3]
