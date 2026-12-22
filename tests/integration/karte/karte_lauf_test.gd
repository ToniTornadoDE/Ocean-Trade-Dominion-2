## Karte Story 014: Lauf im Zeitraffer (States „Lauf (Zeitraffer)“, Edge Case „Nah im Lauf“, Formel `stauchung_x`; AC-23,
## AC-25). Die Rufe `lauf`, `t_lauf` und `ende` kommen wie von `FAKE_16`; der Fake ist hier der Test selbst.
extends GdUnitTestSuite

const KnM := preload("res://tests/fixtures/karte/kn_m_zeichenarten.gd")

const SPIELER: int = 1
const HAMBURG: int = 1
const ROTTERDAM: int = 2
const DAKAR: int = 6
const L_HR: int = 10
const SCHIFF: int = 5
const BILD_S: float = 0.05
const BREITE: float = 390.0
const PETROL_TIEF: String = "082c38"

var _reduziert: bool = false
var _tipps_im_lauf: int = 0
var _treffer: int = 0


func before_test() -> void:
	_reduziert = false
	_tipps_im_lauf = 0
	_treffer = 0


func _verbinden(karte: Karte) -> void:
	karte.tipp_im_lauf.connect(func() -> void: _tipps_im_lauf += 1)
	karte.treffer.connect(func(_a: StringName, _k: PackedInt64Array, _p: Vector2) -> void: _treffer += 1)


# KN_M mit allen Zeichenarten (Namen, Marken, Frachtpunkte, Bahnen, Rümpfe).
func _karte_kn_m() -> Karte:
	var karte: KarteFakes.KarteMitElementen = auto_free(KarteFakes.KarteMitElementen.new())
	karte.elemente = KnM.elemente()
	for el: Zeichenliste.Element in karte.elemente:
		if el.ebene == Zeichenliste.EBENE_MEER:
			el.farbe = KarteFakes.werte().petrol
	_einrichten(karte, KarteFakes.FakePort.new())
	return karte


# Echte Karte mit Weltdaten: eigene Linie Hamburg–Rotterdam, ein eigener fahrender Rumpf (Abfahrt −100 s, Ankunft 100 s).
func _karte_welt() -> Karte:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(L_HR, SPIELER, [HAMBURG, ROTTERDAM])
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	schiffe.fahrend_dazu(SCHIFF, SPIELER, HAMBURG, ROTTERDAM)
	schiffe.liste[0].linie = L_HR
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe}
	var karte: Karte = auto_free(Karte.new())
	_einrichten(karte, port)
	karte.weltdaten_setzen(KarteFakes.weltdaten({HAMBURG: Vector2(190, 100), ROTTERDAM: Vector2(150, 250),
			DAKAR: Vector2(120, 600)}))
	_bilder(karte, 5)
	return karte


func _einrichten(karte: Karte, port: KarteFakes.FakePort) -> void:
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), func() -> bool: return _reduziert,
			KarteSeams.new(), KarteHostPort.new(), KarteFakes.werte())
	karte.size = Vector2(BREITE, 844)
	karte.zeit_quelle_setzen(func() -> int: return 0)
	karte.platzwahl_messgeraet_setzen(func() -> int: return 0)
	_verbinden(karte)
	_bilder(karte, 2)


func _bilder(karte: Karte, n: int, delta: float = BILD_S) -> void:
	for i: int in n:
		karte._process(delta)


func _anzahl(karte: Karte, ebene: int) -> int:
	var n: int = 0
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == ebene:
			n += 1
	return n


func _meer(karte: Karte) -> Color:
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_MEER:
			return e.farbe
	return Color.BLACK


func _rumpf(karte: Karte) -> Zeichenliste.Eintrag:
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_FAHRENDE_EIGENE and e.form == Zeichenliste.FORM_RUMPF and e.farbe.a > 0.9:
			return e
	return null


func test_ac23_nah_im_lauf_bleibt_uebersicht_und_tipp_meldet_nur_lauf_beenden() -> void:
	var karte: Karte = _karte_welt()
	karte.lauf(true)
	_bilder(karte, 2)
	karte.nah()
	_bilder(karte, 8)
	assert_bool(karte.ausschnitt().nah).is_false()
	karte.eingabe().tipp.emit(Vector2(190, 300))
	assert_int(_tipps_im_lauf).is_equal(1)
	assert_int(_treffer).is_equal(0)


