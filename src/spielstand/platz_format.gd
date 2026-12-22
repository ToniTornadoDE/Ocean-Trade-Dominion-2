## Baut einen Platz im Binärformat `LWSS` aus Kopffeldern und Abschnitten
## (ADR-0002 §7, Spielstand Regeln 4 bis 6).
##
## Aufbau: Kennung `LWSS` (4 Byte), dann zwölf int64-Felder in 8 Byte Little Endian
## (Kopf 100 Byte): Formatversion, Schema-Version, Regeldaten-Version, Generation,
## `journal_basis`, Sicherungsnummer, Spielzeit, Sicherungszeit, Gründungszeit, Länge (des ganzen
## Blocks), Datenprüfsumme, Anzahl der Abschnitte. Danach die Abschnitte aufsteigend
## nach Schlüssel in UTF-8-Byte-Reihenfolge, je: Schlüssel als Text-Wert, Version
## (int64), Länge des Inhalts (int64), Inhalt als Wertbaum.
##
## Die Datenprüfsumme setzt [method bauen] zuletzt ein ([DatenPruefsumme]). Die Sicherungszeit
## liest der Spielstand selbst aus der injizierten Uhr; ein Wert außerhalb 0 bis
## 2^33−1 wird als 0 („unbekannt“) geschrieben. Das Bauen hängt sonst weder von
## Gerät noch von Uhr ab: gleiche Eingaben ergeben gleiche Bytes.
class_name PlatzFormat
extends RefCounted

## Kennung am Anfang jedes Platzes.
const KENNUNG: PackedByteArray = [0x4C, 0x57, 0x53, 0x53]
## Länge des Kopfes in Byte: 4 Byte Kennung und zwölf int64-Felder.
const KOPF_BYTES: int = 100
## Anzahl der int64-Felder im Kopf.
const KOPF_FELDER: int = 12
## Formatversion, die dieser Build schreibt: 2 seit der Gründungszeit im Kopf (Story spielstand/054).
const FORMAT_VERSION: int = 2
## Größte gültige Sicherungszeit in Sekunden (2^33−1).
const SICHERUNGSZEIT_MAX: int = 8589934591
## Typmarke Text im Wertbaum, für den Abschnittsschlüssel.
const _TYP_TEXT: int = 1

## Byte-Versatz des Feldes Länge im Kopf.
const OFFSET_LAENGE: int = 4 + 8 * 9
## Byte-Versatz des Feldes Datenprüfsumme im Kopf.
const OFFSET_PRUEFSUMME: int = 4 + 8 * 10
## Byte-Versatz der Abschnittsanzahl im Kopf.
const OFFSET_ANZAHL: int = 4 + 8 * 11


## Kopffelder, die der Aufrufer liefert. Sicherungszeit, Länge, Prüfsumme und
## Abschnittsanzahl setzt [method PlatzFormat.bauen] selbst.
class Kopf:
	extends RefCounted
	## Version des Kopf- und Kodierformats.
	var formatversion: int = FORMAT_VERSION
	## Schema-Version der Systeme.
	var schema_version: int = 0
	## Version der Regeldaten.
	var regeldaten_version: int = 0
	## Generation des Speichers.
	var generation: int = 0
	## Erster Log-Index, der nicht im Zustand steckt.
	var journal_basis: int = 0
	## Laufende Nummer der Sicherung.
	var sicherungsnummer: int = 0
	## Spielzeit des Platzes.
	var spielzeit: int = 0
	## Spielzeit der Gründung in Unix-Sekunden; 0 heißt „unbekannt“.
	var gruendungszeit: int = 0


## Ein Abschnitt: Version und Inhalt als Wertbaum.
class Abschnitt:
	extends RefCounted
	## Version des Abschnitts.
	var version: int = 0
	## Inhalt als Wertbaum (siehe [WertbaumKodierer]).
	var inhalt: Variant = null

	## Legt einen Abschnitt mit [param version_] und [param inhalt_] an.
	func _init(version_: int = 0, inhalt_: Variant = null) -> void:
		version = version_
		inhalt = inhalt_


## Ergebnis des Bauens.
class Ergebnis:
	extends RefCounted
	## true, wenn der Platz gebaut wurde.
	var ok: bool = false
	## Der Block; bei Fehler leer.
	var bytes: PackedByteArray = PackedByteArray()
	## Schlüssel des Abschnitts, dessen Kodieren scheiterte; sonst "".
	var fehler_abschnitt: String = ""
	## Pfad im Wertbaum des Abschnitts, sonst "".
	var fehler_pfad: String = ""
	## Lesbare Ursache; sonst "".
	var fehler_text: String = ""


## Bringt eine Uhrzeit in den Wertebereich der Sicherungszeit; sonst 0 („unbekannt“).
static func sicherungszeit_aus(sekunde: int) -> int:
	if sekunde < 0 or sekunde > SICHERUNGSZEIT_MAX:
		return 0
	return sekunde


