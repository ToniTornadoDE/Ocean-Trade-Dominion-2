## Integration Wegplan mit echtem Liniennetz und echten Schiffen (Fracht Story 029: AC-53, AC-70, AC-75;
## TR-fracht-006, TR-fracht-007). Echt sind Liniennetz, Schiffe und Reisen, Engpass und Fracht, verdrahtet über
## das [ApiRegister]; das Netz ist `WP` (L = 1, Q = 2, M = 3, N = 4). Die Kommandos laufen am Kommando-Anwender
## des jeweiligen Systems, danach ruft der Test den Hook `abschluss_nach_aufruf` der Fracht wie der Kern.
## Eine Hülle um die [FrachtApi] zeichnet auf, was Liniennetz und Schiffe an Fracht melden.
## Der Wegplan rechnet verzögert (beim Hook oder beim nächsten Lesen); der Test liest den Zähler vor dem ersten Lesen.
extends GdUnitTestSuite

const T: int = EngpassSchiffeAufbau.T
const BESITZER: int = 1
const KLASSE_K: int = 1
const L: int = 1
const Q: int = 2
const M: int = 3
const N: int = 4


## Register: baut die Liniennetz-Sicht bei jeder Anfrage neu aus dem Zustand des echten Liniennetzes.
class NetzRegister extends EngpassSchiffeAufbau.Register:
	var netz: Liniennetz
	var regeldaten: LiniennetzRegeldaten

	func sicht(schluessel: StringName) -> Lesesicht:
		if schluessel == &"liniennetz":
			liniennetz = LiniennetzLesesicht.aufbauen(netz.zustand(), regeldaten,
					EngpassSchiffeAufbau.KeineQuelle.new(), {} as Dictionary[int, int], T)
		return super.sicht(schluessel)


## Zeichnet jede Meldung an Fracht auf: je `{methode, linie, bedient}`.
class Huelle extends FrachtApi:
	var _innen: FrachtApi
	var aufrufe: Array[Dictionary] = []

	func _init(innen: FrachtApi) -> void:
		_innen = innen

	## Zahl der Aufrufe von [param methode] für [param linie] (bei `linie_bedient` mit dem Wert [param bedient]).
	func anzahl(methode: StringName, linie: int, bedient: bool = true) -> int:
		var n: int = 0
		for a: Dictionary in aufrufe:
			if a["methode"] == methode and a["linie"] == linie \
					and (methode != &"linie_bedient" or a["bedient"] == bedient):
				n += 1
		return n

	## Zahl aller Aufrufe von [param methode].
	func gesamt(methode: StringName) -> int:
		var n: int = 0
		for a: Dictionary in aufrufe:
			if a["methode"] == methode:
				n += 1
		return n

	func ladung_holen(hafen: int, linie: int, richtung: LiniennetzApi.Richtung, frei: int) -> Array[Posten]:
		return _innen.ladung_holen(hafen, linie, richtung, frei)

	func ladung_abgeben(hafen: int, posten: Array[Posten]) -> void:
		_innen.ladung_abgeben(hafen, posten)

	func ladung_zurueck(hafen: int, posten: Array[Posten]) -> void:
		_innen.ladung_zurueck(hafen, posten)

	func linie_bedient(linie: int, bedient: bool) -> void:
		aufrufe.append({"methode": &"linie_bedient", "linie": linie, "bedient": bedient})
		_innen.linie_bedient(linie, bedient)

	func linie_angelegt(linie: int) -> void:
		aufrufe.append({"methode": &"linie_angelegt", "linie": linie, "bedient": false})
		_innen.linie_angelegt(linie)

	func linie_aufgeloest(linie: int) -> void:
		aufrufe.append({"methode": &"linie_aufgeloest", "linie": linie, "bedient": false})
		_innen.linie_aufgeloest(linie)

	func nachfrage_faktor(hafen: int, faktor_pm: int, dauer_s: int) -> bool:
		return _innen.nachfrage_faktor(hafen, faktor_pm, dauer_s)


