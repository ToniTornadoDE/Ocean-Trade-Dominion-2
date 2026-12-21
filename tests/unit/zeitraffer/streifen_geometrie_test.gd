## Zeitraffer Story 003: Zeitstriche F3 (AC-8), Zeichendichte F4 (AC-9), Ereignis-Klammern (AC-29),
## Lage `y(t)`, langer Strich um 00:00 und Kurzform der Gesamtzeit. Liest die echte Regeldatei des
## Zeitraffers für `punkt_abstand_dp`; die 1 000 Paare für AC-8 liegen als Literal in
## `streifen_striche_paare.gd`.
extends GdUnitTestSuite

const PFAD: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
## `besuch_pause_s` aus `assets/data/regeldaten/kern_klasse_b.json` (Kern, Klasse B).
const BESUCH_PAUSE_S: int = 300
const PAARE: GDScript = preload("res://tests/fixtures/zeitraffer/streifen_striche_paare.gd")

## Bildhöhe des GDD-Beispiels: Streifen 844 − 44 − 70 = 730 dp.
const BILD_HOEHE: int = 844
## Abwesenheit, bei der der 730-dp-Streifen genau 1 dp je 50 s zeigt (730 / 36 500 = 1/50).
const ABW_50S_JE_DP: int = 36500
## Weltzeit-Beginn der Abwesenheit in den F4-Fällen (Mo 00:00 der zweiten Woche, beliebig).
const T0: int = 604800


func _regeln() -> ZeitrafferRegeln:
	var r: ZeitrafferRegeln = ZeitrafferRegeln.aus_text(FileAccess.get_file_as_string(PFAD), BESUCH_PAUSE_S)
	assert_object(r).is_not_null()
	return r


func _ankuenfte(versatz_s: Array) -> PackedInt64Array:
	var liste: PackedInt64Array = PackedInt64Array()
	for v: int in versatz_s:
		liste.append(T0 + v)
	return liste


# AC-8: Zahl der Striche ab 00:00 Weltzeit.
func test_ac8_striche_ab_mitternacht_entsprechen_der_tabelle() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var abw: Array[int] = [3599, 86400, 86401, 604800, 604801, 2419200, 2419201, 3456000, 8640000]
	var erwartet: Array[int] = [0, 24, 4, 28, 7, 28, 14, 20, 25]
	for i: int in abw.size():
		assert_int(StreifenGeometrie.striche(0, abw[i], fehler)).override_failure_message(
			"abw_s %d" % abw[i]).is_equal(erwartet[i])
	assert_int(fehler.wert).is_equal(0)


func test_ac8_striche_haengen_von_t0_ab() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(StreifenGeometrie.striche(21599, 86401, fehler)).is_equal(5)
	assert_int(StreifenGeometrie.striche(3599, 3599, fehler)).is_equal(0)
	assert_int(fehler.wert).is_equal(0)


func test_ac8_unter_einer_stunde_kein_strich_trotz_voller_stunde() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	# Das Intervall (1, 3 600] enthält 01:00, die feste Regel gibt trotzdem 0.
	assert_int(StreifenGeometrie.striche(1, 3599, fehler)).is_equal(0)
	assert_int(StreifenGeometrie.striche(0, 3600, fehler)).is_equal(1)
	assert_int(fehler.wert).is_equal(0)


func test_ac8_feste_1000_paare_nie_mehr_als_striche_max() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var paare: Array = PAARE.PAARE
	assert_int(paare.size()).is_equal(1000)
	for paar: Array in paare:
		var t0: int = paar[0]
		var abw_s: int = paar[1]
		assert_bool(abw_s <= 100000000).is_true()
		assert_int(StreifenGeometrie.striche(t0, abw_s, fehler)).override_failure_message(
			"t0 %d, abw_s %d" % [t0, abw_s]).is_less_equal(ZeitrafferRegeln.STRICHE_MAX)
	assert_int(fehler.wert).is_equal(0)


func test_schritt_s_in_allen_drei_stufen() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(StreifenGeometrie.schritt_s(86400, fehler)).is_equal(3600)
	assert_int(StreifenGeometrie.schritt_s(86401, fehler)).is_equal(21600)
	assert_int(StreifenGeometrie.schritt_s(604800, fehler)).is_equal(21600)
	assert_int(StreifenGeometrie.schritt_s(604801, fehler)).is_equal(86400)
	assert_int(StreifenGeometrie.schritt_s(3456000, fehler)).is_equal(172800)
	assert_int(fehler.wert).is_equal(0)


