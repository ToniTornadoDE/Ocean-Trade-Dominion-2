## Texte und Maße der Textkarte der Führung (einstieg/012 und 013; UX-Spec `einstieg.md`, „Titel und Texte der Schritte“,
## Component Inventory, Layout Zones). Der Host liest `assets/data/darstellung/textkarte.json` und reicht den Text weiter;
## diese Klasse prüft ihn. Fehlt ein Feld oder ist es ungültig, bleibt [method aus_text] bei `null`; es gibt keinen stillen
## Ersatz.
class_name TextkarteWerte
extends RefCounted

## Pfad der Werte-Datei.
const DATEI: String = "res://assets/data/darstellung/textkarte.json"
## Schlüssel des Ersatztexts von Schritt 4, wenn am Heimathafen kein Frachtpunkt steht.
const FRACHTPUNKTE_LEER: StringName = &"frachtpunkte_leer"
## Schritte mit den Platzhaltern, die ihr Text enthalten muss.
const SCHRITTE: Dictionary = {
	&"heimathafen": ["{hafen}", "{name}"],
	&"startlinie": ["{hafen_a}", "{hafen_b}"],
	&"startschiff": [],
	&"frachtpunkte": ["{teu_je_punkt}"],
	FRACHTPUNKTE_LEER: ["{teu_je_punkt}"],
	&"leiste": ["{kasse}"],
	&"hinweisband": [],
	&"t2_engpass": ["{hafen}"],
	&"t2_frachtberg": ["{hafen}", "{linie}"],
	&"t2_hinkt": ["{linie}"],
	&"t2_unterbesetzt": ["{linie}"],
	&"t2_leer": ["{linie}"],
	&"t2_prognose": [],
}
const _TEXTE: Array[String] = ["ueberspringen", "weiter", "schlusswort", "ansehen", "verstanden", "zaehler"]
const _FARBEN: Array[String] = ["grund", "schrift", "druck", "umriss"]
const _MASSE: Array[String] = ["zaehler_deckkraft", "halbfett", "radius", "aussenrand", "innenrand", "abstand_leiste",
	"titel_h", "titel_luft", "zeile_h", "zeilen_max", "text_luft", "knopf_h", "knopf_radius", "groesse_text",
	"groesse_zaehler", "umriss_strich", "umriss_abstand", "geld_skala", "karte_warten_ms", "karte_ein_ms",
	"karte_aus_ms", "umriss_ein_ms", "umriss_wechsel_ms", "sheet_deckkraft",
	"zeile_radius"]

