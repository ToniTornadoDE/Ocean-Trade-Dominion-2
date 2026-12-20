## Prognose Story 018, Formeln ohne Kern: gleiche Forks und ungültiger Messpunkt (GDD AC-40, AC-41, Edge Cases „Kandidat
## und Basis gleich“, „Wert an einem Messpunkt ungültig“). Gerechnet wird gegen den `WA-Double`; Lauf und Abschluss mit
## echtem Kern (AC-2, Strich) stehen in `tests/integration/prognose/prognose_sonderfaelle_lauf_test.gd`.
extends GdUnitTestSuite

const P0: GDScript = preload("res://tests/fixtures/prognose/prognose_p0.gd")
const WA_DOUBLE: GDScript = preload("res://tests/fixtures/prognose/prognose_wa_double.gd")
const START_S: int = 1_700_000_000


func _quelle() -> PrognoseWertQuelle:
	return WA_DOUBLE.linear(P0.ERLOES_TAG, P0.BETRIEB_TAG, START_S)


# Stufe am Messpunkt m aus den Quellen (wie der Rechner: delta, basis_m, stufe_idx).
func _stufe(kandidat: PrognoseWertQuelle, basis: PrognoseWertQuelle, m: int) -> int:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var bezug: int = PrognoseMessung.basis_m(m, PrognoseMessung.erl(basis, START_S, m), P0.BK_MIN, fehler)
	var delta: int = PrognoseMessung.delta(kandidat, basis, START_S, m)
	return PrognoseStufe.stufe_idx(delta, bezug, P0.SCHWELLEN_PM[0], P0.SCHWELLEN_PM[1], P0.SCHWELLEN_PM[2])


# AC-1 (GDD AC-40): Gleiche Forks geben an allen Messpunkten Stufe 0, kein `lohnt_ab`.
func test_ac1_gleiche_forks_geben_stufe_0_und_kein_lohnt_ab() -> void:
	var stufen: Array[int] = []
	for m: int in P0.MESSPUNKTE_S:
		assert_int(PrognoseMessung.delta(_quelle(), _quelle(), START_S, m)).is_equal(0)
		stufen.append(_stufe(_quelle(), _quelle(), m))
	assert_array(stufen).is_equal([0, 0, 0, 0, 0])
	var lohnt: PrognoseLohntAb.Ergebnis = PrognoseLohntAb.rechnen(stufen, P0.MESSPUNKTE_S)
	assert_bool(lohnt.da).is_false()
	assert_int(lohnt.messpunkt_idx).is_equal(-1)


# AC-2 (GDD AC-41) liegt im Integrationstest: Er lässt Lauf und Abschluss mit dem Double laufen. Hier nur die Gültigkeitsprüfung.
func test_gueltigkeit_prueft_beide_arten_und_beide_forks() -> void:
	var m: int = 3600
	for art: StringName in [PrognoseWertQuelle.ART_ERLOES, PrognoseWertQuelle.ART_BETRIEBSERGEBNIS]:
		var basis: PrognoseWertQuelle = _quelle()
		var kandidat: PrognoseWertQuelle = _quelle()
		assert_bool(PrognoseMessung.messpunkt_gueltig(kandidat, basis, START_S, m)).is_true()
		basis.call(&"saettigen", art, START_S + m)
		assert_bool(PrognoseMessung.messpunkt_gueltig(kandidat, basis, START_S, m)).is_false()
		var basis2: PrognoseWertQuelle = _quelle()
		var kandidat2: PrognoseWertQuelle = _quelle()
		kandidat2.call(&"saettigen", art, START_S + m)
		assert_bool(PrognoseMessung.messpunkt_gueltig(kandidat2, basis2, START_S, m)).is_false()
