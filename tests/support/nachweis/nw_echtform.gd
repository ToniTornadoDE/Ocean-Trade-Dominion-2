## Doubles in der Form der echten Lesesichten (Story nachweis/005): [SchiffeLesesicht], [FrachtLesesicht] und [LiniennetzLesesicht] mit
## einstellbaren Werten. Der Nachweis liest sie über die echten Methoden ([method SchiffeLesesicht.wartezeit_kai_s],
## [method FrachtLesesicht.haefen], [method FrachtLesesicht.linie_wartend], [method LiniennetzLesesicht.linien]); die Doubles aus nachweis/002 haben
## diese Form nicht. Per `preload` laden; kein `class_name`.
extends RefCounted


## Schiffe-Sicht mit festem `wartezeit_kai_s` je Besitzer; liest wie die echte Sicht zur Zeit der Sicht.
class SchiffeEcht:
	extends SchiffeLesesicht
	var wartezeit: Dictionary[int, int] = {}

	func wartezeit_kai_s(besitzer: int) -> int:
		return wartezeit.get(besitzer, 0)


## Fracht-Sicht mit festen wartenden TEU je Linie, Richtung und Hafen (Welt-Ladung oder Ladung eines Besitzers, wie
## [method FrachtLesesicht.linie_wartend] sie nach dem Wegplan des Linienbesitzers zählt).
class FrachtEcht:
	extends FrachtLesesicht
	# Vector3i(Linie, Richtung, Hafen) -> TEU.
	var linie_teu: Dictionary[Vector3i, int] = {}
	# Häfen mit wartender Ladung, auch ohne eigene Linie.
	var hafen_menge: Array[int] = []

	func setzen(linie: int, richtung: int, hafen: int, teu: int) -> void:
		linie_teu[Vector3i(linie, richtung, hafen)] = teu
		if not hafen_menge.has(hafen):
			hafen_menge.append(hafen)

	## Ladung an einem Hafen, den keine Linie bedient.
	func hafen_ohne_linie(hafen: int) -> void:
		if not hafen_menge.has(hafen):
			hafen_menge.append(hafen)

	func haefen() -> Array[int]:
		var r: Array[int] = hafen_menge.duplicate()
		r.sort()
		return r

	func linie_wartend(linie: int, richtung: LiniennetzApi.Richtung, hafen: int) -> int:
		return linie_teu.get(Vector3i(linie, richtung, hafen), 0)


## Liniennetz-Sicht mit festen Linien (Quelle und Besitzer).
class LiniennetzEcht:
	extends LiniennetzLesesicht
	var eintraege: Array[LiniennetzLesesicht.LinienSicht] = []

	func linie_setzen(quelle: int, besitzer_: int) -> void:
		var l: LiniennetzLesesicht.LinienSicht = LiniennetzLesesicht.LinienSicht.new()
		l.quelle = quelle
		l.besitzer = besitzer_
		eintraege.append(l)

	func linien() -> Array[LiniennetzLesesicht.LinienSicht]:
		return eintraege.duplicate()
