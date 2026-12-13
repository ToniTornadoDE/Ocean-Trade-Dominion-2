## Prüft die Uhr-Plausibilität und die Rückfrage (Story 020; AC-25, AC-59). Die Schwelle
## `uhr_plausibel_s` kommt als Text aus `kern_regeln.json` (Klasse B), nie als Konstante im Test.
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/simulationskern/kern_regeln.json"
const T: int = 100

var _schwelle_s: int
var _max_s: int
var _uhr: FakeUhr
var _speicher: FakeSpeicher


func before_test() -> void:
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var schwelle: GanzzahlErgebnis = Ganzzahl.lesen(daten["klasse_b"]["uhr_plausibel_s"])
	assert_bool(schwelle.ok).is_true()
	_schwelle_s = schwelle.wert
	var maximum: GanzzahlErgebnis = Ganzzahl.lesen(daten["klasse_b"]["live_rueckstand_max_s"])
	assert_bool(maximum.ok).is_true()
	_max_s = maximum.wert
	_uhr = FakeUhr.new(T)
	_speicher = FakeSpeicher.new()


func _kern() -> Kern:
	var kern: Kern = Kern.new(_uhr, FakeScheibe.new(), _speicher, Regeldaten.new(), null, KernEinstellungen.new())
	kern.rueckstand_max_setzen(_max_s)
	kern.uhr_plausibel_setzen(_schwelle_s)
	kern.stand_uebernehmen(T)
	return kern


# --- AC-25 ---

func test_uhr_genau_schwelle_rechnet() -> void:
	# AC-25
	_uhr.setzen(T + _schwelle_s)
	var kern: Kern = _kern()

	kern.zeit_pruefen()

	assert_bool(kern.rechnet()).is_true()
	assert_bool(kern.uhr_rueckfrage_offen()).is_false()
	assert_str(String(kern.kern_status().grund)).is_equal("")
	assert_int(kern.zielzeit_s()).is_equal(T + _schwelle_s)
	assert_str(String(kern.zustand())).is_equal("nachholen")


func test_uhr_schwelle_plus_eins_bleibt_in_laden_und_fragt() -> void:
	# AC-25
	_uhr.setzen(T + _schwelle_s + 1)
	var kern: Kern = _kern()

	kern.zeit_pruefen()

	assert_str(String(kern.zustand())).is_equal("laden")
	assert_str(String(kern.kern_status().zustand)).is_equal("laden")
	assert_str(String(kern.kern_status().grund)).is_equal("uhr_unplausibel")
	assert_bool(kern.uhr_rueckfrage_offen()).is_true()
	assert_bool(kern.rechnet()).is_false()
	assert_int(kern.scheiben_geplant()).is_equal(0)
	assert_bool(kern.auf_zielzeit_vorruecken()).is_false()
	assert_int(kern.spielzeit_s()).is_equal(T)


func test_ja_holt_vollstaendig_und_ohne_deckel_nach() -> void:
	# AC-25
	_uhr.setzen(T + _schwelle_s + 1)
	var kern: Kern = _kern()
	kern.zeit_pruefen()

	assert_bool(kern.uhr_rueckfrage_beantworten(true)).is_true()

	assert_str(String(kern.zustand())).is_equal("nachholen")
	assert_str(String(kern.kern_status().grund)).is_equal("")
	assert_bool(kern.rechnet()).is_true()
	assert_bool(kern.uhr_rueckfrage_offen()).is_false()
	assert_int(kern.zielzeit_s()).is_equal(T + _schwelle_s + 1)
	assert_bool(kern.auf_zielzeit_vorruecken()).is_true()
	assert_int(kern.spielzeit_s()).is_equal(T + _schwelle_s + 1)
	kern.zeit_pruefen()
	assert_str(String(kern.zustand())).is_equal("live")


func test_ja_gilt_fuer_weitere_pruefung_bis_rueckstand_klein_ist() -> void:
	# AC-25: keine zweite Frage nach „Ja“
	_uhr.setzen(T + _schwelle_s + 1)
	var kern: Kern = _kern()
	kern.zeit_pruefen()
	kern.uhr_rueckfrage_beantworten(true)

	kern.zeit_pruefen()

	assert_bool(kern.uhr_rueckfrage_offen()).is_false()
	assert_bool(kern.rechnet()).is_true()


