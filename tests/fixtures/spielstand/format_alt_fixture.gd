## Hilfsfunktion für Plätze älterer Formatversion (Spielstand-Storys 015 und 054, AC-25).
## Baut aus einem Block im aktuellen Format einen alten: Jede ältere Version hat ein Feld weniger vor der Länge
## (Version 1 ohne Gründungszeit, Version 0 auch ohne Sicherungszeit). Feste alte Blöcke: [constant StFixture.ALT_PFADE].
class_name FormatAltFixture
extends RefCounted


## Macht aus [param neu] (Format dieses Builds) einen Block der Formatversion [param version] (0 oder 1) mit passender
## Länge und Datenprüfsumme.
static func alt_aus(neu: PackedByteArray, version: int = 0) -> PackedByteArray:
	var versatz: int = 4 + 8 * (7 + version)
	var alt: PackedByteArray = neu.slice(0, versatz)
	alt.append_array(neu.slice(PlatzFormat.OFFSET_LAENGE))
	alt.encode_s64(4, version)
	alt.encode_s64(versatz, alt.size())
	alt.encode_s64(versatz + 8, 0)
	alt.encode_s64(versatz + 8, DatenPruefsumme.ueber_bytes(alt))
	return alt


## Macht aus [param neu] einen Block mit Formatversion [param version], ohne Länge oder
## Prüfsumme anzupassen (das Layout einer künftigen Version ist unbekannt).
static func mit_version(neu: PackedByteArray, version: int) -> PackedByteArray:
	var kopie: PackedByteArray = neu.duplicate()
	kopie.encode_s64(4, version)
	return kopie