class Aufbau extends RefCounted:
	var register: NetzRegister = NetzRegister.new()
	var netz: Liniennetz
	var fracht: Fracht
	var engpass: Engpass
	var schiffe: SchiffeSystem
	var huelle: Huelle
	var stub: ZwStub = ZwStub.new()
	var wirtschaft: WaDouble = WaDouble.new()


# Baut Netz WP über das echte Liniennetz; alle vier Linien sind angelegt, bedient ist noch keine.
func _bauen() -> Aufbau:
	var a: Aufbau = Aufbau.new()
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(EngpassSchiffeAufbau.STUFEN, 4, 12, 6, 250)
	assert_bool(ln.ok()).is_true()
	a.netz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	var defs: Array[NetzWp.LinienDef] = NetzWp.linien()
	for i: int in defs.size():
		a.netz.zustand().setzen(Linie.new(i + 1, defs[i].besitzer, defs[i].haefen, 1))
	a.register.netz = a.netz
	a.register.regeldaten = ln.regeldaten
	a.fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	a.fracht.zufall_setzen(a.stub.zufall_wert)
	a.fracht.welt_setzen(WeltLeser.aus_abschnitt(NetzWp.welt_abschnitt()))
	a.fracht.startzustand_anlegen(Gruendung.new(), a.register)
	a.fracht.wirtschaft_setzen(a.wirtschaft)
	a.huelle = Huelle.new(a.fracht.api())
	a.engpass = Engpass.new(KernEinstellungen.new(),
			EngpassRegeldaten.pruefen(7200, 600, 60, 1200, 6, 300, 120).regeldaten,
			WeltLeser.aus_abschnitt(WeltMini.daten()))
	a.engpass.kais_max_setzen(4)
	a.engpass.lesesichten_setzen(a.register)
	a.schiffe = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
	a.register.schiffe = a.schiffe
	a.register.schiffe_regeldaten = SchiffeFixture.regeldaten()
	a.register.schiffe_welt = SchiffeFixture.welt_leser()
	a.fracht.engpass_setzen(a.engpass.api())
	var fuer_schiffe: Dictionary = {
		ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi"): a.netz.api(),
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): a.huelle,
		ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): a.engpass.api(),
	}
	a.schiffe.apis_verdrahten(ApiRegister.new(&"schiffe", fuer_schiffe))
	a.schiffe.nach_laden_ableiten(a.register)
	a.engpass.apis_verdrahten(ApiRegister.new(&"engpass", {
		ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): a.schiffe.api()}))
	a.netz.apis_verdrahten(ApiRegister.new(&"liniennetz", {
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): a.huelle,
		ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): a.schiffe.api()}))
	return a


# Teilt der Linie ein Küstenfrachter-Schiff von Besitzer 1 am Hafen [param hafen] zu (Meldung linie_bedient).
func _schiff(a: Aufbau, nummer: int, linie: int, hafen: int) -> void:
	a.schiffe.api().schiff_anlegen(BESITZER * 8388608 + nummer, BESITZER, hafen, KLASSE_K)
	a.schiffe.schiffszahl_teilwirkung(BESITZER, linie, 1)