## Aufschrift des linken Knopfs.
var ueberspringen: String = ""
## Aufschrift des rechten Knopfs vor dem letzten Schritt von Teil 1.
var weiter: String = ""
## Aufschrift des rechten Knopfs im letzten Schritt von Teil 1.
var schlusswort: String = ""
## Aufschrift des rechten Knopfs im ersten Schritt von Teil 2.
var ansehen: String = ""
## Aufschrift des rechten Knopfs im letzten Schritt von Teil 2.
var verstanden: String = ""
## Aufbau der Schrittanzeige mit `{n}` und `{anzahl}`.
var zaehler: String = ""
## Trenner der Tausender in der Kasse.
var tausender_trenner: String = ""
## Rohbetrag je Anzeigebetrag (Wirtschaft, Formulas).
var geld_skala: float = 0.0
## Knochenweiß, Grund der Karte.
var grund: Color = Color.WHITE
## Petrol: Schrift und Fläche des rechten Knopfs.
var schrift: Color = Color.BLACK
## Fläche des linken Knopfs beim Drücken.
var druck: Color = Color.GRAY
## Umriss um Leiste und Hinweisband.
var umriss: Color = Color.WHITE
## Deckkraft der Schrittanzeige.
var zaehler_deckkraft: float = 0.0
## Verdickung der halbfetten Schrift ([member FontVariation.variation_embolden]).
var halbfett: float = 0.0
## Eckenradius der Karte in dp.
var radius: float = 0.0
## Abstand der Karte zum Bildrand in dp.
var aussenrand: float = 0.0
## Innenrand der Karte in dp.
var innenrand: float = 0.0
## Abstand der Karte zur Oberkante der Leiste in dp.
var abstand_leiste: float = 0.0
## Höhe der Titelzeile in dp.
var titel_h: float = 0.0
## Luft zwischen Titel und Text in dp.
var titel_luft: float = 0.0
## Höhe einer Textzeile in dp.
var zeile_h: float = 0.0
## Höchste Zahl sichtbarer Textzeilen; darüber scrollt der Text.
var zeilen_max: float = 0.0
## Luft zwischen Text und Knöpfen in dp.
var text_luft: float = 0.0
## Höhe der Knöpfe in dp.
var knopf_h: float = 0.0
## Eckenradius der Knöpfe in dp.
var knopf_radius: float = 0.0
## Schriftgröße von Titel, Text und Knöpfen in dp.
var groesse_text: float = 0.0
## Schriftgröße der Schrittanzeige in dp.
var groesse_zaehler: float = 0.0
## Strichstärke des Umrisses in dp.
var umriss_strich: float = 0.0
## Abstand des Umrisses zum Element in dp.
var umriss_abstand: float = 0.0
## Wartezeit der Karte zu Beginn eines Teils, solange die Abdeckung einblendet, in Millisekunden.
var karte_warten_ms: float = 0.0
## Dauer des Hereingleitens der Karte in Millisekunden.
var karte_ein_ms: float = 0.0
## Dauer des Ausblendens der Karte am Ende eines Teils in Millisekunden.
var karte_aus_ms: float = 0.0
## Dauer des Einblendens des Umrisses in Millisekunden.
var umriss_ein_ms: float = 0.0
## Dauer des Einblendens beim Wechsel von einem Umriss zum nächsten in Millisekunden.
var umriss_wechsel_ms: float = 0.0
## Deckkraft der Dämpfung über dem Brennpunkt-Sheet in T2-2.
var sheet_deckkraft: float = 0.0
## Eckenradius des Umrisses um die Prognose-Zeile in dp.
var zeile_radius: float = 0.0

var _schritte: Dictionary = {}


## Liest [param roh]; `null` bei ungültigem JSON, leerem oder fehlendem Text, fehlendem Platzhalter, ungültiger Farbe oder
## einem Maß, das keine positive Zahl ist.
static func aus_text(roh: String) -> TextkarteWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary) or not ((daten as Dictionary).get("schritte") is Dictionary):
		return null
	var d: Dictionary = daten
	var w: TextkarteWerte = TextkarteWerte.new()
	for art: StringName in SCHRITTE:
		var schritt: Variant = (d["schritte"] as Dictionary).get(String(art))
		if not (schritt is Dictionary) or not _ist_text((schritt as Dictionary).get("titel")) \
				or not _ist_text((schritt as Dictionary).get("text")):
			return null
		for platz: String in SCHRITTE[art]:
			if not (schritt["text"] as String).contains(platz):
				return null
	for feld: String in _TEXTE:
		if not _ist_text(d.get(feld)):
			return null
		w.set(feld, d[feld])
	if not w.zaehler.contains("{n}") or not w.zaehler.contains("{anzahl}") or not (d.get("tausender_trenner") is String):
		return null
	w.tausender_trenner = d["tausender_trenner"]
	for feld: String in _FARBEN:
		if not (d.get(feld) is String) or not Color.html_is_valid(d[feld]):
			return null
		w.set(feld, Color.html(d[feld]))
	for feld: String in _MASSE:
		var wert: Variant = d.get(feld)
		if not (wert is float or wert is int) or float(wert) <= 0.0:
			return null
		w.set(feld, float(wert))
	w._schritte = d["schritte"]
	return w


## Titel des Schritts [param art].
func titel(art: StringName) -> String:
	return String((_schritte.get(String(art), {}) as Dictionary).get("titel", ""))


## Text des Schritts [param art] mit [param werte] an den Platzhaltern.
func text(art: StringName, werte: Dictionary) -> String:
	return String((_schritte.get(String(art), {}) as Dictionary).get("text", "")).format(werte)


static func _ist_text(wert: Variant) -> bool:
	return wert is String and (wert as String).strip_edges() != ""
