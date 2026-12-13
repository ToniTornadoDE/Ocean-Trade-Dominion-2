## Prüft Toleranzband und Dreiecksregel des Bauwerkzeugs
## (Weltdaten Story 015, TR-weltdaten-008, GDD AC-02 und AC-03).
extends GdUnitTestSuite

const PAAR_14: Vector2i = Vector2i(1, 4)


func _band(distanz: int) -> PruefungDistanz.DistanzErgebnis:
	var konst: WerkzeugKonstanten = WerkzeugKonstanten.laden()
	return PruefungDistanz.toleranzband_pruefen(
		{PAAR_14: distanz}, {PAAR_14: 10000}, konst.toleranz_pm, konst.sm_je_dp)


func _dreieck(d13: int) -> PruefungDistanz.DistanzErgebnis:
	var ids: Array[int] = [1, 2, 3]
	return PruefungDistanz.dreiecksregel_pruefen(ids, GeometrieD.distanzen(d13))


## Katalog mit `n` Häfen auf einer Geraden, Distanz = Abstand der Kennungen mal 30.
func _katalog(n: int) -> Dictionary:
	var d: Dictionary = {}
	for a: int in range(1, n + 1):
		for c: int in range(a + 1, n + 1):
			d[Vector2i(a, c)] = (c - a) * 30
	return d


func _ids(n: int) -> Array[int]:
	var ids: Array[int] = []
	for i: int in range(1, n + 1):
		ids.append(i)
	return ids


# AC 1
func test_band_grenzen_bestehen() -> void:
	assert_bool(_band(85).bestanden()).is_true()
	assert_bool(_band(115).bestanden()).is_true()


# AC 1
func test_band_ausserhalb_meldet_paar_laenge_bereich() -> void:
	for d: int in [84, 116]:
		var erg: PruefungDistanz.DistanzErgebnis = _band(d)
		assert_int(erg.verstoesse.size()).is_equal(1)
		var v: PruefungDistanz.DistanzVerstoss = erg.verstoesse[0] as PruefungDistanz.DistanzVerstoss
		assert_str(v.art).is_equal(PruefungDistanz.ART_BAND)
		assert_array(v.haefen).is_equal([1, 4])
		assert_int(v.kartenlaenge).is_equal(10000)
		assert_int(v.distanz).is_equal(d)
		assert_int(v.band_von).is_equal(85)
		assert_int(v.band_bis).is_equal(115)
		assert_str(v.text()).contains("1-4").contains("10000").contains("85 bis 115")


# AC 1: Darstellungsänderung ändert weder Distanz noch Länge, das Ergebnis bleibt gleich
func test_band_ist_zustandslos_und_wiederholbar() -> void:
	assert_int(_band(84).verstoesse.size()).is_equal(_band(84).verstoesse.size())
	assert_bool(_band(85).bestanden()).is_true()


func test_band_fehlende_laenge_ist_verstoss() -> void:
	var erg: PruefungDistanz.DistanzErgebnis = PruefungDistanz.toleranzband_pruefen({PAAR_14: 100}, {}, 150, 1)
	assert_str((erg.verstoesse[0] as PruefungDistanz.DistanzVerstoss).art).is_equal(PruefungDistanz.ART_FEHLT)


# AC 2
func test_dreieck_405_besteht_und_beide_im_band() -> void:
	var laengen: Dictionary = GeometrieD.laengen()
	assert_int(laengen[Vector2i(1, 3)] as int).is_equal(40500)
	for d: int in [405, 406]:
		var band: PruefungDistanz.DistanzErgebnis = PruefungDistanz.toleranzband_pruefen(
			GeometrieD.distanzen(d), laengen, 150, 1)
		assert_bool(band.bestanden()).is_true()
	assert_bool(_dreieck(405).bestanden()).is_true()


