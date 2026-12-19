## Feste Texte des Einstiegs (einstieg/005; GDD Einstieg Regel 2 Zeile L10, States „Ohne Speicher“). Die Datei
## `assets/data/darstellung/einstieg_texte.json` trägt sie; diese Klasse prüft sie. Fehlt ein Feld oder ist es leer,
## bleibt [method aus_text] bei `null`, und es gibt keinen stillen Ersatzwert.
class_name EinstiegTexte
extends RefCounted

## Pfad der Textdatei.
const DATEI: String = "res://assets/data/darstellung/einstieg_texte.json"

## Text des Hinweisbands über der Karte ohne Speicher.
var hinweisband_ohne_speicher: String = ""


## Liest [param roh]; `null` bei ungültigem JSON oder fehlendem, leerem oder falsch getyptem Feld.
static func aus_text(roh: String) -> EinstiegTexte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary):
		return null
	var d: Dictionary = daten
	if not (d.get("hinweisband_ohne_speicher") is String) or (d["hinweisband_ohne_speicher"] as String) == "":
		return null
	var t: EinstiegTexte = EinstiegTexte.new()
	t.hinweisband_ohne_speicher = d["hinweisband_ohne_speicher"]
	return t


## Liest [constant DATEI]; `null`, wenn sie fehlt oder ungültig ist.
static func laden() -> EinstiegTexte:
	return aus_text(FileAccess.get_file_as_string(DATEI))