func _kommando(art: StringName, nutz: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = BESITZER
	k.zeitstempel = T
	k.nutzdaten = nutz
	return k


# Besitzer der wartenden Ladung von Hafen 3 nach [param ziel]; -1, wenn keine da ist.
func _besitzer_der_ladung(a: Aufbau, ziel: int) -> int:
	for l: Ladung in a.fracht.zustand().wartende():
		if l.hafen == 3 and l.ziel == ziel:
			return l.besitzer
	return -1


# Wegplan von Besitzer 1 gelesen: [param von] nach [param nach] als Eintrag (null = kein Weg).
func _weg(a: Aufbau, von: int, nach: int) -> Wegplan.Eintrag:
	return a.fracht.lesesicht_aufbauen(T).erste_linie(BESITZER, von, nach)


func _ueber(e: Wegplan.Eintrag, linie: int) -> bool:
	return e != null and e.linie == linie and e.richtung == LiniennetzApi.Richtung.HIN


# AC-53: L löst auf, der Hook rechnet den Plan von Besitzer 1 genau einmal, vor jedem Lesen.
func test_ac53_aufloesen_rechnet_den_wegplan_genau_einmal_vor_dem_naechsten_ereignis() -> void:
	var a: Aufbau = _bauen()
	for q: int in [L, Q, M, N]:
		a.fracht.api().linie_bedient(q, true)
	a.fracht.wegplan_lesen(BESITZER)
	a.fracht.wegplan_lesen(2)
	var k: int = a.fracht.wegplan_rechnungen()
	assert_bool(_ueber(a.fracht.wegplan_lesen(BESITZER).erste_linie(1, 3), L)).is_true()

	a.netz.kommando_anwenden(_kommando(&"linie_aufloesen", {"linie": L}))
	a.fracht.abschluss_nach_aufruf()

	assert_int(a.fracht.wegplan_rechnungen()).is_equal(k + 1)
	assert_bool(_ueber(_weg(a, 1, 3), Q)).is_true()
	assert_object(_weg(a, 2, 5)).is_null()
	assert_int(a.fracht.wegplan_rechnungen()).is_equal(k + 1)


# AC-70: Soll 0 für M meldet im selben Schritt genau einmal "nicht bedient"; Soll 1 genau einmal "bedient".
func test_ac70_schiffszahl_null_und_eins_melden_je_einmal_bedient() -> void:
	var a: Aufbau = _bauen()
	_schiff(a, 1, L, 1)
	_schiff(a, 2, M, 3)
	a.fracht.zustand().ladung_anlegen(3, 4, 100, BESITZER, 3, T)
	a.fracht.wegplan_lesen(BESITZER)
	assert_int(_besitzer_der_ladung(a, 4)).is_equal(BESITZER)
	assert_bool(_ueber(_weg(a, 3, 4), M)).is_true()
	a.huelle.aufrufe.clear()

	a.schiffe.kommando_anwenden(_kommando(&"schiffszahl_setzen", {"linie": M, "soll": 0}))
	assert_int(a.huelle.anzahl(&"linie_bedient", M, false)).is_equal(1)
	assert_int(a.huelle.gesamt(&"linie_bedient")).is_equal(1)
	a.fracht.abschluss_nach_aufruf()

	assert_int(_besitzer_der_ladung(a, 4)).is_equal(0)
	assert_object(_weg(a, 3, 4)).is_null()

	a.huelle.aufrufe.clear()
	a.schiffe.kommando_anwenden(_kommando(&"schiffszahl_setzen", {"linie": M, "soll": 1}))
	assert_int(a.huelle.anzahl(&"linie_bedient", M, true)).is_equal(1)
	assert_int(a.huelle.gesamt(&"linie_bedient")).is_equal(1)


# AC-75: M löst auf; im selben Kommando kommen linie_aufgeloest und genau ein linie_bedient(M, nein).
func test_ac75_aufloesen_meldet_je_einmal_und_rechnet_den_plan_einmal() -> void:
	var a: Aufbau = _bauen()
	_schiff(a, 1, L, 1)
	_schiff(a, 2, Q, 1)
	_schiff(a, 3, M, 3)
	a.fracht.zustand().ladung_anlegen(3, 4, 100, BESITZER, 3, T)
	a.fracht.wegplan_lesen(BESITZER)
	assert_int(_besitzer_der_ladung(a, 4)).is_equal(BESITZER)
	assert_bool(_ueber(_weg(a, 3, 5), M)).is_true()
	var k: int = a.fracht.wegplan_rechnungen()
	a.huelle.aufrufe.clear()

	a.netz.kommando_anwenden(_kommando(&"linie_aufloesen", {"linie": M}))
	assert_int(a.huelle.anzahl(&"linie_aufgeloest", M)).is_equal(1)
	assert_int(a.huelle.anzahl(&"linie_bedient", M, false)).is_equal(1)
	assert_int(a.huelle.gesamt(&"linie_bedient")).is_equal(1)
	a.fracht.abschluss_nach_aufruf()

	assert_int(a.fracht.wegplan_rechnungen()).is_equal(k + 1)
	assert_int(_besitzer_der_ladung(a, 4)).is_equal(0)
	assert_bool(_ueber(_weg(a, 3, 5), Q)).is_true()
	assert_int(a.fracht.wegplan_rechnungen()).is_equal(k + 1)
