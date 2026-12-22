## Prüft die Rückrechnung der Gründungszeit aus Welt-Seed und Weltplan (Story spielstand/054, ADR-0002 §7, AC-25):
## [method EreignisPlanung.gruendungszeit]. Reine Rechenlogik ohne Kern.
extends GdUnitTestSuite

const EV_R0_PFAD: String = "res://tests/fixtures/ereignisse/ev_r0.json"
const S: int = 1794096000
const W: int = 8388608 + 4194304
const ART_PLANEN: int = 40
const HAEFEN_ZAHL: int = 12
const WELT_SEED: int = 4711
const PLANUNGEN: int = 40


func _regeln(aenderung: Dictionary = {}) -> EreignisRegeln:
	var ev: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EV_R0_PFAD)) as Dictionary
	ev.merge(aenderung, true)
	var welt: Dictionary = AbdruckHelfer.mit_abdruck(WeltMini.daten())
	welt.erase("regeldaten_version")
	var b: Dictionary = {"regeldaten_version": "1", "welt": welt, "ereignisse": AbdruckHelfer.mit_abdruck(ev)}
	var befund: LadeBefund = RegeldatenLader.new().laden(JSON.stringify(b), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	return befund.ereignis_regeln


func _zufall(quelle: int, art: int, index: int) -> int:
	return Zufall.zufall_wert(WELT_SEED, quelle, art, index)


# Weltplan, bei S gegründet, nach [param planungen] Planungen.
func _plan(regeln: EreignisRegeln, planungen: int) -> EreignisseZustand:
	var haefen: Array[int] = []
	for h: int in range(1, HAEFEN_ZAHL + 1):
		haefen.append(h)
	var z: EreignisseZustand = EreignisseZustand.new()
	EreignisPlanung.anlegen(z, W, S)
	for _i: int in planungen:
		EreignisPlanung.planen(z, regeln, haefen, z.naechste_planung, ART_PLANEN, _zufall, Fehlerzaehler.new())
		# Angekündigte Ereignisse vor der nächsten Planung beenden, damit das Aufräumen greift.
		for e: EreignisEintrag in z.eintraege():
			if e.beginn + e.dauer <= z.naechste_planung:
				e.zustand = EreignisEintrag.BEENDET
				z.eintrag_setzen(e)
	return z


func _rueckrechnen(z: EreignisseZustand, regeln: EreignisRegeln, spielzeit: int = -1) -> int:
	return EreignisPlanung.gruendungszeit(z, regeln, spielzeit if spielzeit >= 0 else z.naechste_planung, ART_PLANEN, _zufall)


func test_rueckrechnung_trifft_die_gruendung_nach_jeder_zahl_von_planungen() -> void:
	var regeln: EreignisRegeln = _regeln()
	for n: int in [0, 1, 2, PLANUNGEN]:
		var z: EreignisseZustand = _plan(regeln, n)
		assert_int(z.k).is_equal(n)
		assert_int(_rueckrechnen(z, regeln)).is_equal(S)


func test_rueckrechnung_trifft_auch_mit_aufgeraeumten_ereignissen() -> void:
	var regeln: EreignisRegeln = _regeln()
	var z: EreignisseZustand = _plan(regeln, PLANUNGEN)
	assert_int(z.eintraege().size()).is_between(1, PLANUNGEN - 1)
	assert_int(_rueckrechnen(z, regeln)).is_equal(S)


func test_gruendung_nach_der_spielzeit_ist_unbekannt() -> void:
	var regeln: EreignisRegeln = _regeln()
	var z: EreignisseZustand = _plan(regeln, 3)
	assert_int(_rueckrechnen(z, regeln, S)).is_equal(S)
	assert_int(_rueckrechnen(z, regeln, S - 1)).is_equal(0)


func test_ereignis_neben_seiner_planung_ist_unbekannt() -> void:
	var regeln: EreignisRegeln = _regeln()
	var z: EreignisseZustand = _plan(regeln, 3)
	var e: EreignisEintrag = z.eintraege()[0]
	e.beginn += 1
	z.eintrag_setzen(e)
	assert_int(_rueckrechnen(z, regeln)).is_equal(0)


func test_ereignis_ohne_gelaufene_planung_ist_unbekannt() -> void:
	var regeln: EreignisRegeln = _regeln()
	var z: EreignisseZustand = _plan(regeln, 3)
	var e: EreignisEintrag = z.eintraege()[0].kopieren()
	e.kennung = z.k
	z.eintrag_setzen(e)
	assert_int(_rueckrechnen(z, regeln)).is_equal(0)


func test_geaenderter_abstand_faellt_an_gespeicherten_ereignissen_auf() -> void:
	var z: EreignisseZustand = _plan(_regeln(), PLANUNGEN)
	var takt: int = _regeln().ereignis_takt_s
	assert_int(_rueckrechnen(z, _regeln({"ereignis_takt_s": str(takt + 3600)}))).is_equal(0)


# Bekannte Grenze (Doc-Kommentar der Funktion): Ohne gespeicherte Ereignisse fällt eine Regeländerung nicht auf.
func test_grenze_ohne_gespeicherte_ereignisse_bleibt_die_regelaenderung_unbemerkt() -> void:
	var z: EreignisseZustand = _plan(_regeln(), 3)
	z.eintraege_ersetzen([] as Array[EreignisEintrag])
	var wert: int = _rueckrechnen(z, _regeln({"ereignis_takt_s": str(_regeln().ereignis_takt_s + 3600)}))
	assert_int(wert).is_greater(0)
	assert_int(wert).is_not_equal(S)


func test_ohne_weltplan_oder_ohne_weitere_planung_ist_es_unbekannt() -> void:
	var regeln: EreignisRegeln = _regeln()
	assert_int(_rueckrechnen(EreignisseZustand.new(), regeln)).is_equal(0)
	var z: EreignisseZustand = _plan(regeln, 1)
	z.naechste_planung = EreignisPlanung.KEINE_PLANUNG
	assert_int(_rueckrechnen(z, regeln)).is_equal(0)


func test_rueckrechnung_aendert_den_zustand_nicht() -> void:
	var regeln: EreignisRegeln = _regeln()
	var z: EreignisseZustand = _plan(regeln, 5)
	var k: int = z.k
	var naechste: int = z.naechste_planung
	var zahl: int = z.eintraege().size()
	_rueckrechnen(z, regeln)
	assert_array([z.k, z.naechste_planung, z.eintraege().size()]).is_equal([k, naechste, zahl])
