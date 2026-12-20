## Nachweis Story 010: Formeln `fenster_delta`, Ergebnis und Rest je Messwert sowie `basis`
## (GDD nachweis.md AC-6 bis AC-12, AC-73 Teil Basis). Nur Werte im Speicher, kein Kern, keine Datei.
extends GdUnitTestSuite

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")

const BK_MIN: int = 800_000
const FENSTER_S: int = 28_800
const FENSTER_MAX_S: int = 172_800

var _fehler: FehlerPort


func before_test() -> void:
	_fehler = FehlerPort.new()


func _werte(erloes: int, teu: int, betrieb: int, wartezeit: int, wartend: int) -> Messwerte:
	var m: Messwerte = Messwerte.new()
	m.erloes = erloes
	m.teu_abgeliefert = teu
	m.betriebskosten = betrieb
	m.wartezeit_kai_s = wartezeit
	m.fracht_wartend_teu = wartend
	return m


func _delta(art: StringName, zwischen: Messwerte, ende: Messwerte) -> int:
	return NachweisErgebnis.fenster_delta(art, zwischen, ende, _fehler)


# AC-1 (GDD AC-6, AC-7, AC-8)
func test_fensterdifferenz_ergebnis_und_erklaerwerte() -> void:
	var z: Messwerte = _werte(0, 0, 0, 0, 50)
	var haupt: Messwerte = _werte(2_205_000, 420, 800_000, 14_400, 10)
	var kontrolle: Messwerte = _werte(1_575_000, 300, 800_000, 7_200, 6)
	var d_h_be: int = _delta(NachweisErgebnis.ART_BETRIEBSERGEBNIS, z, haupt)
	var d_k_be: int = _delta(NachweisErgebnis.ART_BETRIEBSERGEBNIS, z, kontrolle)
	assert_int(d_h_be).is_equal(1_405_000)
	assert_int(d_k_be).is_equal(775_000)
	assert_int(NachweisErgebnis.ergebnis(d_h_be, d_k_be)).is_equal(630_000)
	assert_int(NachweisErgebnis.ergebnis(_delta(NachweisErgebnis.ART_TEU, z, haupt),
			_delta(NachweisErgebnis.ART_TEU, z, kontrolle))).is_equal(120)
	assert_int(NachweisErgebnis.ergebnis(_delta(NachweisErgebnis.ART_BETRIEBSKOSTEN, z, haupt),
			_delta(NachweisErgebnis.ART_BETRIEBSKOSTEN, z, kontrolle))).is_equal(0)
	assert_int(NachweisErgebnis.ergebnis(_delta(NachweisErgebnis.ART_WARTEZEIT_KAI_S, z, haupt),
			_delta(NachweisErgebnis.ART_WARTEZEIT_KAI_S, z, kontrolle))).is_equal(7_200)
	# Bestand: Wert am Fensterende, der Zwischenstand (50) geht nicht ein.
	assert_int(_delta(NachweisErgebnis.ART_FRACHT_WARTEND_TEU, z, haupt)).is_equal(10)
	assert_int(_delta(NachweisErgebnis.ART_FRACHT_WARTEND_TEU, z, kontrolle)).is_equal(6)
	assert_int(NachweisErgebnis.ergebnis(10, 6)).is_equal(4)


# AC-2 (GDD AC-9)
func test_rest_je_messwert_teu() -> void:
	var ergebnisse: Array[int] = NachweisErgebnis.ergebnisse(420, [300, 400] as Array[int])
	assert_array(ergebnisse).is_equal([120, 20])
	assert_int(NachweisErgebnis.rest(420, 290, ergebnisse)).is_equal(-10)


