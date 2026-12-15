## Story simulationskern/057 AC-6 (Teil NachweisPort): Der Kern übergibt seine Register-Instanz an
## [ZwischenstandAblauf] und [Nachholen]; [method NachweisPort.fensterende_erreicht] erhält genau diese Instanz,
## vor wie nach der Gründung. Aufbau: vollständiger Klasse-B-Satz aus der Kern-Fixture, Kern mit Zwischenständen.
extends GdUnitTestSuite

const ART: StringName = TestSystemKommandos.ART_B
const BETRAG: int = 77


## Nachweis-Aufzeichner: merkt die Register-Argumente von [method fensterende_erreicht] und [method zwischenstand_angelegt].
class Aufzeichner extends TestNachweis:
	var fensterende_register: Array[LesesichtRegister] = []
	var angelegt_register: Array[LesesichtRegister] = []

	func fensterende_erreicht(_t_ende: int, _vor_log_index: int, sichten: LesesichtRegister) -> void:
		fensterende_register.append(sichten)

	func zwischenstand_angelegt(_t_z: int, _eingriff_log_index: int, sichten: LesesichtRegister) -> void:
		angelegt_register.append(sichten)


var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _nachweis: Aufzeichner
var _b: Dictionary


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	_nachweis = Aufzeichner.new()
	_kern.nachweis_anmelden(_nachweis)
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	_b = (daten["klasse_b"] as Dictionary).duplicate()
	assert_bool(_kern.klasse_b_uebernehmen(_b)).is_true()
	var a: Dictionary = daten["klasse_a"] as Dictionary
	_kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	var vorgaben: Dictionary = {&"wirtschaft": TestSystemKommandos.new(&"wirtschaft", BETRAG)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()


func _eingriff() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	return k


## Öffnet über einen Eingriff ein Fenster, lässt es im Nachholen enden und prüft die gemeldeten Register.
func _fensterende_pruefen(haupt: LesesichtRegister) -> void:
	var vorher: int = _nachweis.fensterende_register.size()
	assert_bool(_kern.zwischenstand_ablauf().senden(_eingriff(), _sz.uhr.jetzt_s()).angenommen).is_true()
	assert_bool(_kern.fenster().ist_offen()).is_true()
	_sz.uhr.vorwaerts(Ganzzahl.lesen(_b["fenster_max_s"]).wert + 5000)
	_kern.zeit_pruefen()
	var n: int = 0
	while _kern.zustand() == KernZustand.NACHHOLEN and n < 2000:
		_kern.bild()
		n += 1
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(_nachweis.fensterende_register.size()).is_equal(vorher + 1)
	assert_bool(is_same(_nachweis.fensterende_register[vorher], haupt)).is_true()
	assert_bool(is_same(_nachweis.angelegt_register[_nachweis.angelegt_register.size() - 1], haupt)).is_true()


# AC-6: fensterende_erreicht und zwischenstand_angelegt erhalten die Register-Instanz des Kerns.
func test_ac6_fensterende_erhaelt_register_des_kerns() -> void:
	assert_object(_kern.zwischenstand_ablauf()).is_not_null()
	var haupt: LesesichtRegister = _kern._lesesichten
	_fensterende_pruefen(haupt)


# AC-6: Auch nach der Gründung ist es dieselbe Instanz.
func test_ac6_fensterende_erhaelt_register_des_kerns_nach_gruendung() -> void:
	var haupt: LesesichtRegister = _kern._lesesichten
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 3
	g.welt_seed = 5
	assert_int(_kern.welt_gruenden(g)).is_greater_equal(0)
	assert_bool(is_same(_kern._lesesichten, haupt)).is_true()
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()
	assert_object(_kern.zwischenstand_ablauf()).is_not_null()
	_fensterende_pruefen(haupt)
