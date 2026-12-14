## Story 050 Teil A (AC-B6, AC-B7): „woanders geöffnet“ in Laden und Gründung, Grund bleibt erhalten,
## [method Generation.loesen] über [method Kern.loesen]. Aufbau wie in der Story-031-Suite.
extends GdUnitTestSuite

const ART: StringName = TestSystemKommandos.ART_B
const WOANDERS: StringName = &"woanders_geoeffnet"

var _sz: SzFabrik.SzAufbau
var _kern: Kern


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	_kern = _kern_bauen(_sz, _sz.speicher)


func _kern_bauen(sz: SzFabrik.SzAufbau, speicher: FakeSpeicher) -> Kern:
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, speicher, sz.regeln, null, KernEinstellungen.new())
	var block: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	kern.rueckstand_max_setzen(block[&"live_rueckstand_max_s"] as int)
	var vorgaben: Dictionary = {&"wirtschaft": TestSystemKommandos.new(&"wirtschaft")}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		kern.modul_registrieren(system)
	assert_bool(kern.starten()).is_true()
	return kern


func _live(kern: Kern) -> void:
	kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	kern.zeit_pruefen()
	assert_str(String(kern.zustand())).is_equal("live")


func _gruendung() -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 3
	g.welt_seed = 5
	return g


func _kommando() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	return k


# Ein Schreibergebnis „woanders“, wie der Speicher es meldet.
func _woanders_melden(speicher: FakeSpeicher) -> void:
	speicher.geschrieben.emit(0, WOANDERS)


func _pausiert_woanders(kern: Kern) -> void:
	assert_str(String(kern.zustand())).is_equal("pausiert")
	assert_str(String(kern.kern_status().grund)).is_equal("woanders_geoeffnet")
	assert_bool(kern.woanders_geoeffnet()).is_true()


# AC-B6
func test_ac_b6_ungueltige_uhr_ueberschreibt_woanders_nicht() -> void:
	_live(_kern)
	_woanders_melden(_sz.speicher)
	_pausiert_woanders(_kern)
	_sz.uhr.setzen(-1)
	_kern.zeit_pruefen()
	_pausiert_woanders(_kern)


# AC-B6
func test_ac_b6_unplausible_uhr_ueberschreibt_woanders_nicht() -> void:
	_kern.uhr_plausibel_setzen(10)
	_live(_kern)
	_woanders_melden(_sz.speicher)
	_sz.uhr.vorwaerts(1000)
	_kern.zeit_pruefen()
	_pausiert_woanders(_kern)
	assert_bool(_kern.uhr_rueckfrage_offen()).is_false()


# AC-B6: gilt ebenso für „Sichern hängt“.
func test_ac_b6_ungueltige_uhr_ueberschreibt_sichern_haengt_nicht() -> void:
	_live(_kern)
	assert_bool(_kern.zustandsmaschine().sichern_haengt()).is_true()
	_sz.uhr.setzen(-1)
	_kern.zeit_pruefen()
	assert_str(String(_kern.kern_status().grund)).is_equal(String(KernZustand.GRUND_SICHERN_HAENGT))
	assert_str(String(_kern.zustand())).is_equal("pausiert")


# AC-B7: Meldung in Laden, danach geht der Kern nicht nach Live.
func test_ac_b7_woanders_in_laden_haelt_den_kern_in_pausiert() -> void:
	_woanders_melden(_sz.speicher)
	assert_str(String(_kern.zustand())).is_equal("laden")
	_live_versuchen()
	_pausiert_woanders(_kern)


func _live_versuchen() -> void:
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()


# AC-B7: nach „woanders“ in Laden hilft auch die Uhr-Antwort „Ja“ nicht.
func test_ac_b7_ja_auf_rueckfrage_nach_woanders_bleibt_pausiert() -> void:
	_kern.uhr_plausibel_setzen(10)
	_sz.uhr.vorwaerts(1000)
	_kern.stand_uebernehmen(0)
	_kern.zeit_pruefen()
	assert_bool(_kern.uhr_rueckfrage_offen()).is_true()
	_woanders_melden(_sz.speicher)
	assert_bool(_kern.uhr_rueckfrage_beantworten(true)).is_true()
	_pausiert_woanders(_kern)


# AC-B7: Gründung, die „Sichern hängt“ aufhebt, endet trotz Meldung in Pausiert.
func test_ac_b7_gruendung_nach_woanders_endet_in_pausiert() -> void:
	_live(_kern)
	_woanders_melden(_sz.speicher)
	_pausiert_woanders(_kern)
	assert_int(_kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	_pausiert_woanders(_kern)
	assert_bool(_kern.kommando_dienst().kommando_senden(_kommando()).angenommen).is_false()


# AC-B7: Meldung während der offenen Gründung (Laden), Antwort „ok“.
func test_ac_b7_woanders_waehrend_offener_gruendung_endet_in_pausiert() -> void:
	_live(_kern)
	_sz.speicher.modus_setzen(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.VERSPAETET)
	assert_int(_kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	assert_str(String(_kern.zustand())).is_equal("laden")
	_woanders_melden(_sz.speicher)
	_sz.speicher.ausliefern()
	_pausiert_woanders(_kern)


# AC-B7: die Generation meldet nur einmal.
func test_ac_b7_generation_meldet_genau_einmal() -> void:
	var gen: Generation = Generation.new(_sz.speicher)
	var zaehler: Array[int] = [0]
	gen.woanders_gemeldet.connect(func() -> void: zaehler[0] += 1)
	_woanders_melden(_sz.speicher)
	_woanders_melden(_sz.speicher)
	assert_int(zaehler[0]).is_equal(1)
	assert_bool(gen.woanders()).is_true()


# AC-B7: Kern.loesen löst den Wächter; spätere Antworten zählen nicht.
func test_ac_b7_loesen_trennt_den_alten_kern_vom_speicher() -> void:
	_live(_kern)
	_kern.loesen()
	_woanders_melden(_sz.speicher)
	assert_bool(_kern.woanders_geoeffnet()).is_false()
	assert_str(String(_kern.zustand())).is_equal("live")
