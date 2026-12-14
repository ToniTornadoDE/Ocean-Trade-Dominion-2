## Prüft Battery API und Aufheben der Drosselung (Host-Story 017; ADR-0003 §7, Punkt 3 und Aufheben).
## Die Pause zählt als Summe der gemeldeten `frame_us` (Fake-Uhr: der Test bestimmt `frame_us`).
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/host/drosselung_werte.json"
const FRAME_US: int = 16667
## Bilder je Fenster: 10 s bei 16 667 µs je Bild, aufgerundet.
const BILDER_JE_FENSTER: int = 600
const EREIGNISSE_JE_BILD: int = 10
const REFERENZ_US: int = 100
const SCHNELL_US: int = 100
const LANGSAM_US: int = 200
## 120 s Pause entsprechen 12 Fenstern zu 10 s; 600 Bilder zu 16 667 µs sind knapp über 10 s.
const BILDER_PAUSE: int = 7200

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


func _fenster(d: Drosselung, us_je_ereignis: int) -> void:
	for i: int in BILDER_JE_FENSTER:
		d.scheibe_melden(us_je_ereignis * EREIGNISSE_JE_BILD, EREIGNISSE_JE_BILD, FRAME_US)


## Meldet Bilder, bis [param bilder] erreicht sind.
func _bilder(d: Drosselung, bilder: int, us_je_ereignis: int) -> void:
	for i: int in bilder:
		d.scheibe_melden(us_je_ereignis * EREIGNISSE_JE_BILD, EREIGNISSE_JE_BILD, FRAME_US)


## Drosselung mit Pause, im Proxy-Zustand `gedrosselt` (Referenz 100, danach 200 je Ereignis).
func _gedrosselt_mit_pause() -> Drosselung:
	var d: Drosselung = _drosselung({&"drossel_pause_s": 120, &"akku_min_pm": 200})
	_fenster(d, SCHNELL_US)
	_fenster(d, LANGSAM_US)
	return d


# --- AC-1: Akku-Grenzwerte 199 und 200 ---

func test_ac1_199_nicht_ladend_gedrosselt() -> void:
	var d: Drosselung = _drosselung({&"akku_min_pm": 200})
	d.akku_setzen(199, false)
	assert_bool(d.gedrosselt()).is_true()


func test_ac1_200_nicht_ladend_nicht_gedrosselt() -> void:
	var d: Drosselung = _drosselung({&"akku_min_pm": 200})
	d.akku_setzen(200, false)
	assert_bool(d.gedrosselt()).is_false()


func test_ac1_199_ladend_nicht_gedrosselt() -> void:
	var d: Drosselung = _drosselung({&"akku_min_pm": 200})
	d.akku_setzen(199, true)
	assert_bool(d.gedrosselt()).is_false()


func test_ac1_akku_endet_mit_laden_und_mit_stand_ab_grenze() -> void:
	var d: Drosselung = _drosselung({&"akku_min_pm": 200})
	d.akku_setzen(100, false)
	assert_bool(d.gedrosselt()).is_true()
	d.akku_setzen(100, true)
	assert_bool(d.gedrosselt()).is_false()
	d.akku_setzen(150, false)
	assert_bool(d.gedrosselt()).is_true()
	d.akku_setzen(200, false)
	assert_bool(d.gedrosselt()).is_false()


func test_ac1_akku_gilt_neben_dem_proxy() -> void:
	var d: Drosselung = _gedrosselt_mit_pause()
	d.akku_setzen(500, false)
	assert_bool(d.gedrosselt()).is_true()


func test_ac1_ohne_akku_min_wirkt_der_akku_nicht() -> void:
	var d: Drosselung = _drosselung()
	d.akku_setzen(10, false)
	assert_bool(d.gedrosselt()).is_false()


# --- AC-2: Battery API fehlt ---

func test_ac2_fehlende_api_ohne_wirkung_und_ohne_fehler() -> void:
	var d: Drosselung = _drosselung({&"akku_min_pm": 200})
	d.akku_fehlt()
	assert_bool(d.gedrosselt()).is_false()
	var host_akku: HostAkku = HostAkku.new(d.akku_setzen, d.akku_fehlt)
	host_akku.nicht_vorhanden()
	assert_bool(host_akku.ist_vorhanden()).is_false()
	assert_bool(d.gedrosselt()).is_false()


func test_ac2_fehlende_api_zustand_folgt_dem_proxy() -> void:
	var d: Drosselung = _drosselung({&"akku_min_pm": 200})
	d.akku_fehlt()
	_fenster(d, SCHNELL_US)
	_fenster(d, LANGSAM_US)
	assert_bool(d.gedrosselt()).is_true()


func test_ac2_fehlt_nach_stand_nimmt_die_akku_wirkung_zurueck() -> void:
	var d: Drosselung = _drosselung({&"akku_min_pm": 200})
	d.akku_setzen(100, false)
	d.akku_fehlt()
	assert_bool(d.gedrosselt()).is_false()


# --- AC-3: Probefenster nach drossel_pause_s ---

