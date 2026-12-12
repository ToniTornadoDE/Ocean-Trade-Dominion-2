## Prüft HostEingaenge (Host-Story 005; TR-messung-002, ADR-0003 §2): Zeitzonen-Versatz aus der
## JS-Quelle (Vorzeichen umgekehrt, Sekunden), Rückfall 0, Build-Kennung höchstens 32 Byte,
## beide Quellen injizierbar. Kein Browser, keine Projekteinstellung nötig.
extends GdUnitTestSuite

const MAX_BYTE: int = 32

## Ersatzquelle: liefert einen vom Test gesetzten Wert und zählt Aufrufe.
class Quelle extends RefCounted:
	var wert: Variant = null
	var aufrufe: int = 0

	func lesen() -> Variant:
		aufrufe += 1
		return wert


func _quelle(wert: Variant) -> Quelle:
	var q: Quelle = Quelle.new()
	q.wert = wert
	return q


func _versatz(wert: Variant) -> int:
	var q: Quelle = _quelle(wert)
	return HostEingaenge.new(q.lesen).zeitzone_versatz_s()


func _kennung(wert: Variant) -> String:
	var q: Quelle = _quelle(wert)
	return HostEingaenge.new(Callable(), q.lesen).build_kennung()


# --- AC-1: Versatz, Vorzeichen umgekehrt ---

func test_versatz_plus_120_min_ergibt_minus_7200_s() -> void:
	assert_int(_versatz(120)).is_equal(-7200)


func test_versatz_minus_60_min_ergibt_plus_3600_s() -> void:
	assert_int(_versatz(-60)).is_equal(3600)


func test_versatz_float_aus_js_wird_akzeptiert() -> void:
	assert_int(_versatz(-60.0)).is_equal(3600)


func test_versatz_null_minuten_ist_null() -> void:
	assert_int(_versatz(0)).is_equal(0)


func test_versatz_liest_quelle_bei_jedem_aufruf() -> void:
	var q: Quelle = _quelle(120)
	var e: HostEingaenge = HostEingaenge.new(q.lesen)
	assert_int(e.zeitzone_versatz_s()).is_equal(-7200)
	q.wert = -60
	assert_int(e.zeitzone_versatz_s()).is_equal(3600)
	assert_int(q.aufrufe).is_equal(2)


# --- AC-2: fehlender Wert oder Unsinn gilt 0 ---

func test_versatz_null_wert_ist_0() -> void:
	assert_int(_versatz(null)).is_equal(0)


func test_versatz_text_ist_0() -> void:
	assert_int(_versatz("abc")).is_equal(0)


func test_versatz_nan_und_inf_sind_0() -> void:
	assert_int(_versatz(NAN)).is_equal(0)
	assert_int(_versatz(INF)).is_equal(0)


func test_versatz_ausserhalb_24_stunden_ist_0() -> void:
	assert_int(_versatz(1441)).is_equal(0)
	assert_int(_versatz(-1441)).is_equal(0)


func test_versatz_ohne_quelle_im_headless_lauf_ist_0() -> void:
	# Standardquelle: ausserhalb des Webs gibt es keine JS-Quelle, es gilt 0.
	assert_int(HostEingaenge.new().zeitzone_versatz_s()).is_equal(0)


# --- AC-3: Build-Kennung ---

func test_kennung_wird_durchgereicht() -> void:
	assert_str(_kennung("a1b2c3d-20261213")).is_equal("a1b2c3d-20261213")


func test_kennung_genau_32_byte_ist_erlaubt() -> void:
	var k: String = "x".repeat(MAX_BYTE)
	assert_str(_kennung(k)).is_equal(k)


func test_kennung_ueber_32_byte_ist_leer() -> void:
	assert_str(_kennung("x".repeat(MAX_BYTE + 1))).is_equal("")


func test_kennung_zaehlt_utf8_bytes_nicht_zeichen() -> void:
	# 17 Zeichen "ä" = 34 Byte, aber nur 17 Zeichen.
	assert_str(_kennung("ä".repeat(17))).is_equal("")


func test_kennung_fehlt_ist_leer() -> void:
	assert_str(_kennung(null)).is_equal("")
	assert_str(_kennung("")).is_equal("")
	assert_str(_kennung(42)).is_equal("")


func test_kennung_standardquelle_liefert_text_hoechstens_32_byte() -> void:
	# Im Repo ist die Einstellung nicht gesetzt: leerer Text; sonst gilt die Obergrenze.
	var k: String = HostEingaenge.new().build_kennung()
	assert_int(k.to_utf8_buffer().size()).is_less_equal(MAX_BYTE)


func test_kennung_schluessel_passt_zu_story_003() -> void:
	assert_str(HostEingaenge.KENNUNG_SCHLUESSEL).is_equal("linienwerk/build_kennung")


# --- AC-4: Quellen injizierbar ---

func test_beide_quellen_sind_injizierbar() -> void:
	var v: Quelle = _quelle(-120)
	var k: Quelle = _quelle("abcdef0-20261213")
	var e: HostEingaenge = HostEingaenge.new(v.lesen, k.lesen)
	assert_int(e.zeitzone_versatz_s()).is_equal(7200)
	assert_str(e.build_kennung()).is_equal("abcdef0-20261213")
	assert_int(v.aufrufe).is_equal(1)
	assert_int(k.aufrufe).is_equal(1)
