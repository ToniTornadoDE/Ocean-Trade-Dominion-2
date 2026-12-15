## Prüft die Anmeldung und Verdrahtung der Wirtschaft an der Startstelle [HostStart] (host/025 AC-1 bis AC-3):
## Der Host meldet die [WirtschaftApi] vor `Kern.starten` an, Fracht holt sie in `apis_verdrahten`, und der Host
## ruft nach dem Start `Engpass.wirtschaft_setzen` mit derselben Api. AC-4 (echte Regeldaten) liegt bei host/026.
extends GdUnitTestSuite

const PHASEN: Dictionary = {&"ereignis_planen": 3, &"ereignis_beginn": 4, &"ereignis_ende": 4,
		&"nachfrage_wandel": 5, &"fracht_entsteht": 10}


## Fracht, die die geholte [WirtschaftApi] lesbar macht.
class SichtFracht extends Fracht:
	func wirtschaft_lesen() -> WirtschaftApi:
		return _wirtschaft


## Leerstub für Engpass, der die gesetzte [WirtschaftApi] festhält.
class EngpassStub extends TestSystemBasis:
	var wirtschaft: WirtschaftApi = null
	var aufrufe: int = 0

	func wirtschaft_setzen(w: WirtschaftApi) -> void:
		wirtschaft = w
		aufrufe += 1


class Aufbau extends RefCounted:
	var e: Host.Ergebnis
	var systeme: Array[Fachsystem] = []
	var wirtschaft: Wirtschaft
	var fracht: SichtFracht
	var engpass: EngpassStub


func _welt() -> WeltLeser:
	var befund: LadeBefund = RegeldatenLader.new().laden(
			FileAccess.get_file_as_string("res://assets/data/regeldaten/regeldaten.json"), "", "", "")
	return befund.regeln.welt


# Baut Kern und Systemliste: echte Wirtschaft und Fracht, Engpass als Stub, der Rest als Leerstub.
func _bauen(welt: WeltLeser, mit_wirtschaft: bool = true) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	a.e = Host.Ergebnis.new()
	a.e.kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, Regeldaten.new(1, welt, PHASEN), null, KernEinstellungen.new())
	a.e.kern.api_anmelden(&"engpass", &"EngpassApi", EngpassDouble.new())
	var besitzer: Array[int] = [1, 2]
	a.wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(), WeltdatenW1.new(),
			SrLesesichtDouble.new(), besitzer)
	a.fracht = SichtFracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	a.engpass = EngpassStub.new(&"engpass")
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


# AC-3: Der Host ruft `wirtschaft_setzen` an Engpass genau einmal, mit der Api der Wirtschaft.
func test_ac3_host_setzt_die_wirtschaft_api_an_engpass() -> void:
	var a: Aufbau = _bauen(_welt())
	assert_bool(HostStart.starten(a.e, a.systeme, _welt(), _senke)).is_true()
	assert_int(a.engpass.aufrufe).is_equal(1)
	assert_object(a.engpass.wirtschaft).is_same(a.wirtschaft.api())


# Gegenprobe: Fehlt Wirtschaft in der Liste, meldet der Host nichts an; der Start scheitert an der fehlenden
# Stelle, und Engpass bekommt keine Api.
func test_ohne_wirtschaft_scheitert_der_start_ohne_wirtschaft_setzen() -> void:
	var a: Aufbau = _bauen(_welt(), false)
	assert_bool(HostStart.starten(a.e, a.systeme, _welt(), _senke)).is_false()
	assert_int(a.engpass.aufrufe).is_equal(0)