func test_ergebnis_und_rest_fuer_alle_fuenf_messwertarten() -> void:
	var z: Messwerte = _werte(100, 10, 40, 5, 3)
	var haupt: Messwerte = _werte(1_100, 430, 540, 1_005, 12)
	var k1: Messwerte = _werte(800, 310, 440, 705, 9)
	var k2: Messwerte = _werte(900, 410, 490, 805, 7)
	var ohne: Messwerte = _werte(700, 300, 440, 605, 4)
	var erwartet: Dictionary = {
		NachweisErgebnis.ART_BETRIEBSERGEBNIS: [[500, 300, 350, 200], [200, 150], -50],
		NachweisErgebnis.ART_TEU: [[420, 300, 400, 290], [120, 20], -10],
		NachweisErgebnis.ART_BETRIEBSKOSTEN: [[500, 400, 450, 400], [100, 50], -50],
		NachweisErgebnis.ART_WARTEZEIT_KAI_S: [[1000, 700, 800, 600], [300, 200], -100],
		NachweisErgebnis.ART_FRACHT_WARTEND_TEU: [[12, 9, 7, 4], [3, 5], 0],
	}
	for art: StringName in erwartet:
		var soll: Array = erwartet[art]
		var deltas: Array[int] = [_delta(art, z, haupt), _delta(art, z, k1), _delta(art, z, k2), _delta(art, z, ohne)]
		assert_array(deltas).is_equal(soll[0])
		var ergebnisse: Array[int] = NachweisErgebnis.ergebnisse(deltas[0], [deltas[1], deltas[2]] as Array[int])
		assert_array(ergebnisse).is_equal(soll[1])
		var rest: int = NachweisErgebnis.rest(deltas[0], deltas[3], ergebnisse)
		assert_int(rest).is_equal(soll[2])


# AC-2 (GDD AC-10): gleicher Startwert in allen Verläufen kürzt sich heraus.
func test_startwert_am_zwischenstand_aendert_ergebnis_nicht() -> void:
	for start: int in [0, 7_000_000]:
		var z: Messwerte = _werte(start, start, start, start, 0)
		var haupt: Messwerte = _werte(start + 2_205_000, start + 420, start + 800_000, start + 14_400, 10)
		var kontrolle: Messwerte = _werte(start + 1_575_000, start + 300, start + 800_000, start + 7_200, 6)
		for art: StringName in [NachweisErgebnis.ART_BETRIEBSERGEBNIS, NachweisErgebnis.ART_TEU,
				NachweisErgebnis.ART_BETRIEBSKOSTEN, NachweisErgebnis.ART_WARTEZEIT_KAI_S]:
			var e: int = NachweisErgebnis.ergebnis(_delta(art, z, haupt), _delta(art, z, kontrolle))
			var z0: Messwerte = _werte(0, 0, 0, 0, 0)
			var h0: Messwerte = _werte(2_205_000, 420, 800_000, 14_400, 10)
			var k0: Messwerte = _werte(1_575_000, 300, 800_000, 7_200, 6)
			assert_int(e).is_equal(NachweisErgebnis.ergebnis(_delta(art, z0, h0), _delta(art, z0, k0)))


func test_rest_bei_einem_eingriff_ist_null() -> void:
	var ergebnisse: Array[int] = NachweisErgebnis.ergebnisse(420, [300] as Array[int])
	assert_int(NachweisErgebnis.rest(420, 290, ergebnisse)).is_equal(0)


func test_unbekannte_art_gibt_null_und_zaehlt_fehler() -> void:
	var z: Messwerte = _werte(1, 1, 1, 1, 1)
	assert_int(_delta(&"gibt_es_nicht", z, z)).is_equal(0)
	assert_int(_fehler.wert()).is_equal(1)


func test_bekannte_arten_zaehlen_keinen_fehler() -> void:
	var z: Messwerte = _werte(1, 1, 1, 1, 1)
	for art: StringName in NachweisErgebnis.ARTEN:
		_delta(art, z, z)
	assert_int(_fehler.wert()).is_equal(0)


