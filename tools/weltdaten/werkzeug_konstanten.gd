## Konstanten des Bauwerkzeugs aus `tools/weltdaten/werkzeug.json` (ADR-0004).
##
## Gehören zu keiner Datenklasse. Weitere Stories ergänzen ihre eigenen Felder.
class_name WerkzeugKonstanten
extends RefCounted

## Pfad der Konstantendatei.
const PFAD: String = "res://tools/weltdaten/werkzeug.json"

## Teilstücke je Bogen.
var segmente: int = 0
## Erlaubte Abweichung in Promille.
var toleranz_pm: int = 0
## Globaler Maßstab, sm je dp.
var sm_je_dp: int = 0
## Kleinster erlaubter Abstand zweier Häfen in dp.
var sehne_min: int = 0
## Umkreis um einen Hafen in dp, in dem die Landprüfung entfällt.
var hafen_freiraum: int = 0
## Größte Richtungsabweichung in Grad am Verbindungspunkt zweier Bögen.
var knick_max: int = 0


## Liest die Datei. Bei einem Fehler meldet `push_error` ihn, und die nicht
## lesbaren Felder bleiben 0; `gueltig()` erkennt das.
static func laden(pfad: String = PFAD) -> WerkzeugKonstanten:
	var k: WerkzeugKonstanten = WerkzeugKonstanten.new()
	var text: String = FileAccess.get_file_as_string(pfad)
	var json: JSON = JSON.new()
	if json.parse(text) != OK or not (json.data is Dictionary):
		push_error("werkzeug.json nicht lesbar: %s" % pfad)
		return k
	var d: Dictionary = json.data as Dictionary
	k.segmente = _ganz(d, "segmente")
	k.toleranz_pm = _ganz(d, "toleranz_pm")
	k.sm_je_dp = _ganz(d, "sm_je_dp")
	k.sehne_min = _ganz(d, "sehne_min")
	k.hafen_freiraum = _ganz(d, "hafen_freiraum")
	k.knick_max = _ganz(d, "knick_max")
	return k


## Wahr, wenn alle Konstanten gesetzt und im erlaubten Bereich liegen.
func gueltig() -> bool:
	return segmente > 0 and toleranz_pm >= 0 and toleranz_pm <= 300 and sm_je_dp > 0 and sehne_min > 0 and hafen_freiraum >= 8 and hafen_freiraum <= 20 and knick_max >= 2 and knick_max <= 15


static func _ganz(d: Dictionary, schluessel: String) -> int:
	var wert: Variant = d.get(schluessel)
	if typeof(wert) == TYPE_INT:
		return wert as int
	if typeof(wert) == TYPE_FLOAT and floorf(wert as float) == wert:
		return int(wert as float)
	push_error("werkzeug.json: Schlüssel fehlt oder ist keine Ganzzahl: %s" % schluessel)
	return 0
