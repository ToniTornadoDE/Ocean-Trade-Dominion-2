## Prognose Story 013, Regeln ohne Kern: Ablage-Eintrag aus dem Lauf, kein Abschluss ohne Fork, ohne Eingriffs-ID und ohne
## laufenden Lauf (GDD Regel 12, Edge Cases „Bestätigen und Abschluss“). Lauf und Ablage sind von Hand gebaut, ohne Fork.
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")
const MESSPUNKTE_S: Array[int] = [3600, 14400, 43200, 86400, 172800]


func _lauf(erreicht: int, stufen: Array[int]) -> Prognose.Lauf:
	var lauf: Prognose.Lauf = Prognose.Lauf.new()
	lauf.messpunkte_s = MESSPUNKTE_S.duplicate()
	lauf.erreicht = erreicht
	lauf.stufen.append(stufen.duplicate())
	var deltas: Array = []
	for i: int in erreicht:
		deltas.append((i + 1) * 100)
		lauf.erl_basis.append((i + 1) * 1000)
	lauf.deltas.append(deltas)
	return lauf


func test_eintrag_aus_lauf_uebernimmt_die_erreichten_messpunkte() -> void:
	var ablage: PrognoseAblage = PrognoseAblage.new(256)
	var lauf: Prognose.Lauf = _lauf(2, [-1, 2] as Array[int])
	assert_bool(PrognoseAbschluss.eintrag_aus_lauf(ablage, lauf, 0, 9, 4, false)).is_true()
	var e: PrognoseAblage.Eintrag = ablage.eintrag(9)
	assert_int(e.erreicht).is_equal(2)
	assert_array(e.delta).is_equal([100, 200])
	assert_array(e.erl_basis).is_equal([1000, 2000])
	assert_int(e.stufe_idx).is_equal(2)
	assert_int(e.lohnt_ab_idx).is_equal(1)
	assert_int(e.art).is_equal(4)
	assert_bool(e.eigener_nachweis).is_false()
	assert_bool(e.vollstaendig).is_false()


func test_eintrag_ohne_messpunkt_bei_r_null() -> void:
	var ablage: PrognoseAblage = PrognoseAblage.new(256)
	assert_bool(PrognoseAbschluss.eintrag_aus_lauf(ablage, _lauf(0, [] as Array[int]), 0, 3, 1, true)).is_true()
	assert_int(ablage.eintrag(3).erreicht).is_equal(0)
	assert_bool(ablage.eintrag(3).eigener_nachweis).is_true()


func test_doppelte_eingriffs_id_legt_keinen_zweiten_eintrag_an() -> void:
	var ablage: PrognoseAblage = PrognoseAblage.new(256)
	var lauf: Prognose.Lauf = _lauf(1, [1] as Array[int])
	assert_bool(PrognoseAbschluss.eintrag_aus_lauf(ablage, lauf, 0, 9, 0, true)).is_true()
	assert_bool(PrognoseAbschluss.eintrag_aus_lauf(ablage, lauf, 0, 9, 0, true)).is_false()
	assert_int(ablage.groesse()).is_equal(1)


func _prognose() -> Prognose:
	var p: Prognose = Prognose.new()
	EINSTELLUNGEN.verdrahten(p, MESSPUNKTE_S.duplicate())
	p.nachweis_verdrahten(func(_k: Kommando) -> bool: return true, {&"takt_setzen": 7})
	return p


func _kommando(eingriff_id: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = &"takt_setzen"
	k.besitzer = 1
	k.nutzdaten = {&"linie": 1, &"stufe": 2}
	k.eingriff_id = eingriff_id
	return k


func test_wartender_lauf_ergibt_keinen_abschluss_und_keinen_eintrag() -> void:
	var p: Prognose = _prognose()
	p.lauf_anfordern(&"brennpunkt", [_kommando(0)] as Array[Kommando], &"oeffnen")
	p.kommando_angenommen(_kommando(5))
	assert_array(p.abschluss_ids()).is_empty()
	assert_int(p.ablage().groesse()).is_equal(0)


# Ohne Lauf gibt es nichts zu übernehmen: kein Eintrag, auch nicht ohne Verdrahtung.
func test_ohne_lauf_gibt_es_weder_abschluss_noch_eintrag() -> void:
	var p: Prognose = Prognose.new()
	EINSTELLUNGEN.verdrahten(p, MESSPUNKTE_S.duplicate())
	p.kommando_angenommen(_kommando(5))
	assert_array(p.abschluss_ids()).is_empty()
	assert_int(p.ablage().groesse()).is_equal(0)


func test_pausiert_und_rueckfall_ohne_abschluss_bleiben_wirkungslos() -> void:
	var p: Prognose = _prognose()
	p.pausiert()
	p.rueckfall()
	assert_array(p.abschluss_ids()).is_empty()
	assert_bool(p.rechner().hat_arbeit()).is_false()


func test_ablage_ersetzen_tauscht_die_ablage() -> void:
	var p: Prognose = _prognose()
	var alt: PrognoseAblage = p.ablage()
	var neu: PrognoseAblage = PrognoseAblage.new(128)
	neu.anlegen(4, 1, true)
	p.ablage_ersetzen(neu)
	assert_object(p.ablage()).is_same(neu)
	assert_object(p.ablage()).is_not_same(alt)
	assert_bool(p.ablage().hat(4)).is_true()
