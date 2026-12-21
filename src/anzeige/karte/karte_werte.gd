## Darstellungswerte der Karte (Karte und Netzdarstellung, Story karte/001; ADR-0004 §4). Der Host liest
## `assets/data/darstellung/karte.json` und reicht den Text weiter; diese Klasse prüft ihn. Fehlt ein Feld oder ist es
## ungültig, bleibt [method aus_text] bei `null`, und es gibt keinen stillen Ersatzwert. Spätere Stories der Karte ergänzen
## hier ihre Darstellungswerte.
class_name KarteWerte
extends RefCounted

## Hausfarbe, wenn die Lesesicht der Reederei-Identität fehlt oder leer ist (Minze, Reederei-Identität Edge Cases).
var hausfarbe_rueckfall: Color = Color.BLACK


## Liest [param roh]; `null` bei leerem Text, ungültigem JSON oder fehlendem bzw. ungültigem Feld.
static func aus_text(roh: String) -> KarteWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary):
		return null
	var d: Dictionary = daten
	var farbe: Variant = d.get("hausfarbe_rueckfall")
	if not (farbe is String) or not Color.html_is_valid(farbe as String):
		return null
	var w: KarteWerte = KarteWerte.new()
	w.hausfarbe_rueckfall = Color.html(farbe as String)
	return w
