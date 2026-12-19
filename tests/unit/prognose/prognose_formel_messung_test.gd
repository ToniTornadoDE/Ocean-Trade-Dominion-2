## Prognose Story 004: Formeln `erl`, `be`, `delta` und `basis_m` (GDD prognose.md, AC-13, AC-16, AC-17, AC-18).
## Reine Ganzzahl-Funktionen über `wert_kumuliert`; gerechnet wird gegen den `WA-Double`, den echten Leseweg baut
## Story 020. Werte stammen aus der GDD (Beispieltabellen und Fixtures P0, PG-1, „zweites Schiff“).
extends GdUnitTestSuite

const P0: GDScript = preload("res://tests/fixtures/prognose/prognose_p0.gd")
const ZWEITES_SCHIFF: GDScript = preload("res://tests/fixtures/prognose/prognose_zweites_schiff.gd")
const WA_DOUBLE: GDScript = preload("res://tests/fixtures/prognose/prognose_wa_double.gd")

const START_S: int = 1_700_000_000
const ERLOES_BASIS: Array[int] = [97_167, 388_667, 1_166_000, 2_332_000, 4_664_000]
const BETRIEBSERGEBNIS_BASIS: Array[int] = [63_834, 255_334, 766_000, 1_532_000, 3_064_000]
const DELTA_ZWEITES_SCHIFF: Array[int] = [-33_333, -33_333, 100_000, 500_000, 1_200_000]


func _basis() -> PrognoseWertQuelle:
	return WA_DOUBLE.linear(P0.ERLOES_TAG, P0.BETRIEB_TAG, START_S)


# AC-1 (GDD AC-13)
func test_erl_basis_linear_liefert_werte_der_gdd_tabelle() -> void:
	var basis: PrognoseWertQuelle = _basis()
	for i: int in P0.MESSPUNKTE_S.size():
		assert_int(PrognoseMessung.erl(basis, START_S, P0.MESSPUNKTE_S[i])).is_equal(ERLOES_BASIS[i])


func test_be_basis_linear_liefert_werte_der_gdd_tabelle() -> void:
	var basis: PrognoseWertQuelle = _basis()
	for i: int in P0.MESSPUNKTE_S.size():
		assert_int(PrognoseMessung.be(basis, START_S, P0.MESSPUNKTE_S[i])).is_equal(BETRIEBSERGEBNIS_BASIS[i])


# Zusatz ohne AC.
func test_erl_und_be_ziehen_den_wert_zum_start_ab() -> void:
	var q: PrognoseWertQuelle = WA_DOUBLE.skript({
		PrognoseWertQuelle.ART_ERLOES: {START_S: 500, START_S + 3600: 1700},
		PrognoseWertQuelle.ART_BETRIEBSERGEBNIS: {START_S: -200, START_S + 3600: 100},
	})
	assert_int(PrognoseMessung.erl(q, START_S, 3600)).is_equal(1200)
	assert_int(PrognoseMessung.be(q, START_S, 3600)).is_equal(300)


# AC-2 (GDD AC-16)
func test_delta_zweites_schiff_liefert_werte_der_gdd_tabelle() -> void:
	var basis: PrognoseWertQuelle = _basis()
	var kandidat: PrognoseWertQuelle = ZWEITES_SCHIFF.fork_double(basis, START_S, P0.MESSPUNKTE_S)
	for i: int in P0.MESSPUNKTE_S.size():
		assert_int(PrognoseMessung.delta(kandidat, basis, START_S, P0.MESSPUNKTE_S[i])).is_equal(DELTA_ZWEITES_SCHIFF[i])


