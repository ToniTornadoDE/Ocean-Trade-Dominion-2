## host/012 AC-B1 mit echtem Host und echtem [Kern]: Der Host gibt die Ereigniszahl der Kern-Scheibe
## ([method Kern.ereignisse_letzte_scheibe]) an [method HostScheiben.scheibe_gemessen] weiter.
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/host/scheiben_werte.json"


## Scheiben, die jede Messung festhalten.
class AufzeichnendeScheiben extends HostScheiben:
	var ereignisse: Array[int] = []

	func scheibe_gemessen(scheibe_us: int, ereignisse_: int) -> void:
		ereignisse.append(ereignisse_)
		super.scheibe_gemessen(scheibe_us, ereignisse_)

const ART_ZUG: StringName = &"test_zug"
const ID_ZUG: int = 7
const ABWESENHEIT_S: int = 3600
const TAG_S: int = 86400

var _sz: SzFabrik.SzAufbau
var _kern: Kern


## Baut einen Kern mit geplanten Ereignissen (Aufbau wie `simulationskern_kern_fork_strom_test.gd`).
func _kern_bauen() -> void:
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	var b: Dictionary = (daten["klasse_b"] as Dictionary).duplicate()
	b["puffer_max"] = "65536"
	b["ereignisse_pro_tag"] = str(TAG_S)
	assert_bool(_kern.klasse_b_uebernehmen(b)).is_true()
	var a: Dictionary = daten["klasse_a"] as Dictionary
	_kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	_kern.ereignisse_je_sekunde_setzen(7000)
	_kern.welt_seed_setzen(_sz.welt_seed)
	_kern.ereignis_tabellen_setzen({ART_ZUG: ID_ZUG}, {})
	var vorgaben: Dictionary = {_sz.termine.schluessel(): _sz.termine,
			&"wirtschaft": TestSystemKommandos.new(&"wirtschaft", 77)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()
	for ereignis: Ereignis in _sz.termine.geplante_ereignisse():
		assert_bool(_kern.warteschlange().planen(ereignis, _sz.phasen[ART_ZUG] as int,
				_kern.fehler_port().zaehler())).is_true()


func _werte() -> HostScheiben.Werte:
	var b: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	return HostScheiben.Werte.aus_dictionary(d)


func before_test() -> void:
	_kern_bauen()


func test_echter_host_gibt_die_ereigniszahl_des_echten_kerns_an_die_scheiben() -> void:
	var scheiben: AufzeichnendeScheiben = AufzeichnendeScheiben.new(_werte(), func() -> int: return 0)
	var host: Host = auto_free(Host.new())
	host.verdrahten(_kern, scheiben)
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	_kern.zeit_pruefen()
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))
	var erwartet: Array[int] = []
	var n: int = 0
	while _kern.zustand() == KernZustand.NACHHOLEN and n < 1000:
		host._process(0.016)
		erwartet.append(_kern.ereignisse_letzte_scheibe())
		n += 1
	assert_int(scheiben.ereignisse.size()).is_equal(n)
	assert_array(scheiben.ereignisse).is_equal(erwartet)
	var summe: int = 0
	for z: int in scheiben.ereignisse:
		summe += z
	assert_int(summe).is_greater(0)
