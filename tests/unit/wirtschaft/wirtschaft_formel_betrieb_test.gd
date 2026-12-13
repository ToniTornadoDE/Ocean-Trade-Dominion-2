## Prüft die Formel `betrieb_periode` (Wirtschaft und Abrechnung Story 004, GDD AC-4).
extends GdUnitTestSuite

const K: StringName = RegeldatenWa0.KLASSE_K
const H: StringName = RegeldatenWa0.KLASSE_H
const T_S: int = 21600

## Je Zeile: Verschiebung von t_s, Verschiebung von t_e (beide von 0), Zahl K, Zahl H,
## Kaufsekunde einer K-Marke (-1 = keine), Ergebnis.
const WERTE: Array[Array] = [
	[21600, 64800, 1, 0, -1, 400_000], [21600, 64800, 2, 0, 32400, 700_000],
	[21600, 64800, 0, 1, -1, 1_300_000], [21600, 64800, 2, 1, -1, 2_100_000],
	[0, 21600, 1, 0, -1, 200_000], [30000, 64800, 1, 0, -1, 322_222],
	[21600, 21601, 1, 0, -1, 9],
]


func _flotte(n_k: int, n_h: int) -> Dictionary[StringName, int]:
	var f: Dictionary[StringName, int] = {}
	if n_k > 0:
		f[K] = n_k
	if n_h > 0:
		f[H] = n_h
	return f


func _marken(kaufsekunde: int, anzahl: int = 1) -> Array[Kaufmarke]:
	var m: Array[Kaufmarke] = []
	if kaufsekunde >= 0:
		for i: int in anzahl:
			m.append(Kaufmarke.neu(K, kaufsekunde))
	return m


func _tag_wa0() -> Dictionary[StringName, int]:
	return {K: RegeldatenWa0.BETRIEBSKOSTEN_TAG_K, H: RegeldatenWa0.BETRIEBSKOSTEN_TAG_H}


func test_ac4_werte_wa0_ohne_fehler() -> void:
	for z: Array in WERTE:
		var senke: FehlerPort = FehlerPort.new()
		var r: int = WirtschaftFormeln.betrieb_periode(_flotte(z[2], z[3]), _marken(z[4]),
				z[0], z[1], _tag_wa0(), senke)
		assert_int(r).is_equal(z[5])
		assert_int(senke.wert()).is_equal(0)


func test_ac4_wa_r_rundung_auf_der_summe() -> void:
	var tag: Dictionary[StringName, int] = {K: 43_200, H: 43_200}
	var senke: FehlerPort = FehlerPort.new()
	var r: int = WirtschaftFormeln.betrieb_periode(_flotte(1, 1), _marken(-1), 21600, 21601,
			tag, senke)
	assert_int(r).is_equal(1)
	assert_int(senke.wert()).is_equal(0)
	# Je Klasse gerundet ergäbe 1 + 1 = 2.
	var f: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(Festkomma.rund_div(43_200, 86_400, f) * 2).is_equal(2)


func test_ac4_reihenfolge_der_klassen_aendert_nichts() -> void:
	var tag_h_zuerst: Dictionary[StringName, int] = {H: 2_600_000, K: 800_000}
	var flotte_h_zuerst: Dictionary[StringName, int] = {H: 1, K: 2}
	var senke: FehlerPort = FehlerPort.new()
	assert_int(WirtschaftFormeln.betrieb_periode(flotte_h_zuerst, _marken(-1), 21600, 64800,
			tag_h_zuerst, senke)).is_equal(2_100_000)
	var tag_wa_r: Dictionary[StringName, int] = {H: 43_200, K: 43_200}
	var flotte_wa_r: Dictionary[StringName, int] = {H: 1, K: 1}
	assert_int(WirtschaftFormeln.betrieb_periode(flotte_wa_r, _marken(-1), 21600, 21601,
			tag_wa_r, senke)).is_equal(1)
	assert_int(senke.wert()).is_equal(0)


func test_ac4_abweichung_zwei_marken_bei_einem_schiff() -> void:
	var senke: FehlerPort = FehlerPort.new()
	var r: int = WirtschaftFormeln.betrieb_periode(_flotte(1, 1), _marken(T_S + 30_000, 2),
			T_S, 64800, _tag_wa0(), senke)
	assert_int(r).is_equal(1_300_000)
	assert_int(senke.wert()).is_equal(1)


func test_ac4_abweichung_marke_ohne_schiff() -> void:
	var senke: FehlerPort = FehlerPort.new()
	var r: int = WirtschaftFormeln.betrieb_periode(_flotte(0, 0), _marken(T_S), T_S, 64800,
			_tag_wa0(), senke)
	assert_int(r).is_equal(0)
	assert_int(senke.wert()).is_equal(1)


func test_ac4_negative_sekunden_zaehlen_null_und_einen_fehler() -> void:
	var senke: FehlerPort = FehlerPort.new()
	# Eine Marke bei t_s + 50 000 bei einer Dauer von 43 200: Sekunden wären negativ.
	var r: int = WirtschaftFormeln.betrieb_periode(_flotte(1, 0), _marken(T_S + 50_000), T_S,
			64800, _tag_wa0(), senke)
	assert_int(r).is_equal(0)
	assert_int(senke.wert()).is_equal(1)
