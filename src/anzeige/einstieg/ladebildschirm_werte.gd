## Darstellungswerte des Ladebildschirms (einstieg/003; GDD Einstieg Regel 1, Visual/Audio; UX-Spec `einstieg.md`,
## Component Inventory „Ladebildschirm“, Layout 1). Der Host liest `assets/data/darstellung/ladebildschirm.json` und
## reicht den Text weiter; diese Klasse prüft ihn. Fehlt ein Feld oder ist es ungültig, bleibt [method aus_text] bei
## `null`, und es gibt keinen stillen Ersatzwert.
class_name LadebildschirmWerte
extends RefCounted

## Schriftzug (GDD Regel 1: „Ocean Trade Dominion“).
var text: String = ""
## Petrol-Grund (Art Bible: `#0C3440`).
var grund: Color = Color.BLACK
## Schriftfarbe, Knochenweiß (Art Bible: `#ECE4D4`).
var schrift: Color = Color.WHITE
## Schriftgröße in dp (UX: 28).
var schrift_groesse: int = 0
## Stärke der künstlichen Verstärkung für „halbfett“ (FontVariation.variation_embolden); eine Stellgröße der
## Darstellung, kein Gameplay-Wert. Die UX nennt nur „halbfett“.
var schrift_halbfett: float = 0.0
## Zusätzlicher Buchstabenabstand als Anteil der Schriftgröße (UX: +15 %, „gesperrt gesetzt“).
var laufweite: float = 0.0
## Buchstabenabstand in ganzen Pixeln: [member laufweite] mal [member schrift_groesse], auf die nächste ganze Zahl
## gerundet, weil `FontVariation.spacing_glyph` nur ganze Pixel kennt (28 dp mal 0,15 ergibt 4,2, gesetzt werden 4).
var abstand_px: int = 0
## Seitenrand des Schriftzugs in dp; ist der Name breiter als das Bild minus zwei Ränder, bricht er nach ganzen
## Wörtern um (UX `einstieg.md`, Bildschirmrand 16; nötig seit dem Spielnamen „Ocean Trade Dominion“, 2026-12-19).
var rand_px: int = 0


## Liest [param roh]; `null` bei leerem Text, ungültigem JSON oder fehlendem bzw. falsch getyptem Feld.
static func aus_text(roh: String) -> LadebildschirmWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary):
		return null
	var d: Dictionary = daten
	var w: LadebildschirmWerte = LadebildschirmWerte.new()
	for feld: String in ["text", "grund", "schrift"]:
		if not (d.get(feld) is String) or (d[feld] as String) == "":
			return null
	for feld: String in ["schrift_halbfett", "laufweite"]:
		if not (d.get(feld) is float or d.get(feld) is int):
			return null
	# Die Größe muss ganzzahlig sein (JSON liefert 28 als Zahl 28.0); 28,5 ist ungültig statt still gekürzt.
	var groesse: Variant = d.get("schrift_groesse")
	if not (groesse is float or groesse is int) or not is_equal_approx(float(groesse), roundf(float(groesse))):
		return null
	var rand: Variant = d.get("rand_px")
	if not (rand is float or rand is int) or not is_equal_approx(float(rand), roundf(float(rand))) or float(rand) < 0.0:
		return null
	if not (Color.html_is_valid(d["grund"]) and Color.html_is_valid(d["schrift"])):
		return null
	w.text = d["text"]
	w.grund = Color.html(d["grund"])
	w.schrift = Color.html(d["schrift"])
	w.schrift_groesse = int(roundf(float(groesse)))
	w.schrift_halbfett = float(d["schrift_halbfett"])
	w.laufweite = float(d["laufweite"])
	if w.schrift_groesse <= 0 or w.schrift_halbfett < 0.0 or w.laufweite < 0.0:
		return null
	w.abstand_px = int(roundf(w.laufweite * float(w.schrift_groesse)))
	w.rand_px = int(roundf(float(rand)))
	return w
