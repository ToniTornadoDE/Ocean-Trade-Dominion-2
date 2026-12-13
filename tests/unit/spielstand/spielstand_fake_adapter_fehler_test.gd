## Prüft Einreihung und Fehlerinjektion von FakeAdapter (Spielstand-Story 005, ADR-0002 §14,
## §17; GDD AC-16, AC-21, AC-34, AC-35, AC-37) sowie die Grenzprüfung von
## AdapterFormat.antwort_lesen (Review Story 004).
extends GdUnitTestSuite

const KLEIN: StringName = &"klein"
const JOURNAL: StringName = &"journal"
const PLAETZE: StringName = &"plaetze"
const SCHLUESSEL: PackedByteArray = [1]

var _adapter: FakeAdapter
var _ergebnisse: Array[Array]


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_ergebnisse = []
	_verbinden(_adapter)


func _verbinden(adapter: FakeAdapter) -> void:
	adapter.fertig.connect(
		func(id: int, ergebnis: StringName, daten: PackedByteArray) -> void:
			_ergebnisse.append([id, ergebnis, daten]))


# Ergebnis des Auftrags, oder null, wenn er nicht geendet hat.
func _ergebnis(auftrag_id: int) -> Variant:
	for e: Array in _ergebnisse:
		if e[0] == auftrag_id:
			return String(e[1] as StringName)
	return null


func _ids() -> Array[int]:
	var ids: Array[int] = []
	for e: Array in _ergebnisse:
		ids.append(e[0] as int)
	return ids


func _plan(modus: FakeAdapter.Modus, verzoegerung_ms: int = 0) -> FakeAdapter.Fehlerplan:
	return FakeAdapter.Fehlerplan.neu(modus, verzoegerung_ms)


func _abzug() -> Array[PackedByteArray]:
	var aus: Array[PackedByteArray] = []
	var start: int = _ergebnisse.size()
	for store: StringName in [KLEIN, JOURNAL, PLAETZE]:
		_adapter.lesen_alle(9000 + aus.size(), store)
		aus.append(_ergebnisse[_ergebnisse.size() - 1][2] as PackedByteArray)
	_ergebnisse.resize(start)
	return aus


func _arten_gestartet() -> Array[int]:
	var ids: Array[int] = []
	for p: FakeAdapter.ProtokollEintrag in _adapter.protokoll():
		ids.append(p.auftrag_id)
	return ids


# AC1: Einreihung

func test_ueberlappende_schreibtransaktionen_starten_nacheinander() -> void:
	# Arrange
	_adapter.plan_setzen(1, _plan(FakeAdapter.Modus.NORMAL, 100))

	# Act
	_adapter.schreiben(1, PLAETZE, SCHLUESSEL, PackedByteArray([1]), 0)
	_adapter.schreiben(2, PLAETZE, PackedByteArray([2]), PackedByteArray([2]), 0)

	# Assert — 2 wartet, bis 1 endet.
	assert_array(_arten_gestartet()).is_equal([1])
	assert_int(_adapter.wartende()).is_equal(1)
	assert_bool(_adapter.hat_schluessel(PLAETZE, PackedByteArray([2]))).is_false()
	_adapter.vorruecken(99)
	assert_array(_arten_gestartet()).is_equal([1])
	_adapter.vorruecken(1)
	assert_array(_arten_gestartet()).is_equal([1, 2])
	assert_array(_ids()).is_equal([1, 2])
	assert_int(_adapter.wartende()).is_equal(0)


