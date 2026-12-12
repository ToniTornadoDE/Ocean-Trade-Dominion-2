## Prüft HostUhr (Host-Story 004; ADR-0003 §3): Sekunden ab UTC-Epoche, abgerundet,
## Zeitquelle austauschbar, keine Plausibilitätsprüfung.
extends GdUnitTestSuite

## Ersatz-Zeitquelle: liefert einen festen Wert, der sich setzen lässt.
class FesteQuelle extends RefCounted:
	var wert: float = 0.0

	func lesen() -> float:
		return wert


func _uhr_mit(wert: float) -> Array:
	var quelle: FesteQuelle = FesteQuelle.new()
	quelle.wert = wert
	var uhr: HostUhr = HostUhr.new(quelle.lesen)
	return [uhr, quelle]


func test_host_uhr_ist_uhr_port() -> void:
	var uhr: HostUhr = HostUhr.new()
	assert_bool(uhr is UhrPort).is_true()


func test_host_uhr_liefert_ganze_sekunden_als_int() -> void:
	var paar: Array = _uhr_mit(1700000000.0)
	var uhr: HostUhr = paar[0]
	var s: Variant = uhr.jetzt_s()
	assert_int(typeof(s)).is_equal(TYPE_INT)
	assert_int(s).is_equal(1700000000)


func test_host_uhr_rundet_ab_nie_auf_bei_x_999() -> void:
	var paar: Array = _uhr_mit(1700000000.999)
	var uhr: HostUhr = paar[0]
	assert_int(uhr.jetzt_s()).is_equal(1700000000)


func test_host_uhr_rundet_ab_bei_x_5_und_x_001() -> void:
	var paar: Array = _uhr_mit(1700000000.5)
	var uhr: HostUhr = paar[0]
	assert_int(uhr.jetzt_s()).is_equal(1700000000)
	var quelle: FesteQuelle = paar[1]
	quelle.wert = 1700000000.001
	assert_int(uhr.jetzt_s()).is_equal(1700000000)


func test_host_uhr_liest_quelle_bei_jedem_aufruf_neu() -> void:
	var paar: Array = _uhr_mit(100.0)
	var uhr: HostUhr = paar[0]
	var quelle: FesteQuelle = paar[1]
	assert_int(uhr.jetzt_s()).is_equal(100)
	quelle.wert = 205.7
	assert_int(uhr.jetzt_s()).is_equal(205)


func test_host_uhr_reicht_ruecksprung_unveraendert_durch() -> void:
	var paar: Array = _uhr_mit(2000.0)
	var uhr: HostUhr = paar[0]
	var quelle: FesteQuelle = paar[1]
	assert_int(uhr.jetzt_s()).is_equal(2000)
	quelle.wert = 1500.4
	assert_int(uhr.jetzt_s()).is_equal(1500)
	quelle.wert = -3.2
	assert_int(uhr.jetzt_s()).is_equal(-4)


func test_host_uhr_standardquelle_ist_systemzeit() -> void:
	# Nicht deterministisch im Wert, daher nur Klammer: vorher <= Uhr <= nachher.
	var uhr: HostUhr = HostUhr.new()
	var vorher: int = int(floor(Time.get_unix_time_from_system()))
	var s: int = uhr.jetzt_s()
	var nachher: int = int(floor(Time.get_unix_time_from_system()))
	assert_int(s).is_between(vorher, nachher)
	assert_int(s).is_greater(1700000000)
