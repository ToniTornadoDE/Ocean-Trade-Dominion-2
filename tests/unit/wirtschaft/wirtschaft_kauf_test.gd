## Prüft `kauf_pruefen` und `kauf_buchen` von Wirtschaft (Story 010, GDD AC-13, AC-15, AC-16).
extends GdUnitTestSuite

const T_KAUF: int = 10_800


## LesesichtRegister mit einstellbarer Weltsekunde.
class ZeitRegister extends LesesichtRegister:
	var sekunde: int = 0

	func laufzeit_s() -> int:
		return sekunde


func _wirtschaft(port: FehlerPort) -> Wirtschaft:
	var besitzer: Array[int] = [1, 2]
	var w: Wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(),
			WeltdatenW1.new(), SrLesesichtDouble.new(), besitzer)
	w.fehler_port_setzen(port)
	var zeit: ZeitRegister = ZeitRegister.new()
	zeit.sekunde = T_KAUF
	w.startzustand_anlegen(Gruendung.new(), zeit)
	return w


# AC-13
func test_kauf_pruefen_antwortet_nach_tabelle_und_aendert_nichts() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = _wirtschaft(port)
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	var faelle: Array = [
		[1, 10_000_000, 7_200_000, &"ok"],
		[1, 7_200_000, 7_200_000, &"ok"],
		[1, 7_199_999, 7_200_000, &"kasse_reicht_nicht"],
		[1, -1, 1, &"kasse_reicht_nicht"],
		[1, 10_000_000, 0, &"betrag_ungueltig"],
		[3, 0, 0, &"betrag_ungueltig"],
		[3, 0, 100, &"kein_konto"],
		[0, 0, 100, &"kein_konto"],
	]
	for f: Array in faelle:
		if w.konto(f[0]) != null:
			seams.kasse_setzen(w.konto(f[0]), f[1])
		var kasse_vorher: int = w.konto(1).kasse
		assert_str(String(w.kauf_pruefen(f[0], f[2]))).is_equal(String(f[3]))
		assert_int(w.konto(1).kasse).is_equal(kasse_vorher)
		assert_int(w.konto(1).hauptbuch.size()).is_equal(0)
		assert_int(w.konto(1).kaufmarken.size()).is_equal(0)
		assert_int(port.wert()).is_equal(0)


# AC-13
func test_api_kauf_pruefen_liefert_bool() -> void:
	var w: Wirtschaft = _wirtschaft(FehlerPort.new())
	assert_bool(w.api().kauf_pruefen(1, 7_200_000)).is_true()
	assert_bool(w.api().kauf_pruefen(1, 10_000_001)).is_false()
	assert_bool(w.api().kauf_pruefen(3, 1)).is_false()


# AC-15
func test_kauf_buchen_ohne_pruefung_mit_zu_kleiner_kasse_geht_in_den_dispo() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = _wirtschaft(port)
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	seams.kasse_setzen(w.konto(1), 1_000_000)
	assert_int(w.konto(1).zustand()).is_equal(Konto.Zustand.GEDECKT)

	var ergebnis: Variant = seams.kauf_buchen_ohne_pruefung(w.kauf_buchen,
			[1, 7_200_000, Wirtschaft.KAUF_ART_SCHIFF, 1])

	var k: Konto = w.konto(1)
	assert_bool(ergebnis).is_true()
	assert_int(k.kasse).is_equal(-6_200_000)
	assert_int(port.wert()).is_equal(1)
	assert_int(k.zustand()).is_equal(Konto.Zustand.IM_DISPO)
	assert_int(k.hauptbuch.size()).is_equal(1)
	assert_int(k.hauptbuch[0].art).is_equal(HauptbuchZeile.Art.KAUF)
	assert_int(k.hauptbuch[0].betrag).is_equal(7_200_000)
	assert_int(k.periode.kaeufe).is_equal(7_200_000)


# Kaufmarke (GDD Regel 7), Beleg für AC-14 in Story 014
func test_schiffskauf_legt_marke_an_andere_art_nicht() -> void:
	var w: Wirtschaft = _wirtschaft(FehlerPort.new())
	assert_bool(w.kauf_buchen(1, 1_000, Wirtschaft.KAUF_ART_SCHIFF, 1)).is_true()
	assert_int(w.konto(1).kaufmarken.size()).is_equal(1)
	assert_int(w.konto(1).kaufmarken[0].kaufsekunde).is_equal(T_KAUF)
	assert_bool(w.kauf_buchen(1, 1_000, Wirtschaft.KAUF_ART_SCHIFF + 1, 0)).is_true()
	assert_int(w.konto(1).kaufmarken.size()).is_equal(1)
	assert_int(w.konto(1).zeile_suchen(0, HauptbuchZeile.Art.KAUF).betrag).is_equal(2_000)
	assert_int(w.konto(1).kasse).is_equal(10_000_000 - 2_000)


# AC-16
func test_kauf_buchen_ungueltig_bucht_nichts_und_zaehlt_e() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = _wirtschaft(port)
	var faelle: Array = [
		[1, 0, Wirtschaft.KAUF_ART_SCHIFF, 1],
		[1, -5, Wirtschaft.KAUF_ART_SCHIFF, 1],
		[3, 7_200_000, Wirtschaft.KAUF_ART_SCHIFF, 1],
		[1, 7_200_000, Wirtschaft.KAUF_ART_SCHIFF, 99],
	]
	var erwartet: int = 0
	for f: Array in faelle:
		assert_bool(w.kauf_buchen(f[0], f[1], f[2], f[3])).is_false()
		# Nur der Spieler (Besitzer 1) zählt in E; Besitzer 3 ist nicht der Spieler (Story 013, AC-B1).
		if f[0] == KommandoDienst.BESITZER_SPIELER:
			erwartet += 1
		assert_int(port.wert()).is_equal(erwartet)
		var k: Konto = w.konto(1)
		assert_int(k.kasse).is_equal(10_000_000)
		assert_int(k.hauptbuch.size()).is_equal(0)
		assert_int(k.periode.kaeufe).is_equal(0)
		assert_int(k.kaufmarken.size()).is_equal(0)


# Kaufsekunde nach Laden und im Fork: das Register kommt aus nach_laden_ableiten.
func test_kaufsekunde_folgt_dem_register_nach_kopie_und_ableiten() -> void:
	var w: Wirtschaft = _wirtschaft(FehlerPort.new())
	var kopie: Wirtschaft = w.kopieren() as Wirtschaft
	kopie.fehler_port_setzen(FehlerPort.new())
	var fork_zeit: ZeitRegister = ZeitRegister.new()
	fork_zeit.sekunde = 50_000
	kopie.nach_laden_ableiten(fork_zeit)
	assert_bool(kopie.kauf_buchen(1, 1_000, Wirtschaft.KAUF_ART_SCHIFF, 1)).is_true()
	assert_int(kopie.konto(1).kaufmarken[0].kaufsekunde).is_equal(50_000)
	assert_bool(w.kauf_buchen(1, 1_000, Wirtschaft.KAUF_ART_SCHIFF, 1)).is_true()
	assert_int(w.konto(1).kaufmarken[0].kaufsekunde).is_equal(T_KAUF)