func test_unbeantwortete_transaktion_haelt_alle_folgenden_desselben_umfangs_zurueck() -> void:
	# Arrange
	_adapter.plan_setzen(1, _plan(FakeAdapter.Modus.SCHWEIGEN))

	# Act
	_adapter.schreiben(1, PLAETZE, SCHLUESSEL, PackedByteArray([1]), 0)
	_adapter.schreiben(2, PLAETZE, PackedByteArray([2]), PackedByteArray([2]), 0)
	_adapter.schreiben(3, PLAETZE, PackedByteArray([3]), PackedByteArray([3]), 0)
	_adapter.vorruecken(1000000)

	# Assert — keine zweite Platztransaktion im Protokoll.
	assert_array(_arten_gestartet()).is_equal([1])
	assert_int(_adapter.wartende()).is_equal(2)
	assert_array(_ids()).is_empty()


func test_schweigende_transaktion_endet_nachtraeglich_mit_oncomplete_und_gibt_frei() -> void:
	# Arrange
	_adapter.plan_setzen(1, _plan(FakeAdapter.Modus.SCHWEIGEN))
	_adapter.schreiben(1, PLAETZE, SCHLUESSEL, PackedByteArray([7]), 0)
	_adapter.schreiben(2, PLAETZE, PackedByteArray([2]), PackedByteArray([2]), 0)

	# Act
	var gefunden: bool = _adapter.schweigen_beenden(1, true)

	# Assert
	assert_bool(gefunden).is_true()
	assert_array(_ids()).is_equal([1, 2])
	assert_str(_ergebnis(1) as String).is_equal("ok")
	assert_array(_adapter.wert_lesen(PLAETZE, SCHLUESSEL)).is_equal([7])


func test_schweigende_transaktion_endet_nachtraeglich_mit_onabort_und_schreibt_nichts() -> void:
	# Arrange
	_adapter.plan_setzen(1, _plan(FakeAdapter.Modus.SCHWEIGEN))
	_adapter.schreiben(1, PLAETZE, SCHLUESSEL, PackedByteArray([7]), 0)

	# Act
	_adapter.schweigen_beenden(1, false)

	# Assert
	assert_str(_ergebnis(1) as String).is_equal("gescheitert")
	assert_bool(_adapter.hat_schluessel(PLAETZE, SCHLUESSEL)).is_false()
	assert_bool(_adapter.schweigen_beenden(1, true)).is_false()


func test_transaktionen_verschiedener_stores_laufen_nebeneinander() -> void:
	# Arrange
	_adapter.plan_setzen(1, _plan(FakeAdapter.Modus.SCHWEIGEN))

	# Act
	_adapter.schreiben(1, PLAETZE, SCHLUESSEL, PackedByteArray([1]), 0)
	_adapter.schreiben(2, JOURNAL, SCHLUESSEL, PackedByteArray([2]), 0)

	# Assert
	assert_array(_arten_gestartet()).is_equal([1, 2])
	assert_str(_ergebnis(2) as String).is_equal("ok")


func test_nur_lesende_transaktionen_desselben_stores_laufen_nebeneinander() -> void:
	# Arrange
	_adapter.plan_setzen(1, _plan(FakeAdapter.Modus.SCHWEIGEN))

	# Act
	_adapter.lesen_alle(1, KLEIN)
	_adapter.lesen_alle(2, KLEIN)

	# Assert
	assert_array(_ids()).is_equal([2])


func test_schreiben_wartet_auf_frueheres_lesen_und_lesen_auf_frueheres_schreiben() -> void:
	# Arrange
	_adapter.plan_setzen(1, _plan(FakeAdapter.Modus.SCHWEIGEN))
	_adapter.lesen_alle(1, KLEIN)

	# Act
	_adapter.schreiben(2, KLEIN, SCHLUESSEL, PackedByteArray([1]), 0)
	_adapter.lesen_alle(3, KLEIN)

	# Assert — 3 ist nur lesend, wartet aber auf 2, das auf 1 wartet.
	assert_array(_arten_gestartet()).is_equal([1])
	_adapter.schweigen_beenden(1, true)
	assert_array(_ids()).is_equal([1, 2, 3])


