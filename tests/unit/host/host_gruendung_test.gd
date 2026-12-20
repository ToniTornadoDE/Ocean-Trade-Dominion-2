## Prüft Gründung und Welt-Seed im Host (Host-Story 015; ADR-0003 Key Interfaces) und die einzige
## Fehlerhilfe mit `Eingaben.fehler_senke` (AC-B1, Entscheidung V1). Der Kern ist ein Double mit Aufruf-Protokoll.
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/host/scheiben_werte.json"
const SEED_MAX: int = 4294967295


## Kern-Double: schreibt `bild` und `welt_gruenden` in ein gemeinsames Protokoll.
class GruendungKern extends FakeHostKern:
	var protokoll: Array[String] = []
	var gruendungen: Array[Gruendung] = []
	var antwort: int = 1
	var ablauf: GruendungAblauf = null

	func bild() -> void:
		protokoll.append("bild")

	func welt_gruenden(gruendung: Gruendung) -> int:
		protokoll.append("welt_gruenden")
		gruendungen.append(gruendung)
		return antwort

	func gruendung_ablauf() -> GruendungAblauf:
		return ablauf


## Ablauf, dessen Offen-Zustand der Test setzt.
class OffenerAblauf extends GruendungAblauf:
	var offen: bool = true

	func _init() -> void:
		super._init(FakeSpeicher.new(), null, null, [], null, null, null, null, null, Callable())

	func laeuft() -> bool:
		return offen


class AnmeldeQuelle extends EigenabschnittQuelle:
	var _schluessel: StringName

	func _init(schluessel_: StringName) -> void:
		_schluessel = schluessel_

	func schluessel() -> StringName: return _schluessel
	func version() -> int: return 1
	func wert_lesen() -> Variant: return {}
	func migrieren(_von_version: int, wert: Variant) -> Variant: return wert
	func leer() -> Variant: return {}
	func neue_welt_wert() -> Variant: return {}
	func laden(_wert: Variant) -> void: pass