# Implementation Notes: langer Strich um 00:00, nur wenn schritt_s kleiner als ein Tag ist.
func test_strich_liste_langer_strich_nur_um_mitternacht() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var stunden: Array = StreifenGeometrie.strich_liste(0, 86400, fehler)
	assert_int(stunden.size()).is_equal(24)
	assert_int(stunden[0][0]).is_equal(3600)
	assert_bool(stunden[0][1]).is_false()
	assert_int(stunden[23][0]).is_equal(86400)
	assert_bool(stunden[23][1]).is_true()
	var lange: int = 0
	for strich: Array in StreifenGeometrie.strich_liste(0, 604800, fehler):
		if strich[1]:
			lange += 1
	assert_int(lange).is_equal(7)
	for strich: Array in StreifenGeometrie.strich_liste(0, 3456000, fehler):
		assert_bool(strich[1]).is_false()
	assert_int(fehler.wert).is_equal(0)


# F3: Lage y(t) und Neuberechnung bei anderem Bildmaß (Edge Case Drehung).
func test_y_von_oben_unten_und_bei_anderer_bildhoehe() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(StreifenGeometrie.y_von(T0, T0, 50400, BILD_HOEHE, fehler)).is_equal(70)
	assert_int(StreifenGeometrie.y_von(T0 + 50400, T0, 50400, BILD_HOEHE, fehler)).is_equal(800)
	# GDD-Beispiel: 14 h auf 730 dp, 1 h = 52 dp (abgerundet).
	assert_int(StreifenGeometrie.y_von(T0 + 3600, T0, 50400, BILD_HOEHE, fehler)).is_equal(122)
	assert_int(StreifenGeometrie.y_von(T0 + 50400, T0, 50400, 600, fehler)).is_equal(556)
	assert_int(fehler.wert).is_equal(0)


# AC-9: 2,6 dp Abstand verschmilzt zu einem Punkt (genau 130 s bei 50 s je dp).
func test_ac9_ankuenfte_2_6_dp_auseinander_ergeben_einen_punkt() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var abstand: int = _regeln().punkt_abstand_dp
	var lagen: PackedInt64Array = StreifenGeometrie.punkt_lagen(
		_ankuenfte([1000, 1130]), T0, ABW_50S_JE_DP, BILD_HOEHE, abstand, fehler)
	assert_int(lagen.size()).is_equal(1)
	assert_int(lagen[0]).is_equal(90)
	assert_int(fehler.wert).is_equal(0)


# AC-9: 4 dp Abstand ergibt zwei Punkte (genau 200 s bei 50 s je dp).
func test_ac9_ankuenfte_4_dp_auseinander_ergeben_zwei_punkte() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var abstand: int = _regeln().punkt_abstand_dp
	assert_int(abstand).is_equal(4)
	var lagen: PackedInt64Array = StreifenGeometrie.punkt_lagen(
		_ankuenfte([1000, 1200]), T0, ABW_50S_JE_DP, BILD_HOEHE, abstand, fehler)
	assert_int(lagen.size()).is_equal(2)
	assert_int(lagen[1] - lagen[0]).is_equal(4)
	assert_int(fehler.wert).is_equal(0)


# AC-9 mit dem GDD-Beispiel: 14 h, 730 dp, zwei Ankünfte 3 min auseinander.
func test_ac9_gdd_beispiel_drei_minuten_ergeben_einen_punkt() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var lagen: PackedInt64Array = StreifenGeometrie.punkt_lagen(
		_ankuenfte([3600, 3780]), T0, 50400, BILD_HOEHE, _regeln().punkt_abstand_dp, fehler)
	assert_int(lagen.size()).is_equal(1)
	assert_int(fehler.wert).is_equal(0)


# F4: Verschmelzen misst gegen den zuletzt gezeichneten Punkt, nicht gegen die letzte Ankunft.
func test_ac9_kette_misst_gegen_den_zuletzt_gezeichneten_punkt() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var lagen: PackedInt64Array = StreifenGeometrie.punkt_lagen(
		_ankuenfte([1000, 1100, 1200, 1300]), T0, ABW_50S_JE_DP, BILD_HOEHE,
		_regeln().punkt_abstand_dp, fehler)
	assert_array(Array(lagen)).is_equal([90, 94])
	assert_int(fehler.wert).is_equal(0)