func test_ac3_pause_haelt_den_zustand_und_zaehlt_keine_fenster() -> void:
	var d: Drosselung = _gedrosselt_mit_pause()
	assert_bool(d.gedrosselt()).is_true()
	assert_bool(d.probefenster_aktiv()).is_false()
	# Schnelle Fenster innerhalb der Pause heben nichts auf.
	_bilder(d, BILDER_PAUSE - 2 * BILDER_JE_FENSTER, SCHNELL_US)
	assert_bool(d.gedrosselt()).is_true()
	assert_bool(d.probefenster_aktiv()).is_false()


func test_ac3_probefenster_startet_nach_pause() -> void:
	var d: Drosselung = _gedrosselt_mit_pause()
	_bilder(d, BILDER_PAUSE, LANGSAM_US)
	assert_bool(d.probefenster_aktiv()).is_true()
	assert_bool(d.gedrosselt()).is_true()


func test_ac3_probefenster_unter_schwelle_beendet_gedrosselt() -> void:
	var d: Drosselung = _gedrosselt_mit_pause()
	_bilder(d, BILDER_PAUSE, LANGSAM_US)
	_fenster(d, SCHNELL_US)
	assert_bool(d.gedrosselt()).is_false()
	assert_bool(d.probefenster_aktiv()).is_false()


func test_ac3_probefenster_ueber_schwelle_haelt_und_naechste_pause_beginnt() -> void:
	var d: Drosselung = _gedrosselt_mit_pause()
	_bilder(d, BILDER_PAUSE, LANGSAM_US)
	_fenster(d, LANGSAM_US)
	assert_bool(d.gedrosselt()).is_true()
	assert_bool(d.probefenster_aktiv()).is_false()
	# Zweite Pause, zweites Probefenster, jetzt schnell.
	_bilder(d, BILDER_PAUSE, LANGSAM_US)
	assert_bool(d.probefenster_aktiv()).is_true()
	_fenster(d, SCHNELL_US)
	assert_bool(d.gedrosselt()).is_false()


func test_ac3_ohne_pause_wert_wertet_jedes_fenster() -> void:
	var d: Drosselung = _drosselung()
	_fenster(d, SCHNELL_US)
	_fenster(d, LANGSAM_US)
	assert_bool(d.gedrosselt()).is_true()
	_fenster(d, SCHNELL_US)
	assert_bool(d.gedrosselt()).is_false()


func test_ac3_pause_endet_nie_vor_der_zeit() -> void:
	var d: Drosselung = _gedrosselt_mit_pause()
	# 120 s sind 120 000 000 µs; ein Bild weniger bleibt in der Pause.
	var bilder: int = int(ceil(120.0 * Drosselung.US_JE_S / FRAME_US)) - 1
	_bilder(d, bilder, LANGSAM_US)
	assert_bool(d.probefenster_aktiv()).is_false()
	_bilder(d, 1, LANGSAM_US)
	assert_bool(d.probefenster_aktiv()).is_true()


func test_werte_pause_und_akku_pruefen() -> void:
	assert_object(Drosselung.Werte.aus_dictionary(_werte_dict({&"drossel_pause_s": 120, &"akku_min_pm": 200}))).is_not_null()
	assert_object(Drosselung.Werte.aus_dictionary(_werte_dict({&"drossel_pause_s": -1}))).is_null()
	assert_object(Drosselung.Werte.aus_dictionary(_werte_dict({&"akku_min_pm": 1001}))).is_null()
	assert_object(Drosselung.Werte.aus_dictionary(_werte_dict({&"akku_min_pm": "200"}))).is_null()


# --- AC-4: Umrechnung in Promille ---

func test_ac4_promille_umrechnung_als_int() -> void:
	var stand: Array[int] = []
	var host_akku: HostAkku = HostAkku.new(
		func(pm: int, _laedt: bool) -> void: stand.append(pm), func() -> void: pass)
	host_akku.einspeisen(0.2, false)
	host_akku.einspeisen(0.199, false)
	host_akku.einspeisen(1.0, true)
	host_akku.einspeisen(0.0, false)
	assert_array(stand).is_equal([200, 199, 1000, 0])
	assert_int(host_akku.stand_pm()).is_equal(0)


func test_ac4_ungueltige_staende_werden_begrenzt() -> void:
	var host_akku: HostAkku = HostAkku.new(Callable(), Callable())
	host_akku.einspeisen(1.5, false)
	assert_int(host_akku.stand_pm()).is_equal(1000)
	host_akku.einspeisen(-0.3, false)
	assert_int(host_akku.stand_pm()).is_equal(0)
	host_akku.einspeisen(NAN, false)
	assert_bool(host_akku.ist_vorhanden()).is_false()


func test_ac4_anmelden_ausserhalb_des_webs_ohne_fehler() -> void:
	var host_akku: HostAkku = HostAkku.new(Callable(), Callable())
	assert_bool(host_akku.anmelden(false)).is_false()
	assert_bool(host_akku.ist_vorhanden()).is_false()
