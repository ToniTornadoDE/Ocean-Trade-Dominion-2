## Prüft den Leerlaufmodus des Hosts nach offener Arbeit (Host-Story 012; ADR-0003 §5) samt Klasse-B-Datei
## des Hosts und Scheibenmeldung (AC-B1). Kern und `max_fps` sind Fakes; `Engine` bleibt unberührt.
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/host/scheiben_werte.json"
const DROSSEL_FIXTURE: String = "res://tests/fixtures/host/drosselung_werte.json"
const LEERLAUF_FPS: int = 30
const SOLL_US: int = 16667


## Kern, dessen `arbeit_offen` der Test setzt; `bild()` kann den Wert umschalten.
class FakeKern extends Kern:
	var scheiben: HostScheiben
	var offen: bool = false
	## Wert, auf den `bild()` den Status umschaltet; `null` lässt ihn.
	var offen_nach_bild: Variant = null
	var budgets_us: Array[int] = []
	var ereignisse: int = 0

	func _init() -> void:
		super._init(FakeUhr.new(), FakeScheibe.new(), FakeSpeicher.new(), Regeldaten.new(), null, KernEinstellungen.new())

	func bild() -> void:
		budgets_us.append(scheiben.budget_us())
		if offen_nach_bild != null:
			offen = offen_nach_bild

	func arbeit_offen() -> bool:
		return offen

	## Lesefunktion, die Bahn K im Kern liefern soll (Befund).
	func ereignisse_letzte_scheibe() -> int:
		return ereignisse


## Scheiben, die jede Messung an die Drosselung festhalten.
class AufzeichnendeScheiben extends HostScheiben:
	var meldungen: Array[Vector2i] = []

	func scheibe_gemessen(scheibe_us: int, ereignisse: int) -> void:
		meldungen.append(Vector2i(scheibe_us, ereignisse))
		super.scheibe_gemessen(scheibe_us, ereignisse)


var _uhr_us: int = 0
var _fps: HostTakt.MaxFps
var _kern: FakeKern
var _host: Host


func _zaehl_uhr() -> int:
	_uhr_us += SOLL_US
	return _uhr_us


func _scheiben_werte() -> HostScheiben.Werte:
	var b: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	return HostScheiben.Werte.aus_dictionary(d)


func _host_bauen(scheiben: HostScheiben, leerlauf_fps: int) -> void:
	_kern = FakeKern.new()
	_kern.scheiben = scheiben
	_fps = HostTakt.MaxFps.new()
	_host = auto_free(Host.new())
	_host.verdrahten(_kern, scheiben)
	_host.takt_setzen(HostTakt.new(leerlauf_fps, _fps))
	_host.scheibe_uhr_setzen(_zaehl_uhr)


func before_test() -> void:
	_uhr_us = 0


func test_offene_arbeit_setzt_max_fps_0_und_jede_iteration_bekommt_eine_scheibe() -> void:
	# AC-1
	_host_bauen(HostScheiben.new(_scheiben_werte(), _zaehl_uhr), LEERLAUF_FPS)
	_kern.offen = true
	for i: int in 5:
		_host._process(0.016)
	assert_int(_fps.lesen()).is_equal(0)
	assert_int(_kern.budgets_us.size()).is_equal(5)
	for budget: int in _kern.budgets_us:
		assert_int(budget).is_greater(0)


func test_ohne_offene_arbeit_gilt_leerlauf_takt_aus_der_klasse_b_datei() -> void:
	# AC-2
	var werte: HostWerte = HostWerte.aus_text(_host_werte_text(str(LEERLAUF_FPS)))
	_host_bauen(HostScheiben.new(_scheiben_werte(), _zaehl_uhr), werte.leerlauf_takt_fps)
	_kern.offen = false
	_host._process(0.016)
	assert_int(_fps.lesen()).is_equal(LEERLAUF_FPS)


func test_startwert_der_realen_klasse_b_datei_ist_kein_deckel() -> void:
	# AC-2: Startwert 0
	var werte: HostWerte = HostWerte.laden()
	assert_object(werte).is_not_null()
	_host_bauen(HostScheiben.new(_scheiben_werte(), _zaehl_uhr), werte.leerlauf_takt_fps)
	_fps.setzen(99)
	_host._process(0.016)
	assert_int(werte.leerlauf_takt_fps).is_equal(0)
	assert_int(_fps.lesen()).is_equal(0)