# AC-3 (GDD AC-17)
func test_delta_ueber_dem_deckel_wird_geklemmt() -> void:
	var basis: PrognoseWertQuelle = WA_DOUBLE.skript({PrognoseWertQuelle.ART_BETRIEBSERGEBNIS: {START_S: 0, START_S + 3600: 0, START_S + 14400: 0}})
	var kandidat: PrognoseWertQuelle = WA_DOUBLE.skript({PrognoseWertQuelle.ART_BETRIEBSERGEBNIS: {
		START_S: 0,
		START_S + 3600: PrognoseMessung.DECKEL + 1,
		START_S + 14400: -(PrognoseMessung.DECKEL + 1)}})
	assert_int(PrognoseMessung.delta(kandidat, basis, START_S, 3600)).is_equal(9_000_000_000_000_000)
	assert_int(PrognoseMessung.delta(kandidat, basis, START_S, 14400)).is_equal(-9_000_000_000_000_000)


# Zusatz ohne AC.
func test_delta_mit_extremwerten_laeuft_nicht_ueber() -> void:
	var gross: int = 9_223_372_036_854_775_807
	var basis: PrognoseWertQuelle = WA_DOUBLE.skript({PrognoseWertQuelle.ART_BETRIEBSERGEBNIS: {START_S: 0, START_S + 3600: -gross}})
	var kandidat: PrognoseWertQuelle = WA_DOUBLE.skript({PrognoseWertQuelle.ART_BETRIEBSERGEBNIS: {START_S: 0, START_S + 3600: gross}})
	assert_int(PrognoseMessung.delta(kandidat, basis, START_S, 3600)).is_equal(PrognoseMessung.DECKEL)
	assert_int(PrognoseMessung.delta(basis, kandidat, START_S, 3600)).is_equal(-PrognoseMessung.DECKEL)


# Zusatz ohne AC: Unter dem Deckel bleibt delta unverändert, in beide Richtungen.
func test_delta_unter_dem_deckel_bleibt_unveraendert() -> void:
	var basis: PrognoseWertQuelle = WA_DOUBLE.skript({PrognoseWertQuelle.ART_BETRIEBSERGEBNIS: {START_S: 0, START_S + 3600: 5}})
	var kandidat: PrognoseWertQuelle = WA_DOUBLE.skript({PrognoseWertQuelle.ART_BETRIEBSERGEBNIS: {START_S: 0, START_S + 3600: 12}})
	assert_int(PrognoseMessung.delta(kandidat, basis, START_S, 3600)).is_equal(7)
	assert_int(PrognoseMessung.delta(basis, kandidat, START_S, 3600)).is_equal(-7)


# Zusatz ohne AC: Genau auf dem Deckel bleibt delta der Deckel; darüber wird er es.
func test_delta_auf_und_ueber_dem_deckel_ist_der_deckel() -> void:
	var null_basis: PrognoseWertQuelle = WA_DOUBLE.skript({PrognoseWertQuelle.ART_BETRIEBSERGEBNIS: {START_S: 0, START_S + 3600: 0}})
	var auf: PrognoseWertQuelle = WA_DOUBLE.skript({PrognoseWertQuelle.ART_BETRIEBSERGEBNIS: {START_S: 0, START_S + 3600: PrognoseMessung.DECKEL}})
	var ueber: PrognoseWertQuelle = WA_DOUBLE.skript({PrognoseWertQuelle.ART_BETRIEBSERGEBNIS: {START_S: 0, START_S + 3600: PrognoseMessung.DECKEL + 5}})
	assert_int(PrognoseMessung.delta(auf, null_basis, START_S, 3600)).is_equal(PrognoseMessung.DECKEL)
	assert_int(PrognoseMessung.delta(ueber, null_basis, START_S, 3600)).is_equal(PrognoseMessung.DECKEL)


