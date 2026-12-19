## Darstellungswerte der Installationsanleitung (einstieg/008; UX-Spec `einstieg.md`, Component Inventory „Anleitung, Sheet“,
## Layout Zones). Der Host liest `assets/data/darstellung/anleitung.json` und reicht den Text weiter; diese Klasse prüft ihn.
## Fehlt ein Feld oder ist es ungültig, bleibt [method aus_text] bei `null`, und es gibt keinen stillen Ersatzwert.
class_name AnleitungWerte
extends RefCounted

## Pfad der Werte-Datei.
const DATEI: String = "res://assets/data/darstellung/anleitung.json"

## Petrol-Grund hinter dem Sheet (Art Bible `#0C3440`).
var grund: Color = Color.BLACK
## Petrol-Hoch, Grund des Sheets (`#184C58`).
var sheet_grund: Color = Color.BLACK
## Knochenweiß, Schrift (`#ECE4D4`).
var schrift: Color = Color.WHITE
## Leise Schrift (Knochen-Zwei) für Haltbarkeit und Ziffernkreise.
var schrift_leise: Color = Color.WHITE
## Seiten- und Innenrand in dp (UX: 16).
var rand: int = 0
## Radius der oberen Ecken des Sheets in dp (UX: 12).
var radius: int = 0
## Höhe des Knopfs in dp (UX: 48).
var knopf_hoehe: int = 0
## Durchmesser des Ziffernkreises in dp (UX: 24).
var kreis: int = 0
## Abstand zwischen den Zeilen des Sheets in dp.
var abstand: int = 0
## Abstand zwischen Ziffernkreis und Schritttext in dp.
var schritt_abstand: int = 0
## Eckenradius des Knopfs in dp.
var knopf_radius: int = 0
## Schriftgrößen in dp: Titel, Feld, Nebentext.
var groesse_titel: int = 0
var groesse_feld: int = 0
var groesse_neben: int = 0


## Liest [param roh]; `null` bei ungültigem JSON oder fehlendem bzw. falsch getyptem Feld (Größen ganzzahlig und positiv).
static func aus_text(roh: String) -> AnleitungWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary):
		return null
	var d: Dictionary = daten
	var w: AnleitungWerte = AnleitungWerte.new()
	var farben: Dictionary = {"grund": 0, "sheet_grund": 0, "schrift": 0, "schrift_leise": 0}
	for feld: String in farben:
		if not (d.get(feld) is String) or not Color.html_is_valid(d[feld]):
			return null
	w.grund = Color.html(d["grund"])
	w.sheet_grund = Color.html(d["sheet_grund"])
	w.schrift = Color.html(d["schrift"])
	w.schrift_leise = Color.html(d["schrift_leise"])
	var ganze: Dictionary = {}
	for feld: String in ["rand", "radius", "knopf_hoehe", "kreis", "abstand", "schritt_abstand", "knopf_radius",
			"groesse_titel", "groesse_feld", "groesse_neben"]:
		var wert: Variant = d.get(feld)
		if not (wert is float or wert is int) or not is_equal_approx(float(wert), roundf(float(wert))) or float(wert) < 0.0:
			return null
		ganze[feld] = int(roundf(float(wert)))
	for feld: String in ["knopf_hoehe", "kreis", "groesse_titel", "groesse_feld", "groesse_neben"]:
		if ganze[feld] <= 0:
			return null
	w.rand = ganze["rand"]
	w.radius = ganze["radius"]
	w.knopf_hoehe = ganze["knopf_hoehe"]
	w.kreis = ganze["kreis"]
	w.abstand = ganze["abstand"]
	w.schritt_abstand = ganze["schritt_abstand"]
	w.knopf_radius = ganze["knopf_radius"]
	w.groesse_titel = ganze["groesse_titel"]
	w.groesse_feld = ganze["groesse_feld"]
	w.groesse_neben = ganze["groesse_neben"]
	return w


## Liest [constant DATEI]; `null`, wenn sie fehlt oder ungültig ist.
static func laden() -> AnleitungWerte:
	return aus_text(FileAccess.get_file_as_string(DATEI))
