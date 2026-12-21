## Darstellungswerte der Karte (Karte und Netzdarstellung, Stories karte/001 bis 003; ADR-0004 §4). Der Host liest
## `assets/data/darstellung/karte.json` und reicht den Text weiter; diese Klasse prüft ihn. Fehlt ein Feld oder ist es
## ungültig, bleibt [method aus_text] bei `null`, und es gibt keinen stillen Ersatzwert. Spätere Stories der Karte ergänzen
## hier ihre Darstellungswerte.
class_name KarteWerte
extends RefCounted

## Zahlenfelder, die größer als 0 sein müssen (Tuning Knobs der Karte).
const ZAHLEN_POSITIV: Array[String] = ["nah_faktor"]

## Hausfarbe, wenn die Lesesicht der Reederei-Identität fehlt oder leer ist (Minze, Reederei-Identität Edge Cases).
var hausfarbe_rueckfall: Color = Color.BLACK
## Petrol-Grund, Farbe des Meers (Ebene 1, Art Bible).
var petrol: Color = Color.BLACK
## Vergrößerung der Positionen in der Nahsicht (Tuning Knob `nah_faktor`, Startwert 2).
var nah_faktor: float = 0.0


## Liest [param roh]; `null` bei leerem Text, ungültigem JSON oder fehlendem bzw. ungültigem Feld.
static func aus_text(roh: String) -> KarteWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary):
		return null
	var d: Dictionary = daten
	var w: KarteWerte = KarteWerte.new()
	for feld: String in ["hausfarbe_rueckfall", "petrol"]:
		var farbe: Variant = d.get(feld)
		if not (farbe is String) or not Color.html_is_valid(farbe as String):
			return null
		w.set(feld, Color.html(farbe as String))
	for feld: String in ZAHLEN_POSITIV:
		var zahl: Variant = d.get(feld)
		if not (zahl is float or zahl is int) or not is_finite(float(zahl)) or float(zahl) <= 0.0:
			return null
		w.set(feld, float(zahl))
	return w
