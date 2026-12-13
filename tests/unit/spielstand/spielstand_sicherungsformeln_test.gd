## Prüft die Sicherungsformeln (Spielstand-Story 011, AC-07, AC-08, AC-10, AC-12).
## Schwellen liest jeder Test aus der Datendatei.
extends GdUnitTestSuite

const DATEI: String = "res://assets/data/spielstand/spielstand_werte.json"

var _takt: int = 0
var _max: int = 0
var _frist: int = 0


func before_test() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	_takt = int(d["platz_takt_s"])
	_max = int(d["journal_platz_max"])
	_frist = int(d["platz_frist_ms"])


func _faellig(sekunden: int, journal: int, sichtbar: bool = true, live: bool = true,
		offen: bool = false, schreibt: bool = false) -> bool:
	return SicherungRegeln.platz_faellig(sichtbar, live, offen, schreibt, sekunden, 0, _takt, journal, _max)


func test_datendatei_hat_die_festen_werte() -> void:
	assert_int(_takt).is_equal(120)
	assert_int(_max).is_equal(8)
	assert_int(_frist).is_equal(5000)


func test_platz_faellig_takt_und_journal() -> void:
	# AC-07
	assert_bool(_faellig(130, 3)).is_true()
	assert_bool(_faellig(20, _max)).is_true()
	assert_bool(_faellig(20, 3)).is_false()
	assert_bool(_faellig(_takt - 1, _max - 1)).is_false()
	assert_bool(_faellig(_takt, 0)).is_true()


func test_platz_faellig_sperrbedingungen() -> void:
	# AC-07
	assert_bool(_faellig(130, _max, false)).is_false()
	assert_bool(_faellig(130, _max, true, false)).is_false()
	assert_bool(_faellig(130, _max, true, true, true)).is_false()
	assert_bool(_faellig(130, _max, true, true, false, true)).is_false()


func test_uhrsprung_zurueck_zieht_platz_ok_nach() -> void:
	# AC-08
	var uhr: FakeUhr = FakeUhr.new(10000)
	var t_ok: int = uhr.jetzt_s()
	uhr.setzen(9000)
	t_ok = SicherungRegeln.platz_ok_nachziehen(t_ok, uhr.jetzt_s())
	assert_int(t_ok).is_equal(9000)
	uhr.setzen(9000 + _takt - 1)
	assert_bool(SicherungRegeln.platz_faellig(true, true, false, false, uhr.jetzt_s(), t_ok, _takt, 0, _max)).is_false()
	uhr.setzen(9000 + _takt)
	assert_bool(SicherungRegeln.platz_faellig(true, true, false, false, uhr.jetzt_s(), t_ok, _takt, 0, _max)).is_true()


func test_uhrsprung_zurueck_ohne_nachziehen_loest_nur_das_journal_aus() -> void:
	# AC-08 (max(0, ...))
	assert_bool(SicherungRegeln.platz_faellig(true, true, false, false, 9000, 10000, _takt, 0, _max)).is_false()
	assert_bool(SicherungRegeln.platz_faellig(true, true, false, false, 9000, 10000, _takt, _max, _max)).is_true()


func test_frist_zaehlt_nur_sichtbare_zeit() -> void:
	# AC-10: Zähler wächst nur bei sichtbarem Tab (Fake-Sichtbarkeit V).
	var sicht: Array[bool] = [true]
	var v: FakeSichtbarkeit = FakeSichtbarkeit.new(func(s: bool) -> void: sicht[0] = s)
	var t_sichtbar_ms: int = 0
	var t_start_ms: int = 0
	t_sichtbar_ms += _frist - 1
	assert_bool(SicherungRegeln.platz_frist_abgelaufen(true, t_sichtbar_ms, t_start_ms, _frist)).is_false()
	t_sichtbar_ms += 1
	assert_bool(SicherungRegeln.platz_frist_abgelaufen(true, t_sichtbar_ms, t_start_ms, _frist)).is_true()

	var t2: int = 0
	v.versteckt_melden()
	if sicht[0]:
		t2 += 60000
	assert_int(t2).is_equal(0)
	assert_bool(SicherungRegeln.platz_frist_abgelaufen(true, t2, 0, _frist)).is_false()
	# Ohne offenes Schreiben nie abgelaufen.
	assert_bool(SicherungRegeln.platz_frist_abgelaufen(false, _frist * 2, 0, _frist)).is_false()


func test_platzwahl_niedrigere_nummer_und_neue_nummer() -> void:
	# AC-12
	var a: Array[int] = [7, 8]
	assert_int(SicherungRegeln.platz_waehlen(a)).is_equal(0)
	assert_int(SicherungRegeln.naechste_nummer(a)).is_equal(9)
	var b: Array[int] = [SicherungRegeln.UNGUELTIG, 5]
	assert_int(SicherungRegeln.platz_waehlen(b)).is_equal(0)
	assert_int(SicherungRegeln.naechste_nummer(b)).is_equal(6)
	var c: Array[int] = [5, SicherungRegeln.UNGUELTIG]
	assert_int(SicherungRegeln.platz_waehlen(c)).is_equal(1)
	var d: Array[int] = [9, 8]
	assert_int(SicherungRegeln.platz_waehlen(d)).is_equal(1)