# AC-3 (GDD AC-11)
func test_basis_tabelle_gibt_boden_und_basis() -> void:
	var faelle: Array = [
		[28_800, 1_575_000, BK_MIN, 266_667, 1_575_000],
		[172_800, 0, BK_MIN, 1_600_000, 1_600_000],
		[28_800, 100_000, BK_MIN, 266_667, 266_667],
		[28_800, 1 << 62, BK_MIN, 266_667, 9_000_000_000_000_000],
		[1, 0, BK_MIN, 9, 9],
		[28_800, 0, 1, 1, 1],
	]
	for f: Array in faelle:
		assert_int(NachweisBasis.basis_boden(f[0], f[2], _fehler)).is_equal(f[3])
		assert_int(NachweisBasis.basis(f[0], f[1], f[2], _fehler)).is_equal(f[4])
	assert_int(_fehler.wert()).is_equal(0)


func test_fixture_bk_min_gibt_basis_1575000() -> void:
	assert_int(NachweisBasis.basis(FENSTER_S, 1_575_000, Nw1.bk_min(), _fehler)).is_equal(1_575_000)


func test_negative_erloese_zaehlen_nicht() -> void:
	assert_int(NachweisBasis.basis(FENSTER_S, -5, BK_MIN, _fehler)).is_equal(266_667)


# AC-4 (GDD AC-12, AC-73 Teil Basis)
func test_rest_basis_mit_ohne_alle_gibt_ohne_alle_erloese() -> void:
	var laenge: int = NachweisBasis.laenge_rest(0, FENSTER_S, FENSTER_MAX_S, _fehler)
	assert_int(laenge).is_equal(28_800)
	# Kontrolle_i hat Erlöse 2 000 000, OhneAlle 1 500 000: die Basis folgt OhneAlle.
	assert_int(NachweisBasis.basis(laenge, 1_500_000, BK_MIN, _fehler)).is_equal(1_500_000)


func test_eingriff_e2_ab_t2_gibt_laenge_21600_und_basis_1000000() -> void:
	# t_z = 0, t_ende = 28 800, t_2 = 7 200; Erlöse bei t_2 abzüglich t_z = 400 000, Kontrolle_2 ab t_z 1 400 000.
	var laenge: int = NachweisBasis.laenge_eingriff(FENSTER_S, 7_200, FENSTER_MAX_S, _fehler)
	assert_int(laenge).is_equal(21_600)
	assert_int(NachweisBasis.basis_boden(laenge, BK_MIN, _fehler)).is_equal(200_000)
	# Die Funktion nimmt kumulierte Werte; bei t_z = 0 ist kumuliert gleich ab t_z.
	var erloese: int = NachweisBasis.erloese_fenster_eingriff(1_400_000, 400_000)
	assert_int(erloese).is_equal(1_000_000)
	assert_int(NachweisBasis.basis(laenge, erloese, BK_MIN, _fehler)).is_equal(1_000_000)
	# Rest und "zusammen" rechnen mit der ganzen Fensterlänge.
	assert_int(NachweisBasis.laenge_rest(0, FENSTER_S, FENSTER_MAX_S, _fehler)).is_equal(28_800)
	assert_int(_fehler.wert()).is_equal(0)


func test_eingriff_nach_fensterende_zaehlt_fehler_und_klemmt_auf_null() -> void:
	assert_int(NachweisBasis.laenge_eingriff(FENSTER_S, FENSTER_S + 1, FENSTER_MAX_S, _fehler)).is_equal(0)
	assert_int(_fehler.wert()).is_equal(1)


func test_laenge_ueber_fenster_max_zaehlt_fehler_und_klemmt() -> void:
	assert_int(NachweisBasis.laenge_rest(0, FENSTER_MAX_S + 1, FENSTER_MAX_S, _fehler)).is_equal(FENSTER_MAX_S)
	assert_int(_fehler.wert()).is_equal(1)


func test_laenge_an_den_grenzen_zaehlt_keinen_fehler() -> void:
	assert_int(NachweisBasis.laenge_rest(0, FENSTER_MAX_S, FENSTER_MAX_S, _fehler)).is_equal(FENSTER_MAX_S)
	assert_int(NachweisBasis.laenge_eingriff(FENSTER_S, FENSTER_S, FENSTER_MAX_S, _fehler)).is_equal(0)
	assert_int(_fehler.wert()).is_equal(0)
