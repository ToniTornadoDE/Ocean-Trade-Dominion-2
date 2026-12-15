## Aufbau für die Integration Fracht mit Schiffe (Fracht Story 027): [EngpassSchiffeAufbau] mit echtem Engpass,
## echter Fracht und echten Schiffen, dazu ein [WaDouble] als Wirtschaft und eine Hülle, die jeden Aufruf von
## Schiffe an [FrachtApi] aufzeichnet. Verändert den Engpass-Aufbau nicht; verdrahtet nur Schiffe neu.
class_name FrachtSchiffeAufbau
extends RefCounted

const T: int = EngpassSchiffeAufbau.T
const BESITZER: int = EngpassSchiffeAufbau.BESITZER
const LINIE: int = EngpassSchiffeAufbau.L
const KLASSE_K: int = 1
## Kennungen der Linien in Netz `WP`.
const WP_L: int = 1
const WP_Q: int = 2
const WP_M: int = 3
const WP_N: int = 4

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


## Baut den Aufbau über Netz `WP` (GDD "Testvoraussetzungen"): Linien L, Q, M von Besitzer 1 und N von Besitzer 2 mit
## den Kennungen 1 bis 4 in dieser Reihenfolge. Bedient ist eine Linie erst, wenn Schiffe ihr ein Schiff zuteilt.
static func bauen_wp(phasen_: Dictionary) -> FrachtSchiffeAufbau:
	var a: FrachtSchiffeAufbau = bauen(phasen_)
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(EngpassSchiffeAufbau.STUFEN, 4, 12, 6, 250)
	assert(ln.ok())
	var netz: Liniennetz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten,
			WeltLeser.aus_abschnitt(NetzWp.welt_abschnitt()))
	var defs: Array[NetzWp.LinienDef] = NetzWp.linien()
	for i: int in defs.size():
		netz.zustand().setzen(Linie.new(i + 1, defs[i].besitzer, defs[i].haefen, 1))
	a.basis.register.liniennetz = LiniennetzLesesicht.aufbauen(netz.zustand(), ln.regeldaten,
			EngpassSchiffeAufbau.KeineQuelle.new(), {} as Dictionary[int, int], T)
	a._engpass_mit_wp_welt()
	# Der Aufbau darunter hat L als bedient gemeldet; hier gilt sie erst mit einem Schiff.
	a.basis.fracht.api().linie_bedient(WP_L, false)
	a.basis.fracht.abschluss_nach_aufruf()
	return a


# Der Engpass des Aufbaus darunter kennt nur die Häfen 1 bis 4 von WeltMini; Netz `WP` braucht Kais an 1 bis 6.
# Ein neuer Engpass mit der Welt von Schiffe und Reisen ersetzt ihn, und Fracht und Schiffe bekommen seine API.
func _engpass_mit_wp_welt() -> void:
	var regeldaten: EngpassRegeldaten = EngpassRegeldaten.pruefen(7200, 600, 60, 1200, 6, 300, 120).regeldaten
	var engpass: Engpass = Engpass.new(KernEinstellungen.new(), regeldaten, SchiffeFixture.welt_leser())
	engpass.kais_max_setzen(4)
	engpass.lesesichten_setzen(basis.register)
	engpass.fehler_port_setzen(basis.port_e)
	basis.engpass = engpass
	basis.fracht.engpass_setzen(engpass.api())
	var angebot: Dictionary = {
		ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi"): EngpassSchiffeAufbau.LiniennetzFake.new(),
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): huelle,
		ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): engpass.api(),
	}
	basis.schiffe.apis_verdrahten(ApiRegister.new(&"schiffe", angebot))
	var fuer_engpass: Dictionary = {ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): basis.schiffe.api()}
	basis.register_engpass = ApiRegister.new(&"engpass", fuer_engpass)
	engpass.apis_verdrahten(basis.register_engpass)


## Legt ein Schiff mit frei gewählter Kennung [param quelle] von [param besitzer] an [param hafen] an und teilt es
## [param linie] zu (Soll [param soll]). Die Kennung bestimmt die Ereignisreihenfolge innerhalb einer Sekunde.
func schiff_zuteilen_wp(quelle: int, besitzer: int, hafen: int, linie: int, soll: int) -> Schiff:
	basis.schiffe.api().schiff_anlegen(quelle, besitzer, hafen, KLASSE_K)
	basis.schiffe.schiffszahl_teilwirkung(besitzer, linie, soll)
	return basis.schiffe.zustand().schiff(quelle)


## Summe aller wartenden und fahrenden TEU plus aller abgelieferten TEU beider Besitzer (Erhaltungssumme).
func teu_summe() -> int:
	var summe: int = wirtschaft.summe_teu(1) + wirtschaft.summe_teu(2)
	for l: Ladung in basis.fracht.zustand().ladungen():
		summe += l.menge
	return summe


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


## Läuft bis [param ende] über die Ereignisse von Schiffe und Fracht (Entstehung, Wandel) in der Ordnung Zeit,
## Phase, Quelle. [param nach_ereignis] bekommt jedes Ereignis nach seiner Behandlung. Liefert die Zahl der Ereignisse.
func laufen_mit_fracht(ende: int, nach_ereignis: Callable) -> int:
	var schritte: int = 0
	while schritte < EngpassEreignisLauf.SCHRITTE_MAX:
		var best: Ereignis = null
		var best_schiffe: bool = true
		var kandidaten: Array[Ereignis] = []
		kandidaten.append_array(basis.schiffe.geplante_ereignisse())
		var zahl_schiffe: int = kandidaten.size()
		kandidaten.append_array(basis.fracht.geplante_ereignisse())
		for i: int in kandidaten.size():
			var e: Ereignis = kandidaten[i]
			if best == null or e.zeit < best.zeit \
					or (e.zeit == best.zeit and (phasen[e.art] as int) < (phasen[best.art] as int)) \
					or (e.zeit == best.zeit and phasen[e.art] == phasen[best.art] and e.quelle < best.quelle):
				best = e
				best_schiffe = i < zahl_schiffe
		if best == null or best.zeit > ende:
			break
		basis.register.zeit = best.zeit
		if best_schiffe:
			basis.schiffe.ereignis_behandeln(best)
		else:
			basis.fracht.ereignis_behandeln(best)
			basis.fracht.abschluss_nach_aufruf()
		nach_ereignis.call(best)
		schritte += 1
	return schritte
