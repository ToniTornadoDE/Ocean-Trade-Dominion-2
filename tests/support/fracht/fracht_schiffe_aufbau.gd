## Aufbau für die Integration Fracht mit Schiffe (Fracht Story 027): [EngpassSchiffeAufbau] mit echtem Engpass,
## echter Fracht und echten Schiffen, dazu ein [WaDouble] als Wirtschaft und eine Hülle, die jeden Aufruf von
## Schiffe an [FrachtApi] aufzeichnet. Verändert den Engpass-Aufbau nicht; verdrahtet nur Schiffe neu.
class_name FrachtSchiffeAufbau
extends RefCounted

const T: int = EngpassSchiffeAufbau.T
const BESITZER: int = EngpassSchiffeAufbau.BESITZER
const LINIE: int = EngpassSchiffeAufbau.L
const KLASSE_K: int = 1

## Der Engpass-Aufbau darunter.
var basis: EngpassSchiffeAufbau
## Wirtschaft: protokolliert `fracht_abgeliefert`.
var wirtschaft: WaDouble = WaDouble.new()
## Hülle um die FrachtApi, über die Schiffe aufruft.
var huelle: FrachtHuelle
## Gespeicherte Ereignisphasen (einmal geladen).
var phasen: Dictionary


## Zeichnet jeden Aufruf von Schiffe an Fracht auf: je `{methode, hafen, posten: Array[Posten]}`.
class FrachtHuelle extends FrachtApi:
	var _innen: FrachtApi
	var aufrufe: Array[Dictionary] = []

	func _init(innen: FrachtApi) -> void:
		_innen = innen

	## Zahl der Aufrufe der Methode [param methode].
	func anzahl(methode: StringName) -> int:
		var n: int = 0
		for a: Dictionary in aufrufe:
			if a["methode"] == methode:
				n += 1
		return n

	func ladung_holen(hafen: int, linie: int, richtung: LiniennetzApi.Richtung, frei: int) -> Array[Posten]:
		var r: Array[Posten] = _innen.ladung_holen(hafen, linie, richtung, frei)
		aufrufe.append({"methode": &"ladung_holen", "hafen": hafen, "posten": r.duplicate()})
		return r

	func ladung_abgeben(hafen: int, posten: Array[Posten]) -> void:
		aufrufe.append({"methode": &"ladung_abgeben", "hafen": hafen, "posten": posten.duplicate()})
		_innen.ladung_abgeben(hafen, posten)

	func ladung_zurueck(hafen: int, posten: Array[Posten]) -> void:
		aufrufe.append({"methode": &"ladung_zurueck", "hafen": hafen, "posten": posten.duplicate()})
		_innen.ladung_zurueck(hafen, posten)

	func linie_bedient(linie: int, bedient: bool) -> void:
		aufrufe.append({"methode": &"linie_bedient", "hafen": 0, "posten": []})
		_innen.linie_bedient(linie, bedient)

	func linie_angelegt(linie: int) -> void:
		_innen.linie_angelegt(linie)

	func linie_aufgeloest(linie: int) -> void:
		_innen.linie_aufgeloest(linie)

	func nachfrage_faktor(hafen: int, faktor_pm: int, dauer_s: int) -> bool:
		return _innen.nachfrage_faktor(hafen, faktor_pm, dauer_s)


## Baut den Aufbau mit Linie 1 über die Häfen 1, 2, 3 von Besitzer 1 und der echten Schiffe-Sicht.
static func bauen(phasen_: Dictionary) -> FrachtSchiffeAufbau:
	var a: FrachtSchiffeAufbau = FrachtSchiffeAufbau.new()
	a.phasen = phasen_
	a.basis = EngpassSchiffeAufbau.bauen("kurz_laden", false, true)
	a.basis.fracht.wirtschaft_setzen(a.wirtschaft)
	a.huelle = FrachtHuelle.new(a.basis.fracht.api())
	var angebot: Dictionary = {
		ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi"): EngpassSchiffeAufbau.LiniennetzFake.new(),
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): a.huelle,
		ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): a.basis.engpass.api(),
	}
	a.basis.schiffe.apis_verdrahten(ApiRegister.new(&"schiffe", angebot))
	return a


## Kennung des Schiffs mit der Nummer [param nummer] von Besitzer 1.
static func schiff_quelle(nummer: int) -> int:
	return BESITZER * 8388608 + nummer


## Legt ein Küstenfrachter-Schiff an [param hafen] an und teilt es Linie 1 zu (Soll [param soll]).
func schiff_zuteilen(nummer: int, hafen: int, soll: int) -> void:
	basis.schiffe.api().schiff_anlegen(schiff_quelle(nummer), BESITZER, hafen, KLASSE_K)
	basis.schiffe.schiffszahl_teilwirkung(BESITZER, LINIE, soll)


## Läuft bis [param ende] (absolute Sekunden); [param nach_ereignis] bekommt jedes Ereignis.
func laufen(ende: int, nach_ereignis: Callable) -> void:
	EngpassEreignisLauf.laufen(basis, phasen, ende, nach_ereignis)
