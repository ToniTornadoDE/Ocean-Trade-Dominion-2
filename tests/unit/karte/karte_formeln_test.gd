## Karte Story 003: Formeln `massstab_ue` (AC-1), `nah_versatz` (AC-2), `auto_versatz` (AC-3), `ringe_ueberlappen` (AC-6)
## und die Wirkung von `Karte.hinweisband_steht` auf Maßstab und oberen Rand.
extends GdUnitTestSuite

## Toleranzen der GDD-Fixtures: dp ±0,5, Maßstäbe ±0,001.
const TOL_DP: float = 0.5
const TOL_M: float = 0.001
## `KN_REF`: Bild 390 × 844, Safe Area 47 und 34, `leiste_h` 72.
const KN_REF_BILD: Vector2 = Vector2(390, 844)
const KN_REF_SAFE_O: float = 47.0
const KN_REF_SAFE_U: float = 34.0
const LEISTE_H: float = 72.0
## `KN_M`: Hamburg und Rotterdam im Referenzraum.
const HAMBURG: Vector2 = Vector2(192, 102)
const ROTTERDAM: Vector2 = Vector2(175, 160)

var _w: KarteWerte = null


func before_test() -> void:
	_w = KarteFakes.werte()


func _kf(bild: Vector2, safe_o: float, safe_u: float, band: bool = false) -> Rect2:
	return KarteFormeln.kartenflaeche(bild, safe_o, safe_u, LEISTE_H, _w.rand_seite, KarteFormeln.rand_o(_w, band))


func _kf_ref(band: bool = false) -> Rect2:
	return _kf(KN_REF_BILD, KN_REF_SAFE_O, KN_REF_SAFE_U, band)


# AC-1: KN_REF 0,790, Rand 40,9 links und rechts, oberer Rand 71.
func test_massstab_kn_ref_ist_0_790_mit_rand_40_9_und_oben_71() -> void:
	var kf: Rect2 = _kf_ref()
	var m: float = KarteFormeln.massstab_ue(kf)
	var v: Vector2 = KarteFormeln.uebersicht_versatz(kf, m)
	assert_float(m).is_equal_approx(0.790, TOL_M)
	assert_float(v.x).is_equal_approx(40.9, TOL_DP)
	assert_float(KN_REF_BILD.x - (v.x + KarteFormeln.REFERENZ.x * m)).is_equal_approx(40.9, TOL_DP)
	assert_float(v.y).is_equal_approx(71.0, TOL_DP)


# AC-1: Mit stehendem Hinweisband 0,767, oberer Rand 91.
func test_massstab_mit_hinweisband_ist_0_767_und_oben_91() -> void:
	var kf: Rect2 = _kf_ref(true)
	var m: float = KarteFormeln.massstab_ue(kf)
	assert_float(m).is_equal_approx(0.767, TOL_M)
	assert_float(KarteFormeln.uebersicht_versatz(kf, m).y).is_equal_approx(91.0, TOL_DP)


# AC-1: 375 × 667 (Safe Area 20 und 0) 0,653; 320 × 568 0,536; keine Untergrenze.
func test_massstab_kleiner_geraete_ohne_untergrenze() -> void:
	assert_float(KarteFormeln.massstab_ue(_kf(Vector2(375, 667), 20.0, 0.0))).is_equal_approx(0.653, TOL_M)
	assert_float(KarteFormeln.massstab_ue(_kf(Vector2(320, 568), 20.0, 0.0))).is_equal_approx(0.536, TOL_M)


# AC-2: s_n 1,581; vx −300 → −246,4, 50 → 20, Mitte Hamburg → −108,5.
func test_nah_versatz_klemmt_hart() -> void:
	var kf: Rect2 = _kf_ref()
	var s_n: float = _w.nah_faktor * KarteFormeln.massstab_ue(kf)
	assert_float(s_n).is_equal_approx(1.581, TOL_M)
	assert_float(KarteFormeln.nah_versatz(Vector2(-300, 0), kf, s_n).x).is_equal_approx(-246.4, TOL_DP)
	assert_float(KarteFormeln.nah_versatz(Vector2(50, 0), kf, s_n).x).is_equal_approx(20.0, TOL_DP)
	var mitte_hamburg: float = kf.get_center().x - HAMBURG.x * s_n
	assert_float(KarteFormeln.nah_versatz(Vector2(mitte_hamburg, 0), kf, s_n).x).is_equal_approx(-108.5, TOL_DP)


