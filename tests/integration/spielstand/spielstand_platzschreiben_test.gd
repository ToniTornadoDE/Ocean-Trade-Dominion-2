## Prüft das Platzschreiben (Spielstand-Story 012; Spielstand AC-16, AC-19; ADR-0002 §3, §6;
## ADR-0003 §6 Nachtrag V7) gegen den FakeAdapter und eine Fake-Uhr.
extends GdUnitTestSuite

const FRIST_MS: int = 5000

var _adapter: FakeAdapter
var _spielstand: Spielstand
var _schreiber: PlatzSchreiber
var _ergebnisse: Array[StringName]


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_ergebnisse = []
	_neu(SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)


func _neu(a: int, b: int) -> void:
	_schreiber = _spielstand.platz_schreiber_bauen(_adapter, StFixture.uhr(), FRIST_MS, 3, a, b)
	_schreiber.geschrieben.connect(func(_id: int, e: StringName) -> void: _ergebnisse.append(e))


func _abschnitte() -> Dictionary:
	return {"x": PlatzFormat.Abschnitt.new(1, {"a": 1})}


func _kopf() -> PlatzKopf:
	return PlatzKopf.new()


func _plan(modus: FakeAdapter.Modus) -> void:
	_adapter.plan_setzen(_schreiber.naechste_auftrag_id(), FakeAdapter.Fehlerplan.neu(modus))


func _schreibvorgaenge() -> Array[FakeAdapter.ProtokollEintrag]:
	var treffer: Array[FakeAdapter.ProtokollEintrag] = []
	for e: FakeAdapter.ProtokollEintrag in _adapter.protokoll():
		if e.art == FakeAdapter.ART_SCHREIBEN:
			treffer.append(e)
	return treffer


# AC-16: oncomplete, onerror, onabort

func test_oncomplete_bestaetigt_mit_einer_transaktion_auf_einem_store() -> void:
	# Act
	var id: int = _schreiber.schreiben(_abschnitte(), _kopf())

	# Assert
	assert_int(id).is_greater(0)
	assert_array(_ergebnisse).is_equal([&"ok"])
	assert_bool(_schreiber.nicht_gesichert()).is_false()
	assert_bool(_schreiber.schreibt()).is_false()
	var p: Array[FakeAdapter.ProtokollEintrag] = _adapter.protokoll()
	assert_int(p.size()).is_equal(1)
	assert_str(p[0].store).is_equal(AdapterFormat.STORE_PLAETZE)
	assert_str(p[0].ausgang).is_equal(&"ok")


func test_onerror_und_onabort_gelten_als_gescheitert() -> void:
	for modus: FakeAdapter.Modus in [FakeAdapter.Modus.ONERROR, FakeAdapter.Modus.ONABORT]:
		# Arrange
		_ergebnisse.clear()
		_plan(modus)

		# Act
		_schreiber.schreiben(_abschnitte(), _kopf())

		# Assert
		assert_array(_ergebnisse).is_equal([&"gescheitert"])
		assert_bool(_schreiber.nicht_gesichert()).is_true()
		assert_bool(_schreiber.schreibt()).is_false()


func test_vor_oncomplete_wechselt_der_status_nie_auf_gesichert() -> void:
	# Arrange: erst gescheitert, dann ein schweigendes Schreiben
	_plan(FakeAdapter.Modus.ONERROR)
	_schreiber.schreiben(_abschnitte(), _kopf())
	assert_bool(_schreiber.nicht_gesichert()).is_true()
	var id: int = _schreiber.naechste_auftrag_id()
	_plan(FakeAdapter.Modus.SCHWEIGEN)

	# Act / Assert
	_schreiber.schreiben(_abschnitte(), _kopf())
	assert_bool(_schreiber.nicht_gesichert()).is_true()
	_adapter.schweigen_beenden(id, true)
	assert_bool(_schreiber.nicht_gesichert()).is_false()


func test_speicher_voll_wird_durchgereicht() -> void:
	# Arrange
	_plan(FakeAdapter.Modus.SPEICHER_VOLL)

	# Act
	_schreiber.schreiben(_abschnitte(), _kopf())

	# Assert
	assert_array(_ergebnisse).is_equal([&"speicher_voll"])
	assert_bool(_schreiber.nicht_gesichert()).is_true()


func test_kodierfehler_gilt_als_gescheitert_ohne_transaktion() -> void:
	# Arrange: Fließkommawert ist nicht kodierbar
	var schlecht: Dictionary = {"x": PlatzFormat.Abschnitt.new(1, {"a": 1.5})}

	# Act
	_schreiber.schreiben(schlecht, _kopf())

	# Assert
	assert_array(_ergebnisse).is_equal([&"gescheitert"])
	assert_bool(_schreiber.nicht_gesichert()).is_true()
	assert_bool(_schreiber.schreibt()).is_false()
	assert_int(_adapter.protokoll().size()).is_equal(0)