func test_wechsel_auf_offen_wirkt_in_derselben_iteration() -> void:
	# AC-3: Der Kern wird in dieser Iteration offen; max_fps ist am Ende derselben Iteration 0.
	_host_bauen(HostScheiben.new(_scheiben_werte(), _zaehl_uhr), LEERLAUF_FPS)
	_kern.offen = false
	_host._process(0.016)
	assert_int(_fps.lesen()).is_equal(LEERLAUF_FPS)
	_kern.offen_nach_bild = true
	_host._process(0.016)
	assert_int(_fps.lesen()).is_equal(0)
	_kern.offen_nach_bild = false
	_host._process(0.016)
	assert_int(_fps.lesen()).is_equal(LEERLAUF_FPS)


func test_ohne_takt_bleibt_die_engine_unberuehrt() -> void:
	# AC-4: Die Schnittstelle ist injizierbar; ohne Takt und mit Fake berührt der Host `Engine` nicht.
	var vorher: int = Engine.max_fps
	_host_bauen(HostScheiben.new(_scheiben_werte(), _zaehl_uhr), LEERLAUF_FPS)
	_kern.offen = false
	_host._process(0.016)
	_host.takt_setzen(null)
	_host._process(0.016)
	assert_int(Engine.max_fps).is_equal(vorher)
	assert_int(_fps.lesen()).is_equal(LEERLAUF_FPS)


func test_scheibe_gemessen_je_iteration_mit_ereigniszahl_der_scheibe() -> void:
	# AC-B1: Zahl aus der Lesefunktion des Kerns.
	var scheiben: AufzeichnendeScheiben = AufzeichnendeScheiben.new(_scheiben_werte(), _zaehl_uhr)
	_host_bauen(scheiben, LEERLAUF_FPS)
	_kern.ereignisse = 7
	_host._process(0.016)
	_kern.ereignisse = 3
	_host._process(0.016)
	assert_int(scheiben.meldungen.size()).is_equal(2)
	assert_int(scheiben.meldungen[0].y).is_equal(7)
	assert_int(scheiben.meldungen[1].y).is_equal(3)
	assert_int(scheiben.meldungen[1].x).is_greater(0)


func test_ereignis_quelle_des_hosts_hat_vorrang_vor_dem_kern() -> void:
	# AC-B1
	var scheiben: AufzeichnendeScheiben = AufzeichnendeScheiben.new(_scheiben_werte(), _zaehl_uhr)
	_host_bauen(scheiben, LEERLAUF_FPS)
	_kern.ereignisse = 7
	_host.ereignis_quelle_setzen(func() -> int: return 11)
	_host._process(0.016)
	assert_int(scheiben.meldungen[0].y).is_equal(11)


func test_klasse_b_datei_traegt_die_drosselwerte_der_fixture() -> void:
	# AC-B1: assets/data/host/host_werte.json == tests/fixtures/host/drosselung_werte.json
	var echt: HostWerte = HostWerte.laden()
	var b: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DROSSEL_FIXTURE))["klasse_b"]
	assert_object(echt).is_not_null()
	assert_int(echt.drossel.fenster_s).is_equal(Ganzzahl.lesen(b["drossel_fenster_s"]).wert)
	assert_int(echt.drossel.faktor_pm).is_equal(Ganzzahl.lesen(b["drossel_faktor_pm"]).wert)
	assert_int(echt.drossel.deckel_us).is_equal(Ganzzahl.lesen(b["drossel_deckel_us"]).wert)


func test_klasse_b_datei_lehnt_ungueltige_werte_ab() -> void:
	# AC-B1 (Ladeweg) und AC-2 (sichere Spanne 0 oder 10 bis 60)
	assert_object(HostWerte.aus_text(_host_werte_text("5"))).is_null()
	assert_object(HostWerte.aus_text(_host_werte_text("61"))).is_null()
	assert_object(HostWerte.aus_text(_host_werte_text("10"))).is_not_null()
	assert_object(HostWerte.aus_text("kein json")).is_null()
	assert_object(HostWerte.aus_text("{\"klasse_b\": {\"leerlauf_takt_fps\": \"0\"}}")).is_null()


func _host_werte_text(leerlauf: String) -> String:
	return JSON.stringify({"klasse_b": {
		"drossel_fenster_s": "10", "drossel_faktor_pm": "1500", "drossel_deckel_us": "30000",
		"leerlauf_takt_fps": leerlauf}})
