## Story simulationskern/055 AC-B3: Halt für spät abgelegte Kontrollaufträge, Sicherung am Ereignisrand beim
## Aufholen in Live (OFFEN, nicht belegt) und `live_rueckstand_max_s` aus Klasse B.
extends GdUnitTestSuite

const ART: StringName = TestSystemKommandos.ART_B
const BETRAG: int = 77

## Nachweis, der Aufträge nur auf Anweisung des Tests zurückgibt (Fenster und ID frei wählbar).
class Spaet extends TestNachweis:
	var t_z: int = 0
	var eingriff_id: int = 0

	func kommando_angenommen(_kommando: Kommando, _log_index: int, _zeit: int, _wirkung: Wirkung, _sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
		var liste: Array[KontrollAuftrag] = []
		if eingriff_id != 0:
			var auftrag: KontrollAuftrag = KontrollAuftrag.new()
			auftrag.t_z = t_z
			auftrag.eingriff_id = eingriff_id
			liste.append(auftrag)
			eingriff_id = 0
		return liste


var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _nachweis: Spaet
var _klasse_b: Dictionary


func _kern_bauen(klasse_b_uebernehmen: bool, rueckstand_max: String = "") -> void:
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	_nachweis = Spaet.new()
	_kern.nachweis_anmelden(_nachweis)
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	_klasse_b = (daten["klasse_b"] as Dictionary).duplicate()
	_klasse_b["puffer_max"] = "65536"
	_klasse_b["ereignisse_pro_tag"] = "86400"
	if rueckstand_max != "":
		_klasse_b["live_rueckstand_max_s"] = rueckstand_max
	if klasse_b_uebernehmen:
		assert_bool(_kern.klasse_b_uebernehmen(_klasse_b)).is_true()
	_kern.ereignis_tabellen_setzen({}, {})
	var a: Dictionary = daten["klasse_a"] as Dictionary
	_kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	var vorgaben: Dictionary = {&"wirtschaft": TestSystemKommandos.new(&"wirtschaft", BETRAG)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())


func _spieler(eingriff: bool) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = eingriff
	return k


func test_b3_spaet_abgelegter_auftrag_erhaelt_den_halt_des_geschlossenen_fensters() -> void:
	_kern_bauen(true)
	_kern.zeit_pruefen()
	assert_bool(_kern.zwischenstand_ablauf().senden(_spieler(true), _sz.uhr.jetzt_s()).angenommen).is_true()
	var t_z: int = _kern.spielzeit_s()
	# Gegenprobe: Im noch offenen Fenster bleibt der Halt offen.
	_nachweis.t_z = t_z
	_nachweis.eingriff_id = 4
	assert_bool(_kern.zwischenstand_ablauf().senden(_spieler(false), _sz.uhr.jetzt_s()).angenommen).is_true()
	var offen: KontrollAuftrag = _kern.kontroll_verwaltung().auftrag_finden(t_z, 4)
	assert_object(offen).is_not_null()
	assert_object(offen.halt).is_null()
	# Fenster endet; ein danach abgelegter Auftrag erhält den Halt sofort.
	var grenze: int = _kern.spielzeit_s() + 10
	_kern.zwischenstand_ablauf().fenster_beenden(grenze)
	assert_object(offen.halt).is_not_null()
	_nachweis.t_z = t_z
	_nachweis.eingriff_id = 5
	assert_bool(_kern.zwischenstand_ablauf().senden(_spieler(false), _sz.uhr.jetzt_s()).angenommen).is_true()
	var spaet: KontrollAuftrag = _kern.kontroll_verwaltung().auftrag_finden(t_z, 5)
	assert_object(spaet).is_not_null()
	assert_object(spaet.halt).is_not_null()
	assert_int(spaet.halt.t_s).is_equal(grenze)
	assert_int(spaet.halt.vor_log_index).is_equal(-1)


func test_b3_rueckstand_max_kommt_aus_klasse_b_ohne_setter() -> void:
	_kern_bauen(true)
	_kern.zeit_pruefen()
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))
	var grenze: int = Ganzzahl.lesen(_klasse_b["live_rueckstand_max_s"]).wert
	_sz.uhr.vorwaerts(grenze)
	_kern.zeit_pruefen()
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))
	_sz.uhr.vorwaerts(1)
	_kern.zeit_pruefen()
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))


func test_b3_ungueltiger_rueckstand_ist_startfehler_und_aendert_nichts() -> void:
	_kern_bauen(false)
	var schlecht: Dictionary = _klasse_b.duplicate()
	schlecht["live_rueckstand_max_s"] = "-1"
	assert_bool(_kern.klasse_b_uebernehmen(schlecht)).is_false()
	assert_bool(_kern.klasse_b_uebernehmen(_klasse_b)).is_true()