# AC-2: Kartenfläche 700 dp breit → Welt waagrecht mittig; senkrecht bleibt die Klemmung.
func test_nah_versatz_breite_flaeche_steht_mittig() -> void:
	var kf_ref: Rect2 = _kf_ref()
	var s_n: float = _w.nah_faktor * KarteFormeln.massstab_ue(kf_ref)
	var kf: Rect2 = Rect2(kf_ref.position.x, kf_ref.position.y, 700.0, kf_ref.size.y)
	var welt_b: float = KarteFormeln.REFERENZ.x * s_n
	for vx: float in [-500.0, 0.0, 300.0]:
		var v: Vector2 = KarteFormeln.nah_versatz(Vector2(vx, 0), kf, s_n)
		assert_float(v.x - kf.position.x).is_equal_approx(kf.end.x - (v.x + welt_b), TOL_DP)
	assert_float(KarteFormeln.nah_versatz(Vector2(0, 500), kf, s_n).y).is_equal_approx(kf.position.y, TOL_DP)


# AC-3: Rechteck 160 bis 520, Sheet 470 → −66; frei 100 bis 300 → 0; zu hoch 100 bis 700 → −29.
func test_auto_versatz_ueber_dem_sheet() -> void:
	var kf_oben: float = _kf_ref().position.y
	assert_float(kf_oben).is_equal_approx(71.0, TOL_DP)
	assert_float(KarteFormeln.auto_versatz(160, 520, kf_oben, 470, _w.fokus_luft)).is_equal_approx(-66.0, TOL_DP)
	assert_float(KarteFormeln.auto_versatz(100, 300, kf_oben, 470, _w.fokus_luft)).is_equal_approx(0.0, TOL_DP)
	assert_float(KarteFormeln.auto_versatz(100, 700, kf_oben, 470, _w.fokus_luft)).is_equal_approx(-29.0, TOL_DP)


# Sheet-Oberkante unter kf_oben + 44 → „passt nicht“, auch für ein kleines Rechteck.
func test_auto_versatz_sheet_zu_hoch_passt_nicht() -> void:
	assert_float(KarteFormeln.auto_versatz(200, 210, 71, 71 + 43, _w.fokus_luft)).is_equal_approx(-129.0, TOL_DP)


# AC-6: Hamburg–Rotterdam bei 0,790 falsch, 0,653 wahr, 0,536 wahr; genau 40 dp falsch.
func test_ringe_ueberlappen_je_massstab() -> void:
	var erwartet: Dictionary = {0.790: false, 0.653: true, 0.536: true}
	for m: float in erwartet:
		var ue: bool = KarteFormeln.ringe_ueberlappen(HAMBURG * m, ROTTERDAM * m, _w.ring_luft)
		assert_bool(ue).override_failure_message("Maßstab %.3f" % m).is_equal(erwartet[m])
	assert_bool(KarteFormeln.ringe_ueberlappen(Vector2.ZERO, Vector2(40, 0), _w.ring_luft)).is_false()
	assert_bool(KarteFormeln.ringe_ueberlappen(Vector2.ZERO, Vector2(39.9, 0), _w.ring_luft)).is_true()


func test_ringe_ohne_wendende_linie_ueberlappen_nie() -> void:
	assert_bool(KarteFormeln.ringe_ueberlappen(Vector2.ZERO, Vector2(1, 0), _w.ring_luft, false)).is_false()


