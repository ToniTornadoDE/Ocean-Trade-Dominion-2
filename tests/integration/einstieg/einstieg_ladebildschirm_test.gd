## Prüft den Ladebildschirm in der Hauptszene (einstieg/003, AC-1 und AC-2; GDD Einstieg AC-1): Der Host hängt ihn
## vor dem Ladebeginn an, er steht, solange der Spielstand kein Ergebnis meldet, und endet mit dem Ergebnis.
## Der Adapter öffnet erst, wenn der Test es erlaubt; so steht das Ergebnis aus wie im Web-Build mit langsamem Speicher.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"


## Adapter, der das Beanspruchen (erster Auftrag der Ladepipeline) zurückhält, bis [method freigeben] läuft.
class VerzoegerterAdapter extends FakeAdapter:
	var _offen_id: int = -1
	var _marke: bool = false

	func beanspruchen(auftrag_id: int, ersetzen_marke: bool) -> void:
		_offen_id = auftrag_id
		_marke = ersetzen_marke

	func wartet() -> bool:
		return _offen_id >= 0

	func freigeben() -> void:
		var id: int = _offen_id
		_offen_id = -1
		super.beanspruchen(id, _marke)


var _adapter: VerzoegerterAdapter = null
var _codes: Array[StringName] = []
var _uhr_us: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_adapter = VerzoegerterAdapter.new()
	_codes = []
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _hauptszene(ladebildschirm_roh: String = "<standard>", regeldaten_roh: String = "<standard>") -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return 1_700_000_000
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		if regeldaten_roh != "<standard>":
			e.regeldaten_roh = regeldaten_roh
		if ladebildschirm_roh != "<standard>":
			e.ladebildschirm_roh = ladebildschirm_roh
		e.speicher.geladen.connect(func(le: LadeErgebnis) -> void: _codes.append(le.code))
	add_child(host)
	return auto_free(host)


# AC-1: Beim Start steht der Ladebildschirm mit „Ocean Trade Dominion“, solange kein Ergebnis kam.
func test_ac1_ladebildschirm_steht_bis_zum_ergebnis_und_ist_ein_kind_des_hosts() -> void:
	var host: Host = _hauptszene()
	var bild: Ladebildschirm = host.start_ergebnis().ladebildschirm
	assert_object(bild).is_not_null()
	assert_object(bild.get_parent()).is_same(host)
	assert_bool(_adapter.wartet()).is_true()
	assert_int(_codes.size()).is_equal(0)
	assert_bool(bild.visible).is_true()
	assert_str(bild.schriftzug().text).is_equal("Ocean Trade Dominion")
	await get_tree().process_frame
	await get_tree().process_frame
	assert_bool(bild.visible).is_true()
	assert_bool(bild.ist_beendet()).is_false()


# AC-2: Kommt das Ergebnis, endet der Ladebildschirm im selben Bild; ein Ergebnis kommt genau einmal.
func test_ac2_ladebildschirm_endet_mit_dem_ladeergebnis() -> void:
	var host: Host = _hauptszene()
	var bild: Ladebildschirm = host.start_ergebnis().ladebildschirm
	_adapter.freigeben()
	assert_int(_codes.size()).is_equal(1)
	assert_bool(bild.ist_beendet()).is_true()
	assert_bool(bild.visible).is_false()
	await get_tree().process_frame
	assert_bool(is_instance_valid(bild)).is_false()


# Fehlt die Datei der Darstellungsdaten, ist es ein Startfehler "Datei fehlt" ohne Ladebeginn.
func test_fehlende_ladebildschirm_datei_ist_ein_startfehler() -> void:
	var host: Host = _hauptszene("")
	assert_str(String(host.start_ergebnis().fehler)).is_equal(String(Host.FEHLER_DATEI_FEHLT))
	assert_str(host.start_ergebnis().fehler_grund).contains("ladebildschirm.json")


# Ungültige Darstellungsdaten: eigener Startfehler, Ladebeginn bleibt aus.
func test_ungueltige_ladebildschirm_datei_ist_ein_startfehler() -> void:
	var host: Host = _hauptszene("{}")
	assert_str(String(host.start_ergebnis().fehler)).is_equal(String(Host.FEHLER_LADEBILDSCHIRM))
	assert_object(host.start_ergebnis().ladebildschirm).is_null()
	assert_bool(host.start_ergebnis().laden_gestartet).is_false()


# Ein anderer Startfehler (beschädigte Regeldaten): kein Ladebildschirm, der ewig steht, und genau eine Meldung.
func test_anderer_startfehler_haengt_keinen_ladebildschirm_an() -> void:
	var arten: Array[StringName] = []
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return 1_700_000_000
		e.scheiben_zeit = func() -> int: return 1000
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		e.regeldaten_roh = "{}"
		e.fehler_senke = func(art: StringName) -> void: arten.append(art)
	add_child(host)
	auto_free(host)
	var erg: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(erg.fehler)).is_not_empty()
	assert_object(erg.ladebildschirm).is_null()
	for k: Node in host.get_children():
		assert_bool(k is Ladebildschirm).is_false()
	assert_int(arten.size()).is_equal(1)
	assert_array(arten).is_equal([erg.fehler])
