## Prüft Schritte 5 und 6 des Stichtags von Wirtschaft: Hauptbuch, Falten, neue Periode
## (Story 015, GDD AC-10, AC-24, AC-34, AC-35). Sekunden sind absolut ab `T_W`.
extends GdUnitTestSuite

const T_W: int = WirtschaftSzenario.T_W
const GRENZE: int = 9_223_372_036_854_775_807


func _kommando_tilgen(betrag: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = Wirtschaft.KOMMANDO_KREDIT_TILGEN
	k.besitzer = 1
	k.nutzdaten = {Wirtschaft.NUTZ_BETRAG: betrag}
	return k


# AC-10
func test_ac10_ablieferungen_ergeben_eine_erloeszeile_der_periode_41531() -> void:
	var w: Wirtschaft = WirtschaftSzenario.wirtschaft_bauen(FehlerPort.new(), 0, T_W)
	w.fracht_abgeliefert(1, 1, 2, 10)
	w.fracht_abgeliefert(1, 1, 3, 5)
	w.fracht_abgeliefert(1, 2, 3, 1)

	w.stichtag_rechnen(w.konto(1), T_W + 21_600)

	var k: Konto = w.konto(1)
	var zeile: HauptbuchZeile = k.zeile_suchen(41_531, HauptbuchZeile.Art.ERLOES)
	assert_int(zeile.betrag).is_equal(167_000)
	assert_int(zeile.teu).is_equal(16)
	assert_int(k.hauptbuch.size()).is_equal(1)


# Schritt 5: nur Beträge ungleich 0 werden Zeilen; Betrieb, Zins und Tilgung stehen darin
func test_ac20_zeilen_der_periode_41532_und_neue_periode() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = WirtschaftSzenario.wirtschaft_bauen(port, 1, T_W + 21_600)
	var k: Konto = w.konto(1)
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	seams.kasse_setzen(k, 13_600_000)
	seams.schuld_setzen(k, 3_600_000)
	w.fracht_abgeliefert(1, 1, 3, 6)
	w.fracht_abgeliefert(1, 1, 2, 152)
	var marke: Array[Kaufmarke] = [Kaufmarke.neu(Wirtschaft.klassen_schluessel(1), T_W + 21_600)]
	seams.kaufmarken_setzen(k, marke)

	w.stichtag_rechnen(k, T_W + 64_800)

	assert_int(k.zeile_suchen(41_532, HauptbuchZeile.Art.ERLOES).betrag).is_equal(1_166_000)
	assert_int(k.zeile_suchen(41_532, HauptbuchZeile.Art.ERLOES).teu).is_equal(158)
	assert_int(k.zeile_suchen(41_532, HauptbuchZeile.Art.BETRIEB).betrag).is_equal(400_000)
	assert_int(k.zeile_suchen(41_532, HauptbuchZeile.Art.ZINS).betrag).is_equal(36_000)
	assert_int(k.zeile_suchen(41_532, HauptbuchZeile.Art.TILGUNG).betrag).is_equal(229_800)
	assert_int(k.hauptbuch.size()).is_equal(4)
	assert_int(k.periode.nummer).is_equal(41_533)
	assert_int(k.periode.beginn_s).is_equal(T_W + 64_800)
	assert_int(k.periode.erloese).is_equal(0)
	assert_int(k.periode.teu).is_equal(0)
	assert_int(k.periode.tilgungen).is_equal(0)
	assert_int(k.kaufmarken.size()).is_equal(0)
	assert_int(w.naechster_stichtag_s()).is_equal(T_W + 108_000)
	assert_int(port.wert()).is_equal(0)


func test_nullbetraege_ergeben_keine_zeile() -> void:
	var w: Wirtschaft = WirtschaftSzenario.wirtschaft_bauen(FehlerPort.new(), 0, T_W)

	w.stichtag_rechnen(w.konto(1), T_W + 21_600)

	assert_int(w.konto(1).hauptbuch.size()).is_equal(0)
	assert_int(w.konto(1).periode.nummer).is_equal(41_532)


func test_stichtagssekunde_liefert_den_folgenden_stichtag() -> void:
	var w: Wirtschaft = WirtschaftSzenario.wirtschaft_bauen(FehlerPort.new(), 0, T_W)

	w.stichtag_rechnen(w.konto(1), T_W + 21_600)

	assert_int(w.naechster_stichtag_s()).is_equal(T_W + 64_800)


# AC-24
func test_ac24_manuelle_und_automatische_tilgung_teilen_eine_zeile() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = WirtschaftSzenario.wirtschaft_bauen(port, 1, T_W + 21_600)
	var k: Konto = w.konto(1)
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	seams.kasse_setzen(k, 13_600_000)
	seams.schuld_setzen(k, 3_600_000)
	w.fracht_abgeliefert(1, 1, 3, 6)
	w.fracht_abgeliefert(1, 1, 2, 152)
	w.kommando_anwenden(_kommando_tilgen(1_000_000))
	assert_int(k.kasse).is_equal(12_600_000)
	assert_int(k.schuld).is_equal(2_600_000)

	var ergebnis: StichtagErgebnis = w.stichtag_rechnen(k, T_W + 64_800)

	assert_int(ergebnis.zinsen).is_equal(26_000)
	assert_int(ergebnis.tilgung).is_equal(229_800)
	assert_int(k.kasse).is_equal(13_110_200)
	assert_int(k.schuld).is_equal(2_370_200)
	assert_int(k.zeile_suchen(41_532, HauptbuchZeile.Art.TILGUNG).betrag).is_equal(1_229_800)
	assert_int(k.hauptbuch.size()).is_equal(4)


# AC-34, erster Teil: Kasse sättigt
func test_ac34_kasse_saettigt_und_e_steigt_um_eins() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = WirtschaftSzenario.wirtschaft_bauen(port, 0, T_W)
	var k: Konto = w.konto(1)
	WirtschaftSeams.new(true).kasse_setzen(k, GRENZE - 100)
	assert_int(w.fracht_abgeliefert(1, 1, 2, 1)).is_equal(7_000)

	w.stichtag_rechnen(k, T_W + 21_600)

	assert_int(k.kasse).is_equal(GRENZE)
	assert_int(port.wert()).is_equal(1)


# AC-34, zweiter Teil: Summe seit Spielbeginn sättigt beim Falten
func test_ac34_summe_seit_beginn_saettigt_beim_falten() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = WirtschaftSzenario.wirtschaft_bauen(port, 0, T_W)
	var k: Konto = w.konto(1)
	WirtschaftSeams.new(true).summe_setzen(k, HauptbuchZeile.Art.ERLOES, GRENZE - 100, 0)
	var zeile: HauptbuchZeile = HauptbuchZeile.new()
	zeile.periodennummer = 1
	zeile.art = HauptbuchZeile.Art.ERLOES
	zeile.betrag = 1_000
	k.hauptbuch.append(zeile)

	w.stichtag_rechnen(k, T_W + 21_600)

	assert_int(k.summe.betraege[HauptbuchZeile.Art.ERLOES]).is_equal(GRENZE)
	assert_int(k.hauptbuch.size()).is_equal(0)
	assert_int(port.wert()).is_equal(1)


# AC-35
func test_ac35_periode_41531_ist_gefaltet_und_28_zeilen_bleiben() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = WirtschaftSzenario.wirtschaft_bauen(port, 1, T_W)

	var stichtage: int = WirtschaftSzenario.bis_stichtag_rechnen(w, T_W + 626_400)

	var k: Konto = w.konto(1)
	assert_int(stichtage).is_equal(15)
	assert_int(k.summe.betraege[HauptbuchZeile.Art.ERLOES]).is_equal(840_000)
	assert_int(k.summe.teu).is_equal(120)
	assert_int(k.summe.betraege[HauptbuchZeile.Art.BETRIEB]).is_equal(200_000)
	assert_int(k.hauptbuch.size()).is_equal(28)
	var kleinste: int = 1 << 62
	var groesste: int = 0
	for z: HauptbuchZeile in k.hauptbuch:
		kleinste = mini(kleinste, z.periodennummer)
		groesste = maxi(groesste, z.periodennummer)
	assert_int(kleinste).is_equal(41_532)
	assert_int(groesste).is_equal(41_545)
	assert_int(k.kasse).is_equal(28_560_000)
	assert_int(port.wert()).is_equal(0)