# Hinweisband an der Karte: Maßstab und Kartenfläche wechseln ab dem nächsten Bild (0,790/71 ↔ 0,767/91).
func test_hinweisband_steht_wirkt_auf_massstab_und_oberen_rand() -> void:
	var karte: Karte = auto_free(Karte.new())
	var lage: PlattformLage = PlattformLage.new({&"safe_o": KN_REF_SAFE_O, &"safe_u": KN_REF_SAFE_U})
	var lage_quelle: Callable = func() -> PlattformLage: return lage
	karte.einrichten(KarteFakes.FakePort.new(), lage_quelle, NachweisSchliesszeiten.new(400, 1000, 1600), Callable(),
			KarteSeams.new(), KarteHostPort.new(), _w)
	karte.size = KN_REF_BILD
	karte.leiste_h_setzen(LEISTE_H)
	karte._process(0.0)
	assert_float(karte.bild().massstab).is_equal_approx(0.790, TOL_M)
	assert_float(karte.kartenflaeche().position.y).is_equal_approx(71.0, TOL_DP)
	assert_float(karte.bild().transform.nach_bild(Vector2.ZERO).x).is_equal_approx(40.9, TOL_DP)
	karte.hinweisband_steht(true)
	assert_bool(karte.hinweisband()).is_true()
	karte._process(0.0)
	assert_float(karte.bild().massstab).is_equal_approx(0.767, TOL_M)
	assert_float(karte.kartenflaeche().position.y).is_equal_approx(91.0, TOL_DP)
	assert_float(karte.bild().transform.nach_bild(Vector2.ZERO).y).is_equal_approx(91.0, TOL_DP)
	karte.hinweisband_steht(false)
	karte._process(0.0)
	assert_float(karte.bild().massstab).is_equal_approx(0.790, TOL_M)


# Nutzerentscheidung 8a (2026-12-22, GDD 82260295): Bahnen 4 dp auseinander, Stärken 1,5 / 2 / 3 dp, Bahnenband 18 dp;
# `bahnenband` gilt nur von 18 bis 24 dp (Tuning Knobs: unter 18 dp hat die vierte Bahn keinen Platz).
func test_werte_bahnen_nach_entscheidung_8a_und_bahnenband_18_bis_24() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/darstellung/karte.json"))
	var w: KarteWerte = KarteWerte.aus_text(JSON.stringify(d))
	assert_array([w.bahn_abstand, w.staerke_klein, w.staerke_mittel, w.staerke_gross, w.bahnenband]) \
			.is_equal([4.0, 1.5, 2.0, 3.0, 18.0])
	for falsch: float in [17.0, 24.5]:
		d["bahnenband"] = falsch
		assert_object(KarteWerte.aus_text(JSON.stringify(d))).is_null()
	for gut: float in [18.0, 24.0]:
		d["bahnenband"] = gut
		assert_object(KarteWerte.aus_text(JSON.stringify(d))).is_not_null()


# Nutzerentscheid 8d (2026-12-22, GDD 9e7199bd): `doppeltipp_ms` 300, Pflichtfeld im Bereich 200 bis 500.
func test_werte_doppeltipp_ms_300_und_nur_200_bis_500() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/darstellung/karte.json"))
	assert_float(KarteWerte.aus_text(JSON.stringify(d)).doppeltipp_ms).is_equal(300.0)
	for falsch: float in [199.0, 501.0]:
		d["doppeltipp_ms"] = falsch
		assert_object(KarteWerte.aus_text(JSON.stringify(d))).is_null()
	for gut: float in [200.0, 500.0]:
		d["doppeltipp_ms"] = gut
		assert_object(KarteWerte.aus_text(JSON.stringify(d))).is_not_null()
	d.erase("doppeltipp_ms")
	assert_object(KarteWerte.aus_text(JSON.stringify(d))).is_null()


func test_werte_ohne_rand_seite_sind_ungueltig() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/darstellung/karte.json"))
	d.erase("rand_seite")
	assert_object(KarteWerte.aus_text(JSON.stringify(d))).is_null()
	d["rand_seite"] = 20
	d["ring_luft"] = -1
	assert_object(KarteWerte.aus_text(JSON.stringify(d))).is_null()
	d["ring_luft"] = 0
	assert_object(KarteWerte.aus_text(JSON.stringify(d))).is_not_null()
