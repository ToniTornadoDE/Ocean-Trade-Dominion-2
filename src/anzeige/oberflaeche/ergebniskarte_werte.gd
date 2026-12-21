## Darstellungswerte der Ergebniskarte des Nachweises (Entscheidungs-Oberfläche Stories 029 und 030; GDD nachweis.md,
## Visual/Audio „Die Ergebniskarte“ und „Kartenart“). Der Aufrufer liest die Werte-Datei und reicht den Text weiter; diese
## Klasse prüft ihn. Fehlt ein Feld oder ist es ungültig, bleibt [method aus_text] bei `null`; es gibt keinen stillen
## Ersatzwert.
##
## Schema: Farben als Hex (`#RRGGBB`): `grund` (Petrol-Hoch), `schrift` (Knochenweiß), `schrift_leise` (Knochen-Zwei),
## `schrift_auf_pille` (Petrol-Grund, Schrift der gefüllten Pille); ganze Zahlen in dp, mindestens 0: `radius`, `rand`,
## `abstand`, `spalt`, `pille_umriss`, `pille_innen`; ganze Zahlen in dp, größer 0: `pille_hoehe`, `pille_klein_hoehe`,
## `pille_breite`, `groesse_satz`, `groesse_pille`, `groesse_klein`; Zahlen in dp, größer 0: `rest_strich`, `rest_an`,
## `rest_aus` (gestrichelter Rand der Rest-Karte).
class_name ErgebniskarteWerte
extends RefCounted

## Grund der Karte (Petrol-Hoch `#184C58`).
var grund: Color = Color.BLACK
## Schrift und Fläche der positiven Pille (Knochenweiß `#ECE4D4`).
var schrift: Color = Color.WHITE
## Leise Schrift, Umriss der Pille bei Stufe 0 und Rand der Rest-Karte (Knochen-Zwei `#C8C0B0`).
var schrift_leise: Color = Color.WHITE
## Schrift auf der gefüllten Pille (Petrol-Grund `#0C3440`).
var schrift_auf_pille: Color = Color.BLACK
## Eckenradius der Karte in dp.
var radius: int = 0
## Innenrand der Karte in dp.
var rand: int = 0
## Abstand zwischen den Zeilen der Karte in dp.
var abstand: int = 0
## Abstand zwischen Pille und Vergleich bzw. Betrag in einer Zeile in dp.
var spalt: int = 0
## Stärke des Umrisses der Pille in dp (ganzzahlig, `StyleBoxFlat`).
var pille_umriss: int = 0
## Waagrechter Innenrand der Pille in dp.
var pille_innen: int = 0
## Höhe der Pille in dp.
var pille_hoehe: int = 0
## Höhe der kleinen Pille der Zeile „zusammen“ in dp.
var pille_klein_hoehe: int = 0
## Mindestbreite jeder Pille in dp (gleiche Breite für alle Stufen).
var pille_breite: int = 0
## Schriftgröße des Satzes (Grundgröße) in dp.
var groesse_satz: int = 0
## Schriftgröße in der Pille und des Vergleichs in dp.
var groesse_pille: int = 0
## Schriftgröße von Betrag, Zusatz und Zeile „zusammen“ in dp.
var groesse_klein: int = 0
## Strichstärke des gestrichelten Rands der Rest-Karte in dp.
var rest_strich: float = 0.0
## Länge eines Strichs des Rands der Rest-Karte in dp.
var rest_an: float = 0.0
## Länge einer Lücke des Rands der Rest-Karte in dp.
var rest_aus: float = 0.0

const _FARBEN: Array[String] = ["grund", "schrift", "schrift_leise", "schrift_auf_pille"]
const _GANZ_AB_NULL: Array[String] = ["radius", "rand", "abstand", "spalt", "pille_umriss", "pille_innen"]
const _GANZ_POSITIV: Array[String] = ["pille_hoehe", "pille_klein_hoehe", "pille_breite", "groesse_satz", "groesse_pille",
		"groesse_klein"]
const _ZAHL_POSITIV: Array[String] = ["rest_strich", "rest_an", "rest_aus"]


## Liest [param roh]; `null` bei ungültigem JSON oder fehlendem bzw. falsch getyptem Feld.
static func aus_text(roh: String) -> ErgebniskarteWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary):
		return null
	var d: Dictionary = daten
	var w: ErgebniskarteWerte = ErgebniskarteWerte.new()
	for feld: String in _FARBEN:
		if not (d.get(feld) is String) or not Color.html_is_valid(d[feld]):
			return null
		w.set(feld, Color.html(d[feld]))
	for feld: String in _GANZ_AB_NULL + _GANZ_POSITIV:
		var wert: Variant = d.get(feld)
		if not (wert is float or wert is int) or not is_equal_approx(float(wert), roundf(float(wert))):
			return null
		var ganz: int = int(roundf(float(wert)))
		if ganz < 0 or (ganz == 0 and _GANZ_POSITIV.has(feld)):
			return null
		w.set(feld, ganz)
	for feld: String in _ZAHL_POSITIV:
		var wert: Variant = d.get(feld)
		if not (wert is float or wert is int) or float(wert) <= 0.0:
			return null
		w.set(feld, float(wert))
	return w
