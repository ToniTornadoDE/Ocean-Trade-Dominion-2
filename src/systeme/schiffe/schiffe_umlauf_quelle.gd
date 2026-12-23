## Umsetzung des Ports [UmlaufQuelle] aus den Formeln von Schiffe und Reisen (Story 035, GDD
## Formulas "Folgen für die Planung", ADR-0005 §8). Rechnet
## `umlauf_s = 2 · Σ reise_s + 2 · (haefen − 1) · halt_s` mit [method SchiffeFormeln.reise_s] und
## [method SchiffeFormeln.halt_s]. Reine Funktion: kein Zustand, keine Wirkung auf Zähler oder
## Zufallsindex; ein Fehlerzähler lebt nur im Aufruf. Die Zuordnung zum Liniennetz steht beim
## Aufbau des Systems, nicht hier. Welt und Regeldaten sind unveränderlich; die Quelle merkt sich darum jedes Ergebnis
## je Hafenfolge und Klasse.
class_name SchiffeUmlaufQuelle
extends UmlaufQuelle

var _welt: WeltLeser
var _regeldaten: SchiffeRegeldaten
# Klasse -> Hafenfolge -> Umlauf in Sekunden, auch KEINE.
var _gemerkt: Dictionary[int, Dictionary] = {}


## Baut die Quelle über die Weltdaten-Lesesicht und die Regeldaten von Schiffe und Reisen.
func _init(welt: WeltLeser, regeldaten: SchiffeRegeldaten) -> void:
	_welt = welt
	_regeldaten = regeldaten


## Lesesicht der Weltdaten, mit der die Quelle rechnet.
func welt() -> WeltLeser:
	return _welt


## Umlaufzeit der Hafenfolge [param haefen] mit [param bezugsklasse]. [constant OHNE_KLASSE]
## nimmt den Küstenfrachter (kleinste Geschwindigkeit). [constant KEINE] bei weniger als 2
## Häfen, unbekanntem Hafen oder unbekannter Klasse, fehlender Distanz oder Rechenfehler.
func umlauf_s(haefen: Array[int], bezugsklasse: int) -> int:
	var je_folge: Dictionary = _gemerkt.get_or_add(bezugsklasse, {})
	var gemerkt: Variant = je_folge.get(haefen)
	if gemerkt == null:
		gemerkt = _rechnen(haefen, bezugsklasse)
		# Kopie als Schlüssel: Ändert der Aufrufer seine Liste, bleibt der Eintrag auffindbar und richtig.
		je_folge[haefen.duplicate()] = gemerkt
	return gemerkt


func _rechnen(haefen: Array[int], bezugsklasse: int) -> int:
	var klasse: int = Bezugsklasse.bestimmen(_welt, {}) if bezugsklasse == OHNE_KLASSE else bezugsklasse
	if haefen.size() < 2 or not _welt.hat_kennung(WeltLeser.ART_KLASSE, klasse):
		return KEINE
	for h: int in haefen:
		if not _welt.hat_kennung(WeltLeser.ART_HAFEN, h):
			return KEINE
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var geschw: int = _welt.feld(WeltLeser.ART_KLASSE, klasse, &"geschwindigkeit")
	var summe: int = 0
	for i: int in haefen.size() - 1:
		var distanz: int = _welt.distanz(haefen[i], haefen[i + 1])
		if distanz <= 0:
			return KEINE
		summe += SchiffeFormeln.reise_s(distanz, geschw, _regeldaten.zeit_faktor_pm, fehler)
	var kapazitaet: int = _welt.feld(WeltLeser.ART_KLASSE, klasse, &"kapazitaet")
	var halt: int = SchiffeFormeln.halt_s(kapazitaet, _regeldaten.fuell_plan_pm,
			_regeldaten.grund_s, _regeldaten.je_teu_s, fehler)
	if fehler.wert > 0:
		return KEINE
	return 2 * summe + 2 * (haefen.size() - 1) * halt
