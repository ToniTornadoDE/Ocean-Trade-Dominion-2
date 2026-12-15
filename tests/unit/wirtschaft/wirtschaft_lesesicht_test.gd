## Prüft die Lesesicht je Konto von Wirtschaft (Story 024, GDD AC-40, Regel 13).
extends GdUnitTestSuite

const T_LESEN: int = WirtschaftSzenario.T_W + 10_800


## Wirtschaft mit 1 K ab `T_W`, gelesen zur Sekunde `T_W + 10 800`.
func _wirtschaft(port: FehlerPort) -> Wirtschaft:
	var w: Wirtschaft = WirtschaftSzenario.wirtschaft_bauen(port, 1, WirtschaftSzenario.T_W)
	var zeit: WirtschaftSzenario.ZeitRegister = WirtschaftSzenario.ZeitRegister.new()
	zeit.sekunde = T_LESEN
	w.nach_laden_ableiten(zeit)
	return w


# AC-40
func test_lesesicht_zeigt_werte_aus_ac_40_und_aendert_nichts() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = _wirtschaft(port)
	var vorher: PackedInt64Array = _stand(w)
	var s: WirtschaftLesesicht = w.lesesicht_aufbauen(1)
	assert_int(s.kasse).is_equal(10_000_000)
	assert_int(s.schuld).is_equal(0)
	assert_int(s.rahmen).is_equal(3_600_000)
	assert_int(s.zustand).is_equal(Konto.Zustand.GEDECKT)
	assert_int(s.erloese).is_equal(0)
	assert_int(s.teu).is_equal(0)
	assert_int(s.betrieb_aufgelaufen).is_equal(100_000)
	assert_int(s.naechster_stichtag_s).is_equal(WirtschaftSzenario.T_W + 21_600)
	assert_bool(s.deckt(1)).is_true()
	assert_bool(s.deckt(2)).is_false()
	assert_int(s.gueltig_ab_s).is_equal(T_LESEN)
	assert_int(s.snapshot_id).is_equal(-1)
	assert_array(_stand(w)).is_equal(vorher)
	assert_int(port.wert()).is_equal(0)


func test_schreiben_in_die_sicht_aendert_konto_und_zweite_sicht_nicht() -> void:
	var w: Wirtschaft = _wirtschaft(FehlerPort.new())
	w.fracht_abgeliefert(1, 1, 2, 3)
	var vorher: PackedInt64Array = _stand(w)
	var a: WirtschaftLesesicht = w.lesesicht_aufbauen(1)
	assert_int(a.hauptbuch.size()).is_equal(1)
	a.hauptbuch[0].betrag = 1
	a.hauptbuch.clear()
	a.summe.teu = 77
	a.summe.betraege[0] = 5
	var b: WirtschaftLesesicht = w.lesesicht_aufbauen(1)
	assert_int(b.hauptbuch.size()).is_equal(1)
	assert_int(b.hauptbuch[0].betrag).is_equal(21_000)
	assert_int(b.summe.teu).is_equal(0)
	assert_int(b.summe.betraege[0]).is_equal(0)
	assert_array(_stand(w)).is_equal(vorher)


func test_im_dispo_deckt_keine_klasse() -> void:
	var w: Wirtschaft = _wirtschaft(FehlerPort.new())
	assert_bool(WirtschaftSeams.new(true).kasse_setzen(w.konto(1), -1)).is_true()
	var s: WirtschaftLesesicht = w.lesesicht_aufbauen(1)
	assert_int(s.zustand).is_equal(Konto.Zustand.IM_DISPO)
	assert_bool(s.deckt(1)).is_false()
	assert_bool(s.deckt(2)).is_false()


func test_ohne_konto_ist_die_sicht_null() -> void:
	assert_object(_wirtschaft(FehlerPort.new()).lesesicht_aufbauen(3)).is_null()


## Stand des Kontos 1 als Zahlenfolge (Kasse, Schuld, Zeilen, Erlöse, Marken, Stichtag).
func _stand(w: Wirtschaft) -> PackedInt64Array:
	var k: Konto = w.konto(1)
	return PackedInt64Array([k.kasse, k.schuld, k.hauptbuch.size(), k.periode.erloese,
			k.kaufmarken.size(), w.naechster_stichtag_s(), k.summe.teu])
