## Prüft `rahmen_von`, `schuld_von` und `zustand_von` der Lesesicht von Wirtschaft (Story 031,
## GDD Regel 13, AC-40, TR-wirtschaft-009).
extends GdUnitTestSuite

const T_LESEN: int = WirtschaftSzenario.T_W + 10_800


## Wirtschaft mit Besitzer 1 (2 K) und 2 (1 K, Schuld 500 000, Kasse -1, also im Dispo).
func _wirtschaft() -> Wirtschaft:
	var besitzer: Array[int] = [1, 2]
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	flotte.flotte_setzen(1, 1, 2)
	flotte.flotte_setzen(2, 1, 1)
	var w: Wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(),
			WeltdatenW1.new(), flotte, besitzer)
	w.fehler_port_setzen(FehlerPort.new())
	var zeit: WirtschaftSzenario.ZeitRegister = WirtschaftSzenario.ZeitRegister.new()
	zeit.sekunde = WirtschaftSzenario.T_W
	w.startzustand_anlegen(Gruendung.new(), zeit)
	zeit.sekunde = T_LESEN
	w.nach_laden_ableiten(zeit)
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	assert_bool(seams.schuld_setzen(w.konto(1), 100_000)).is_true()
	assert_bool(seams.schuld_setzen(w.konto(2), 500_000)).is_true()
	assert_bool(seams.kasse_setzen(w.konto(2), -1)).is_true()
	return w


func _stand(w: Wirtschaft) -> PackedInt64Array:
	var r: PackedInt64Array = PackedInt64Array()
	for b: int in [1, 2]:
		var k: Konto = w.konto(b)
		r.append_array([k.kasse, k.schuld, k.zustand(), k.hauptbuch.size()])
	r.append(w.naechster_stichtag_s())
	return r


# AC-1
func test_werte_je_besitzer_gleichen_dem_konto() -> void:
	var w: Wirtschaft = _wirtschaft()
	var s: WirtschaftLesesicht = w.lesesicht_aufbauen(1)
	for b: int in [1, 2]:
		assert_int(s.schuld_von(b)).is_equal(w.konto(b).schuld)
		assert_int(s.zustand_von(b)).is_equal(w.konto(b).zustand())
		assert_int(s.rahmen_von(b)).is_equal(w.lesesicht_aufbauen(b).rahmen)
	assert_int(s.schuld_von(1)).is_equal(100_000)
	assert_int(s.schuld_von(2)).is_equal(500_000)
	assert_int(s.zustand_von(1)).is_equal(Konto.Zustand.GEDECKT)
	assert_int(s.zustand_von(2)).is_equal(Konto.Zustand.IM_DISPO)
	assert_int(s.rahmen_von(1)).is_equal(s.rahmen)
	assert_int(s.rahmen_von(1)).is_equal(3_600_000 * 2)
	assert_int(s.rahmen_von(2)).is_equal(3_600_000)
	assert_int(s.schuld_von(1)).is_equal(s.schuld)
	assert_int(s.zustand_von(1)).is_equal(s.zustand)


# AC-2
func test_ohne_konto_liefern_die_methoden_null_und_gedeckt() -> void:
	var s: WirtschaftLesesicht = _wirtschaft().lesesicht_aufbauen(1)
	assert_int(s.rahmen_von(3)).is_equal(0)
	assert_int(s.schuld_von(3)).is_equal(0)
	assert_int(s.zustand_von(3)).is_equal(Konto.Zustand.GEDECKT)
	assert_bool(s.hat_konto(3)).is_false()


# AC-3
func test_lesen_ist_rein_und_wiederholbar() -> void:
	var w: Wirtschaft = _wirtschaft()
	var vorher: PackedInt64Array = _stand(w)
	var s: WirtschaftLesesicht = w.lesesicht_aufbauen(1)
	var a: Array[int] = [s.rahmen_von(2), s.schuld_von(2), s.zustand_von(2)]
	var b: Array[int] = [s.rahmen_von(2), s.schuld_von(2), s.zustand_von(2)]
	assert_array(a).is_equal(b)
	s.rahmen_je_besitzer[2] = 1
	s.schuld_je_besitzer[2] = 1
	s.zustand_je_besitzer[2] = Konto.Zustand.GEDECKT
	assert_array(_stand(w)).is_equal(vorher)
	var s2: WirtschaftLesesicht = w.lesesicht_aufbauen(1)
	assert_int(s2.rahmen_von(2)).is_equal(3_600_000)
	assert_int(s2.schuld_von(2)).is_equal(500_000)
	assert_int(s2.zustand_von(2)).is_equal(Konto.Zustand.IM_DISPO)
