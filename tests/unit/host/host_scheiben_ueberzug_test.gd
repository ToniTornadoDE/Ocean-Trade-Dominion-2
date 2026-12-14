## Prüft die Überzugsregel von HostScheiben (Host-Story 007; ADR-0003 §4).
## Soll-Takt 16 667, reserve_us 2 000: "zu langsam" heißt Median über 18 667.
## Der Zustand ändert sich nur durch gemeldete Bildabstände, nie durch eine Uhr.
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/host/scheiben_werte.json"
const SOLL_US: int = 16667
const LANGSAM_US: int = 19000

var _roh: Dictionary = {}


func before_test() -> void:
	_roh = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))


func _werte(aenderungen: Dictionary = {}) -> Dictionary:
	var aus: Dictionary = {}
	var b: Dictionary = _roh["klasse_b"]
	for schluessel: String in b:
		aus[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	for schluessel: Variant in aenderungen:
		aus[schluessel] = aenderungen[schluessel]
	return aus


func _scheiben(quelle: Callable = Callable()) -> HostScheiben:
	return HostScheiben.new(HostScheiben.Werte.aus_dictionary(_werte()), quelle)


func _fenster(scheiben: HostScheiben, us: int, anzahl: int = 60) -> void:
	for i: int in anzahl:
		scheiben.abstand_melden(us)


func test_zu_langsames_fenster_senkt_je_auswertung_um_reserve() -> void:
	# AC-1: Formel bei 19 000 ist 10 000 (Deckel); je Fenster 2 000 weniger.
	var s: HostScheiben = _scheiben()
	_fenster(s, LANGSAM_US)
	assert_int(s.ueberzug_stufen()).is_equal(1)
	assert_int(s.budget_us()).is_equal(8000)
	_fenster(s, LANGSAM_US)
	assert_int(s.budget_us()).is_equal(6000)


func test_absenkung_stoppt_bei_budget_min() -> void:
	# AC-1: nie unter budget_min_us, auch nach vielen Fenstern; die Stufe wächst nicht weiter.
	var s: HostScheiben = _scheiben()
	for i: int in 10:
		_fenster(s, LANGSAM_US)
	assert_int(s.budget_us()).is_equal(2000)
	assert_int(s.ueberzug_stufen()).is_equal(4)


func test_schwelle_ist_streng_groesser_soll_plus_reserve() -> void:
	# AC-1: Median genau 18 667 senkt nicht, 18 668 senkt.
	var s: HostScheiben = _scheiben()
	_fenster(s, SOLL_US + 2000)
	assert_int(s.ueberzug_stufen()).is_equal(0)
	_fenster(s, SOLL_US + 2001)
	assert_int(s.ueberzug_stufen()).is_equal(1)


func test_entscheidend_ist_der_median_nicht_der_mittelwert() -> void:
	# AC-1: 29 Ausreißer und 31 Sollwerte senken nicht; 31 langsame und 29 Sollwerte senken.
	var s: HostScheiben = _scheiben()
	_fenster(s, 100000, 29)
	_fenster(s, SOLL_US, 31)
	assert_int(s.ueberzug_stufen()).is_equal(0)
	var t: HostScheiben = _scheiben()
	_fenster(t, SOLL_US, 29)
	_fenster(t, 100000, 31)
	assert_int(t.ueberzug_stufen()).is_equal(1)


func test_auswertung_erst_nach_60_abstaenden() -> void:
	# AC-1: einmal je 60 Bilder, nicht je Bild.
	var s: HostScheiben = _scheiben()
	_fenster(s, LANGSAM_US, 59)
	assert_int(s.ueberzug_stufen()).is_equal(0)
	s.abstand_melden(LANGSAM_US)
	assert_int(s.ueberzug_stufen()).is_equal(1)


func test_haltendes_fenster_hebt_stufenweise_zurueck_nie_ueber_die_formel() -> void:
	# AC-2: Formel bei Soll-Takt 8 667; Stufe 4 -> 3 -> 2 -> 1 -> 0, danach bleibt es bei 8 667.
	var s: HostScheiben = _scheiben()
	for i: int in 4:
		_fenster(s, LANGSAM_US)
	assert_int(s.budget_us()).is_equal(2000)
	_fenster(s, SOLL_US)
	assert_int(s.budget_us()).is_equal(8667 - 3 * 2000)
	_fenster(s, SOLL_US)
	assert_int(s.budget_us()).is_equal(8667 - 2 * 2000)
	_fenster(s, SOLL_US)
	_fenster(s, SOLL_US)
	assert_int(s.ueberzug_stufen()).is_equal(0)
	assert_int(s.budget_us()).is_equal(8667)
	_fenster(s, SOLL_US)
	assert_int(s.budget_us()).is_equal(8667)


func test_reserve_unter_1000_wird_beim_laden_abgelehnt() -> void:
	# AC-3: 999 abgelehnt, 1 000 angenommen.
	assert_object(HostScheiben.Werte.aus_dictionary(_werte({&"reserve_us": 999}))).is_null()
	var ok: HostScheiben.Werte = HostScheiben.Werte.aus_dictionary(_werte({&"reserve_us": 1000}))
	assert_object(ok).is_not_null()
	assert_int(ok.reserve_us).is_equal(1000)


func test_zustand_aendert_sich_nur_ueber_abstaende_nicht_ueber_eine_uhr() -> void:
	# AC-4: die Zeitquelle wird für die Regel nie gelesen; gleiche Abstände ergeben gleichen Zustand.
	var aufrufe: Array[int] = [0]
	var s: HostScheiben = _scheiben(func() -> int:
		aufrufe[0] += 1
		return 0)
	_fenster(s, LANGSAM_US, 120)
	var t: HostScheiben = _scheiben()
	_fenster(t, LANGSAM_US, 120)
	assert_int(aufrufe[0]).is_equal(0)
	assert_int(s.ueberzug_stufen()).is_equal(2)
	assert_int(s.budget_us()).is_equal(t.budget_us())
