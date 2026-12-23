## Texte und Maße der Spielstand-Sheets Exportieren, Importieren, „Text einfügen“, Vergleich und Streifen „Neue Welt“
## (EO Story 032; UX-Spec `spielstand.md`). Liest `assets/data/darstellung/spielstand_sheets.json`. Texte, die der
## Spielstand schon führt (Einträge, Gründe, Vergleich), stehen in [SpielstandMeldungenWerte].
##
## Schema: `texte` (Objekt mit allen Schlüsseln aus `_TEXTE`, nicht leer), `tausender_trenner` (Text), ganze Zahlen größer 0:
## `feld_h`, `feld_schrift`, `vorschau_zeichen`, `umriss`, `kerbe_b`, `kerbe_h`; `schrift_leise` als Hex-Farbe. Fehlt ein Feld
## oder ist es ungültig, liefert [method aus_text] `null`; es gibt keinen stillen Ersatzwert.
class_name SpielstandSheetsWerte
extends RefCounted

## Pfad der Wertedatei.
const DATEI: String = "res://assets/data/darstellung/spielstand_sheets.json"
const _TEXTE: Array[String] = ["zurueck", "stand", "spielzeit", "zeit", "gesichert", "zeichen", "export_datei",
		"export_datei_unterzeile", "export_text", "export_text_unterzeile", "export_roh", "export_roh_grund",
		"export_als_datei", "export_kopiert", "export_gescheitert", "import_gescheitert", "wird_importiert",
		"import_datei_unterzeile", "import_text_unterzeile",
		"text_hinweis", "pruefen", "wird_geprueft", "wird_ersetzt", "wird_angelegt"]
const _ZAHLEN: Array[String] = ["feld_h", "feld_schrift", "vorschau_zeichen", "umriss", "kerbe_b", "kerbe_h"]

## Trennzeichen der Tausender in Zeichenzahlen.
var tausender_trenner: String = ""
## Höhe des Textfelds in dp.
var feld_h: int = 0
## Schriftgröße des Textfelds in dp.
var feld_schrift: int = 0
## Höchste Zahl der Zeichen, die das Feld der Szene unter dem HTML-Feld zeigt; ein Stand als Text ist sehr lang.
var vorschau_zeichen: int = 0
## Farbe von Unterzeilen, Umriss und Kerbe (Knochen-Zwei).
var schrift_leise: Color = Color.WHITE
## Stärke des Umrisses der unumkehrbaren Knöpfe in dp.
var umriss: int = 0
## Breite der Kerbe nach einem Export in dp.
var kerbe_b: int = 0
## Höhe der Kerbe nach einem Export in dp.
var kerbe_h: int = 0

var _texte: Dictionary = {}


## Text zu [param schluessel]; leer, wenn unbekannt.
func text(schluessel: StringName) -> String:
	return str(_texte.get(String(schluessel), ""))


## [param n] mit Tausendertrennung, etwa „1 336“.
func zahl(n: int) -> String:
	return StufenChips.betrag_text(maxi(n, 0), 1, tausender_trenner)


## Sicherungszeit [param unix_s] als Datum und Uhrzeit, um [param zeitzone_min] Minuten gegen UTC verschoben.
func zeit(unix_s: int, zeitzone_min: int) -> String:
	var d: Dictionary = Time.get_datetime_dict_from_unix_time(unix_s + zeitzone_min * 60)
	return text(&"zeit").format({"tag": "%02d" % d["day"], "monat": "%02d" % d["month"], "stunde": "%02d" % d["hour"],
			"minute": "%02d" % d["minute"]})


## Liest [param roh]; `null` bei ungültigem JSON oder fehlendem, leerem oder falsch getyptem Feld.
static func aus_text(roh: String) -> SpielstandSheetsWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary) or not ((daten as Dictionary).get("texte") is Dictionary):
		return null
	var d: Dictionary = daten
	var w: SpielstandSheetsWerte = SpielstandSheetsWerte.new()
	for k: String in _TEXTE:
		var t: Variant = (d["texte"] as Dictionary).get(k)
		if not (t is String) or (t as String).is_empty():
			return null
		w._texte[k] = t
	for k: String in _ZAHLEN:
		var z: Variant = d.get(k)
		if not (z is float or z is int) or float(z) <= 0.0 or not is_equal_approx(float(z), roundf(float(z))):
			return null
		w.set(k, int(z))
	if not (d.get("tausender_trenner") is String) or not (d.get("schrift_leise") is String) \
			or not Color.html_is_valid(d["schrift_leise"]):
		return null
	w.tausender_trenner = d["tausender_trenner"]
	w.schrift_leise = Color.html(d["schrift_leise"])
	return w