## Alter der Welt in Sekunden: [param spielzeit] minus [param gruendungszeit] (Spielstand Regel 4). -1 heißt „unbekannt“:
## Die Gründungszeit ist 0 oder passt nicht zur Spielzeit.
static func weltalter_s(spielzeit: int, gruendungszeit: int) -> int:
	if gruendungszeit <= 0 or gruendungszeit > spielzeit:
		return -1
	return spielzeit - gruendungszeit


## Baut den Platz. [param abschnitte] bildet den Schlüssel (String) auf einen
## [PlatzFormat.Abschnitt] ab; die Einfügefolge spielt keine Rolle. Die
## Sicherungszeit kommt aus [param uhr]. Scheitert das Kodieren eines Abschnitts,
## ist `ok` false und der Schlüssel steht in `fehler_abschnitt`.
static func bauen(kopf: Kopf, abschnitte: Dictionary, uhr: UhrPort) -> Ergebnis:
	var ergebnis: Ergebnis = Ergebnis.new()
	var schluessel: Array[String] = []
	for s: Variant in abschnitte.keys():
		schluessel.append(String(s))
	schluessel.sort_custom(func(a: String, b: String) -> bool:
		return WertbaumKodierer.bytes_kleiner(a.to_utf8_buffer(), b.to_utf8_buffer()))

	var rumpf: PackedByteArray = PackedByteArray()
	for s: String in schluessel:
		var abschnitt: Abschnitt = abschnitte[s] if abschnitte.has(s) else abschnitte[StringName(s)]
		var kodiert: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(abschnitt.inhalt)
		if not kodiert.ok:
			ergebnis.fehler_abschnitt = s
			ergebnis.fehler_pfad = kodiert.fehler_pfad
			ergebnis.fehler_text = "Abschnitt \"%s\": %s" % [s, kodiert.fehler_text]
			return ergebnis
		_haenge_abschnitt(rumpf, s, abschnitt.version, kodiert.bytes)

	var block: PackedByteArray = block_ohne_pruefsumme(kopf, sicherungszeit_aus(uhr.jetzt_s()), rumpf, schluessel.size())
	block.encode_s64(OFFSET_PRUEFSUMME, DatenPruefsumme.fuer_platz(block))
	ergebnis.ok = true
	ergebnis.bytes = block
	return ergebnis


## Der Abschnittsrahmen bis vor den Inhalt (Schlüssel, Version, Länge des Inhalts). Der [PlatzKodierer] setzt den Block
## daraus in Teilstücken zusammen; mit dem Inhalt dahinter ist das Ergebnis byteweise das von [method bauen].
static func abschnitt_rahmen(schluessel: String, version: int, inhalt_laenge: int) -> PackedByteArray:
	var ziel: PackedByteArray = PackedByteArray()
	var utf8: PackedByteArray = schluessel.to_utf8_buffer()
	ziel.append(_TYP_TEXT)
	_haenge_int64(ziel, utf8.size())
	ziel.append_array(utf8)
	_haenge_int64(ziel, version)
	_haenge_int64(ziel, inhalt_laenge)
	return ziel


## Der Kopf des Blocks (Kennung und zwölf int64-Felder), die Datenprüfsumme steht als 0.
static func kopf_bytes(kopf: Kopf, sicherungszeit: int, laenge: int, anzahl: int) -> PackedByteArray:
	return _kopf_bytes(kopf, sicherungszeit, laenge, anzahl)


## Baut den Block aus Kopf und Rumpf, die Datenprüfsumme steht als 0. [param anzahl] ist die Zahl der Abschnitte.
## Die Prüfsumme setzt der Aufrufer ein ([method bauen] tut es in einem Zug).
static func block_ohne_pruefsumme(kopf: Kopf, sicherungszeit: int, rumpf: PackedByteArray, anzahl: int) -> PackedByteArray:
	var block: PackedByteArray = _kopf_bytes(kopf, sicherungszeit, KOPF_BYTES + rumpf.size(), anzahl)
	block.append_array(rumpf)
	return block


static func _haenge_int64(ziel: PackedByteArray, wert: int) -> void:
	var o: int = ziel.size()
	ziel.resize(o + 8)
	ziel.encode_s64(o, wert)


## Hängt einen Abschnittsrahmen an: Schlüssel als Text-Wert, Version, Länge, Inhalt.
static func _haenge_abschnitt(ziel: PackedByteArray, schluessel: String, version: int, inhalt: PackedByteArray) -> void:
	ziel.append_array(abschnitt_rahmen(schluessel, version, inhalt.size()))
	ziel.append_array(inhalt)


## Baut den Kopf (Kennung und zwölf int64-Felder); die Datenprüfsumme steht als 0, [method bauen] setzt sie ein.
static func _kopf_bytes(kopf: Kopf, sicherungszeit: int, laenge: int, anzahl: int) -> PackedByteArray:
	var block: PackedByteArray = PackedByteArray()
	block.append_array(KENNUNG)
	for feld: int in [kopf.formatversion, kopf.schema_version, kopf.regeldaten_version,
			kopf.generation, kopf.journal_basis, kopf.sicherungsnummer, kopf.spielzeit,
			sicherungszeit, kopf.gruendungszeit, laenge, 0, anzahl]:
		_haenge_int64(block, feld)
	return block