func test_beanspruchen_umfasst_alle_stores_und_wartet_hinter_jedem() -> void:
	# Arrange
	_adapter.plan_setzen(1, _plan(FakeAdapter.Modus.SCHWEIGEN))
	_adapter.schreiben(1, JOURNAL, SCHLUESSEL, PackedByteArray([1]), 0)

	# Act
	_adapter.beanspruchen(2, false)
	_adapter.schreiben(3, PLAETZE, SCHLUESSEL, PackedByteArray([1]), 0)

	# Assert
	assert_array(_arten_gestartet()).is_equal([1])
	_adapter.schweigen_beenden(1, true)
	assert_array(_ids()).is_equal([1, 2, 3])


func test_antwort_im_fertig_handler_darf_einen_neuen_auftrag_einreihen() -> void:
	# Arrange
	_adapter.fertig.connect(
		func(id: int, _e: StringName, _d: PackedByteArray) -> void:
			if id == 1:
				_adapter.schreiben(2, PLAETZE, SCHLUESSEL, PackedByteArray([1]), 0))

	# Act
	_adapter.schreiben(1, PLAETZE, SCHLUESSEL, PackedByteArray([1]), 0)

	# Assert
	assert_array(_ids()).is_equal([1, 2])


# AC2: Fehlerinjektion

func test_verzoegerung_laeuft_ueber_die_fake_uhr() -> void:
	# Arrange
	_adapter.plan_setzen(1, _plan(FakeAdapter.Modus.NORMAL, 250))

	# Act
	_adapter.schreiben(1, PLAETZE, SCHLUESSEL, PackedByteArray([1]), 0)

	# Assert — nichts im Store, bis die Zeit abläuft; das Protokoll zeigt "offen".
	assert_int(_adapter.protokoll().size()).is_equal(1)
	assert_str(String(_adapter.protokoll()[0].ausgang)).is_equal("offen")
	assert_bool(_adapter.hat_schluessel(PLAETZE, SCHLUESSEL)).is_false()
	_adapter.vorruecken(249)
	assert_that(_ergebnis(1)).is_null()
	_adapter.vorruecken(1)
	assert_str(_ergebnis(1) as String).is_equal("ok")
	assert_int(_adapter.jetzt_ms()).is_equal(250)
	assert_str(String(_adapter.protokoll()[0].ausgang)).is_equal("ok")


func test_verzoegerungen_enden_in_reihenfolge_der_faelligkeit() -> void:
	# Arrange
	_adapter.plan_setzen(1, _plan(FakeAdapter.Modus.NORMAL, 300))
	_adapter.plan_setzen(2, _plan(FakeAdapter.Modus.NORMAL, 100))

	# Act — verschiedene Stores, laufen nebeneinander.
	_adapter.schreiben(1, PLAETZE, SCHLUESSEL, PackedByteArray([1]), 0)
	_adapter.schreiben(2, JOURNAL, SCHLUESSEL, PackedByteArray([1]), 0)
	_adapter.vorruecken(1000)

	# Assert
	assert_array(_ids()).is_equal([2, 1])


func test_wartende_transaktion_startet_zum_ende_der_vorherigen_mit_eigener_verzoegerung() -> void:
	# Arrange
	_adapter.plan_setzen(1, _plan(FakeAdapter.Modus.NORMAL, 100))
	_adapter.plan_setzen(2, _plan(FakeAdapter.Modus.NORMAL, 50))
	_adapter.schreiben(1, PLAETZE, SCHLUESSEL, PackedByteArray([1]), 0)
	_adapter.schreiben(2, PLAETZE, PackedByteArray([2]), PackedByteArray([1]), 0)

	# Act
	_adapter.vorruecken(149)
	var davor: Variant = _ergebnis(2)
	_adapter.vorruecken(1)

	# Assert
	assert_that(davor).is_null()
	assert_str(_ergebnis(2) as String).is_equal("ok")


