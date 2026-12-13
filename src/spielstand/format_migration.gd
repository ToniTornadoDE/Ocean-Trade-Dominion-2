## Ladepipeline Schritt 4 (ADR-0002 §9, Spielstand Regel 11, AC-25): Formatmigration des Kopfes,
## vor allen Abschnitten.
##
## Die Formatversion ist von der Schema-Version getrennt. Das einzige ältere Format,
## [constant ALTE_VERSION], trägt zehn int64-Felder im Kopf (84 Byte): es fehlt die Sicherungszeit
## nach der Spielzeit. Die Migration fügt sie mit 0 ein („unbekannt“), setzt die Formatversion auf
## [constant PlatzFormat.FORMAT_VERSION], rechnet Länge und Datenprüfsumme neu und lässt den
## Rumpf bytegleich. Sie arbeitet auf einer Kopie; der Eingabeblock bleibt unverändert.
## Ein Platz mit Formatversion über dem Build lässt sich nicht lesen ([method ist_neuer]).
class_name FormatMigration
extends RefCounted

## Formatversion des Kopfes ohne Sicherungszeit.
const ALTE_VERSION: int = 0
## Länge des alten Kopfes in Byte: Kennung und zehn int64-Felder.
const ALTE_KOPF_BYTES: int = 84
## Versatz der Länge im alten Kopf.
const _ALT_OFFSET_LAENGE: int = 4 + 8 * 7
## Versatz der Datenprüfsumme im alten Kopf.
const _ALT_OFFSET_PRUEFSUMME: int = 4 + 8 * 8
## Versatz, an dem die Sicherungszeit steht (nach der Spielzeit, Feld 6).
const _OFFSET_SICHERUNGSZEIT: int = 4 + 8 * 7


## true, wenn [param bytes] Kennung und Formatversion [constant ALTE_VERSION] trägt.
static func ist_aelter(bytes: PackedByteArray) -> bool:
	return _formatfeld(bytes) == ALTE_VERSION and _hat_kennung_und_feld(bytes)


## true, wenn [param bytes] die Kennung trägt und eine Formatversion über dem Build.
## Das Layout ist unbekannt; mehr als Kennung und Version wird nicht geprüft.
static func ist_neuer(bytes: PackedByteArray) -> bool:
	return _hat_kennung_und_feld(bytes) and _formatfeld(bytes) > PlatzFormat.FORMAT_VERSION


## Migriert einen Block alter Formatversion auf die aktuelle. Liefert einen leeren Block, wenn
## [param bytes] kein gültiger alter Block ist (Länge oder Datenprüfsumme stimmen nicht).
static func migrieren(bytes: PackedByteArray) -> PackedByteArray:
	if not ist_aelter(bytes) or bytes.size() < ALTE_KOPF_BYTES:
		return PackedByteArray()
	if bytes.decode_s64(_ALT_OFFSET_LAENGE) != bytes.size():
		return PackedByteArray()
	var kopie: PackedByteArray = bytes.duplicate()
	kopie.encode_s64(_ALT_OFFSET_PRUEFSUMME, 0)
	if bytes.decode_s64(_ALT_OFFSET_PRUEFSUMME) != DatenPruefsumme.ueber_bytes(kopie):
		return PackedByteArray()
	var neu: PackedByteArray = bytes.slice(0, _OFFSET_SICHERUNGSZEIT)
	neu.resize(_OFFSET_SICHERUNGSZEIT + 8)
	neu.encode_s64(_OFFSET_SICHERUNGSZEIT, 0)
	neu.append_array(bytes.slice(_OFFSET_SICHERUNGSZEIT))
	neu.encode_s64(4, PlatzFormat.FORMAT_VERSION)
	neu.encode_s64(PlatzFormat.OFFSET_LAENGE, neu.size())
	neu.encode_s64(PlatzFormat.OFFSET_PRUEFSUMME, DatenPruefsumme.fuer_platz(neu))
	return neu


static func _hat_kennung_und_feld(bytes: PackedByteArray) -> bool:
	return bytes.size() >= 12 and bytes.slice(0, PlatzFormat.KENNUNG.size()) == PlatzFormat.KENNUNG


static func _formatfeld(bytes: PackedByteArray) -> int:
	return bytes.decode_s64(4) if bytes.size() >= 12 else -1
