## Doubles der Lesesichten für die Lagebild-Tests der KI (Story ki/005): ein Register mit festen Sichten und Sichten,
## die Daten ohne Kern ausgeben. Nur für Unit-Tests (kein Dateizugriff, kein echter Kern).
extends RefCounted


## Register, das je Schlüssel eine vorbereitete Sicht liefert und jeden Schlüssel mitschreibt.
class Register:
	extends LesesichtRegister
	var sichten: Dictionary = {}
	var gelesen: Array[StringName] = []
	var zeit: int = 0

	func sicht(schluessel: StringName) -> Lesesicht:
		gelesen.append(schluessel)
		return sichten.get(schluessel) as Lesesicht

	func laufzeit_s() -> int:
		return zeit

	func log_lesen(_ab: int, _max: int) -> Array[LogEintrag]:
		gelesen.append(&"log")
		return []


class NetzSicht:
	extends LiniennetzLesesicht
	var liste: Array[LiniennetzLesesicht.LinienSicht] = []

	func linien() -> Array[LiniennetzLesesicht.LinienSicht]:
		return liste


class SchiffeSicht:
	extends SchiffeLesesicht
	var liste: Array[SchiffeLesesicht.SchiffSicht] = []

	func schiffe() -> Array[SchiffeLesesicht.SchiffSicht]:
		return liste

	func schiffe_zugeteilt(linie: int) -> int:
		var n: int = 0
		for s: SchiffeLesesicht.SchiffSicht in liste:
			if s.linie == linie:
				n += 1
		return n


class FrachtSicht:
	extends FrachtLesesicht
	## Hafen -> Ziel -> TEU der Welt-Ladung.
	var welt: Dictionary = {}
	## "linie:richtung:hafen" -> TEU.
	var linie_teu: Dictionary = {}

	func haefen() -> Array[int]:
		var r: Array[int] = []
		for h: int in welt:
			r.append(h)
		r.sort()
		return r

	func wartend_welt_je_ziel(hafen: int) -> Dictionary[int, int]:
		var r: Dictionary[int, int] = {}
		for z: int in welt.get(hafen, {}):
			r[z] = welt[hafen][z]
		return r

	func linie_wartend(linie: int, richtung: LiniennetzApi.Richtung, hafen: int) -> int:
		return linie_teu.get("%d:%d:%d" % [linie, richtung, hafen], 0)


class EngpassFassade:
	extends EngpassRegisterLesesicht
	var sicht: EngpassBesitzerSicht = null
	var kais_je_hafen: Dictionary = {}

	func _init() -> void:
		super._init(null)

	func besitzer_sicht(_b: int) -> EngpassBesitzerSicht:
		return sicht

	func paar_sicht(_b: int, hafen: int) -> EngpassPaarSicht:
		var p: EngpassPaarSicht = EngpassPaarSicht.new()
		p.kais = kais_je_hafen.get(hafen, 0)
		return p

	func kais(_b: int, hafen: int) -> int:
		return kais_je_hafen.get(hafen, 0)


class InvestSicht:
	extends InvestitionenLesesicht
	var haefen_erschlossen: Array[int] = []

	func erschlossen(_b: int, hafen: int) -> bool:
		return haefen_erschlossen.has(hafen)