func test_onerror_meldet_gescheitert_und_schreibt_nichts() -> void:
	# Arrange
	_adapter.plan_setzen(1, _plan(FakeAdapter.Modus.ONERROR))

	# Act
	_adapter.schreiben(1, PLAETZE, SCHLUESSEL, PackedByteArray([1]), 0)

	# Assert
	assert_str(_ergebnis(1) as String).is_equal("gescheitert")
	assert_bool(_adapter.hat_schluessel(PLAETZE, SCHLUESSEL)).is_false()
	assert_str(String(_adapter.protokoll()[0].ausgang)).is_equal("onerror")
	assert_int(_adapter.schreibvorgaenge()).is_equal(0)


func test_onabort_meldet_gescheitert_und_schreibt_nichts() -> void:
	# Arrange
	_adapter.plan_setzen(1, _plan(FakeAdapter.Modus.ONABORT))

	# Act
	_adapter.schreiben(1, PLAETZE, SCHLUESSEL, PackedByteArray([1]), 0)

	# Assert
	assert_str(_ergebnis(1) as String).is_equal("gescheitert")
	assert_bool(_adapter.hat_schluessel(PLAETZE, SCHLUESSEL)).is_false()
	assert_str(String(_adapter.protokoll()[0].ausgang)).is_equal("onabort")


func test_halbschreiben_legt_nur_einen_teil_der_bytes_ab_und_bestaetigt_nicht() -> void:
	# Arrange
	_adapter.plan_setzen(1, _plan(FakeAdapter.Modus.HALB))

	# Act
	_adapter.schreiben(1, PLAETZE, SCHLUESSEL, PackedByteArray([1, 2, 3, 4, 5, 6]), 0)

	# Assert
	assert_array(_adapter.wert_lesen(PLAETZE, SCHLUESSEL)).is_equal([1, 2, 3])
	assert_str(_ergebnis(1) as String).is_equal("gescheitert")
	assert_str(String(_adapter.protokoll()[0].ausgang)).is_equal("halb_geschrieben")
	assert_int(_adapter.schreibvorgaenge()).is_equal(1)


func test_halbschreiben_bei_anderer_art_als_schreiben_bricht_ab() -> void:
	# Arrange
	_adapter.beanspruchen(1, false)
	var davor: Array[PackedByteArray] = _abzug()
	_adapter.plan_setzen(2, _plan(FakeAdapter.Modus.HALB))

	# Act
	_adapter.beanspruchen(2, false)

	# Assert
	assert_str(_ergebnis(2) as String).is_equal("gescheitert")
	assert_array(_abzug()).is_equal(davor)


func test_speicher_voll_meldet_quota_fehler_und_schreibt_nichts() -> void:
	# Arrange
	_adapter.plan_setzen(1, _plan(FakeAdapter.Modus.SPEICHER_VOLL))

	# Act
	_adapter.schreiben(1, PLAETZE, SCHLUESSEL, PackedByteArray([1]), 0)

	# Assert
	assert_str(_ergebnis(1) as String).is_equal("speicher_voll")
	assert_bool(_adapter.hat_schluessel(PLAETZE, SCHLUESSEL)).is_false()


func test_speicher_voll_trifft_lesen_nicht() -> void:
	# Arrange
	_adapter.plan_setzen(1, _plan(FakeAdapter.Modus.SPEICHER_VOLL))

	# Act
	_adapter.lesen_alle(1, KLEIN)

	# Assert
	assert_str(_ergebnis(1) as String).is_equal("ok")


func test_plan_gilt_nur_fuer_den_naechsten_auftrag_mit_dieser_id() -> void:
	# Arrange
	_adapter.plan_setzen(1, _plan(FakeAdapter.Modus.ONERROR))
	_adapter.schreiben(1, PLAETZE, SCHLUESSEL, PackedByteArray([1]), 0)

	# Act
	_adapter.schreiben(1, PLAETZE, SCHLUESSEL, PackedByteArray([1]), 0)

	# Assert
	assert_str(_ergebnis(1) as String).is_equal("gescheitert")
	assert_array(_adapter.wert_lesen(PLAETZE, SCHLUESSEL)).is_equal([1])


