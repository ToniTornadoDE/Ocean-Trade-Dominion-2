## Karte Story 014, Prüfpunkt des Zeitraffers: Nach einer langen Pause ruft 16 `lauf(true)`, ohne den alten Lauf mit `ende()`
## zu schließen. Der alte Lauf endet ohne Einsetz-Folge, der neue beginnt einen Besuch; danach meldet `ende()` genau einmal.
extends GdUnitTestSuite

const KnM := preload("res://tests/fixtures/karte/kn_m_zeichenarten.gd")
const NF := preload("res://tests/fixtures/karte/nachweis_fenster.gd")

const BILD_S: float = 0.05

var _ende_bilder: Array[int] = []
var _bild_nr: int = 0


func before_test() -> void:
	_ende_bilder.clear()
	_bild_nr = 0


func _karte() -> Karte:
	var karte: KarteFakes.KarteMitElementen = auto_free(KarteFakes.KarteMitElementen.new())
	karte.elemente = KnM.elemente()
	karte.einrichten(KarteFakes.FakePort.new(), Callable(), NF.schliesszeiten(), func() -> bool: return false,
			KarteSeams.new(), KarteHostPort.new(), KarteFakes.werte())
	karte.size = Vector2(390, 844)
	karte.zeit_quelle_setzen(func() -> int: return 0)
	karte.platzwahl_messgeraet_setzen(func() -> int: return 0)
	karte.einsetz_folge_beendet.connect(func() -> void: _ende_bilder.append(_bild_nr))
	_bilder(karte, 2)
	return karte


func _bilder(karte: Karte, n: int) -> void:
	for i: int in n:
		_bild_nr += 1
		karte._process(BILD_S)


func test_lauf_lauf_ende_meldet_genau_einmal() -> void:
	var karte: Karte = _karte()
	karte.lauf(true)
	_bilder(karte, 3)
	karte.lauf(true)
	_bilder(karte, 3)
	assert_array(_ende_bilder).is_empty()
	karte.ende()
	_bilder(karte, 30)
	assert_array(_ende_bilder).has_size(1)
	assert_float(karte.bild().transform.stauchung_x).is_equal(1.0)


func test_zweites_lauf_true_beginnt_neuen_lauf_mit_neuer_zeit() -> void:
	var karte: Karte = _karte()
	karte.lauf(true)
	karte.t_lauf(5000)
	_bilder(karte, 2)
	assert_bool(karte._lauf_zustand.t_gesetzt).is_true()
	karte.lauf(true)
	# Der neue Lauf wartet auf die erste Zeit von 16; die alte Zeit gilt nicht mehr.
	assert_bool(karte._lauf_zustand.t_gesetzt).is_false()
	assert_bool(karte._lauf_zustand.an).is_true()


func test_lauf_waehrend_der_einsetz_folge_beendet_sie_ohne_meldung() -> void:
	var karte: Karte = _karte()
	karte.lauf(true)
	_bilder(karte, 2)
	karte.ende()
	_bilder(karte, 3)
	karte.lauf(true)
	_bilder(karte, 30)
	assert_array(_ende_bilder).is_empty()
	karte.ende()
	_bilder(karte, 30)
	assert_array(_ende_bilder).has_size(1)