class AnmeldeNachweis extends NachweisPort:
	func naechste_grenze_s() -> int: return -1
	func fensterende_erreicht(_t_ende: int, _vor_log_index: int, _sichten: LesesichtRegister) -> void: pass
	func zielzeit_bestaetigt(_t_ziel: int) -> void: pass
	func zwischenstand_angelegt(_t_z: int, _eingriff_log_index: int, _sichten: LesesichtRegister) -> void: pass
	func kommando_angenommen(_kommando: Kommando, _log_index: int, _zeit: int, _wirkung: Wirkung, _sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
		return []
	func kontrolle_gestartet(_t_z: int, _ohne_eingriff: int, _versuch: int) -> void: pass

	func besuch_begonnen(_spielzeit_s: int) -> void: pass

	func kontrolle_am_halt(_t_z: int, _ohne_eingriff: int, _t_ende: int, _sichten: LesesichtRegister) -> void: pass
	func kontrolle_nicht_ermittelt(_t_z: int, _ohne_eingriff: int, _grund: StringName) -> void: pass
	func zuruecksetzen(_fensterdaten: Variant) -> void: pass
	func fensterdaten_lesen() -> Variant: return null


var _kern: GruendungKern
var _host: Host
var _bytes: PackedByteArray = PackedByteArray([0, 0, 0, 0])
var _meldungen: Array[StringName] = []
var _uhr_us: int = 0


func _zaehl_uhr() -> int:
	_uhr_us += 16667
	return _uhr_us


func _werte() -> HostScheiben.Werte:
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var b: Dictionary = roh["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	return HostScheiben.Werte.aus_dictionary(d)


func _quelle() -> PackedByteArray:
	return _bytes


func _senke(art: StringName) -> void:
	_meldungen.append(art)


func before_test() -> void:
	_uhr_us = 0
	_bytes = PackedByteArray([0, 0, 0, 0])
	_meldungen = []
	_kern = GruendungKern.new()
	_kern.scheiben = HostScheiben.new(_werte(), _zaehl_uhr)
	_host = auto_free(Host.new())
	_host.verdrahten(_kern, _kern.scheiben)
	_host._zufall_quelle = _quelle


func _eingaben() -> Host.Eingaben:
	var e: Host.Eingaben = Host.Eingaben.new()
	e.regeldaten_roh = RegeldatenVarianten.roh(RegeldatenVarianten.R1_M)
	e.darstellung_roh = RegeldatenVarianten.darstellung_roh()
	e.scheiben_werte = _werte()
	e.speicher = FakeSpeicher.new()
	e.uhr_quelle = func() -> float: return 1_700_000_000.0
	e.tag_quelle = func(_n: StringName) -> bool: return false
	e.fehler_senke = _senke
	return e


func test_bestaetigen_liefert_true_und_zweiter_aufruf_davor_false() -> void:
	# AC-1
	assert_bool(_host.gruendung_bestaetigen("Reederei", &"rot", 3)).is_true()
	assert_bool(_host.gruendung_bestaetigen("Andere", &"blau", 4)).is_false()
	_host._process(0.016)
	assert_int(_kern.gruendungen.size()).is_equal(1)
	assert_str(_kern.gruendungen[0].name).is_equal("Reederei")
	assert_int(_kern.gruendungen[0].heimathafen).is_equal(3)


func test_bestaetigen_waehrend_offener_gruendung_liefert_false() -> void:
	# AC-1
	_kern.ablauf = OffenerAblauf.new()
	_host.gruendung_bestaetigen("Reederei", &"rot", 3)
	_host._process(0.016)
	assert_bool(_host.gruendung_bestaetigen("Zweite", &"rot", 1)).is_false()
	(_kern.ablauf as OffenerAblauf).offen = false
	_host._process(0.016)
	assert_bool(_host.gruendung_bestaetigen("Zweite", &"rot", 1)).is_true()


func test_bestaetigen_ohne_verdrahtung_liefert_false() -> void:
	# AC-1 (Randfall)
	var leer: Host = auto_free(Host.new())
	assert_bool(leer.gruendung_bestaetigen("X", &"rot", 1)).is_false()


func test_welt_gruenden_laeuft_zu_beginn_des_naechsten_process_vor_bild() -> void:
	# AC-2
	_host.gruendung_bestaetigen("Reederei", &"rot", 3)
	assert_array(_kern.protokoll).is_empty()
	_host._process(0.016)
	_host._process(0.016)
	assert_array(_kern.protokoll).is_equal(["welt_gruenden", "bild", "bild"])


func test_seed_stammt_aus_der_injizierten_quelle() -> void:
	# AC-2
	_bytes = PackedByteArray([0x01, 0x02, 0x03, 0x04])
	_host.gruendung_bestaetigen("Reederei", &"rot", 3)
	_host._process(0.016)
	assert_int(_kern.gruendungen[0].welt_seed).is_equal(0x01020304)


func test_seed_aus_null_bytes_ist_null() -> void:
	# AC-3
	_host.gruendung_bestaetigen("Reederei", &"rot", 3)
	_host._process(0.016)
	assert_int(_kern.gruendungen[0].welt_seed).is_equal(0)


func test_seed_aus_ff_bytes_ist_2_hoch_32_minus_1() -> void:
	# AC-3
	_bytes = PackedByteArray([0xFF, 0xFF, 0xFF, 0xFF])
	_host.gruendung_bestaetigen("Reederei", &"rot", 3)
	_host._process(0.016)
	assert_int(_kern.gruendungen[0].welt_seed).is_equal(SEED_MAX)


func test_standardquelle_liefert_seed_im_bereich() -> void:
	# AC-3 (echte Quelle Crypto)
	_host._zufall_quelle = Callable()
	_host.gruendung_bestaetigen("Reederei", &"rot", 3)
	_host._process(0.016)
	assert_int(_kern.gruendungen[0].welt_seed).is_between(0, SEED_MAX)


func test_hauptschleife_laeuft_waehrend_der_gruendung_weiter() -> void:
	# AC-4
	_kern.ablauf = OffenerAblauf.new()
	_host.gruendung_bestaetigen("Reederei", &"rot", 3)
	for i: int in 3:
		_host._process(0.016)
	assert_int(_kern.protokoll.count("bild")).is_equal(3)


func test_kern_antwort_minus_eins_gibt_die_gruendung_wieder_frei() -> void:
	# AC-1 (Randfall): lehnt der Kern ab, bleibt der Host nicht gesperrt.
	_kern.antwort = -1
	_host.gruendung_bestaetigen("Reederei", &"rot", 3)
	_host._process(0.016)
	assert_bool(_host.gruendung_bestaetigen("Neu", &"rot", 3)).is_true()


func test_fehler_daten_wird_einmal_gemeldet() -> void:
	# AC-B1
	var e: Host.Eingaben = _eingaben()
	e.regeldaten_roh = "kein json"
	var erg: Host.Ergebnis = (auto_free(Host.new()) as Host).starten(e)
	assert_str(String(erg.fehler)).is_equal(String(Host.FEHLER_DATEN))
	assert_array(_meldungen).is_equal([Host.FEHLER_DATEN])


func test_fehler_tags_wird_einmal_gemeldet() -> void:
	# AC-B1
	var e: Host.Eingaben = _eingaben()
	e.tag_quelle = func(n: StringName) -> bool: return n == &"testbau" or n == &"messbau"
	var erg: Host.Ergebnis = (auto_free(Host.new()) as Host).starten(e)
	assert_str(String(erg.fehler)).is_equal(String(Host.FEHLER_TAGS))
	assert_array(_meldungen).is_equal([Host.FEHLER_TAGS])


func test_fehler_scheiben_wird_einmal_gemeldet() -> void:
	# AC-B1
	var e: Host.Eingaben = _eingaben()
	e.scheiben_werte = null
	var erg: Host.Ergebnis = (auto_free(Host.new()) as Host).starten(e)
	assert_str(String(erg.fehler)).is_equal(String(Host.FEHLER_SCHEIBEN))
	assert_array(_meldungen).is_equal([Host.FEHLER_SCHEIBEN])


func test_fehler_host_werte_wird_einmal_gemeldet() -> void:
	# AC-B1
	var e: Host.Eingaben = _eingaben()
	e.host_werte_roh = "kein json"
	var erg: Host.Ergebnis = (auto_free(Host.new()) as Host).starten(e)
	assert_str(String(erg.fehler)).is_equal(String(Host.FEHLER_HOST_WERTE))
	assert_array(_meldungen).is_equal([Host.FEHLER_HOST_WERTE])


func test_fehler_anmeldung_wird_einmal_gemeldet_und_e_bleibt_null() -> void:
	# AC-B1: der Kern ist gebaut, trotzdem erreicht der Startfehler seinen FehlerPort nicht.
	var e: Host.Eingaben = _eingaben()
	e.einstieg_quelle = AnmeldeQuelle.new(&"einstieg")
	e.messung_quelle = AnmeldeQuelle.new(&"einstieg")
	var erg: Host.Ergebnis = (auto_free(Host.new()) as Host).starten(e)
	assert_str(String(erg.fehler)).is_equal(String(Host.FEHLER_ANMELDUNG))
	assert_array(_meldungen).is_equal([Host.FEHLER_ANMELDUNG])
	assert_object(erg.kern).is_not_null()
	assert_int(erg.kern.fehler_wert()).is_equal(0)


func test_fehler_nachweis_wird_einmal_gemeldet() -> void:
	# AC-B1
	var e: Host.Eingaben = _eingaben()
	e.nachweis = AnmeldeNachweis.new()
	var host: Host = auto_free(Host.new())
	var erg: Host.Ergebnis = host.starten(e)
	assert_array(_meldungen).is_empty()
	assert_bool(host.nachweis_anmelden(erg, AnmeldeNachweis.new())).is_false()
	assert_array(_meldungen).is_equal([Host.FEHLER_NACHWEIS])
	assert_int(erg.kern.fehler_wert()).is_equal(0)


func test_gelungener_start_ruft_die_senke_nicht() -> void:
	# AC-B1
	var erg: Host.Ergebnis = (auto_free(Host.new()) as Host).starten(_eingaben())
	assert_str(String(erg.fehler)).is_equal("")
	assert_array(_meldungen).is_empty()


func test_gruendung_fehlerweg_ist_rueckgabewert_ohne_ergebnis_fehler_und_senke() -> void:
	# AC-B1
	_host.gruendung_bestaetigen("A", &"rot", 1)
	assert_bool(_host.gruendung_bestaetigen("B", &"rot", 1)).is_false()
	assert_array(_meldungen).is_empty()