func test_standard_plan_gilt_fuer_auftraege_ohne_eigenen_plan() -> void:
	# Arrange
	_adapter.standard_plan = _plan(FakeAdapter.Modus.ONERROR)
	_adapter.plan_setzen(2, _plan(FakeAdapter.Modus.NORMAL))

	# Act
	_adapter.schreiben(1, PLAETZE, SCHLUESSEL, PackedByteArray([1]), 0)
	_adapter.schreiben(2, PLAETZE, SCHLUESSEL, PackedByteArray([1]), 0)

	# Assert
	assert_array(_ids()).is_equal([1, 2])
	assert_str(String(_ergebnisse[0][1] as StringName)).is_equal("gescheitert")
	assert_str(String(_ergebnisse[1][1] as StringName)).is_equal("ok")


func test_wachter_gilt_auch_bei_verzoegerung_und_meldet_woanders_geoeffnet() -> void:
	# Arrange
	_adapter.beanspruchen(1, false)
	_adapter.beanspruchen(2, false)
	_adapter.plan_setzen(3, _plan(FakeAdapter.Modus.NORMAL, 10))

	# Act
	_adapter.schreiben(3, PLAETZE, SCHLUESSEL, PackedByteArray([1]), 1)
	_adapter.vorruecken(10)

	# Assert
	assert_str(_ergebnis(3) as String).is_equal("woanders_geoeffnet")
	assert_bool(_adapter.hat_schluessel(PLAETZE, SCHLUESSEL)).is_false()


# AC3: fehlende Datenbank

func test_ohne_datenbank_scheitert_das_oeffnen() -> void:
	# Arrange
	var ohne: FakeAdapter = FakeAdapter.ohne_datenbank()
	var mit: FakeAdapter = FakeAdapter.new()
	var meldungen: Array = []
	var merken: Callable = func(id: int, ergebnis: StringName, daten: PackedByteArray) -> void:
		meldungen.append([id, String(ergebnis), daten.size()])
	ohne.fertig.connect(merken)
	mit.fertig.connect(merken)

	# Act
	ohne.oeffnen(7)
	mit.oeffnen(8)

	# Assert: fertig kommt noch im selben Aufruf, ohne Daten (ADR-0002 V8)
	assert_array(meldungen).is_equal([[7, "gescheitert", 0], [8, "ok", 0]])


func test_ohne_datenbank_liefert_beanspruchen_einen_fehler_und_nichts_wird_geschrieben() -> void:
	# Arrange
	var adapter: FakeAdapter = FakeAdapter.ohne_datenbank()
	_verbinden(adapter)

	# Act
	adapter.beanspruchen(1, true)
	adapter.schreiben(2, PLAETZE, SCHLUESSEL, PackedByteArray([1]), 1)
	adapter.lesen_alle(3, KLEIN)

	# Assert
	assert_array(_ids()).is_equal([1, 2, 3])
	for e: Array in _ergebnisse:
		assert_str(String(e[1] as StringName)).is_equal("gescheitert")
	assert_int(adapter.schreibvorgaenge()).is_equal(0)
	assert_int(adapter.protokoll().size()).is_equal(0)
	assert_bool(adapter.hat_schluessel(KLEIN, "generation".to_utf8_buffer())).is_false()


# AC4: Abbruch lässt den Store bytegleich

