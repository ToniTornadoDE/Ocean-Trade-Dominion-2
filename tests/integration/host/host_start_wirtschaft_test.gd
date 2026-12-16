## Prüft die Anmeldung und Verdrahtung der Wirtschaft an der Startstelle [HostStart] (host/025 AC-1 bis AC-3):
## Der Host meldet die [WirtschaftApi] vor `Kern.starten` an, Fracht holt sie in `apis_verdrahten`, und der Host
## holt Engpass dieselbe Api in `apis_verdrahten` (engpass/037; der Host ruft kein `wirtschaft_setzen`). AC-4 (echte Regeldaten) liegt bei host/026.
extends GdUnitTestSuite

const SchiffeDouble: GDScript = preload("res://tests/support/fakes/schiffe_api_double.gd")
const PHASEN: Dictionary = {&"ereignis_planen": 3, &"ereignis_beginn": 4, &"ereignis_ende": 4,
		&"nachfrage_wandel": 5, &"fracht_entsteht": 10}


## Fracht, die die geholte [WirtschaftApi] lesbar macht.
class SichtFracht extends Fracht:
	func wirtschaft_lesen() -> WirtschaftApi:
		return _wirtschaft


## Echter Engpass, der die geholte [WirtschaftApi] lesbar macht.
class SichtEngpass extends Engpass:
	func wirtschaft_lesen() -> WirtschaftApi:
		return _wirtschaft


class Aufbau extends RefCounted:
	var e: Host.Ergebnis
	var systeme: Array[Fachsystem] = []
	var wirtschaft: Wirtschaft
	var fracht: SichtFracht
	var engpass: SichtEngpass


func _welt() -> WeltLeser:
	var befund: LadeBefund = RegeldatenLader.new().laden(
			FileAccess.get_file_as_string("res://assets/data/regeldaten/regeldaten.json"), "", "", "")
	return befund.regeln.welt


# Baut Kern und Systemliste: echte Wirtschaft und Fracht, Engpass echt, der Rest als Leerstub.
func _bauen(welt: WeltLeser, mit_wirtschaft: bool = true) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	a.e = Host.Ergebnis.new()
	a.e.kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, Regeldaten.new(1, welt, PHASEN), null, KernEinstellungen.new())
	a.e.kern.api_anmelden(&"schiffe", &"SchiffeApi", SchiffeDouble.new())
	var besitzer: Array[int] = [1, 2]
	a.wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(), WeltdatenW1.new(),
			SrLesesichtDouble.new(), besitzer)
	a.fracht = SichtFracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	var regeldaten: EngpassRegeldaten = EngpassRegeldaten.pruefen(7200, 600, 60, 1200, 6, 300, 120).regeldaten
	a.engpass = SichtEngpass.new(KernEinstellungen.new(), regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	for schluessel: StringName in Kern.SYSTEMORDNUNG:
		match schluessel:
			&"wirtschaft":
				if mit_wirtschaft:
					a.systeme.append(a.wirtschaft)
			&"fracht":
				a.systeme.append(a.fracht)
			&"engpass":
				a.systeme.append(a.engpass)
			_:
				a.systeme.append(TestSystemBasis.new(schluessel))
	return a


func _senke(_art: StringName) -> void:
	pass


# AC-1 und AC-2: Der Start gelingt, und Fracht hält danach genau die Api der angemeldeten Wirtschaft.
func test_ac1_ac2_fracht_holt_die_wirtschaft_api() -> void:
	var a: Aufbau = _bauen(_welt())
	assert_bool(HostStart.starten(a.e, a.systeme, _welt(), _senke)).is_true()
	assert_str(String(a.e.fehler)).is_empty()
	assert_object(a.fracht.wirtschaft_lesen()).is_not_null()
	assert_object(a.fracht.wirtschaft_lesen()).is_same(a.wirtschaft.api())
	assert_int(a.e.kern.fehler_wert()).is_equal(0)


# AC-3 (engpass/037 AC-5): Nach dem Start hält Engpass die Api der Wirtschaft, ohne dass der Host sie setzt.
func test_ac3_engpass_hat_nach_dem_start_die_wirtschaft_api() -> void:
	var a: Aufbau = _bauen(_welt())
	assert_object(a.engpass.wirtschaft_lesen()).is_null()
	assert_bool(HostStart.starten(a.e, a.systeme, _welt(), _senke)).is_true()
	assert_object(a.engpass.wirtschaft_lesen()).is_not_null()
	assert_object(a.engpass.wirtschaft_lesen()).is_same(a.wirtschaft.api())


# Gegenprobe: Fehlt Wirtschaft in der Liste, meldet der Host nichts an; der Start scheitert an der fehlenden
# Stelle, und Engpass bekommt keine Api.
func test_ohne_wirtschaft_scheitert_der_start_und_engpass_bekommt_keine_api() -> void:
	var a: Aufbau = _bauen(_welt(), false)
	assert_bool(HostStart.starten(a.e, a.systeme, _welt(), _senke)).is_false()
	assert_object(a.engpass.wirtschaft_lesen()).is_null()
