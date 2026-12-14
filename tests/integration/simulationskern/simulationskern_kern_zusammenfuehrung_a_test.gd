## Story 054 Teil A (AC-B9, AC-B13, AC-B18): „woanders“ aus welt_anlegen, Seed und Zufall in Gründung und Platz,
## Bemessung des Ereignisstroms nach spätem Abonnieren und nach der Gründung.
extends GdUnitTestSuite

const WOANDERS: StringName = &"woanders_geoeffnet"
const TAG_S: int = 86400
const PUFFER_MAX: int = 65536

var _sz: SzFabrik.SzAufbau
var _kern: Kern


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	var b: Dictionary = (daten["klasse_b"] as Dictionary).duplicate()
	b["puffer_max"] = str(PUFFER_MAX)
	b["ereignisse_pro_tag"] = str(TAG_S)
	assert_bool(_kern.klasse_b_uebernehmen(b)).is_true()
	_kern.ereignisse_je_sekunde_setzen(7000)
	var vorgaben: Dictionary = {&"wirtschaft": TestSystemKommandos.new(&"wirtschaft")}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()


func _gruendung(seed_: int = 5) -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 3
	g.welt_seed = seed_
	return g


# AC-B9
func test_ac_b9_woanders_aus_welt_anlegen_schickt_den_kern_nach_pausiert() -> void:
	_sz.speicher.modus_setzen(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.VERSPAETET)
	assert_int(_kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	_sz.speicher.welt_angelegt.emit(0, WOANDERS)
	assert_str(String(_kern.zustand())).is_equal("pausiert")
	assert_str(String(_kern.kern_status().grund)).is_equal("woanders_geoeffnet")
	assert_bool(_kern.woanders_geoeffnet()).is_true()


# AC-B9
func test_ac_b9_generation_meldet_woanders_aus_welt_angelegt_genau_einmal() -> void:
	var gen: Generation = Generation.new(_sz.speicher)
	var zaehler: Array[int] = [0]
	gen.woanders_gemeldet.connect(func() -> void: zaehler[0] += 1)
	_sz.speicher.welt_angelegt.emit(0, WOANDERS)
	_sz.speicher.welt_angelegt.emit(1, WOANDERS)
	_sz.speicher.geschrieben.emit(2, WOANDERS)
	assert_int(zaehler[0]).is_equal(1)
	assert_bool(gen.woanders()).is_true()


# AC-B18
func test_ac_b18_abonnieren_nach_der_gruendung_wird_bemessen() -> void:
	assert_int(_kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	assert_str(String(_kern.zustand())).is_equal("live")
	_kern.ereignisstrom().abonnieren(1000)
	var erwartet: int = maxi(1, Planung.ereignis_puffer(1000, _kern.abwesenheit_s(), TAG_S, PUFFER_MAX))
	assert_int(erwartet).is_less(PUFFER_MAX)
	assert_int(_kern.ereignisstrom().kapazitaet()).is_equal(erwartet)


# AC-B18
func test_ac_b18_abonnieren_nach_nachholen_beginn_wird_bemessen() -> void:
	_sz.uhr.vorwaerts(120)
	_kern.zeit_pruefen()
	_kern.bild()
	_kern.ereignisstrom().abonnieren(1000)
	var erwartet: int = maxi(1, Planung.ereignis_puffer(1000, 120, TAG_S, PUFFER_MAX))
	assert_int(erwartet).is_less(PUFFER_MAX)
	assert_int(_kern.ereignisstrom().kapazitaet()).is_equal(erwartet)


# AC-B13
func test_ac_b13_gruendung_gibt_seed_setzt_zufall_neu_und_schreibt_ihn_in_die_platz_sicht() -> void:
	_kern.welt_seed_setzen(99)
	_kern.zufall_zustand().ziehen(99, 7, 3, 0, _kern.fehler_port().zaehler())
	assert_int(_kern.zufall_zustand().letzter_index(7, 3)).is_equal(0)
	assert_int(_kern.welt_gruenden(_gruendung(1234))).is_greater_equal(0)
	assert_int(_kern.welt_seed()).is_equal(1234)
	assert_int(_kern.zufall_zustand().letzter_index(7, 3)).is_equal(-1)
	_kern.zufall_zustand().ziehen(1234, 7, 3, 0, _kern.fehler_port().zaehler())
	_kern.zufall_zustand().ziehen(1234, 2, 9, 4, _kern.fehler_port().zaehler())
	var werte: Array = _kern.abschnitte_schreiben(true)[0].werte()
	var gelesen: KernAbschnitt = KernAbschnitt.lesen(werte)
	assert_object(gelesen).is_not_null()
	assert_int(gelesen.welt_seed).is_equal(1234)
	assert_int(gelesen.zufall.letzter_index(7, 3)).is_equal(0)
	assert_int(gelesen.zufall.letzter_index(2, 9)).is_equal(4)
	# Prüfsummen-Sicht ohne Seed, aber mit der Indexliste des Zufalls (055 AC-B7, Entscheidung TD 2026-12-14);
	# sie ist keine Platz-Form und wird nicht mit `KernAbschnitt.lesen` gelesen.
	var summen_werte: Array = _kern.abschnitte_schreiben()[0].werte()
	assert_array(summen_werte[4] as Array).is_equal(_kern.zufall_zustand().als_liste())


# AC-B13: Lesen und Prüfen des Zufalls im Abschnitt.
func test_ac_b13_beschaedigter_zufall_laesst_lesen_scheitern() -> void:
	var z: ZufallZustand = ZufallZustand.new()
	z.ziehen(5, 1, 1, 0, Fehlerzaehler.new())
	assert_object(ZufallZustand.aus_liste(z.als_liste())).is_not_null()
	assert_object(ZufallZustand.aus_liste([2, 1, 0, 1, 1, 0])).is_null()
	assert_object(ZufallZustand.aus_liste([1, 1])).is_null()
	assert_object(ZufallZustand.aus_liste([1, 1, -2])).is_null()
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	KernAbschnitt.schreiben(s, 0, Besitz.new(), EreignisWarteschlange.new(), 3, 1, 5, z)
	var k: KernAbschnitt = KernAbschnitt.lesen(s.werte())
	assert_int(k.log_ende).is_equal(3)
	assert_int(k.welt_seed).is_equal(5)
	assert_int(k.zufall.letzter_index(1, 1)).is_equal(0)
