## EO Story 001: Vorrang der Eingabesperren (Querformat > Einstieg > Warten auf das Journal > Lauf) und rekursive Sperre der
## angemeldeten Bereiche (ADR-0007 §7; GDD Entscheidungs-Oberfläche, States and Transitions).
extends GdUnitTestSuite


func _sperre() -> EingabeSperre:
	return auto_free(EingabeSperre.new())


func test_vorrang_querformat_vor_einstieg_vor_journal_vor_lauf() -> void:
	var s: EingabeSperre = _sperre()

	s.setzen(EingabeSperre.Grund.LAUF, true)
	assert_int(s.wirksam()).is_equal(EingabeSperre.Grund.LAUF)
	s.setzen(EingabeSperre.Grund.JOURNAL, true)
	assert_int(s.wirksam()).is_equal(EingabeSperre.Grund.JOURNAL)
	s.setzen(EingabeSperre.Grund.EINSTIEG, true)
	assert_int(s.wirksam()).is_equal(EingabeSperre.Grund.EINSTIEG)
	s.setzen(EingabeSperre.Grund.QUERFORMAT, true)
	assert_int(s.wirksam()).is_equal(EingabeSperre.Grund.QUERFORMAT)

	s.setzen(EingabeSperre.Grund.QUERFORMAT, false)
	assert_int(s.wirksam()).is_equal(EingabeSperre.Grund.EINSTIEG)
	s.setzen(EingabeSperre.Grund.EINSTIEG, false)
	assert_int(s.wirksam()).is_equal(EingabeSperre.Grund.JOURNAL)
	s.setzen(EingabeSperre.Grund.JOURNAL, false)
	assert_int(s.wirksam()).is_equal(EingabeSperre.Grund.LAUF)
	s.setzen(EingabeSperre.Grund.LAUF, false)
	assert_int(s.wirksam()).is_equal(EingabeSperre.Grund.KEINE)


func test_einstieg_sperrt_angemeldete_bereiche_rekursiv_und_gibt_sie_wieder_frei() -> void:
	var s: EingabeSperre = _sperre()
	var bereich: Control = auto_free(Control.new())
	s.bereich_anmelden(bereich)
	assert_int(bereich.mouse_behavior_recursive).is_equal(Control.MOUSE_BEHAVIOR_INHERITED)

	s.setzen(EingabeSperre.Grund.EINSTIEG, true)

	assert_bool(s.alles_gesperrt()).is_true()
	assert_int(bereich.mouse_behavior_recursive).is_equal(Control.MOUSE_BEHAVIOR_DISABLED)
	assert_int(bereich.focus_behavior_recursive).is_equal(Control.FOCUS_BEHAVIOR_DISABLED)
	s.setzen(EingabeSperre.Grund.EINSTIEG, false)
	assert_int(bereich.mouse_behavior_recursive).is_equal(Control.MOUSE_BEHAVIOR_INHERITED)
	assert_int(bereich.focus_behavior_recursive).is_equal(Control.FOCUS_BEHAVIOR_INHERITED)


func test_warten_auf_journal_sperrt_nur_primaerknoepfe() -> void:
	var s: EingabeSperre = _sperre()
	var bereich: Control = auto_free(Control.new())
	s.bereich_anmelden(bereich)

	s.setzen(EingabeSperre.Grund.JOURNAL, true)

	assert_bool(s.alles_gesperrt()).is_false()
	assert_bool(s.primaerknoepfe_gesperrt()).is_true()
	assert_int(bereich.mouse_behavior_recursive).is_equal(Control.MOUSE_BEHAVIOR_INHERITED)


func test_bereich_nach_der_sperre_angemeldet_ist_sofort_gesperrt() -> void:
	var s: EingabeSperre = _sperre()
	s.setzen(EingabeSperre.Grund.QUERFORMAT, true)
	var bereich: Control = auto_free(Control.new())

	s.bereich_anmelden(bereich)

	assert_int(bereich.mouse_behavior_recursive).is_equal(Control.MOUSE_BEHAVIOR_DISABLED)
