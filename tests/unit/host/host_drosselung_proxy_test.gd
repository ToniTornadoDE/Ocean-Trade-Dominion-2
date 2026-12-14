## Prüft Durchsatz-Proxy und 30-Hz-Deckel der Drosselung (Host-Story 016; ADR-0003 §7).
## Werte kommen aus `drosselung_werte.json` (Text, gelesen mit `Ganzzahl.lesen`).
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/host/drosselung_werte.json"
const FRAME_NORMAL_US: int = 16667
## Iterationen je Fenster: 10 s bei 16 667 µs je Bild, aufgerundet.
const BILDER_JE_FENSTER: int = 600
const EREIGNISSE_JE_BILD: int = 10
const REFERENZ_US_JE_EREIGNIS: int = 100

var _roh: Dictionary = {}


func before_test() -> void:
	_roh = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))


func _werte_dict(aenderungen: Dictionary = {}) -> Dictionary:
	var aus: Dictionary = {}
	var b: Dictionary = _roh["klasse_b"]
	for schluessel: String in b:
		aus[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	for schluessel: Variant in aenderungen:
		aus[schluessel] = aenderungen[schluessel]
	return aus


func _drosselung(aenderungen: Dictionary = {}) -> Drosselung:
	return Drosselung.new(Drosselung.Werte.aus_dictionary(_werte_dict(aenderungen)))


## Meldet ein volles Fenster mit [param us_je_ereignis] und [param frame_us] je Bild.
func _fenster(d: Drosselung, us_je_ereignis: int, ereignisse_je_bild: int = EREIGNISSE_JE_BILD, frame_us: int = FRAME_NORMAL_US) -> void:
	for i: int in BILDER_JE_FENSTER:
		d.scheibe_melden(us_je_ereignis * ereignisse_je_bild, ereignisse_je_bild, frame_us)


func test_werte_pruefen_pflichtfelder() -> void:
	assert_object(Drosselung.Werte.aus_dictionary(_werte_dict())).is_not_null()
	for schluessel: StringName in Drosselung.Werte.SCHLUESSEL:
		var ohne: Dictionary = _werte_dict()
		ohne.erase(schluessel)
		assert_object(Drosselung.Werte.aus_dictionary(ohne)).is_null()
		assert_object(Drosselung.Werte.aus_dictionary(_werte_dict({schluessel: 0}))).is_null()


func test_ac1_proxy_grenzwerte_1499_und_1500_promille() -> void:
	# AC-1: Referenz 1 000 µs je Ereignis; 1 499 ‰ bleibt false, 1 500 ‰ ist true.
	var knapp: Drosselung = _drosselung()
	_fenster(knapp, 1000)
	assert_bool(knapp.gedrosselt()).is_false()
	_fenster(knapp, 1499)
	assert_bool(knapp.gedrosselt()).is_false()
	var genau: Drosselung = _drosselung()
	_fenster(genau, 1000)
	_fenster(genau, 1500)
	assert_bool(genau.gedrosselt()).is_true()


func test_ac1_zustand_erst_nach_fensterende() -> void:
	var d: Drosselung = _drosselung()
	_fenster(d, REFERENZ_US_JE_EREIGNIS)
	for i: int in BILDER_JE_FENSTER - 1:
		d.scheibe_melden(150 * EREIGNISSE_JE_BILD, EREIGNISSE_JE_BILD, FRAME_NORMAL_US)
	assert_bool(d.gedrosselt()).is_false()
	d.scheibe_melden(150 * EREIGNISSE_JE_BILD, EREIGNISSE_JE_BILD, FRAME_NORMAL_US)
	assert_bool(d.gedrosselt()).is_true()


func test_ac1_summe_statt_einzelscheiben() -> void:
	# Einzelscheiben sind ungleich (0 oder 2x); nur die Summe zählt: Mittel 1 500 ‰.
	var d: Drosselung = _drosselung()
	_fenster(d, REFERENZ_US_JE_EREIGNIS)
	for i: int in BILDER_JE_FENSTER:
		var us: int = 2 * 150 * EREIGNISSE_JE_BILD if i % 2 == 0 else 0
		d.scheibe_melden(us, EREIGNISSE_JE_BILD, FRAME_NORMAL_US)
	assert_bool(d.gedrosselt()).is_true()


func test_ac1_zustand_endet_wenn_durchsatz_zurueckkehrt() -> void:
	var d: Drosselung = _drosselung()
	_fenster(d, REFERENZ_US_JE_EREIGNIS)
	_fenster(d, 200)
	assert_bool(d.gedrosselt()).is_true()
	_fenster(d, REFERENZ_US_JE_EREIGNIS)
	assert_bool(d.gedrosselt()).is_false()


func test_ac2_referenz_ist_kleinster_fensterwert_und_sinkt_mit() -> void:
	# Fenster 1: 200, Fenster 2: 100 (neue Referenz), Fenster 3: 160 = 1 600 ‰ der neuen Referenz.
	var d: Drosselung = _drosselung()
	_fenster(d, 200)
	assert_bool(d.gedrosselt()).is_false()
	_fenster(d, 100)
	assert_bool(d.gedrosselt()).is_false()
	_fenster(d, 160)
	assert_bool(d.gedrosselt()).is_true()


func test_ac2_referenz_startet_je_besuch_neu() -> void:
	var alt: Drosselung = _drosselung()
	_fenster(alt, 100)
	_fenster(alt, 200)
	assert_bool(alt.gedrosselt()).is_true()
	# Ein neuer Besuch ist eine neue Instanz: 200 ist dort die Referenz selbst.
	var neu: Drosselung = _drosselung()
	_fenster(neu, 200)
	assert_bool(neu.gedrosselt()).is_false()


func test_ac3_deckel_ohne_proxy_treffer() -> void:
	# frame_us 30 000 über das ganze Fenster; Durchsatz gleich der Referenz.
	var d: Drosselung = _drosselung()
	_fenster(d, REFERENZ_US_JE_EREIGNIS, EREIGNISSE_JE_BILD, 30000)
	assert_bool(d.gedrosselt()).is_true()


func test_ac3_deckel_greift_nicht_bei_29999_oder_einem_schnellen_bild_je_fenster() -> void:
	var d: Drosselung = _drosselung()
	_fenster(d, REFERENZ_US_JE_EREIGNIS, EREIGNISSE_JE_BILD, 29999)
	assert_bool(d.gedrosselt()).is_false()
	var e: Drosselung = _drosselung()
	for i: int in BILDER_JE_FENSTER:
		var frame_us: int = FRAME_NORMAL_US if i % 100 == 7 else 40000
		e.scheibe_melden(REFERENZ_US_JE_EREIGNIS * EREIGNISSE_JE_BILD, EREIGNISSE_JE_BILD, frame_us)
	assert_bool(e.gedrosselt()).is_false()


func test_ac4_fenster_ohne_ereignis_aendert_nichts() -> void:
	var d: Drosselung = _drosselung()
	_fenster(d, 100)
	_fenster(d, 200)
	assert_bool(d.gedrosselt()).is_true()
	# Leeres Fenster (auch mit Scheibenzeit, aber ohne Ereignis): Zustand bleibt.
	for i: int in BILDER_JE_FENSTER:
		d.scheibe_melden(500, 0, FRAME_NORMAL_US)
	assert_bool(d.gedrosselt()).is_true()
	# Die Referenz blieb 100: 160 trifft, obwohl das leere Fenster dazwischen lag.
	_fenster(d, 160)
	assert_bool(d.gedrosselt()).is_true()
	_fenster(d, 100)
	assert_bool(d.gedrosselt()).is_false()


func test_ac4_leeres_erstes_fenster_setzt_keine_referenz() -> void:
	var d: Drosselung = _drosselung()
	for i: int in BILDER_JE_FENSTER:
		d.scheibe_melden(0, 0, FRAME_NORMAL_US)
	assert_bool(d.gedrosselt()).is_false()
	_fenster(d, 300)
	assert_bool(d.gedrosselt()).is_false()
	_fenster(d, 400)
	assert_bool(d.gedrosselt()).is_false()
	_fenster(d, 450)
	assert_bool(d.gedrosselt()).is_true()


func test_ac5_fensterlaenge_aus_der_datei() -> void:
	# drossel_fenster_s = 20: nach 10 s noch keine Auswertung, nach 20 s schon.
	var d: Drosselung = _drosselung({&"drossel_fenster_s": 20})
	for i: int in BILDER_JE_FENSTER:
		d.scheibe_melden(100 * EREIGNISSE_JE_BILD, EREIGNISSE_JE_BILD, FRAME_NORMAL_US)
	_fenster(d, 100)
	_fenster(d, 100)
	assert_bool(d.gedrosselt()).is_false()
	_fenster(d, 200)
	_fenster(d, 200)
	assert_bool(d.gedrosselt()).is_true()


func test_ac5_faktor_und_deckel_aus_der_datei() -> void:
	var streng: Drosselung = _drosselung({&"drossel_faktor_pm": 1200})
	_fenster(streng, 100)
	_fenster(streng, 120)
	assert_bool(streng.gedrosselt()).is_true()
	var deckel: Drosselung = _drosselung({&"drossel_deckel_us": 20000})
	_fenster(deckel, 100, EREIGNISSE_JE_BILD, 20000)
	assert_bool(deckel.gedrosselt()).is_true()


func test_host_scheiben_gedrosselt_ueber_drosselung_und_frame_us() -> void:
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/host/scheiben_werte.json"))
	var sw: Dictionary = {}
	for schluessel: String in roh["klasse_b"]:
		sw[StringName(schluessel)] = Ganzzahl.lesen(roh["klasse_b"][schluessel]).wert
	var s: HostScheiben = HostScheiben.new(HostScheiben.Werte.aus_dictionary(sw))
	s.scheibe_gemessen(1000, 10)
	assert_bool(s.gedrosselt()).is_false()
	s.drosselung_setzen(_drosselung())
	for i: int in BILDER_JE_FENSTER:
		s.abstand_melden(FRAME_NORMAL_US)
		s.scheibe_gemessen(REFERENZ_US_JE_EREIGNIS * EREIGNISSE_JE_BILD, EREIGNISSE_JE_BILD)
	assert_bool(s.gedrosselt()).is_false()
	for i: int in BILDER_JE_FENSTER:
		s.abstand_melden(FRAME_NORMAL_US)
		s.scheibe_gemessen(200 * EREIGNISSE_JE_BILD, EREIGNISSE_JE_BILD)
	assert_bool(s.gedrosselt()).is_true()
	s.drosselung_setzen(null)
	assert_bool(s.gedrosselt()).is_false()


func test_ueberlaufgrenze_riesige_meldung_zaehlt_wie_die_grenze() -> void:
	# Referenz 100 µs je Ereignis; ein Fenster mit Höchstwerten (ohne Klemmen liefe us * n über int64).
	var d: Drosselung = _drosselung()
	_fenster(d, REFERENZ_US_JE_EREIGNIS)
	d.scheibe_melden(Drosselung.MAX_US, Drosselung.MAX_EREIGNISSE, 1)
	d.scheibe_melden(9223372036854775807, 9223372036854775807, FRAME_NORMAL_US * BILDER_JE_FENSTER)
	assert_bool(d.gedrosselt()).is_true()
	var grenze: Drosselung = _drosselung()
	_fenster(grenze, REFERENZ_US_JE_EREIGNIS)
	grenze.scheibe_melden(9223372036854775807, 1, 1)
	grenze.scheibe_melden(0, 0, FRAME_NORMAL_US * BILDER_JE_FENSTER)
	assert_bool(grenze.gedrosselt()).is_true()


func test_ueberlaufgrenze_gleichbleibendes_verhaeltnis_an_der_grenze_bleibt_false() -> void:
	# Referenz = Fenster an der Grenze: Verhältnis 1 000 ‰ liegt unter 1 500 ‰ und darf nicht überlaufen.
	var d: Drosselung = _drosselung()
	var rest_us: int = FRAME_NORMAL_US * BILDER_JE_FENSTER - FRAME_NORMAL_US
	for i: int in 2:
		d.scheibe_melden(Drosselung.MAX_US, Drosselung.MAX_EREIGNISSE, FRAME_NORMAL_US)
		d.scheibe_melden(0, 0, rest_us)
		assert_bool(d.gedrosselt()).is_false()


func test_ueberlaufgrenze_faktor_pm_ueber_der_grenze_wird_abgelehnt() -> void:
	assert_object(Drosselung.Werte.aus_dictionary(_werte_dict({&"drossel_faktor_pm": Drosselung.MAX_FAKTOR_PM}))).is_not_null()
	assert_object(Drosselung.Werte.aus_dictionary(_werte_dict({&"drossel_faktor_pm": Drosselung.MAX_FAKTOR_PM + 1}))).is_null()