func test_abbruch_laesst_alle_stores_bytegleich_zum_stand_davor() -> void:
	# Arrange
	_adapter.beanspruchen(1, true)
	_adapter.schreiben(2, JOURNAL, AdapterFormat.journal_schluessel(1, 1), PackedByteArray([9]), 1)
	_adapter.schreiben(3, PLAETZE, "A".to_utf8_buffer(), PackedByteArray([1, 2, 3]), 1)
	var davor: Array[PackedByteArray] = _abzug()
	var protokoll_davor: int = _adapter.schreibvorgaenge()

	# Act — jede Art und beide Abbruchwege, auch verzögert und nach Schweigen.
	_adapter.plan_setzen(10, _plan(FakeAdapter.Modus.ONABORT))
	_adapter.schreiben(10, PLAETZE, "A".to_utf8_buffer(), PackedByteArray([7, 7]), 1)
	_adapter.plan_setzen(11, _plan(FakeAdapter.Modus.ONABORT, 20))
	_adapter.loeschen_bis(11, JOURNAL, PackedByteArray([0xFF]), 1)
	_adapter.plan_setzen(12, _plan(FakeAdapter.Modus.ONABORT))
	_adapter.beanspruchen(12, false)
	_adapter.plan_setzen(13, _plan(FakeAdapter.Modus.SCHWEIGEN))
	_adapter.schreiben(13, KLEIN, "generation".to_utf8_buffer(), PackedByteArray([0]), 1)
	_adapter.vorruecken(20)
	_adapter.schweigen_beenden(13, false)

	# Assert
	assert_array(_abzug()).is_equal(davor)
	assert_int(_adapter.schreibvorgaenge()).is_equal(protokoll_davor)


# Review Story 004: Grenzprüfung antwort_lesen

func test_antwort_lesen_liest_eine_gueltige_antwort() -> void:
	# Arrange
	_adapter.schreiben(1, JOURNAL, AdapterFormat.journal_schluessel(1, 1), PackedByteArray([5]), 0)
	_adapter.lesen_alle(2, JOURNAL)

	# Act
	var antwort: AdapterFormat.LesenAntwort = AdapterFormat.antwort_lesen(_ergebnisse[1][2] as PackedByteArray)

	# Assert
	assert_object(antwort).is_not_null()
	assert_int(antwort.werte.size()).is_equal(1)


func test_antwort_lesen_gibt_bei_jedem_gekuerzten_puffer_null_und_nie_einen_indexfehler() -> void:
	# Arrange
	_adapter.schreiben(1, JOURNAL, "waechter".to_utf8_buffer(), PackedByteArray([1, 2]), 0)
	_adapter.schreiben(2, JOURNAL, AdapterFormat.journal_schluessel(1, 1), PackedByteArray([5, 6, 7]), 0)
	_adapter.lesen_alle(3, JOURNAL)
	var voll: PackedByteArray = _ergebnisse[2][2] as PackedByteArray
	var satzgrenzen: Array[int] = []
	var pos: int = 0
	while pos < voll.size():
		pos += 5 + (AdapterFormat._u32(voll, pos + 1)) 
		pos += 4 + AdapterFormat._u32(voll, pos)
		satzgrenzen.append(pos)

	# Act / Assert — nur an Satzgrenzen (und bei 0) ist ein Präfix gültig.
	for laenge: int in voll.size():
		var antwort: AdapterFormat.LesenAntwort = AdapterFormat.antwort_lesen(voll.slice(0, laenge))
		if laenge == 0 or satzgrenzen.has(laenge):
			assert_object(antwort).is_not_null()
		else:
			assert_object(antwort).is_null()


func test_antwort_lesen_weist_unbekannte_art_und_riesige_laengen_ab() -> void:
	# Assert
	assert_object(AdapterFormat.antwort_lesen(PackedByteArray([2, 0, 0, 0, 0, 0, 0, 0, 0]))).is_null()
	assert_object(AdapterFormat.antwort_lesen(PackedByteArray([1, 0xFF, 0xFF, 0xFF, 0xFF]))).is_null()
	assert_object(AdapterFormat.antwort_lesen(
			PackedByteArray([1, 0, 0, 0, 0, 0xFF, 0xFF, 0xFF, 0xFF]))).is_null()
