## Aussehen von Brennpunkt-Sheet und Brennpunktliste (UX `design/ux/brennpunkt.md`, Component Inventory): Maße, Muster und
## Farbe aus `assets/data/darstellung/massnahmen_feld.json`. Fehlt ein Feld oder ist es ungültig, liefert
## [method aus_text] `null`; es gibt keinen stillen Ersatzwert.
class_name EoFeldWerte
extends RefCounted

## Pfad der Wertedatei.
const DATEI: String = "res://assets/data/darstellung/massnahmen_feld.json"
const _ZAHLEN: Array[String] = ["feld_luecke", "feld_radius", "umriss", "umriss_gewaehlt", "innenrand",
		"gesperrt_alpha", "muster_b", "muster_h", "muster_abstand", "punkt_h", "knopf_radius", "knopf_innenrand",
		"halbfett", "marke", "marke_rand", "marke_abstand", "lesezeile_h", "einzug", "trennlinie", "trennlinie_alpha"]
const _MUSTER: Array[String] = ["muster_plus", "muster_minus", "muster_punkt"]

## Abstand unter einem Feld in dp; er zählt zur Feldhöhe `zeile_h`.
var feld_luecke: float = 0.0
## Eckenradius eines Felds in dp.
var feld_radius: float = 0.0
## Umriss eines Felds und des Umriss-Knopfs in dp.
var umriss: float = 0.0
## Umriss des gewählten Felds in dp (K4).
var umriss_gewaehlt: float = 0.0
## Seitlicher Innenrand eines Felds in dp.
var innenrand: float = 0.0
## Deckkraft gesperrter Namen und Knöpfe (K6).
var gesperrt_alpha: float = 0.0
## Breite des Prognose-Musters in dp.
var muster_b: float = 0.0
## Dicke des Prognose-Musters in dp.
var muster_h: float = 0.0
## Abstand zwischen Muster und Wörtern in dp.
var muster_abstand: float = 0.0
## Dicke der punktierten Linie neben „wird gerechnet“ in dp.
var punkt_h: float = 0.0
## Eckenradius der Knöpfe in dp.
var knopf_radius: float = 0.0
## Seitlicher Innenrand der Knöpfe in dp.
var knopf_innenrand: float = 0.0
## Verdickung der halbfetten Schrift ([member FontVariation.variation_embolden]).
var halbfett: float = 0.0
## Diagonale der Engpass-Raute vor Titel und Eintrag in dp.
var marke: float = 0.0
## Rand der Raute in dp.
var marke_rand: float = 0.0
## Abstand zwischen Raute und Titel in dp.
var marke_abstand: float = 0.0
## Höhe einer Lesezeile in dp.
var lesezeile_h: float = 0.0
## Einzug des Texts im Listeneintrag und Platz des Pfeils in dp.
var einzug: float = 0.0
## Dicke der Trennlinie in dp.
var trennlinie: float = 0.0
## Deckkraft der Trennlinie.
var trennlinie_alpha: float = 0.0
## Muster „Plus“ (an, aus) in dp.
var muster_plus: PackedFloat32Array = PackedFloat32Array()
## Muster „Minus“ (an, aus, an, aus) in dp.
var muster_minus: PackedFloat32Array = PackedFloat32Array()
## Punktierte Linie neben „wird gerechnet“ (an, aus) in dp.
var muster_punkt: PackedFloat32Array = PackedFloat32Array()
## Messing der Prognose-Muster.
var messing: Color = Color.BLACK


## Liest [param roh]; `null` bei ungültigem JSON oder fehlendem bzw. ungültigem Feld.
static func aus_text(roh: String) -> EoFeldWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not daten is Dictionary:
		return null
	var d: Dictionary = daten
	var w := EoFeldWerte.new()
	for feld: String in _ZAHLEN:
		var wert: Variant = d.get(feld)
		if not (wert is float or wert is int) or float(wert) <= 0.0:
			return null
		w.set(feld, float(wert))
	for feld: String in _MUSTER:
		if not d.get(feld) is Array or (d[feld] as Array).size() < 2:
			return null
		var muster := PackedFloat32Array()
		for teil: Variant in d[feld]:
			if not (teil is float or teil is int) or float(teil) <= 0.0:
				return null
			muster.append(float(teil))
		w.set(feld, muster)
	if not d.get("messing") is String or not Color.html_is_valid(d["messing"]):
		return null
	w.messing = Color.html(d["messing"])
	return w


## Die Werte aus [constant DATEI]; `null`, wenn die Datei fehlt oder ungültig ist.
static func laden() -> EoFeldWerte:
	return aus_text(FileAccess.get_file_as_string(DATEI))


## Waagrechter Platz neben den Wörtern der Prognose-Zeile in dp: Innenränder, Umriss der Wahl und Muster (K10, „B − 67“
## ohne Seitenrand des Sheets).
func neben_zeile2() -> float:
	return neben_name() + muster_b + muster_abstand


## Waagrechter Platz neben dem Namen eines Felds in dp.
func neben_name() -> float:
	return 2.0 * innenrand + umriss_gewaehlt
