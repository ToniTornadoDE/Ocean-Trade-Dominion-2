## Prüfsumme des Simulationszustands (GDD Formel `pruefsumme`, Regel 10 und 26).
##
## `pruefsumme = h1 · 2^31 + h2` mit `h_j(i) = (h_j(i−1) · B_j + w_i) mod P_j`, `h_j(0) = 1`.
## Nur Ganzzahlen, in 64-Bit-`int` ohne Überlauf: Wert unter 2^62. Das Ergebnis geht als Text oder
## binär weiter, nie als JSON-Zahl ([method Ergebnis.als_text]).
##
## Die Wortfolge entsteht aus der kanonischen Kodierung des Wertbaums ([WertbaumKodierer]) in
## Systemordnung. Welche Abschnitte zählen, legt [constant ZAEHLENDE_ABSCHNITTE] fest; alles
## andere (Verwaltungsdaten, `messung`, `einstieg`, `logbuch`) geht nicht ein. Die Summe hängt
## nicht von Zeitscheiben ab: sie liest nur Abschnitte.
class_name Pruefsumme
extends RefCounted

## Erster Primzahl-Modul.
const P1: int = 2147483647
## Zweiter Primzahl-Modul.
const P2: int = 2147483629
## Basis zu P1.
const B1: int = 1000003
## Basis zu P2.
const B2: int = 1000033
## Verschiebung von h1.
const VERSCHIEBUNG: int = 31

## Abschnitte des Simulationszustands in Systemordnung (ADR-0005 §1): zuerst `kern`, dann die
## Systeme. Liste im Kern, kein Merkmal im Fachsystem. Jeder andere Schlüssel (Generation,
## Sicherungsnummer, `journal_basis`, Zwischenstände, `messung`, `einstieg`, `logbuch` und die
## übrigen Verwaltungsdaten) bleibt außen vor.
const ZAEHLENDE_ABSCHNITTE: Array[StringName] = [
	&"kern", &"identitaet", &"liniennetz", &"schiffe", &"engpass", &"fracht",
	&"wirtschaft", &"investitionen", &"ki", &"ereignisse",
]

const _MASKE32: int = 0xFFFFFFFF


## Ergebnis der Prüfsumme über Abschnitte.
class Ergebnis:
	extends RefCounted
	## true, wenn alle zählenden Abschnitte kodiert wurden.
	var ok: bool = false
	## Die Prüfsumme; bei Fehler 0.
	var wert: int = 0
	## Ursache und Pfad bei Fehler, sonst "".
	var fehler_text: String = ""

	## Die Summe als Dezimaltext (Speicherform, nie als JSON-Zahl).
	func als_text() -> String:
		return str(wert)


## Prüfsumme über eine Wortfolge (Werte 0 bis 2^32−1).
static func ueber_woerter(woerter: PackedInt64Array) -> int:
	return (h1(woerter) << VERSCHIEBUNG) + h2(woerter)


## Erste Hash-Reihe über die Wortfolge.
static func h1(woerter: PackedInt64Array) -> int:
	return _reihe(woerter, B1, P1)


## Zweite Hash-Reihe über die Wortfolge.
static func h2(woerter: PackedInt64Array) -> int:
	return _reihe(woerter, B2, P2)


## Prüfsumme über die zählenden Abschnitte. Fremde Schlüssel werden übergangen, die Übergabefolge
## spielt keine Rolle. Scheitert die Kodierung eines Abschnitts, ist `ok` false.
static func ueber_abschnitte(abschnitte: Array[AbschnittSchreiber]) -> Ergebnis:
	var ergebnis: Ergebnis = Ergebnis.new()
	var woerter: PackedInt64Array = PackedInt64Array()
	for schluessel: StringName in ZAEHLENDE_ABSCHNITTE:
		for abschnitt: AbschnittSchreiber in abschnitte:
			if abschnitt.schluessel != schluessel:
				continue
			var kodiert: WertbaumKodierer.Ergebnis = abschnitt.kodieren()
			if not kodiert.ok:
				ergebnis.fehler_text = "Abschnitt %s: %s" % [schluessel, kodiert.fehler_text]
				return ergebnis
			_text_woerter(woerter, String(schluessel))
			_int_woerter(woerter, abschnitt.version)
			woerter.append_array(woerter_aus_bytes(kodiert.bytes))
	ergebnis.ok = true
	ergebnis.wert = ueber_woerter(woerter)
	return ergebnis


## Wandelt einen kanonisch kodierten Wertbaum in Wörter: Typmarke ein Wort, jeder int64 zwei
## 32-Bit-Wörter (niederwertig zuerst), Text und Bytes mit Länge und je Byte ein Wort.
## Bricht bei unvollständigen Eingaben ab und gibt die bis dahin gewonnenen Wörter zurück
## (der Kodierer erzeugt solche Eingaben nicht).
static func woerter_aus_bytes(bytes: PackedByteArray) -> PackedInt64Array:
	var woerter: PackedInt64Array = PackedInt64Array()
	_wert_lesen(bytes, 0, woerter)
	return woerter


static func _reihe(woerter: PackedInt64Array, basis: int, modul: int) -> int:
	var h: int = 1
	for w: int in woerter:
		h = (h * basis + w) % modul
	return h


static func _int_woerter(ziel: PackedInt64Array, wert: int) -> void:
	ziel.append(wert & _MASKE32)
	ziel.append((wert >> 32) & _MASKE32)


static func _text_woerter(ziel: PackedInt64Array, text: String) -> void:
	var utf8: PackedByteArray = text.to_utf8_buffer()
	_int_woerter(ziel, utf8.size())
	for b: int in utf8:
		ziel.append(b)


## Liest einen Wert ab `pos`; gibt die Position dahinter zurück, bei Abbruch -1.
static func _wert_lesen(bytes: PackedByteArray, pos: int, ziel: PackedInt64Array) -> int:
	if pos >= bytes.size():
		return -1
	var typ: int = bytes[pos]
	ziel.append(typ)
	pos += 1
	if pos + 8 > bytes.size():
		return -1
	var n: int = bytes.decode_s64(pos)
	_int_woerter(ziel, n)
	if typ == WertbaumKodierer.TYP_GANZZAHL:
		return pos + 8
	if n < 0:
		return -1
	return _inhalt_lesen(typ, n, bytes, pos + 8, ziel)


## Liest den Inhalt eines Wertes (Text, Bytes, Liste, Tabelle) ab `pos`; Position dahinter oder -1.
static func _inhalt_lesen(typ: int, n: int, bytes: PackedByteArray, pos: int, ziel: PackedInt64Array) -> int:
	match typ:
		WertbaumKodierer.TYP_TEXT, WertbaumKodierer.TYP_BYTES:
			if pos + n > bytes.size():
				return -1
			for i: int in n:
				ziel.append(bytes[pos + i])
			return pos + n
		WertbaumKodierer.TYP_LISTE:
			return _werte_lesen(bytes, pos, n, ziel)
		WertbaumKodierer.TYP_TABELLE:
			return _werte_lesen(bytes, pos, n * 2, ziel)
	return -1


static func _werte_lesen(bytes: PackedByteArray, pos: int, anzahl: int, ziel: PackedInt64Array) -> int:
	for i: int in anzahl:
		pos = _wert_lesen(bytes, pos, ziel)
		if pos < 0:
			return -1
	return pos
