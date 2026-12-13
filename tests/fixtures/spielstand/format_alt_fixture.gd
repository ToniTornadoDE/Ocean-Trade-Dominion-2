## Hilfsfunktion für Plätze älterer Formatversion (Spielstand-Story 015, AC-25).
## Kein zweites Golden-File: der alte Kopf entsteht jedes Mal aus einem Block im aktuellen
## Format, indem die Sicherungszeit (Feld 7) entfällt: zehn int64-Felder statt elf.
class_name FormatAltFixture
extends RefCounted


## Macht aus [param neu] (Format dieses Builds) einen Block der Formatversion
## [constant FormatMigration.ALTE_VERSION]: ohne Sicherungszeit, Länge um 8 kleiner,
## Datenprüfsumme für das alte Layout neu gerechnet.
static func alt_aus(neu: PackedByteArray) -> PackedByteArray:
	var versatz: int = 4 + 8 * 7
	var alt: PackedByteArray = neu.slice(0, versatz)
	alt.append_array(neu.slice(versatz + 8))
	alt.encode_s64(4, FormatMigration.ALTE_VERSION)
	alt.encode_s64(4 + 8 * 7, alt.size())
	alt.encode_s64(4 + 8 * 8, 0)
	alt.encode_s64(4 + 8 * 8, DatenPruefsumme.ueber_bytes(alt))
	return alt


## Macht aus [param neu] einen Block mit Formatversion [param version], ohne Länge oder
## Prüfsumme anzupassen (das Layout einer künftigen Version ist unbekannt).
static func mit_version(neu: PackedByteArray, version: int) -> PackedByteArray:
	var kopie: PackedByteArray = neu.duplicate()
	kopie.encode_s64(4, version)
	return kopie