func test_platzwahl_und_nummer_nach_regel_8() -> void:
	# Arrange: Nummern (7, 8) -> Platz A mit Nummer 9
	_neu(7, 8)

	# Act
	_schreiber.schreiben(_abschnitte(), _kopf())

	# Assert
	var a: LadePipeline.GelesenerPlatz = LadePipeline.platz_pruefen(&"A",
			_adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer()))
	assert_object(a).is_not_null()
	assert_int(a.sicherungsnummer).is_equal(9)
	assert_int(a.generation).is_equal(3)
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_PLAETZE, "B".to_utf8_buffer())).is_false()


# AC-19: Hindernisse und Frist

func test_offener_journal_eintrag_haelt_das_schreiben_bis_zum_naechsten_ereignisrand() -> void:
	# Arrange
	_schreiber.eintrag_offen = true

	# Act / Assert: sonst faellig, aber kein Schreiben
	assert_bool(_faellig()).is_false()
	assert_int(_schreiber.schreiben(_abschnitte(), _kopf())).is_equal(-1)
	assert_int(_adapter.protokoll().size()).is_equal(0)
	_schreiber.eintrag_offen = false
	assert_bool(_faellig()).is_true()
	assert_int(_schreiber.schreiben(_abschnitte(), _kopf())).is_greater(0)
	assert_int(_schreibvorgaenge().size()).is_equal(1)


func test_laufendes_schreiben_in_der_frist_blockiert_ein_zweites() -> void:
	# Arrange
	_plan(FakeAdapter.Modus.SCHWEIGEN)
	var id: int = _schreiber.schreiben(_abschnitte(), _kopf())
	_spielstand.sichtbare_zeit_setzen(FRIST_MS - 1)

	# Act / Assert
	assert_bool(_schreiber.schreibt()).is_true()
	assert_bool(_schreiber.nicht_gesichert()).is_false()
	assert_bool(_faellig()).is_false()
	assert_int(_schreiber.schreiben(_abschnitte(), _kopf())).is_equal(-1)
	_adapter.schweigen_beenden(id, true)
	assert_bool(_faellig()).is_true()
	assert_int(_schreibvorgaenge().size()).is_equal(1)
	assert_int(_adapter.wartende()).is_equal(0)


func test_nach_fristablauf_gilt_nicht_gesichert_und_es_beginnt_keine_zweite() -> void:
	# Arrange: Frist beginnt beim zuletzt gemeldeten Stand
	_spielstand.sichtbare_zeit_setzen(1000)
	_plan(FakeAdapter.Modus.SCHWEIGEN)
	var id: int = _schreiber.schreiben(_abschnitte(), _kopf())

	# Act
	_spielstand.sichtbare_zeit_setzen(1000 + FRIST_MS)

	# Assert
	assert_bool(_schreiber.nicht_gesichert()).is_true()
	assert_bool(_schreiber.schreibt()).is_true()
	assert_bool(_faellig()).is_false()
	assert_int(_schreiber.schreiben(_abschnitte(), _kopf())).is_equal(-1)
	assert_int(_schreibvorgaenge().size()).is_equal(1)

	# Späte Bestätigung beendet „nicht gesichert“
	_adapter.schweigen_beenden(id, true)
	assert_bool(_schreiber.nicht_gesichert()).is_false()
	assert_array(_ergebnisse).is_equal([&"ok"])


func test_spaeter_abbruch_nach_fristablauf_wiederholt_denselben_platz() -> void:
	# Arrange: Nummern (4, 2): Platz B wird geschrieben
	_neu(4, 2)
	_plan(FakeAdapter.Modus.SCHWEIGEN)
	var id: int = _schreiber.schreiben(_abschnitte(), _kopf())
	_spielstand.sichtbare_zeit_setzen(FRIST_MS)
	_adapter.schweigen_beenden(id, false)
	assert_bool(_schreiber.nicht_gesichert()).is_true()

	# Act
	_schreiber.schreiben(_abschnitte(), _kopf())

	# Assert: beide Versuche auf Platz B, kein Schreiben auf A
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer())).is_false()
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_PLAETZE, "B".to_utf8_buffer())).is_true()
	assert_bool(_schreiber.nicht_gesichert()).is_false()


func test_sichtbare_zeit_vor_dem_bauen_wird_uebernommen() -> void:
	# Arrange: Spielstand kennt den Stand, bevor der Schreiber existiert
	var spielstand: Spielstand = Spielstand.new()
	spielstand.sichtbare_zeit_setzen(9000)
	var s: PlatzSchreiber = spielstand.platz_schreiber_bauen(_adapter, StFixture.uhr(), FRIST_MS, 1, -1, -1)
	_adapter.plan_setzen(s.naechste_auftrag_id(), FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SCHWEIGEN))

	# Act
	s.schreiben(_abschnitte(), _kopf())

	# Assert: Beginn bei 9000, noch keine Frist
	assert_bool(s.nicht_gesichert()).is_false()
	spielstand.sichtbare_zeit_setzen(9000 + FRIST_MS)
	assert_bool(s.nicht_gesichert()).is_true()


func _faellig() -> bool:
	return _schreiber.platz_faellig(true, true, 1000, 0, 120, 0, 8)
