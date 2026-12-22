## Ladepipeline Schritt 4 (ADR-0002 §7 und §9, Spielstand Regel 11, AC-25): Formatmigration des Kopfes,
## vor allen Abschnitten.
##
## Die Formatversion ist von der Schema-Version getrennt. Version 0 trägt zehn int64-Felder im Kopf (84 Byte),
## Version 1 dazu die Sicherungszeit nach der Spielzeit (92 Byte), Version 2 dazu die Gründungszeit nach der
## Sicherungszeit (100 Byte). Die Migration fügt jedes fehlende Feld mit 0 ein („unbekannt“), setzt die Formatversion auf
## [constant PlatzFormat.FORMAT_VERSION], rechnet Länge und Datenprüfsumme neu und lässt den
## Rumpf bytegleich. Sie arbeitet auf einer Kopie; der Eingabeblock bleibt unverändert.
## Die Gründungszeit rechnet erst der Kern nach dem Lesen der Abschnitte zurück; hier sind sie unbekannt.
## Ein Platz mit Formatversion über dem Build lässt sich nicht lesen ([method ist_neuer]).
class_name FormatMigration
extends RefCounted

## Länge des Kopfes der Formatversion 0 in Byte: Kennung und zehn int64-Felder. Jede Version danach hat ein Feld mehr.
const KOPF_BYTES_V0: int = 84
## Versatz der Länge im Kopf der Formatversion 0. Neue Felder stehen immer direkt davor.
const _OFFSET_LAENGE_V0: int = 4 + 8 * 7


## true, wenn [param bytes] die Kennung trägt und eine Formatversion unter der dieses Builds.
static func ist_aelter(bytes: PackedByteArray) -> bool:
	return _hat_kennung_und_feld(bytes) and _formatfeld(bytes) >= 0 and _formatfeld(bytes) < PlatzFormat.FORMAT_VERSION


## true, wenn [param bytes] die Kennung trägt und eine Formatversion über dem Build.
## Das Layout ist unbekannt; mehr als Kennung und Version wird nicht geprüft.
static func ist_neuer(bytes: PackedByteArray) -> bool:
	return _hat_kennung_und_feld(bytes) and _formatfeld(bytes) > PlatzFormat.FORMAT_VERSION


## Migriert einen Block alter Formatversion auf die aktuelle. Liefert einen leeren Block, wenn
## [param bytes] kein gültiger alter Block ist (Länge oder Datenprüfsumme stimmen nicht).
static func migrieren(bytes: PackedByteArray) -> PackedByteArray:
	if not ist_aelter(bytes):
		return PackedByteArray()
	var version: int = _formatfeld(bytes)
	if bytes.size() < KOPF_BYTES_V0 + 8 * version:
		return PackedByteArray()
	var offset_laenge: int = _OFFSET_LAENGE_V0 + 8 * version
	var offset_pruefsumme: int = offset_laenge + 8
	if bytes.decode_s64(offset_laenge) != bytes.size():
		return PackedByteArray()
	var kopie: PackedByteArray = bytes.duplicate()
	kopie.encode_s64(offset_pruefsumme, 0)
	if bytes.decode_s64(offset_pruefsumme) != DatenPruefsumme.ueber_bytes(kopie):
		return PackedByteArray()
	var neu: PackedByteArray = bytes.slice(0, offset_laenge)
	# Je fehlende Version ein Feld mit 0; resize füllt mit Nullen.
	neu.resize(offset_laenge + 8 * (PlatzFormat.FORMAT_VERSION - version))
	neu.append_array(bytes.slice(offset_laenge))
	neu.encode_s64(4, PlatzFormat.FORMAT_VERSION)
	neu.encode_s64(PlatzFormat.OFFSET_LAENGE, neu.size())
	neu.encode_s64(PlatzFormat.OFFSET_PRUEFSUMME, DatenPruefsumme.fuer_platz(neu))
	return neu


static func _hat_kennung_und_feld(bytes: PackedByteArray) -> bool:
	return bytes.size() >= 12 and bytes.slice(0, PlatzFormat.KENNUNG.size()) == PlatzFormat.KENNUNG


static func _formatfeld(bytes: PackedByteArray) -> int:
	return bytes.decode_s64(4) if bytes.size() >= 12 else -1
