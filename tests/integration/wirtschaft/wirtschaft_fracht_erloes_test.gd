## Wirtschaft Story 026: Ablieferung durch echte Fracht, Schiffe und Engpass bucht Erlös in die Periode, nicht in die
## Kasse (GDD Core Rule 5, AC-43; TR-wirtschaft-005; ADR-0005 §8). Wirtschaft ist die echte Hülle mit `WA0` und `W1`;
## Fracht ruft sie nur über [WirtschaftApi]. Netz `WP`, Linie L = [1, 2, 3], ein K von Besitzer 1, 120 TEU 1 nach 3.
extends GdUnitTestSuite

const T: int = FrachtSchiffeAufbau.T
const TAGE: int = 86400
## Beginn der Periode von Besitzer 1: ein Stichtag der Weltsekunde `T_W` vor der Ablieferung (11 Perioden zu 21 600 s),
## sodass der nächste Stichtag nach der Ablieferung liegt und sie in dieselbe Periode fällt.
const PERIODENBEGINN_S: int = WirtschaftSzenario.T_W + 11 * 21_600

# Ereignisphasen einmal laden und für alle Tests behalten.
var _phasen: Dictionary = {}


## Zeichnet jeden Aufruf von Fracht an die echte Wirtschaft auf und reicht ihn durch.
class WirtschaftHuelle extends WirtschaftApi:
	var _innen: WirtschaftApi
	## Je Aufruf `{methode, besitzer, herkunft, ziel, menge}`.
	var aufrufe: Array[Dictionary] = []

	func _init(innen: WirtschaftApi) -> void:
		_innen = innen

	func kauf_pruefen(besitzer: int, betrag: int) -> bool:
		aufrufe.append({"methode": &"kauf_pruefen"})
		return _innen.kauf_pruefen(besitzer, betrag)

	func kauf_buchen(besitzer: int, betrag: int, art: int, klasse: int) -> bool:
		aufrufe.append({"methode": &"kauf_buchen"})
		return _innen.kauf_buchen(besitzer, betrag, art, klasse)

	func erloes_je_teu(herkunft: int, ziel: int) -> int:
		aufrufe.append({"methode": &"erloes_je_teu"})
		return _innen.erloes_je_teu(herkunft, ziel)

	func fracht_abgeliefert(besitzer: int, herkunft: int, ziel: int, menge: int) -> int:
		aufrufe.append({"methode": &"fracht_abgeliefert", "besitzer": besitzer, "herkunft": herkunft,
				"ziel": ziel, "menge": menge})
		return _innen.fracht_abgeliefert(besitzer, herkunft, ziel, menge)

	## Zahl der Aufrufe der Methode [param methode].
	func anzahl(methode: StringName) -> int:
		return aufrufe.filter(func(x: Dictionary) -> bool: return x["methode"] == methode).size()


## Aufbau samt echter Wirtschaft: Konto für Besitzer 1, Start zur Sekunde [constant PERIODENBEGINN_S].
class Aufbau extends RefCounted:
	var a: FrachtSchiffeAufbau
	var wirtschaft: Wirtschaft
	var huelle: WirtschaftHuelle
	var fehler_w: Fehlerzaehler = Fehlerzaehler.new()


func before() -> void:
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	assert_bool(befund.ist_gueltig()).is_true()
	_phasen = befund.regeln.ereignisphasen()


func _nichts(_e: Ereignis) -> void:
	pass


# Baut Netz `WP` mit echter Fracht, Schiffen, Engpass und echter Wirtschaft; 120 TEU warten an Hafen 1 nach 3.
func _aufbauen() -> Aufbau:
	var r: Aufbau = Aufbau.new()
	r.a = FrachtSchiffeAufbau.bauen_wp(_phasen)
	var port: FehlerPort = FehlerPort.new(r.fehler_w)
	r.wirtschaft = WirtschaftSzenario.wirtschaft_bauen(port, 1, PERIODENBEGINN_S)
	r.huelle = WirtschaftHuelle.new(r.wirtschaft.api())
	r.a.basis.fracht.wirtschaft_setzen(r.huelle)
	r.a.basis.fracht.zustand().ladung_anlegen(1, 3, 120, 0, 1, T)
	r.a.schiff_zuteilen_wp(FrachtSchiffeAufbau.schiff_quelle(1), 1, 1, FrachtSchiffeAufbau.WP_L, 1)
	return r


