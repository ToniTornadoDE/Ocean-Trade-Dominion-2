## Zeitraffer Story 002: gezeigte Zeit nach F2 (AC-5), Halt des Läufers und Warte-Hinweis (AC-7),
## 64-Bit-Produkt `abw_s · e_ms` (TR-zeitraffer-004). Liest die echte Regeldatei des Zeitraffers;
## Wanduhr und `t_fertig` kommen aus Testdoubles.
extends GdUnitTestSuite

const PFAD: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
## `besuch_pause_s` aus `assets/data/regeldaten/kern_klasse_b.json` (Kern, Klasse B).
const BESUCH_PAUSE_S: int = 300
## Spielzeit des geladenen Stands; ungleich 0, damit ein fehlendes `t0` auffällt.
const T0: int = 100000
## Abwesenheit aus AC-5 und AC-7 (14 h); über `lauf_voll_s`, also `lauf_ms` 5 000.
const ABW_S: int = 50400
## Bildzeit der Testläufe in ms (60 Bilder je Sekunde, gerundet).
const BILD_MS: int = 16


## Fake-Kern: meldet das Ende der letzten fertigen Scheibe nach Vorgabe des Tests.
class FakeKern:
	var t_fertig_s: int = 0

	func t_fertig() -> int:
		return t_fertig_s


var _uhr_ms: int = 0
var _kern: FakeKern
var _fehler: Fehlerzaehler


func before_test() -> void:
	_uhr_ms = 0
	_kern = FakeKern.new()
	_fehler = Fehlerzaehler.new()


func _uhr() -> int:
	return _uhr_ms


func _gestartet(abw_s: int, t_fertig_s: int) -> LaufUhr:
	var regeln: ZeitrafferRegeln = ZeitrafferRegeln.aus_text(FileAccess.get_file_as_string(PFAD), BESUCH_PAUSE_S)
	assert_object(regeln).is_not_null()
	_kern.t_fertig_s = t_fertig_s
	var uhr: LaufUhr = LaufUhr.new(regeln, _fehler, _uhr, _kern.t_fertig)
	uhr.starten(T0, abw_s)
	return uhr


## Stellt die Wanduhr auf [param ms] und rechnet ein Bild.
func _bild_bei(uhr: LaufUhr, ms: int) -> void:
	_uhr_ms = ms
	uhr.bild()


## Rechnet Bilder zu je [constant BILD_MS], bis die Uhr wartet; liefert den Uhrstand des ersten Halt-Bilds.
func _bis_halt(uhr: LaufUhr) -> int:
	for _i: int in 400:
		_bild_bei(uhr, _uhr_ms + BILD_MS)
		if uhr.wartet():
			return _uhr_ms
	fail("Die Lauf-Uhr hat nie gehalten.")
	return -1


# AC-5: F2 mit sofort fertigem Kern.
func test_ac5_bei_e_ms_2750_zeigt_t0_plus_27720() -> void:
	var uhr: LaufUhr = _gestartet(ABW_S, T0 + ABW_S)
	_bild_bei(uhr, 2750)
	assert_int(uhr.e_ms()).is_equal(2750)
	assert_int(uhr.t_lauf()).is_equal(T0 + 27720)
	assert_bool(uhr.wartet()).is_false()
	assert_int(_fehler.wert).is_equal(0)


func test_ac5_bei_e_ms_5000_zeigt_die_zielzeit() -> void:
	var uhr: LaufUhr = _gestartet(ABW_S, T0 + ABW_S)
	_bild_bei(uhr, 2750)
	_bild_bei(uhr, 5000)
	assert_int(uhr.e_ms()).is_equal(5000)
	assert_int(uhr.t_lauf()).is_equal(T0 + ABW_S)


func test_ac5_ueber_lauf_ms_hinaus_bleibt_die_uhr_auf_der_zielzeit() -> void:
	var uhr: LaufUhr = _gestartet(ABW_S, T0 + ABW_S)
	_bild_bei(uhr, 5000)
	_bild_bei(uhr, 5016)
	assert_int(uhr.e_ms()).is_equal(5000)
	assert_int(uhr.t_lauf()).is_equal(T0 + ABW_S)
	assert_bool(uhr.wartet()).is_false()


func test_vor_dem_ersten_bild_zeigt_t0() -> void:
	var uhr: LaufUhr = _gestartet(ABW_S, T0 + ABW_S)
	assert_int(uhr.e_ms()).is_equal(0)
	assert_int(uhr.t_lauf()).is_equal(T0)


# AC-7: Halt auf t_fertig.
func test_ac7_laeufer_steht_auf_t_fertig_und_e_ms_waechst_nicht() -> void:
	var uhr: LaufUhr = _gestartet(ABW_S, T0 + 10000)
	_bis_halt(uhr)
	var e_halt: int = uhr.e_ms()
	assert_int(uhr.t_lauf()).is_equal(T0 + 10000)
	for _i: int in 3:
		_bild_bei(uhr, _uhr_ms + BILD_MS)
		assert_int(uhr.e_ms()).is_equal(e_halt)
		assert_int(uhr.t_lauf()).is_equal(T0 + 10000)
		assert_bool(uhr.wartet()).is_true()


func test_ac7_hinweis_erscheint_bei_600_ms_nicht_bei_599_ms() -> void:
	var uhr: LaufUhr = _gestartet(ABW_S, T0 + 10000)
	var halt_ms: int = _bis_halt(uhr)
	assert_bool(uhr.hinweis_sichtbar()).is_false()
	_bild_bei(uhr, halt_ms + 599)
	assert_bool(uhr.hinweis_sichtbar()).is_false()
	_bild_bei(uhr, halt_ms + 600)
	assert_bool(uhr.hinweis_sichtbar()).is_true()


func test_ac7_naechste_scheibe_laesst_den_laeufer_ohne_sprung_weiterlaufen() -> void:
	var uhr: LaufUhr = _gestartet(ABW_S, T0 + 10000)
	var halt_ms: int = _bis_halt(uhr)
	_bild_bei(uhr, halt_ms + 600)
	var e_halt: int = uhr.e_ms()
	_kern.t_fertig_s = T0 + ABW_S
	_bild_bei(uhr, halt_ms + 600 + BILD_MS)
	assert_int(uhr.e_ms()).is_equal(e_halt + BILD_MS)
	assert_bool(uhr.wartet()).is_false()
	assert_bool(uhr.hinweis_sichtbar()).is_false()
	assert_int(uhr.t_lauf()).is_equal(T0 + 10321)


# TR-zeitraffer-004: 100 Tage Abwesenheit, Produkt 8 640 000 · 5 000 braucht 64 Bit.
func test_hundert_tage_erreichen_die_zielzeit_ohne_fehler() -> void:
	var uhr: LaufUhr = _gestartet(8640000, T0 + 8640000)
	_bild_bei(uhr, 5000)
	assert_int(uhr.t_lauf()).is_equal(T0 + 8640000)
	assert_int(_fehler.wert).is_equal(0)
