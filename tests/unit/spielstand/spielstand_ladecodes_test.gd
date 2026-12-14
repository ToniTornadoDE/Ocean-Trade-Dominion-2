## Prüft Story 045: Ladecodes L11 `woanders_geoeffnet` und L12 `lesen_gescheitert`
## (Einstieg Regel 2, Spielstand Regel 11; das GDD zieht die Codes noch nach).
extends GdUnitTestSuite

var _spielstand: Spielstand
var _speicher: FakeSpeicher
var _laden: Laden


func before_test() -> void:
	_spielstand = Spielstand.new()
	_speicher = FakeSpeicher.new()
	_laden = Laden.new(_speicher)


func _pipeline(status: LadePipeline.Status, adapter_ergebnis: StringName = &"") -> LadePipeline.Ergebnis:
	var e: LadePipeline.Ergebnis = LadePipeline.Ergebnis.new()
	e.status = status
	e.adapter_ergebnis = adapter_ergebnis
	return e


func _melden(code: StringName) -> void:
	var ergebnis: LadeErgebnis = LadeErgebnis.new()
	ergebnis.code = code
	_laden.starten(null)
	_speicher.geladen.emit(ergebnis)


func _ablauf() -> GruendungAblauf:
	var status: KernStatus = KernStatus.new()
	var systeme: Array[Fachsystem] = []
	return GruendungAblauf.new(_speicher, KernZustand.new(status), status, systeme, null, null,
			Spielzeit.new(5), FakeUhr.new(1000), null, func(_start_s: int) -> void: pass)


# AC-1
func test_ac1_woanders_geoeffnet_ergibt_l11_gesperrt_und_gruendung_minus_1() -> void:
	# Arrange
	var e: LadePipeline.Ergebnis = _pipeline(LadePipeline.Status.BEANSPRUCHEN_GESCHEITERT, &"woanders_geoeffnet")
	_spielstand.laden_auswerten(e)
	var le: LadeErgebnis = _spielstand.lade_ergebnis_bauen(e)
	var ablauf: GruendungAblauf = _ablauf()

	# Act
	_laden.starten(null)
	_speicher.geladen.emit(le)
	ablauf.laden_ausgewertet(_laden.ergebnis())

	# Assert
	assert_str(String(le.code)).is_equal("L11")
	assert_str(String(le.grund)).is_equal("woanders_geoeffnet")
	assert_bool(_laden.gescheitert()).is_true()
	assert_bool(_laden.bereit()).is_false()
	assert_bool(_spielstand.schreiben_gesperrt()).is_true()
	assert_int(_spielstand.status()).is_equal(SpeicherStatus.Wert.GESPERRT)
	assert_int(ablauf.welt_gruenden(Gruendung.new())).is_equal(-1)


func test_ac1_neu_geladen_hebt_die_sperre_der_gruendung_auf() -> void:
	var ablauf: GruendungAblauf = _ablauf()
	var le: LadeErgebnis = LadeErgebnis.new()
	le.code = &"L11"
	ablauf.laden_ausgewertet(le)
	assert_int(ablauf.welt_gruenden(Gruendung.new())).is_equal(-1)
	ablauf.neu_geladen()
	_speicher.modus_setzen(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.VERSPAETET)
	assert_int(ablauf.welt_gruenden(Gruendung.new())).is_greater_equal(0)
	assert_bool(ablauf.laeuft()).is_true()


func test_andere_codes_sperren_die_gruendung_nicht() -> void:
	var ablauf: GruendungAblauf = _ablauf()
	for code: StringName in [&"L1", &"L2", &"L6", &"L10", &"L12"]:
		var le: LadeErgebnis = LadeErgebnis.new()
		le.code = code
		ablauf.laden_ausgewertet(le)
	_speicher.modus_setzen(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.VERSPAETET)
	assert_int(ablauf.welt_gruenden(Gruendung.new())).is_greater_equal(0)


# AC-2
func test_ac2_lesen_gescheitert_ergibt_l12_laden_gescheitert_und_gruendung_erlaubt() -> void:
	# Arrange
	var e: LadePipeline.Ergebnis = _pipeline(LadePipeline.Status.LESEN_GESCHEITERT)
	_spielstand.laden_auswerten(e)
	var le: LadeErgebnis = _spielstand.lade_ergebnis_bauen(e)
	var ablauf: GruendungAblauf = _ablauf()

	# Act
	_laden.starten(null)
	_speicher.geladen.emit(le)
	ablauf.laden_ausgewertet(_laden.ergebnis())

	# Assert
	assert_str(String(le.code)).is_equal("L12")
	assert_str(String(le.grund)).is_equal("lesen_gescheitert")
	assert_bool(_laden.gescheitert()).is_true()
	assert_bool(_spielstand.schreiben_gesperrt()).is_true()
	assert_int(_spielstand.status()).is_not_equal(SpeicherStatus.Wert.GESPERRT)
	_spielstand.welt_bestaetigt()
	assert_bool(_spielstand.schreiben_gesperrt()).is_false()


# AC-3 (L6 ausgenommen: bleibt zugleich ohne_platz und gescheitert, Simulationskern AC-42 und AC-46)
func test_ac3_kein_code_leer_und_genau_ein_praedikat() -> void:
	var codes: Array[StringName] = [&"L1", &"L2", &"L3", &"L4", &"L5", &"L7", &"L8", &"L9",
			&"L10", &"L11", &"L12"]
	for code: StringName in codes:
		_melden(code)
		var wahr: int = int(_laden.bereit()) + int(_laden.ohne_platz()) + int(_laden.zur_anleitung()) \
				+ int(_laden.gescheitert())
		assert_int(wahr).override_failure_message("Code %s" % code).is_equal(1)


func test_ac3_l6_ist_ohne_platz_und_gescheitert() -> void:
	_melden(&"L6")
	assert_bool(_laden.ohne_platz()).is_true()
	assert_bool(_laden.gescheitert()).is_true()
	assert_bool(_laden.bereit()).is_false()


func test_ac3_lade_ergebnis_bauen_liefert_nie_den_leeren_code() -> void:
	var status_liste: Array[LadePipeline.Status] = [
		LadePipeline.Status.GEWAEHLT, LadePipeline.Status.LEER,
		LadePipeline.Status.BITTE_AKTUALISIEREN, LadePipeline.Status.MIGRATION_GESCHEITERT,
		LadePipeline.Status.BESCHAEDIGT, LadePipeline.Status.REGELDATEN_UNGUELTIG,
		LadePipeline.Status.BEANSPRUCHEN_GESCHEITERT, LadePipeline.Status.LESEN_GESCHEITERT,
	]
	for status: LadePipeline.Status in status_liste:
		var le: LadeErgebnis = _spielstand.lade_ergebnis_bauen(_pipeline(status))
		assert_str(String(le.code)).is_not_empty()
	var woanders: LadeErgebnis = _spielstand.lade_ergebnis_bauen(
			_pipeline(LadePipeline.Status.BEANSPRUCHEN_GESCHEITERT, &"woanders_geoeffnet"))
	assert_str(String(woanders.code)).is_equal("L11")
