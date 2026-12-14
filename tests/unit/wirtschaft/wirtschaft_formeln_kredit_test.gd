## Prüft Zinsen, Tilgung und Kreditrahmen (Wirtschaft und Abrechnung Story 005, GDD AC-5 bis AC-7).
extends GdUnitTestSuite

const ZINS_BP: int = 100
const ZINSDECKEL_PM: int = 150
const TILGUNG_PM: int = 300
const RAHMEN_PM: int = 500

## Je Zeile: schuld, kasse_nach_saldo, erloese_periode, erwartete Zinsen (AC-5).
const ZINSEN: Array[Array] = [
	[3_600_000, 5_000_000, 1_166_000, 36_000], [3_600_000, 5_000_000, 100_000, 15_000],
	[3_600_000, -1_000_000, 0, 0], [0, -400_000, 1_000_000, 4_000],
	[0, 400_000, 1_000_000, 0], [50, 0, 1_000_000, 1], [49, 0, 1_000_000, 0],
	[1_000_000, 0, 3, 0], [1_000_000, 0, 4, 1],
]
## Je Zeile: saldo, schuld, kasse_nach_zinsen, erwartete Tilgung (AC-6).
const TILGUNG: Array[Array] = [
	[766_000, 3_600_000, 5_000_000, 229_800], [766_000, 100_000, 5_000_000, 100_000],
	[766_000, 3_600_000, 50_000, 50_000], [0, 3_600_000, 5_000_000, 0],
	[-400_000, 3_600_000, 5_000_000, 0], [766_000, 0, 5_000_000, 0],
	[766_000, 3_600_000, 0, 0], [766_000, 3_600_000, -1, 0], [1, 3_600_000, 5_000_000, 0],
	[2, 3_600_000, 5_000_000, 1], [5, 3_600_000, 5_000_000, 2],
]
## Je Zeile: Anzahl K, Anzahl H, kaufpreis eines Fremdschiffs (0 = keins), flottenwert, rahmen (AC-7).
const RAHMEN: Array[Array] = [
	[1, 0, 0, 7_200_000, 3_600_000], [2, 0, 0, 14_400_000, 7_200_000],
	[2, 1, 0, 38_400_000, 19_200_000], [0, 0, 0, 0, 0], [0, 0, 3, 3, 2],
]


func test_ac5_zinsen_tabelle() -> void:
	for z: Array in ZINSEN:
		var f: Fehlerzaehler = Fehlerzaehler.new()
		assert_int(WirtschaftFormeln.zinsen(z[0], z[1], z[2], ZINS_BP, ZINSDECKEL_PM, f)) \
				.is_equal(z[3])
		assert_int(f.wert).is_equal(0)


func test_ac5_groesster_wert_ohne_ueberlauf() -> void:
	var f: Fehlerzaehler = Fehlerzaehler.new()
	var z: int = WirtschaftFormeln.zinsen(1_000_000_000_000_000, 0, 1_000_000_000_000_000,
			WirtschaftRegeldaten.ZINS_BP_MAX, WirtschaftRegeldaten.ZINSDECKEL_PM_MAX, f)
	assert_int(z).is_equal(200_000_000_000_000)
	assert_int(f.wert).is_equal(0)


func test_ac6_tilgung_tabelle_und_nichtnegativ() -> void:
	for z: Array in TILGUNG:
		var f: Fehlerzaehler = Fehlerzaehler.new()
		var t: int = WirtschaftFormeln.tilgung(z[0], z[1], z[2], TILGUNG_PM, f)
		assert_int(t).is_equal(z[3])
		assert_int(f.wert).is_equal(0)
		assert_bool(z[2] - t >= 0 or z[2] < 0).is_true()
		assert_bool(z[1] - t >= 0).is_true()


func test_ac7_flottenwert_und_kreditrahmen() -> void:
	for z: Array in RAHMEN:
		var flotte: Dictionary[StringName, int] = {}
		var preis: Dictionary[StringName, int] = {}
		flotte[RegeldatenWa0.KLASSE_K] = z[0]
		flotte[RegeldatenWa0.KLASSE_H] = z[1]
		preis[RegeldatenWa0.KLASSE_K] = RegeldatenWa0.KAUFPREIS_K
		preis[RegeldatenWa0.KLASSE_H] = RegeldatenWa0.KAUFPREIS_H
		if z[2] > 0:
			flotte[&"X"] = 1
			preis[&"X"] = z[2]
		var senke: FehlerPort = FehlerPort.new()
		var f: Fehlerzaehler = Fehlerzaehler.new()
		var wert: int = WirtschaftFormeln.flottenwert(flotte, preis, senke)
		assert_int(wert).is_equal(z[3])
		assert_int(WirtschaftFormeln.kreditrahmen(wert, RAHMEN_PM, f)).is_equal(z[4])
		assert_int(senke.wert()).is_equal(0)
		assert_int(f.wert).is_equal(0)