# Läuft bis zur Ablieferung (Meldung an Wirtschaft) und hält Kasse und Periode am Ende des Ereignisses fest.
func _bis_ablieferung(r: Aufbau) -> Dictionary:
	var stand: Dictionary = {"zeit": -1, "kasse": -1, "erloese": -1, "kasse_vorher": -1}
	stand["kasse_vorher"] = r.wirtschaft.konto(1).kasse
	var beobachte: Callable = func(e: Ereignis) -> void:
		if stand["zeit"] < 0 and r.huelle.anzahl(&"fracht_abgeliefert") == 1:
			stand["zeit"] = e.zeit
			stand["kasse"] = r.wirtschaft.konto(1).kasse
			stand["erloese"] = r.wirtschaft.konto(1).periode.erloese
	r.a.laufen(T + 2 * TAGE, beobachte)
	return stand


# AC-43: Ablieferung von 120 TEU 1 nach 3 bucht 120 · 17 000 = 2 040 000 mit 120 TEU in die Periode; die Kasse bleibt.
func test_ac43_ablieferung_bucht_erloes_in_die_periode_und_nicht_in_die_kasse() -> void:
	var r: Aufbau = _aufbauen()
	var kasse_start: int = r.wirtschaft.konto(1).kasse
	var stichtag: int = r.wirtschaft.naechster_stichtag_s()
	var stand: Dictionary = _bis_ablieferung(r)

	assert_int(r.huelle.anzahl(&"fracht_abgeliefert")).is_equal(1)
	var meldung: Dictionary = r.huelle.aufrufe.filter(
			func(x: Dictionary) -> bool: return x["methode"] == &"fracht_abgeliefert")[0]
	assert_int(meldung["besitzer"] as int).is_equal(1)
	assert_int(meldung["herkunft"] as int).is_equal(1)
	assert_int(meldung["ziel"] as int).is_equal(3)
	assert_int(meldung["menge"] as int).is_equal(120)
	assert_int(r.wirtschaft.erloes_je_teu(1, 3)).is_equal(17_000)

	# Die Periode hat den Erlös mit den TEU; die Kasse ist zum Zeitpunkt der Ablieferung unverändert.
	assert_int(stand["zeit"] as int).is_greater(T)
	assert_int(stand["zeit"] as int).is_less(stichtag)
	assert_int(stand["erloese"] as int).is_equal(2_040_000)
	assert_int(stand["kasse"] as int).is_equal(kasse_start)
	var k: Konto = r.wirtschaft.konto(1)
	assert_int(k.periode.erloese).is_equal(2_040_000)
	assert_int(k.periode.teu).is_equal(120)
	assert_int(k.kasse).is_equal(kasse_start)


# AC-43 (Stichtag): Erst der Stichtag schreibt den Erlös der Periode in die Kasse.
func test_ac43_erst_der_stichtag_schreibt_den_erloes_in_die_kasse() -> void:
	var r: Aufbau = _aufbauen()
	var kasse_start: int = r.wirtschaft.konto(1).kasse
	var stichtag: int = r.wirtschaft.naechster_stichtag_s()
	_bis_ablieferung(r)
	assert_int(r.wirtschaft.konto(1).kasse).is_equal(kasse_start)

	var ergebnis: StichtagErgebnis = r.wirtschaft.stichtag_rechnen(r.wirtschaft.konto(1), stichtag)

	assert_object(ergebnis).is_not_null()
	assert_int(r.wirtschaft.konto(1).kasse).is_not_equal(kasse_start)
	assert_int(r.wirtschaft.konto(1).periode.erloese).is_equal(0)


# Wirtschaft ruft nie zurück: Fracht ruft nur `fracht_abgeliefert`; Fehler E und S bleiben 0, auch der von Wirtschaft.
func test_wirtschaft_ruft_nie_zurueck_und_fehler_bleiben_null() -> void:
	var r: Aufbau = _aufbauen()
	_bis_ablieferung(r)

	assert_int(r.huelle.anzahl(&"fracht_abgeliefert")).is_equal(1)
	assert_int(r.huelle.aufrufe.size()).is_equal(1)
	assert_int(r.fehler_w.wert).is_equal(0)
	assert_int(r.a.basis.fehler_e.wert + r.a.basis.fehler_s.wert).is_equal(0)
