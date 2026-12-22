## Texte und Maße des Meldebildschirms (einstieg/011; UX-Spec `einstieg.md`, Wireframes 7 und 8, Tabelle „Meldung und Uhr-Rückfrage
## je Grund“, Layout Zones). Der Host liest `assets/data/darstellung/meldebildschirm.json` und reicht den Text weiter; diese
## Klasse prüft ihn. Fehlt ein Feld oder ist es ungültig, bleibt [method aus_text] bei `null`; es gibt keinen stillen Ersatz.
class_name MeldebildschirmWerte
extends RefCounted

## Pfad der Werte-Datei.
const DATEI: String = "res://assets/data/darstellung/meldebildschirm.json"
## Codes, für die ein Text da sein muss.
const CODES: Array[StringName] = [&"L4", &"L5", &"L6", &"L7", &"L8", &"L8_nein", &"L9", &"L12"]
## Knöpfe aus [member Verteilung.Wahl.knoepfe], für die eine Aufschrift da sein muss.
const KNOEPFE: Array[StringName] = [&"export", &"rohexport", &"neue_welt", &"neu_laden", &"nein", &"ja"]
## Platzhalter, die [member datum] enthalten muss.
const DATUM_FELDER: Array[String] = ["{tag}", "{monat}", "{jahr}", "{uhrzeit}"]
const _MONATE_ANZAHL: int = 12
const _FARBEN: Array[String] = ["sheet_grund", "schrift", "leise", "dunkel"]
const _MASSE: Array[String] = ["trennlinie_deckkraft", "halbfett", "rand", "radius", "titel_h", "grund_h", "datum_h", "zeile_h", "luft",
	"eintrag_h", "knopf_h", "knopf_radius", "knopf_umriss", "luecke", "rand_unten", "sheet_min", "oben_frei",
	"groesse_titel", "groesse_feld", "einfahrt_ms", "ausfahrt_ms"]

## Petrol-Hoch, Grund des Sheets.
var sheet_grund: Color = Color.BLACK
## Knochenweiß: Schrift und Fläche des Primärknopfs.
var schrift: Color = Color.WHITE
## Knochen-Zwei: Umriss, Trennlinie und gedrückte Flächen.
var leise: Color = Color.WHITE
## Petrol: Schrift auf dem Primärknopf.
var dunkel: Color = Color.BLACK
## Deckkraft von Trennlinie und gedrücktem Eintrag.
var trennlinie_deckkraft: float = 0.0
## Verdickung der halbfetten Schrift ([member FontVariation.variation_embolden]).
var halbfett: float = 0.0
## Seitenrand in dp.
var rand: float = 0.0
## Radius der oberen Ecken des Sheets in dp.
var radius: float = 0.0
## Höhe der Titelzeile in dp.
var titel_h: float = 0.0
## Höhe der Grund-Zeile in dp.
var grund_h: float = 0.0
## Höhe der Datumszeile der Uhr-Rückfrage in dp.
var datum_h: float = 0.0
## Zeilenhöhe des Satzes in dp.
var zeile_h: float = 0.0
## Luft unter dem Kopf in dp.
var luft: float = 0.0
## Höhe des Eintrags für den Export in dp.
var eintrag_h: float = 0.0
## Höhe der Knopfzeile in dp.
var knopf_h: float = 0.0
## Eckenradius der Knöpfe in dp.
var knopf_radius: float = 0.0
## Dicke des Umrisses in dp (UX 1,5; [StyleBoxFlat] kennt nur ganze Werte).
var knopf_umriss: float = 0.0
## Abstand zwischen zwei Knöpfen in dp.
var luecke: float = 0.0
## Rand unter der Knopfzeile in dp, über der Safe Area.
var rand_unten: float = 0.0
## Mindesthöhe des Sheets in dp.
var sheet_min: float = 0.0
## Höhe in dp unter der oberen Safe Area, die das Sheet frei lässt; darüber scrollt der Kopf.
var oben_frei: float = 0.0
## Schriftgröße des Titels in dp.
var groesse_titel: float = 0.0
## Schriftgröße von Grund, Satz und Knöpfen in dp.
var groesse_feld: float = 0.0
## Dauer der Einfahrt von unten in ms.
var einfahrt_ms: float = 0.0
## Dauer der Ausfahrt nach unten in ms.
var ausfahrt_ms: float = 0.0
## Aufbau der Datumszeile mit [constant DATUM_FELDER].
var datum: String = ""
## Zeichen rechts im Eintrag.
var pfeil: String = ""

var _meldungen: Dictionary = {}
var _knoepfe: Dictionary = {}
var _monate: Array = []


## Liest [param roh]; `null` bei ungültigem JSON, fehlendem oder leerem Text, ungültiger Farbe oder einem Maß, das keine
## positive Zahl ist.
static func aus_text(roh: String) -> MeldebildschirmWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary):
		return null
	var d: Dictionary = daten
	if not (d.get("meldungen") is Dictionary) or not (d.get("knoepfe") is Dictionary) or not _ist_text(d.get("pfeil")):
		return null
	var w: MeldebildschirmWerte = MeldebildschirmWerte.new()
	for code: StringName in CODES:
		var zeile: Variant = (d["meldungen"] as Dictionary).get(String(code))
		if not (zeile is Dictionary):
			return null
		for feld: String in ["titel", "grund", "satz"]:
			if not _ist_text((zeile as Dictionary).get(feld)):
				return null
	for knopf: StringName in KNOEPFE:
		if not _ist_text((d["knoepfe"] as Dictionary).get(String(knopf))):
			return null
	for feld: String in DATUM_FELDER:
		if not (d.get("datum") is String) or not (d["datum"] as String).contains(feld):
			return null
	if not (d.get("monate") is Array) or (d["monate"] as Array).size() != _MONATE_ANZAHL or not (d["monate"] as Array).all(_ist_text):
		return null
	for feld: String in _FARBEN:
		if not (d.get(feld) is String) or not Color.html_is_valid(d[feld]):
			return null
		w.set(feld, Color.html(d[feld]))
	for feld: String in _MASSE:
		var wert: Variant = d.get(feld)
		if not (wert is float or wert is int) or float(wert) <= 0.0:
			return null
		w.set(feld, float(wert))
	w._meldungen = d["meldungen"]
	w._knoepfe = d["knoepfe"]
	w._monate = d["monate"]
	w.datum = d["datum"]
	w.pfeil = d["pfeil"]
	return w


## Text [param feld] (`titel`, `grund`, `satz`) der Meldung [param code]; leer, wenn es sie nicht gibt.
func text(code: StringName, feld: String) -> String:
	return String((_meldungen.get(String(code), {}) as Dictionary).get(feld, ""))


## Aufschrift des Knopfs [param knopf]; leer, wenn es ihn nicht gibt.
func knopf_text(knopf: StringName) -> String:
	return String(_knoepfe.get(String(knopf), ""))


## Datum und Uhrzeit zu [param lokal_s] (Unix-Sekunden, schon um die Zeitzone verschoben), etwa „10. Dezember 2026, 14:32“.
func datum_text(lokal_s: int) -> String:
	var z: Dictionary = Time.get_datetime_dict_from_unix_time(lokal_s)
	return datum.format({"tag": z["day"], "monat": _monate[int(z["month"]) - 1], "jahr": z["year"],
			"uhrzeit": "%02d:%02d" % [z["hour"], z["minute"]]})


static func _ist_text(wert: Variant) -> bool:
	return wert is String and not (wert as String).strip_edges().is_empty()