# AC 2
func test_dreieck_406_meldet_drei_haefen_und_summen() -> void:
	var erg: PruefungDistanz.DistanzErgebnis = _dreieck(406)
	assert_int(erg.verstoesse.size()).is_equal(1)
	var v: PruefungDistanz.DistanzVerstoss = erg.verstoesse[0] as PruefungDistanz.DistanzVerstoss
	assert_str(v.art).is_equal(PruefungDistanz.ART_DREIECK)
	assert_array(v.haefen).is_equal([1, 2, 3])
	assert_int(v.distanz).is_equal(406)
	assert_int(v.summe).is_equal(405)
	assert_str(v.text()).contains("1, 2, 3").contains("406").contains("405")


# AC 3
func test_dreiecke_geprueft_12_haefen() -> void:
	var erg: PruefungDistanz.DistanzErgebnis = PruefungDistanz.dreiecksregel_pruefen(_ids(12), _katalog(12))
	assert_int(erg.dreiecke_geprueft).is_equal(660)
	assert_bool(erg.bestanden()).is_true()


# AC 3
func test_dreiecke_geprueft_25_haefen() -> void:
	var erg: PruefungDistanz.DistanzErgebnis = PruefungDistanz.dreiecksregel_pruefen(_ids(25), _katalog(25))
	assert_int(erg.dreiecke_geprueft).is_equal(6900)
	assert_bool(erg.bestanden()).is_true()


func test_dreieck_fehlendes_paar_ist_verstoss() -> void:
	var d: Dictionary = GeometrieD.distanzen(405)
	d.erase(Vector2i(2, 3))
	var ids: Array[int] = [1, 2, 3]
	var erg: PruefungDistanz.DistanzErgebnis = PruefungDistanz.dreiecksregel_pruefen(ids, d)
	assert_bool(erg.bestanden()).is_false()
	assert_str((erg.verstoesse[0] as PruefungDistanz.DistanzVerstoss).art).is_equal(PruefungDistanz.ART_FEHLT)


# AC 1: Bandgrenzen werden nach innen gerundet (GDD Beispiel Dakar-Durban 33670: 287 bis 387)
func test_band_grenzen_runden_nach_innen() -> void:
	var erg: PruefungDistanz.DistanzErgebnis = PruefungDistanz.toleranzband_pruefen({PAAR_14: 286}, {PAAR_14: 33670}, 150, 1)
	var v: PruefungDistanz.DistanzVerstoss = erg.verstoesse[0] as PruefungDistanz.DistanzVerstoss
	assert_int(v.band_von).is_equal(287)
	assert_int(v.band_bis).is_equal(387)
	assert_bool(PruefungDistanz.toleranzband_pruefen({PAAR_14: 287}, {PAAR_14: 33670}, 150, 1).bestanden()).is_true()
	assert_bool(PruefungDistanz.toleranzband_pruefen({PAAR_14: 387}, {PAAR_14: 33670}, 150, 1).bestanden()).is_true()
	assert_bool(PruefungDistanz.toleranzband_pruefen({PAAR_14: 388}, {PAAR_14: 33670}, 150, 1).bestanden()).is_false()


# Gemeldeter Bereich und im_band stimmen für alle Längen überein
func test_band_bereich_deckt_sich_mit_im_band() -> void:
	for laenge: int in range(9990, 10040):
		var erg: PruefungDistanz.DistanzErgebnis = PruefungDistanz.toleranzband_pruefen({PAAR_14: 1}, {PAAR_14: laenge}, 150, 1)
		var v: PruefungDistanz.DistanzVerstoss = erg.verstoesse[0] as PruefungDistanz.DistanzVerstoss
		for d: int in range(v.band_von - 2, v.band_bis + 3):
			var erlaubt: bool = d >= v.band_von and d <= v.band_bis
			assert_bool(PruefungDistanz.im_band(d, laenge, 150, 1)).is_equal(erlaubt)


func test_band_laenge_ohne_distanz_ist_verstoss() -> void:
	var erg: PruefungDistanz.DistanzErgebnis = PruefungDistanz.toleranzband_pruefen({}, {PAAR_14: 10000}, 150, 1)
	assert_int(erg.verstoesse.size()).is_equal(1)
	assert_str((erg.verstoesse[0] as PruefungDistanz.DistanzVerstoss).art).is_equal(PruefungDistanz.ART_FEHLT)