# Zusatz ohne AC: Sättigung der Differenz in erl und be (int64-Grenzen) läuft nicht über.
func test_erl_und_be_saettigen_die_differenz_an_den_int64_grenzen() -> void:
	var gross: int = 9_223_372_036_854_775_807
	var q: PrognoseWertQuelle = WA_DOUBLE.skript({
		PrognoseWertQuelle.ART_ERLOES: {START_S: -5, START_S + 3600: gross},
		PrognoseWertQuelle.ART_BETRIEBSERGEBNIS: {START_S: 5, START_S + 3600: -gross},
	})
	assert_int(PrognoseMessung.erl(q, START_S, 3600)).is_equal(gross)
	assert_int(PrognoseMessung.be(q, START_S, 3600)).is_equal(-gross - 1)


# Zusatz ohne AC: Der WA-Double meldet erzwungene Sättigung über `wert_gueltig`.
func test_wa_double_saettigen_macht_wert_gueltig_falsch() -> void:
	var q: PrognoseWertQuelle = _basis()
	assert_bool(q.wert_gueltig(PrognoseWertQuelle.ART_ERLOES, START_S + 3600)).is_true()
	q.call(&"saettigen", PrognoseWertQuelle.ART_ERLOES, START_S + 3600)
	assert_bool(q.wert_gueltig(PrognoseWertQuelle.ART_ERLOES, START_S + 3600)).is_false()
	assert_bool(q.wert_gueltig(PrognoseWertQuelle.ART_BETRIEBSERGEBNIS, START_S + 3600)).is_true()
	assert_bool(q.wert_gueltig(PrognoseWertQuelle.ART_ERLOES, START_S + 14400)).is_true()


# Zusatz ohne AC.
func test_deckel_liegt_unter_2_hoch_53() -> void:
	assert_int(PrognoseMessung.DECKEL).is_equal(9_000_000_000_000_000)
	assert_bool(PrognoseMessung.DECKEL < (1 << 53)).is_true()


# AC-4 (GDD AC-18)
func test_basis_m_nimmt_den_erloes_wenn_er_groesser_ist() -> void:
	assert_int(PrognoseMessung.basis_m(3600, 97_167, P0.BK_MIN, Fehlerzaehler.new())).is_equal(97_167)


func test_basis_m_ohne_erloes_nimmt_den_betrieb_des_guenstigsten_schiffs() -> void:
	assert_int(PrognoseMessung.basis_m(3600, 0, P0.BK_MIN, Fehlerzaehler.new())).is_equal(33_333)
	assert_int(PrognoseMessung.basis_m(172_800, 0, P0.BK_MIN, Fehlerzaehler.new())).is_equal(1_600_000)


func test_basis_m_ist_nie_null_auch_mit_bk_min_1() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	for m: int in P0.MESSPUNKTE_S:
		assert_int(PrognoseMessung.basis_m(m, 0, 1, fehler)).is_greater_equal(1)
	assert_int(PrognoseMessung.basis_m(1, 0, 1, fehler)).is_equal(1)
	assert_int(fehler.wert).is_equal(0)


# Zusatz ohne AC.
func test_basis_m_klemmt_den_erloes_am_deckel() -> void:
	assert_int(PrognoseMessung.basis_m(3600, PrognoseMessung.DECKEL + 1, P0.BK_MIN, Fehlerzaehler.new())) \
			.is_equal(PrognoseMessung.DECKEL)


# Zusatz ohne AC.
func test_basis_m_negativer_erloes_zaehlt_nicht() -> void:
	assert_int(PrognoseMessung.basis_m(3600, -5, P0.BK_MIN, Fehlerzaehler.new())).is_equal(33_333)


# Zusatz ohne AC: An allen fünf Messpunkten der GDD übersteigt der Erlös den Betrieb eines Schiffs; basis_m ist der Erlös.
func test_basis_m_mit_allen_messpunkten_der_gdd_tabelle_ist_der_erloes() -> void:
	for i: int in P0.MESSPUNKTE_S.size():
		assert_int(PrognoseMessung.basis_m(P0.MESSPUNKTE_S[i], ERLOES_BASIS[i], P0.BK_MIN, Fehlerzaehler.new())).is_equal(ERLOES_BASIS[i])