# AC-9: Stichtags-Marken bis 7 Tage, darüber keine.
func test_ac9_marken_bei_604800_ja_bei_604801_nein() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var stichtag: PackedInt64Array = PackedInt64Array([T0 + 86400])
	assert_bool(StreifenGeometrie.marke_zeigen(604800)).is_true()
	assert_bool(StreifenGeometrie.marke_zeigen(604801)).is_false()
	assert_int(StreifenGeometrie.marken_lagen(stichtag, T0, 604800, BILD_HOEHE, fehler).size()).is_equal(1)
	assert_int(StreifenGeometrie.marken_lagen(stichtag, T0, 604801, BILD_HOEHE, fehler).size()).is_equal(0)
	assert_int(fehler.wert).is_equal(0)


# Edge Case: Stichtag auf Höhe einer Ankunft, beide werden gezeichnet.
func test_stichtag_auf_hoehe_einer_ankunft_zeichnet_beide() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var zeiten: PackedInt64Array = _ankuenfte([1000])
	var punkte: PackedInt64Array = StreifenGeometrie.punkt_lagen(
		zeiten, T0, ABW_50S_JE_DP, BILD_HOEHE, _regeln().punkt_abstand_dp, fehler)
	var marken: PackedInt64Array = StreifenGeometrie.marken_lagen(zeiten, T0, ABW_50S_JE_DP, BILD_HOEHE, fehler)
	assert_array(Array(punkte)).is_equal([90])
	assert_array(Array(marken)).is_equal([90])
	assert_int(fehler.wert).is_equal(0)


# AC-29: drei gleichzeitig aktive Ereignisse, die zwei frühesten Beginne erhalten die Spuren.
func test_ac29_drei_aktive_ereignisse_zeigen_die_zwei_fruehesten() -> void:
	var beginne: PackedInt64Array = PackedInt64Array([T0 + 300, T0 + 100, T0 + 200])
	var enden: PackedInt64Array = PackedInt64Array([T0 + 9000, T0 + 9000, T0 + 9000])
	var spuren: PackedInt32Array = StreifenGeometrie.klammer_spuren(beginne, enden)
	assert_int(spuren[1]).is_equal(0)
	assert_int(spuren[2]).is_equal(1)
	assert_int(spuren[0]).is_equal(StreifenGeometrie.NUR_LISTE)


func test_klammer_spur_wird_nach_dem_ende_wieder_frei() -> void:
	var beginne: PackedInt64Array = PackedInt64Array([T0 + 100, T0 + 150, T0 + 250])
	var enden: PackedInt64Array = PackedInt64Array([T0 + 200, T0 + 400, T0 + 500])
	assert_array(Array(StreifenGeometrie.klammer_spuren(beginne, enden))).is_equal([0, 1, 0])


func test_klammer_gleicher_beginn_folgt_der_eingabefolge() -> void:
	var beginne: PackedInt64Array = PackedInt64Array([T0 + 100, T0 + 100, T0 + 100])
	var enden: PackedInt64Array = PackedInt64Array([T0 + 900, T0 + 900, T0 + 900])
	assert_array(Array(StreifenGeometrie.klammer_spuren(beginne, enden))).is_equal(
		[0, 1, StreifenGeometrie.NUR_LISTE])


# F4 Output Range und UI Requirements: Gesamtzeit kurz.
func test_gesamtzeit_kurz_in_allen_stufen() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_array(StreifenGeometrie.gesamtzeit_kurz(2520, fehler)).is_equal(
		[StreifenGeometrie.SCHLUESSEL_MIN, 42])
	assert_array(StreifenGeometrie.gesamtzeit_kurz(50400, fehler)).is_equal(
		[StreifenGeometrie.SCHLUESSEL_H, 14])
	assert_array(StreifenGeometrie.gesamtzeit_kurz(172800, fehler)).is_equal(
		[StreifenGeometrie.SCHLUESSEL_H, 48])
	assert_array(StreifenGeometrie.gesamtzeit_kurz(273600, fehler)).is_equal(
		[StreifenGeometrie.SCHLUESSEL_TAGE, 3])
	assert_array(StreifenGeometrie.gesamtzeit_kurz(3456000, fehler)).is_equal(
		[StreifenGeometrie.SCHLUESSEL_T, 40])
	assert_int(fehler.wert).is_equal(0)
