## Review Sprint 16, Bahn K (Story 025): F2 (Vorrücken mit t_lauf unter der Zielzeit), F3 (negativer Welt-Seed)
## und F4 (arbeit_offen wartet auf t_lauf) am echten [Kern].
extends GdUnitTestSuite

const ZEITRAFFER_US: int = 2000000
const ABWESENHEIT_S: int = 3600
const SICHERUNG_S: int = 30

var _sz: SzFabrik.SzAufbau
var _kern: Kern


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	_kern.nachweis_anmelden(TestNachweis.new())
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	var b: Dictionary = (daten["klasse_b"] as Dictionary).duplicate()
	b["puffer_max"] = "65536"
	b["ereignisse_pro_tag"] = "86400"
	assert_bool(_kern.klasse_b_uebernehmen(b)).is_true()
	_kern.ereignis_tabellen_setzen({}, {})
	var a: Dictionary = daten["klasse_a"] as Dictionary
	_kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	var vorgaben: Dictionary = {&"wirtschaft": TestSystemKommandos.new(&"wirtschaft", 77)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()


# Nachholen mit angemeldetem Abnehmer, dessen t_lauf die Spielzeit schon erreicht hat und unter der Zielzeit liegt.
# Ohne Ereignisse liefe eine einzige Scheibe bis zur Zielzeit; darum steht die Grenze am Anfang.
func _nachholen_mit_grenze() -> int:
	_kern.nachhol_sicherung_setzen(SICHERUNG_S)
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	_kern.zeit_pruefen()
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))
	var strom: Ereignisstrom = _kern.ereignisstrom() as Ereignisstrom
	assert_bool(strom.abonnieren(ZEITRAFFER_US)).is_true()
	var t_lauf: int = _kern.spielzeit_s()
	strom.t_lauf_melden(t_lauf)
	assert_int(t_lauf).is_less(_kern.zielzeit_s())
	return t_lauf


# F2: Der Aufruf kehrt zurück, obwohl die Grenze das Rechnen anhält, und sichert nichts.
func test_f2_vorruecken_mit_t_lauf_unter_der_zielzeit_kehrt_zurueck_ohne_sicherung() -> void:
	var t_lauf: int = _nachholen_mit_grenze()
	var vorher: int = _kern.spielzeit_s()
	var ergebnis: bool = _kern.auf_zielzeit_vorruecken()
	assert_bool(ergebnis).is_equal(_kern.spielzeit_s() != vorher)
	assert_int(_kern.spielzeit_s()).is_less(_kern.zielzeit_s())
	assert_int(_kern.spielzeit_s()).is_equal(t_lauf)
	assert_bool(ergebnis).is_false()
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))
	assert_bool(_kern._nachholen.laeuft()).is_true()
	assert_int(_kern._nachholen.sicherungen()).is_equal(0)
	# Zweiter Aufruf ohne neue Grenze: kehrt wieder zurück, Spielzeit bleibt stehen.
	var stand: int = _kern.spielzeit_s()
	assert_bool(_kern.auf_zielzeit_vorruecken()).is_false()
	assert_int(_kern.spielzeit_s()).is_equal(stand)
	assert_int(_kern._nachholen.sicherungen()).is_equal(0)


# F4: Das Nachholen wartet auf t_lauf, arbeit_offen bleibt true; nach dem Abmelden rechnet es zu Ende.
func test_f4_arbeit_offen_bleibt_true_solange_das_nachholen_auf_t_lauf_wartet() -> void:
	_nachholen_mit_grenze()
	_kern.auf_zielzeit_vorruecken()
	assert_bool(_kern._nachholen.wartet_auf_abnehmer()).is_true()
	assert_bool(_kern.arbeit_offen()).is_true()
	assert_bool(_kern.kern_status().arbeit_offen).is_true()
	(_kern.ereignisstrom() as Ereignisstrom).abmelden()
	assert_bool(_kern.auf_zielzeit_vorruecken()).is_true()
	assert_int(_kern.spielzeit_s()).is_equal(_kern.zielzeit_s())
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_bool(_kern.arbeit_offen()).is_false()


# F3: Ein negativer Seed ändert den Seed nicht und geht an den FehlerPort.
func test_f3_negativer_welt_seed_ist_ein_fehler_ueber_den_fehler_port() -> void:
	_kern.welt_seed_setzen(5)
	var e: int = _kern.fehler_wert()
	_kern.welt_seed_setzen(-1)
	assert_int(_kern.welt_seed()).is_equal(5)
	assert_int(_kern.fehler_wert()).is_equal(e + 1)
	assert_str(String(_kern.erster_fehler_art())).is_equal("welt_seed_negativ")
	_kern.welt_seed_setzen(0)
	assert_int(_kern.welt_seed()).is_equal(0)
	assert_int(_kern.fehler_wert()).is_equal(e + 1)


func test_f3_gruendung_mit_negativem_seed_wird_abgelehnt_und_aendert_nichts() -> void:
	_kern.welt_seed_setzen(5)
	var g: Gruendung = Gruendung.new()
	g.welt_seed = -7
	var e: int = _kern.fehler_wert()
	assert_int(_kern.welt_gruenden(g)).is_equal(-1)
	assert_int(_kern.welt_seed()).is_equal(5)
	assert_int(_kern.fehler_wert()).is_equal(e + 1)
	assert_int(_kern.erster_fehler_schluessel()).is_equal(-7)
