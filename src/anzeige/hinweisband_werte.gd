## Darstellungswerte des Hinweisbands (Spielstand-Story 037; UX-Spec `hauptbildschirm.md`, R4 Hinweisband). Liest
## `assets/data/darstellung/hinweisband.json`. Fehlt ein Feld oder ist es ungültig, bleibt [method aus_text] bei
## `null`; es gibt keinen stillen Ersatzwert.
##
## Schema: `baender` (Objekt Kennung zu Text; `probe_im_browser` ist Pflicht und nicht leer); Farben als Hex
## (`#RRGGBB`): `grund`, `kante`, `druck_grund`, `druck_kante`, `schrift`, `hintergrund`; ganze Zahlen in dp:
## `kante_px`, `druck_kante_px`, `schrift_groesse` (größer 0), `pille_hoehe`, `treffer_hoehe` (mindestens
## `pille_hoehe`), `rand`, `radius`, `oben`; `pfeil` als Text.
class_name HinweisbandWerte
extends RefCounted

## Kennung zu Text der Bänder.
var texte: Dictionary = {}
var grund: Color = Color.BLACK
var kante: Color = Color.BLACK
var kante_px: int = 0
var druck_grund: Color = Color.BLACK
var druck_kante: Color = Color.BLACK
var druck_kante_px: int = 0
var schrift: Color = Color.WHITE
var schrift_groesse: int = 0
var pfeil: String = ""
var pille_hoehe: int = 0
var treffer_hoehe: int = 0
var rand: int = 0
var radius: int = 0
## Abstand der Pille vom oberen Rand in dp (`safe_o` der Referenz).
var oben: int = 0
var hintergrund: Color = Color.BLACK


## Text des Bands mit dieser Kennung; leer, wenn die Datei ihn nicht kennt.
func text_fuer(kennung: StringName) -> String:
	return str(texte.get(String(kennung), ""))


## Liest [param roh]; `null` bei leerem Text, ungültigem JSON, fehlendem oder falsch getyptem Feld oder fehlendem
## Text für `probe_im_browser`.
static func aus_text(roh: String) -> HinweisbandWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary):
		return null
	var d: Dictionary = daten
	if not (d.get("baender") is Dictionary):
		return null
	var baender: Dictionary = d["baender"]
	if not (baender.get("probe_im_browser") is String) or (baender["probe_im_browser"] as String) == "":
		return null
	for feld: String in ["grund", "kante", "druck_grund", "druck_kante", "schrift", "hintergrund"]:
		if not (d.get(feld) is String) or not Color.html_is_valid(d[feld]):
			return null
	for feld: String in ["kante_px", "druck_kante_px", "schrift_groesse", "pille_hoehe", "treffer_hoehe", "rand", "radius",
			"oben"]:
		var wert: Variant = d.get(feld)
		if not (wert is float or wert is int) or float(wert) < 0.0 or not is_equal_approx(float(wert), roundf(float(wert))):
			return null
	if not (d.get("pfeil") is String) or int(d["schrift_groesse"]) <= 0 or int(d["treffer_hoehe"]) < int(d["pille_hoehe"]):
		return null
	var w: HinweisbandWerte = HinweisbandWerte.new()
	w.texte = baender.duplicate()
	w.grund = Color.html(d["grund"])
	w.kante = Color.html(d["kante"])
	w.kante_px = int(d["kante_px"])
	w.druck_grund = Color.html(d["druck_grund"])
	w.druck_kante = Color.html(d["druck_kante"])
	w.druck_kante_px = int(d["druck_kante_px"])
	w.schrift = Color.html(d["schrift"])
	w.schrift_groesse = int(d["schrift_groesse"])
	w.pfeil = d["pfeil"]
	w.pille_hoehe = int(d["pille_hoehe"])
	w.treffer_hoehe = int(d["treffer_hoehe"])
	w.rand = int(d["rand"])
	w.radius = int(d["radius"])
	w.oben = int(d["oben"])
	w.hintergrund = Color.html(d["hintergrund"])
	return w
