## Prüft die Speicher-Sonde des Messbaus (Host-Story 019; ADR-0003 §1, ADR-0008 §7): zwei Zweige
## nach injizierter Plattform, Vergleich des Höchststands mit der Obergrenze, kein stiller Nullwert
## und Besitz der Sonde bei der Messbau-Steuerung. Der Gerätelauf (Heap-Wert im Web-Build) steht
## im Gerätebericht, nicht hier.
extends GdUnitTestSuite

const MIB: int = 1_048_576
const OBERGRENZE_MB: int = 512
const HOOK: String = "res://tools/web/heap_hook.js"
const FIXTURE: String = "res://tests/fixtures/host/scheiben_werte.json"
const HOST_SZENE: String = "res://src/host/host.tscn"


## Zählende Quelle mit fester Antwortfolge; die letzte Antwort bleibt stehen.
class Quelle extends RefCounted:
	var werte: Array[int] = []
	var aufrufe: int = 0

	func _init(w: Array[int]) -> void:
		werte = w

	func lesen() -> int:
		var i: int = mini(aufrufe, werte.size() - 1)
		aufrufe += 1
		return werte[i]


class FakeKarteSeams extends RefCounted:
	func zeichnen_erzwingen(_an: bool) -> void:
		pass


func _sonde(plattform: SpeicherSonde.Plattform, desktop: Quelle, web: Quelle) -> SpeicherSonde:
	return SpeicherSonde.new(plattform, desktop.lesen, web.lesen, OBERGRENZE_MB)


func test_ac1_desktop_liest_nur_die_desktop_quelle() -> void:
	var d: Quelle = Quelle.new([7 * MIB])
	var w: Quelle = Quelle.new([99 * MIB])
	var m: SpeicherSonde.Messung = _sonde(SpeicherSonde.Plattform.DESKTOP, d, w).messen()
	assert_int(m.byte).is_equal(7 * MIB)
	assert_int(d.aufrufe).is_equal(1)
	assert_int(w.aufrufe).is_equal(0)
	assert_bool(m.tragfaehig).is_true()


func test_ac1_web_liest_nur_die_web_quelle() -> void:
	var d: Quelle = Quelle.new([7 * MIB])
	var w: Quelle = Quelle.new([99 * MIB])
	var m: SpeicherSonde.Messung = _sonde(SpeicherSonde.Plattform.WEB, d, w).messen()
	assert_int(m.byte).is_equal(99 * MIB)
	assert_int(w.aufrufe).is_equal(1)
	assert_int(d.aufrufe).is_equal(0)


func test_ac1_echte_desktop_quelle_liefert_mehr_als_null() -> void:
	assert_int(SpeicherSonde.desktop_quelle().call()).is_greater(0)


func test_ac1_echte_web_quelle_ohne_hook_liefert_null() -> void:
	# Headless gibt es keine JavaScriptBridge-Seite; die Quelle darf nicht fehlschlagen, sondern meldet 0.
	assert_int(SpeicherSonde.web_quelle().call()).is_equal(0)


func test_ac1_laufzeit_waehlt_desktop_ohne_web_tag() -> void:
	var s: SpeicherSonde = SpeicherSonde.fuer_laufzeit(false, OBERGRENZE_MB)
	assert_int(s.plattform).is_equal(SpeicherSonde.Plattform.DESKTOP)
	var w: SpeicherSonde = SpeicherSonde.fuer_laufzeit(true, OBERGRENZE_MB)
	assert_int(w.plattform).is_equal(SpeicherSonde.Plattform.WEB)


func test_ac2_web_null_ist_nicht_tragfaehig_und_keine_null_als_wert() -> void:
	var d: Quelle = Quelle.new([1])
	var w: Quelle = Quelle.new([0])
	var m: SpeicherSonde.Messung = _sonde(SpeicherSonde.Plattform.WEB, d, w).messen()
	assert_bool(m.tragfaehig).is_false()
	assert_bool(m.ueberschritten).is_false()
	assert_str(m.befund).is_not_empty()


func test_ac2_negativer_wert_ist_nicht_tragfaehig() -> void:
	var m: SpeicherSonde.Messung = _sonde(SpeicherSonde.Plattform.WEB, Quelle.new([1]), Quelle.new([-5])).messen()
	assert_bool(m.tragfaehig).is_false()


func test_ac3_genau_an_der_obergrenze_ist_keine_ueberschreitung() -> void:
	var m: SpeicherSonde.Messung = _sonde(SpeicherSonde.Plattform.WEB, Quelle.new([1]), Quelle.new([OBERGRENZE_MB * MIB])).messen()
	assert_bool(m.ueberschritten).is_false()
	assert_bool(m.tragfaehig).is_true()


