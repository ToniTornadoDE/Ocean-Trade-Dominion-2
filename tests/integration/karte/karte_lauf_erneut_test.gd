## Karte Story 014, Prüfpunkt des Zeitraffers: Nach einer langen Pause ruft 16 `lauf(true)`, ohne den alten Lauf mit `ende()`
## zu schließen. Der alte Lauf endet ohne Einsetz-Folge, der neue beginnt einen Besuch; danach meldet `ende()` genau einmal.
extends GdUnitTestSuite

const KnM := preload("res://tests/fixtures/karte/kn_m_zeichenarten.gd")
const NF := preload("res://tests/fixtures/karte/nachweis_fenster.gd")

const BILD_S: float = 0.05
const HAEFEN: int = 12
const KOSTEN_JE_HAFEN_US: int = 400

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


# Karte mit zwölf benannten Häfen, deren Platzwahl je Bild einen Hafen schafft; fertig bis zum Ende der ersten Wahl.
func _karte_mit_platzwahl_in_schritten() -> Karte:
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(KarteFakes.FakePort.new(), Callable(), NF.schliesszeiten(), func() -> bool: return false,
			KarteSeams.new(), KarteHostPort.new(), KarteFakes.werte())
	karte.size = Vector2(390, 844)
	var lagen: Dictionary = {}
	for h: int in HAEFEN:
		lagen[h + 1] = Vector2(60 + 90 * (h % 4), 150 + 150 * (h / 4))
	karte.weltdaten_setzen(KarteFakes.weltdaten(lagen))
	karte.zeit_quelle_setzen(func() -> int: return 0)
	var uhr_us: Array[int] = [0]
	karte.platzwahl_messgeraet_setzen(func() -> int:
		uhr_us[0] += KOSTEN_JE_HAFEN_US
		return uhr_us[0])
	karte.platzwahl_bild_us_setzen(1)
	_bis_platzwahl_fertig(karte)
	assert_int(_im_lauf_verborgene(karte)).is_greater(0)
	return karte


func _bis_platzwahl_fertig(karte: Karte) -> void:
	_bilder(karte, 1)
	for i: int in 50:
		if not karte.platzwahl_laeuft():
			return
		_bilder(karte, 1)
	fail("Platzwahl endet nicht")


# Namen, Marken und Frachtpunkte im Bild.
func _im_lauf_verborgene(karte: Karte) -> int:
	var n: int = 0
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if KarteLauf.EBENEN_AUS.has(e.ebene):
			n += 1
	return n


# States „Lauf (Zeitraffer)“: Eine Platzwahl, die beim Beginn des Laufs noch in Schritten rechnet, hält das alte Bild mit
# den Namen nicht fest. Endet der Lauf vor ihr, erscheinen die Namen erst mit der neuen Wahl.
func test_erstes_bild_des_laufs_ohne_namen_auch_bei_laufender_platzwahl() -> void:
	var karte: Karte = _karte_mit_platzwahl_in_schritten()
	karte.hinweisband_steht(true)
	_bilder(karte, 1)
	assert_bool(karte.platzwahl_laeuft()).is_true()
	karte.lauf(true)
	_bilder(karte, 1)
	assert_bool(karte.platzwahl_laeuft()).is_true()
	assert_int(_im_lauf_verborgene(karte)).is_equal(0)
	karte.ende()
	_bilder(karte, 2)
	assert_bool(karte.platzwahl_laeuft()).is_true()
	assert_int(_im_lauf_verborgene(karte)).is_equal(0)
	_bis_platzwahl_fertig(karte)
	_bilder(karte, 1)
	assert_int(_im_lauf_verborgene(karte)).is_greater(0)


# Regel 11, AC-44: Ohne Lauf bleibt das alte Bild bis zur fertigen Platzwahl stehen.
func test_ohne_lauf_bleibt_das_alte_bild_bis_zur_fertigen_platzwahl() -> void:
	var karte: Karte = _karte_mit_platzwahl_in_schritten()
	var altes: KarteBild = karte.bild()
	karte.hinweisband_steht(true)
	_bilder(karte, 2)
	assert_bool(karte.platzwahl_laeuft()).is_true()
	assert_object(karte.bild()).is_same(altes)
	_bis_platzwahl_fertig(karte)
	assert_object(karte.bild()).is_not_same(altes)