func test_ac25_lauf_ohne_namen_marken_frachtpunkte_bahnen_auf_petrol_tief_gestaucht() -> void:
	var karte: Karte = _karte_kn_m()
	assert_int(_anzahl(karte, Zeichenliste.EBENE_BESCHRIFTUNG)).is_greater(0)
	karte.lauf(true)
	_bilder(karte, 1)
	assert_int(_anzahl(karte, Zeichenliste.EBENE_BESCHRIFTUNG)).is_equal(0)
	assert_int(_anzahl(karte, Zeichenliste.EBENE_ENGPASS)).is_equal(0)
	assert_int(_anzahl(karte, Zeichenliste.EBENE_FRACHTPUNKTE)).is_equal(0)
	assert_int(_anzahl(karte, Zeichenliste.EBENE_BAHNEN)).is_equal(0)
	assert_int(_anzahl(karte, Zeichenliste.EBENE_FAHRENDE_EIGENE)).is_equal(3)
	assert_str(_meer(karte).to_html(false)).is_equal(PETROL_TIEF)
	var t: KarteTransform = karte.bild().transform
	assert_float(t.stauchung_x).is_equal_approx((BREITE - KarteTransform.STREIFEN_B) / BREITE, 0.0001)
	assert_float(t.streifen_b).is_equal_approx(KarteTransform.STREIFEN_B, 0.0001)
	karte.eingabe().tipp.emit(Vector2(190, 300))
	assert_int(_tipps_im_lauf).is_equal(1)
	assert_int(_treffer).is_equal(0)


func test_ac25_nach_ende_in_150_ms_auf_voller_breite_und_petrol_grund() -> void:
	var karte: Karte = _karte_kn_m()
	karte.lauf(true)
	_bilder(karte, 2)
	karte.ende()
	_bilder(karte, 2)
	var mitte: KarteTransform = karte.bild().transform
	assert_float(mitte.stauchung_x).is_less(1.0)
	assert_float(mitte.streifen_b).is_between(1.0, KarteTransform.STREIFEN_B - 1.0)
	_bilder(karte, 2)
	var t: KarteTransform = karte.bild().transform
	assert_float(t.stauchung_x).is_equal(1.0)
	assert_float(t.streifen_b).is_equal(0.0)
	assert_str(_meer(karte).to_html(false)).is_equal(KarteFakes.werte().petrol.to_html(false))
	assert_int(_anzahl(karte, Zeichenliste.EBENE_BESCHRIFTUNG)).is_greater(0)
	assert_int(_anzahl(karte, Zeichenliste.EBENE_ENGPASS)).is_greater(0)
	karte.eingabe().tipp.emit(Vector2(190, 300))
	assert_int(_tipps_im_lauf).is_equal(0)
	assert_int(_treffer).is_equal(1)


func test_ende_bei_reduzierter_bewegung_im_ersten_bild_volle_breite() -> void:
	_reduziert = true
	var karte: Karte = _karte_kn_m()
	karte.lauf(true)
	_bilder(karte, 2)
	karte.ende()
	_bilder(karte, 1)
	assert_float(karte.bild().transform.stauchung_x).is_equal(1.0)
	assert_str(_meer(karte).to_html(false)).is_equal(KarteFakes.werte().petrol.to_html(false))


func test_ruempfe_im_lauf_zur_zeit_von_16_ohne_heckwelle() -> void:
	var karte: Karte = _karte_welt()
	# Ruhe: eigener fahrender Rumpf mit Heckwelle (drei Marken, Story 018).
	assert_int(_anzahl(karte, Zeichenliste.EBENE_FAHRENDE_EIGENE)).is_equal(4)
	karte.lauf(true)
	karte.t_lauf(-100)
	_bilder(karte, 1)
	assert_int(_anzahl(karte, Zeichenliste.EBENE_FAHRENDE_EIGENE)).is_equal(1)
	var hamburg: Vector2 = karte.bild().transform.nach_bild(Vector2(190, 100))
	assert_float(_rumpf(karte).punkte[0].distance_to(hamburg)).is_less(1.0)
	karte.t_lauf(100)
	_bilder(karte, 1)
	var rotterdam: Vector2 = karte.bild().transform.nach_bild(Vector2(150, 250))
	assert_float(_rumpf(karte).punkte[0].distance_to(rotterdam)).is_less(1.0)


func test_lauf_beendet_abdeckung_sofort_und_ignoriert_abdeckungs_rufe() -> void:
	var karte: Karte = _karte_welt()
	karte.fokus([[HAMBURG, Karte.BRENNPUNKT_ORT_HAFEN]])
	_bilder(karte, 6)
	assert_str(String(karte.abdeckung().art)).is_equal(String(KarteAbdeckung.ART_FOKUS))
	karte.lauf(true)
	assert_str(String(karte.abdeckung().art)).is_equal(String(KarteAbdeckung.ART_KEINE))
	karte.linienfilter(L_HR)
	karte.einstieg({"art": Karte.EINSTIEG_HAFEN, "kennung": HAMBURG})
	_bilder(karte, 2)
	assert_str(String(karte.abdeckung().art)).is_equal(String(KarteAbdeckung.ART_KEINE))


func test_lauf_und_ende_ohne_lauf_beginnen_den_besuch_in_der_uebersicht() -> void:
	var karte: Karte = _karte_welt()
	karte.nah()
	_bilder(karte, 8)
	assert_bool(karte.ausschnitt().nah).is_true()
	karte.lauf(true)
	_bilder(karte, 1)
	assert_bool(karte.ausschnitt().nah).is_false()
	karte.ende()
	_bilder(karte, 6)
	karte.nah()
	_bilder(karte, 8)
	assert_bool(karte.ausschnitt().nah).is_true()
	karte.ende()
	_bilder(karte, 1)
	assert_bool(karte.ausschnitt().nah).is_false()