func test_nein_rechnet_nicht_schreibt_nichts_und_fragt_erneut() -> void:
	# AC-25
	_uhr.setzen(T + _schwelle_s + 1)
	var kern: Kern = _kern()
	kern.zeit_pruefen()

	assert_bool(kern.uhr_rueckfrage_beantworten(false)).is_true()

	assert_str(String(kern.zustand())).is_equal("laden")
	assert_bool(kern.rechnet()).is_false()
	assert_bool(kern.uhr_rueckfrage_offen()).is_true()
	assert_int(kern.spielzeit_s()).is_equal(T)
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(0)
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.KLEIN)).is_equal(0)
	# nächster Start: neuer Kern, gleicher Stand, gleiche Uhr
	var neu: Kern = _kern()
	neu.zeit_pruefen()
	assert_bool(neu.uhr_rueckfrage_offen()).is_true()
	assert_str(String(neu.zustand())).is_equal("laden")


func test_antwort_ohne_rueckfrage_ist_wirkungslos() -> void:
	var kern: Kern = _kern()
	kern.zeit_pruefen()

	assert_bool(kern.uhr_rueckfrage_beantworten(true)).is_false()
	assert_str(String(kern.zustand())).is_equal("live")


func test_ohne_schwelle_gibt_es_keine_rueckfrage() -> void:
	_uhr.setzen(T + _schwelle_s + 1)
	var kern: Kern = Kern.new(_uhr, FakeScheibe.new(), _speicher, Regeldaten.new(), null, KernEinstellungen.new())
	kern.stand_uebernehmen(T)

	kern.zeit_pruefen()

	assert_bool(kern.uhr_rueckfrage_offen()).is_false()
	assert_bool(kern.rechnet()).is_true()


# --- AC-59 ---

func test_live_mit_uhr_schwelle_plus_eins_wechselt_nach_laden() -> void:
	# AC-59
	var kern: Kern = _kern()
	kern.zeit_pruefen()
	assert_str(String(kern.zustand())).is_equal("live")
	_uhr.setzen(T + _schwelle_s + 1)

	kern.zeit_pruefen()

	assert_str(String(kern.zustand())).is_equal("laden")
	assert_str(String(kern.kern_status().grund)).is_equal("uhr_unplausibel")
	assert_bool(kern.uhr_rueckfrage_offen()).is_true()
	assert_bool(kern.rechnet()).is_false()
	assert_int(kern.spielzeit_s()).is_equal(T)
	assert_bool(kern.auf_zielzeit_vorruecken()).is_false()


func test_pausiert_mit_uhr_schwelle_plus_eins_wechselt_beim_zeigen_nach_laden() -> void:
	# AC-59
	var kern: Kern = _kern()
	kern.zeit_pruefen()
	kern.sichtbarkeit_setzen(false)
	assert_str(String(kern.zustand())).is_equal("pausiert")
	_uhr.setzen(T + _schwelle_s + 1)

	kern.sichtbarkeit_setzen(true)

	assert_str(String(kern.zustand())).is_equal("laden")
	assert_bool(kern.uhr_rueckfrage_offen()).is_true()
	assert_bool(kern.rechnet()).is_false()
	assert_int(kern.spielzeit_s()).is_equal(T)


func test_pausiert_mit_uhr_genau_schwelle_geht_nach_nachholen() -> void:
	# AC-59: Grenze
	var kern: Kern = _kern()
	kern.zeit_pruefen()
	kern.sichtbarkeit_setzen(false)
	_uhr.setzen(T + _schwelle_s)

	kern.sichtbarkeit_setzen(true)

	assert_str(String(kern.zustand())).is_equal("nachholen")
	assert_bool(kern.uhr_rueckfrage_offen()).is_false()


func test_uhrkorrektur_nach_rueckfrage_verlaesst_laden_ohne_antwort() -> void:
	# AC-59: Uhr wieder plausibel, keine offene Frage mehr; Laden darf nicht hängen
	var kern: Kern = _kern()
	kern.zeit_pruefen()
	_uhr.setzen(T + _schwelle_s + 1)
	kern.zeit_pruefen()
	assert_str(String(kern.zustand())).is_equal("laden")
	_uhr.setzen(T + _schwelle_s)

	kern.zeit_pruefen()

	assert_bool(kern.uhr_rueckfrage_offen()).is_false()
	assert_str(String(kern.zustand())).is_equal("nachholen")
