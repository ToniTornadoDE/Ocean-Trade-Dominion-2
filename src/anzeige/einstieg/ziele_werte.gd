## Stellschrauben der Ziele (einstieg/025; GDD Einstieg, Tuning Knobs `ziel_reihenfolge` und `ziel_fernhafen`). Klasse B:
## Sie ändern nur die Darstellung und stehen deshalb in `assets/data/darstellung/ziele.json`, nicht im Regeldatenbündel. Der
## Host liest die Datei und reicht den Text weiter; ist er ungültig, bleibt [method aus_text] bei `null`.
class_name ZieleWerte
extends RefCounted

## Pfad der Werte-Datei.
const DATEI: String = "res://assets/data/darstellung/ziele.json"

## Reihenfolge der drei Ziele ([constant EinstiegZiele.Z1], [constant EinstiegZiele.Z2], [constant EinstiegZiele.Z3]).
var reihenfolge: Array[StringName] = []
## Kennung des Beispielhafens von Z3 Stufe (a).
var fernhafen: int = 0


## Liest [param roh]; `null` bei ungültigem JSON, einer Reihenfolge, die nicht jedes der drei Ziele genau einmal nennt, oder
## einem Fernhafen, der keine positive Ganzzahl ist.
static func aus_text(roh: String) -> ZieleWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary):
		return null
	var liste: Variant = (daten as Dictionary).get("ziel_reihenfolge")
	var hafen: Variant = (daten as Dictionary).get("ziel_fernhafen")
	if not (liste is Array) or not (hafen is float or hafen is int):
		return null
	if float(hafen) < 1.0 or float(hafen) != floorf(float(hafen)):
		return null
	var w: ZieleWerte = ZieleWerte.new()
	for ziel: Variant in liste as Array:
		if not (ziel is String) or not EinstiegZiele.ALLE.has(StringName(ziel)) or w.reihenfolge.has(StringName(ziel)):
			return null
		w.reihenfolge.append(StringName(ziel))
	if w.reihenfolge.size() != EinstiegZiele.ALLE.size():
		return null
	w.fernhafen = int(hafen)
	return w
