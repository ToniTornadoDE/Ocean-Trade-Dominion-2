## Prüft `querformat` (web-plattform/009, AC-1, AC-2; ADR-0009 §12): die Regel [method PlattformLage.ist_querformat] und
## die Übernahme in die Lage von [WebPlattform] und [DesktopPlattform] über `groesse_melden`.
extends GdUnitTestSuite

var _lagen: Array[PlattformLage] = []


func before_test() -> void:
	_lagen = []


func test_hochformat_ist_kein_querformat() -> void:
	assert_bool(PlattformLage.ist_querformat(Vector2(390, 844))).is_false()


func test_breiter_als_hoch_ist_querformat() -> void:
	assert_bool(PlattformLage.ist_querformat(Vector2(844, 390))).is_true()


func test_quadrat_ist_kein_querformat() -> void:
	assert_bool(PlattformLage.ist_querformat(Vector2(500, 500))).is_false()


func test_leere_groesse_ist_kein_querformat() -> void:
	assert_bool(PlattformLage.ist_querformat(Vector2(0, 0))).is_false()


func _adapter_pruefen(p: PlattformPort, melden: Callable) -> void:
	p.lage_geaendert.connect(func(l: PlattformLage) -> void: _lagen.append(l))
	# Hochformat: unverändert, kein Signal.
	melden.call(Vector2(390, 844))
	assert_array(_lagen).is_empty()
	# Querformat: genau ein Signal.
	melden.call(Vector2(844, 390))
	assert_int(_lagen.size()).is_equal(1)
	assert_bool(p.lage().querformat).is_true()
	assert_bool(_lagen[0] == p.lage()).is_true()
	# Gleiche Ausrichtung, andere Größe: kein Signal.
	melden.call(Vector2(900, 400))
	assert_int(_lagen.size()).is_equal(1)
	# Zurück ins Hochformat: genau eines.
	melden.call(Vector2(390, 844))
	assert_int(_lagen.size()).is_equal(2)
	assert_bool(p.lage().querformat).is_false()


func test_web_plattform_uebernimmt_querformat_nur_bei_wechsel() -> void:
	var p: WebPlattform = WebPlattform.new(FakePlattformBruecke.new(), func() -> float: return 390.0)
	_adapter_pruefen(p, p.groesse_melden)


func test_desktop_plattform_uebernimmt_querformat_nur_bei_wechsel() -> void:
	var p: DesktopPlattform = DesktopPlattform.new()
	_adapter_pruefen(p, p.groesse_melden)


func test_querformat_laesst_die_uebrigen_felder_unveraendert() -> void:
	# Arrange
	var bruecke: FakePlattformBruecke = FakePlattformBruecke.new()
	var p: WebPlattform = WebPlattform.new(bruecke, func() -> float: return 390.0)
	bruecke.einspeisen(WebPlattform.MELDUNG_TASTATUR, 300.0, -1)
	# Act
	p.groesse_melden(Vector2(844, 390))
	# Assert
	assert_float(p.lage().tastatur_hoehe).is_equal(300.0)
	assert_int(p.lage().schrift_faktor_pm).is_equal(1000)
