## Texte und Maße des Menüpunkts und des Sheets „Messung teilen“ (Test-Messung Story 011, GDD `test-messung.md`, UI
## Requirements). Liest `assets/data/darstellung/messung_teilen.json`. Alle Felder sind Pflicht; fehlt eines oder ist es
## ungültig, liefert [method aus_text] `null`.
##
## Schema: acht flache Texte, davon genau sieben mit dem Wort `messung` im Schlüssel (AC-23); ganze Zahlen größer 0:
## `untertitel_groesse`, `vorschau_zeilen`, `vorschau_zeichen`, `vorschau_schrift`, `vorschau_rand`; Farben als Hex:
## `untertitel_farbe`, `vorschau_grund`.
class_name MessungTeilenWerte
extends RefCounted

## Pfad der Wertedatei.
const DATEI: String = "res://assets/data/darstellung/messung_teilen.json"

# Schlüssel der Datei und das Feld, in das der Text kommt.
const _TEXTE: Dictionary[String, StringName] = {
	"menue.messung_teilen": &"menue_titel",
	"menue.messung_teilen.untertitel": &"menue_untertitel",
	"messung.sheet.titel": &"sheet_titel",
	"messung.sheet.satz": &"sheet_satz",
	"messung.kopieren": &"kopieren",
	"messung.datei_teilen": &"datei_teilen",
	"messung.kopiert": &"kopiert",
	"zwischenablage": &"zwischenablage",
}
const _ZAHLEN: Array[String] = ["untertitel_groesse", "vorschau_zeilen", "vorschau_zeichen", "vorschau_schrift",
		"vorschau_rand"]
const _FARBEN: Array[String] = ["untertitel_farbe", "vorschau_grund"]

## Titel und Untertitel des Eintrags im Menü Spielstand.
var menue_titel: String = ""
var menue_untertitel: String = ""
## Titel und Satz des Sheets.
var sheet_titel: String = ""
var sheet_satz: String = ""
## Die zwei Einträge des Sheets.
var kopieren: String = ""
var datei_teilen: String = ""
## Unterzeile von „Als Text kopieren“ vor und nach dem Kopieren.
var zwischenablage: String = ""
var kopiert: String = ""
## Schriftgröße in dp und Farbe des Untertitels im Menü.
var untertitel_groesse: int = 0
var untertitel_farbe: Color = Color.WHITE
## Höchste Zahl der Zeilen und Zeichen in der Vorschau; der ganze Text ist bis zu 37 kB lang.
var vorschau_zeilen: int = 0
var vorschau_zeichen: int = 0
## Schriftgröße und Innenrand der Vorschau in dp, Farbe ihrer Fläche.
var vorschau_schrift: int = 0
var vorschau_rand: int = 0
var vorschau_grund: Color = Color.BLACK


## Liest [param roh]; `null` bei ungültigem JSON oder fehlendem, leerem oder falsch getyptem Feld.
static func aus_text(roh: String) -> MessungTeilenWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary):
		return null
	var d: Dictionary = daten
	var w: MessungTeilenWerte = MessungTeilenWerte.new()
	for k: String in _TEXTE:
		var t: Variant = d.get(k)
		if not (t is String) or (t as String).is_empty():
			return null
		w.set(_TEXTE[k], t)
	for k: String in _ZAHLEN:
		var z: Variant = d.get(k)
		if not (z is float or z is int) or float(z) <= 0.0 or not is_equal_approx(float(z), roundf(float(z))):
			return null
		w.set(k, int(z))
	for k: String in _FARBEN:
		if not (d.get(k) is String) or not Color.html_is_valid(d[k]):
			return null
		w.set(k, Color.html(d[k]))
	return w