func test_ac3_ein_byte_ueber_der_obergrenze_ist_ueberschreitung() -> void:
	var m: SpeicherSonde.Messung = _sonde(SpeicherSonde.Plattform.WEB, Quelle.new([1]), Quelle.new([OBERGRENZE_MB * MIB + 1])).messen()
	assert_bool(m.ueberschritten).is_true()
	assert_int(m.obergrenze_mb).is_equal(OBERGRENZE_MB)


func test_ac3_hoechststand_faellt_nicht_wieder() -> void:
	var s: SpeicherSonde = _sonde(SpeicherSonde.Plattform.WEB, Quelle.new([1]), Quelle.new([600 * MIB, 100 * MIB]))
	s.messen()
	var m: SpeicherSonde.Messung = s.messen()
	assert_int(m.byte).is_equal(600 * MIB)
	assert_bool(m.ueberschritten).is_true()


func test_ac3_mb_wert_der_messung() -> void:
	var m: SpeicherSonde.Messung = _sonde(SpeicherSonde.Plattform.WEB, Quelle.new([1]), Quelle.new([3 * MIB + MIB / 2])).messen()
	assert_float(m.mb).is_equal(3.5)


func test_ac3_obergrenze_null_oder_negativ_ist_programmfehler_nicht_stilles_ueber() -> void:
	# Die Sonde klemmt nicht: sie nimmt mindestens 1 MiB als Obergrenze nicht an, sondern meldet im Befund.
	var s: SpeicherSonde = SpeicherSonde.new(SpeicherSonde.Plattform.WEB, Callable(), Quelle.new([1]).lesen, 0)
	assert_bool(s.obergrenze_gueltig()).is_false()


func test_ac2_hook_skript_vorhanden_und_nennt_den_lesepunkt() -> void:
	assert_bool(FileAccess.file_exists(HOOK)).is_true()
	var text: String = FileAccess.get_file_as_string(HOOK)
	assert_str(text).contains("WebAssembly.instantiate")
	assert_str(text).contains("WebAssembly.instantiateStreaming")
	assert_str(text).contains(SpeicherSonde.WEB_LESEPUNKT)
	assert_str(text).contains("byteLength")


func _eingaben() -> Host.Eingaben:
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var b: Dictionary = roh["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	var e: Host.Eingaben = Host.Eingaben.new()
	e.regeldaten_roh = RegeldatenVarianten.roh(RegeldatenVarianten.R1_M)
	e.darstellung_roh = RegeldatenVarianten.darstellung_roh()
	e.scheiben_werte = HostScheiben.Werte.aus_dictionary(d)
	e.speicher = FakeSpeicher.new()
	e.uhr_quelle = func() -> float: return 1_700_000_000
	e.karte_seams = FakeKarteSeams.new()
	return e


func test_ac4_messbau_steuerung_haelt_genau_eine_sonde() -> void:
	var e: Host.Eingaben = _eingaben()
	e.tag_quelle = func(name: StringName) -> bool: return name == &"messbau"
	var host: Host = auto_free(load(HOST_SZENE).instantiate())
	var ergebnis: Host.Ergebnis = host.starten(e)
	assert_str(String(ergebnis.fehler)).is_empty()
	assert_object(ergebnis.messbau_steuerung).is_not_null()
	assert_object(ergebnis.messbau_steuerung.speicher_sonde).is_not_null()
	assert_int(ergebnis.messbau_steuerung.speicher_sonde.plattform).is_equal(SpeicherSonde.Plattform.DESKTOP)


func test_ac4_spieler_preset_hat_keine_steuerung_und_keine_sonde() -> void:
	var e: Host.Eingaben = _eingaben()
	e.tag_quelle = func(_name: StringName) -> bool: return false
	var host: Host = auto_free(load(HOST_SZENE).instantiate())
	var ergebnis: Host.Ergebnis = host.starten(e)
	assert_str(String(ergebnis.fehler)).is_empty()
	assert_object(ergebnis.messbau_steuerung).is_null()


## Das Messbau-Preset trägt `heap_hook.js` unverändert als Head-Include (Story 019); die anderen Presets nicht.
func test_messbau_preset_traegt_den_heap_hook_als_head_include() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	assert_int(cfg.load("res://export_presets.cfg")).is_equal(OK)
	var hook: String = FileAccess.get_file_as_string(HOOK).rstrip("\n")
	for nr: int in 3:
		var name: String = str(cfg.get_value("preset.%d" % nr, "name"))
		var kopf: String = str(cfg.get_value("preset.%d.options" % nr, "html/head_include"))
		if name == "Messbau":
			assert_str(kopf).is_equal("<script>\n%s\n</script>" % hook)
		else:
			assert_str(kopf).is_equal("")
