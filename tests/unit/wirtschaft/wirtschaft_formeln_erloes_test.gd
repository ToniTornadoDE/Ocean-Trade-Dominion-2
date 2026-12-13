## Prüft die Formeln Erlös, nächster Stichtag und Periodennummer (Wirtschaft und Abrechnung
## Story 003, GDD AC-1 bis AC-3).
extends GdUnitTestSuite

const T_W: int = 1_794_096_000
const ZWEI_HOCH_40: int = 1_099_511_627_776

## Je Zeile: grund, je_sm, distanz, menge, erwartetes je_teu, erwarteter erloes.
const ERLOES: Array[Array] = [
	[2000, 50, 65, 1, 5250, 5250], [2000, 50, 400, 30, 22000, 660000],
	[2000, 50, 30, 1, 3500, 3500], [2000, 50, 1000, 1, 52000, 52000],
	[0, 1_000_000, 1000, 10_000, 1_000_000_000, 10_000_000_000_000],
]
## Je Zeile: t, erwarteter nächster Stichtag.
const STICHTAG: Array[Array] = [
	[0, 21600], [21599, 21600], [21600, 64800], [64799, 64800], [64800, 108000],
	[86399, 108000], [T_W, T_W + 21600], [ZWEI_HOCH_40, 1_099_511_647_200],
]
## Je Zeile: t_stichtag, erwartete Periodennummer.
const PERIODE: Array[Array] = [
	[21600, 1], [64800, 2], [108000, 3], [T_W + 21600, 41531], [T_W + 64800, 41532],
	[T_W + 108000, 41533], [T_W + 626400, 41545], [1_099_511_647_200, 25_451_659],
]


func test_ac1_erloes_tabelle_ohne_fehler() -> void:
	for z: Array in ERLOES:
		assert_int(WirtschaftFormeln.erloes_je_teu(z[0], z[1], z[2])).is_equal(z[4])
		assert_int(WirtschaftFormeln.erloes(z[3], z[4])).is_equal(z[5])


func test_ac1_gleicher_hafen_und_fehlendes_paar_nur_grundanteil() -> void:
	var welt: WeltdatenW1 = WeltdatenW1.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	for paar: Array in [[1, 1], [1, 99]]:
		var je_teu: int = WirtschaftFormeln.erloes_je_teu(2000, 50, welt.distanz(paar[0], paar[1]))
		assert_int(je_teu).is_equal(2000)
		assert_int(WirtschaftFormeln.erloes(10, je_teu)).is_equal(20000)
	assert_int(fehler.wert).is_equal(0)


func test_ac1_w1_paare_mit_wa0() -> void:
	var welt: WeltdatenW1 = WeltdatenW1.new()
	var r: WirtschaftRegeldaten = RegeldatenWa0.regeldaten()
	var erwartet: Array[Array] = [[1, 2, 7000], [1, 3, 17000], [2, 3, 12000]]
	for z: Array in erwartet:
		var d: int = welt.distanz(z[0], z[1])
		assert_int(WirtschaftFormeln.erloes_je_teu(r.erloes_grund, r.erloes_je_sm, d)).is_equal(z[2])


func test_ac2_naechster_stichtag_tabelle() -> void:
	for z: Array in STICHTAG:
		var f: Fehlerzaehler = Fehlerzaehler.new()
		assert_int(WirtschaftFormeln.naechster_stichtag(z[0], f)).is_equal(z[1])
		assert_int(f.wert).is_equal(0)


func test_ac2_eigenschaften_groesser_hoechstens_halber_tag_und_lage() -> void:
	for t: int in [0, 1, 21599, 21600, 43200, 64800, 86399, 86400, 123457, T_W, ZWEI_HOCH_40]:
		var s: int = WirtschaftFormeln.naechster_stichtag(t, Fehlerzaehler.new())
		assert_bool(s > t).is_true()
		assert_bool(s <= t + 43200).is_true()
		assert_bool(s % 86400 == 21600 or s % 86400 == 64800).is_true()


func test_ac2_t_null_ab_div_nicht_rund_div() -> void:
	# rund_div(21600, 43200) wäre 1 und ergäbe 64 800.
	var f: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(Festkomma.rund_div(21600, 43200, f)).is_equal(1)
	assert_int(WirtschaftFormeln.naechster_stichtag(0, f)).is_equal(21600)


func test_ac3_periode_nr_tabelle() -> void:
	for z: Array in PERIODE:
		var f: Fehlerzaehler = Fehlerzaehler.new()
		assert_int(WirtschaftFormeln.periode_nr(z[0], f)).is_equal(z[1])
		assert_int(f.wert).is_equal(0)


func test_ac3_bei_21600_ab_div_nicht_rund_div() -> void:
	# rund_div(21600, 43200) wäre 1, plus 1 ergäbe 2.
	var f: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(Festkomma.rund_div(21600, 43200, f)).is_equal(1)
	assert_int(WirtschaftFormeln.periode_nr(21600, f)).is_equal(1)


func test_t_w_liegt_auf_mitternacht() -> void:
	assert_int(T_W % 86400).is_equal(0)
	assert_int(WirtschaftFormeln.periode_nr(T_W + 21600, Fehlerzaehler.new()) - 1).is_equal(41530)
