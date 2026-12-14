## Testgerüst von Brennpunkte und Maßnahmen (Brennpunkte Story 002): Netz BM-1, Regeldaten BM0 mit
## R1, S1, E0 und `eingriffe_nachweis_max`, und die Doubles EG, LT, SR, FN, Kern, Prognose und WA.
## Die Werte stammen aus den Testvoraussetzungen des GDD.
extends GdUnitTestSuite

const BESITZER_1_LINIEN: Array[int] = [11, 12, 13, 14]


func _kommando(art: StringName, besitzer: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = besitzer
	return k


func test_netz_bm1_liefert_haefen_klassen_und_unbekannte_kennung() -> void:
	# Arrange / Act
	var welt: WeltLeser = BmNetz.welt_leser()
	# Assert
	assert_array(BmNetz.HAEFEN).is_equal([1, 2, 3, 4, 5, 6])
	assert_int(BmNetz.UNBEKANNT).is_equal(99)
	assert_int(BmNetz.KAPAZITAET_K).is_equal(120)
	assert_int(BmNetz.KAPAZITAET_H).is_equal(300)
	assert_bool(welt.hat_kennung(&"hafen", 1)).is_true()
	assert_bool(welt.hat_kennung(&"hafen", 6)).is_true()
	assert_bool(welt.hat_kennung(&"hafen", BmNetz.UNBEKANNT)).is_false()
	assert_int(welt.feld(&"klasse", BmNetz.KLASSE_K, &"kapazitaet")).is_equal(120)
	assert_int(welt.feld(&"klasse", BmNetz.KLASSE_H, &"kapazitaet")).is_equal(300)


func test_netz_bm1_linien_gehoeren_den_richtigen_besitzern() -> void:
	var lt: BmLtDouble = BmNetz.lt_double()
	assert_array(lt.quellen_von(1)).is_equal(BESITZER_1_LINIEN)
	assert_array(lt.quellen_von(2)).is_equal([21])
	assert_array(lt.haefen(11)).is_equal([1, 2])
	assert_array(lt.haefen(12)).is_equal([2, 3])
	assert_array(lt.haefen(13)).is_equal([3, 4])
	assert_array(lt.haefen(14)).is_equal([2, 5])
	assert_array(lt.haefen(21)).is_equal([5, 6])


func test_netz_bm1_jede_linie_hat_die_standardwerte() -> void:
	var lt: BmLtDouble = BmNetz.lt_double()
	var sr: BmSrDouble = BmNetz.sr_double()
	var eg: BmEgDouble = BmNetz.eg_double()
	for quelle: int in [11, 12, 13, 14, 21]:
		assert_int(lt.takt_stufe(quelle)).is_equal(3)
		assert_int(lt.takt_s(quelle)).is_equal(21600)
		assert_int(lt.schiffe_bedarf(quelle)).is_equal(3)
		assert_str(lt.lage(quelle)).is_equal("im_takt")
		assert_int(sr.schiffe_zugeteilt(quelle)).is_equal(2)
		assert_str(eg.grundsatz(quelle)).is_equal("standard")
	assert_int(sr.frei(1, BmNetz.KLASSE_K)).is_equal(4)
	assert_int(sr.frei(2, BmNetz.KLASSE_K)).is_equal(1)


func test_regeldaten_bm0_liefert_die_werte_der_testvoraussetzungen() -> void:
	var regeln: BrennpunkteRegeln = Bm0Regeldaten.regeln()
	assert_int(regeln.brennpunkt_max).is_equal(3)
	assert_int(regeln.massnahmen_je_brennpunkt).is_equal(3)
	assert_int(regeln.frachtberg_pm).is_equal(1500)
	assert_int(regeln.leer_schwelle_pm).is_equal(250)
	assert_int(regeln.leer_min_schiffe).is_equal(2)


func test_regeldaten_r1_s1_e0_und_nachweis_max_liefern_die_testwerte() -> void:
	assert_array(Bm0Regeldaten.R1_TAKT_STUFEN_S).is_equal([86400, 43200, 28800, 21600])
	assert_int(Bm0Regeldaten.R1_LAGE_SCHWELLE_PM).is_equal(250)
	assert_int(Bm0Regeldaten.R1_FENSTER).is_equal(6)
	assert_array(Bm0Regeldaten.S1).is_equal(SchiffeFixture.S1)
	assert_int(Bm0Regeldaten.E0_ENGPASS_MAX).is_equal(3)
	assert_int(Bm0Regeldaten.EINGRIFFE_NACHWEIS_MAX).is_equal(3)


func test_eg_fn_wa_und_sr_doubles_liefern_genau_die_eingestellten_felder() -> void:
	# Arrange
	var eg: BmEgDouble = BmEgDouble.new()
	eg.engpass_setzen(2, &"kai_knapp", 400, 1)
	eg.wartende_setzen(11, 5)
	var fn: BmFnDouble = BmFnDouble.new()
	fn.wartend_setzen(2, 3, 150)
	fn.erste_linie_setzen(1, 2, 3, 12)
	var wa: BmWaDouble = BmWaDouble.new()
	wa.kontostand_setzen(1, 7000)
	var sr: BmSrDouble = BmSrDouble.new()
	sr.schiff_setzen(501, SchiffZustand.Wert.FAEHRT, 11, 80, false)
	# Act / Assert
	assert_int(eg.engpaesse().size()).is_equal(1)
	assert_int(eg.engpaesse()[0]["schwere_pm"]).is_equal(400)
	assert_str(eg.engpaesse()[0]["grund"]).is_equal("kai_knapp")
	assert_int(eg.wartende(11)).is_equal(5)
	assert_int(eg.wartende(99)).is_equal(0)
	assert_int(fn.wartend(2, 3)).is_equal(150)
	assert_int(fn.wartend(2, 4)).is_equal(0)
	assert_int(fn.erste_linie(1, 2, 3)).is_equal(12)
	assert_int(fn.erste_linie(1, 2, 4)).is_equal(0)
	assert_int(wa.kontostand(1)).is_equal(7000)
	assert_int(sr.schiffe().size()).is_equal(1)
	assert_int(sr.schiffe()[0]["ladung_teu"]).is_equal(80)
	assert_bool(sr.schiffe()[0]["ausscheidend"]).is_false()


func test_lt_double_lesesicht_ist_eine_kopie() -> void:
	var lt: BmLtDouble = BmNetz.lt_double()
	var haefen: Array[int] = lt.haefen(11)
	haefen.append(9)
	assert_array(lt.haefen(11)).is_equal([1, 2])


func test_kern_double_prueft_mit_einstellbarem_ausgang_und_protokolliert() -> void:
	# Arrange
	var kern: BmKernDouble = BmKernDouble.new()
	var annahme: Kommando = _kommando(&"takt_setzen", 1)
	# Act 1: Standard nimmt an
	var erstes: PruefErgebnis = kern.kommandos.kommando_pruefen(annahme)
	kern.pruefung_setzen(false, &"takt_unveraendert")
	var zweites: PruefErgebnis = kern.kommandos.kommando_pruefen(annahme)
	# Assert
	assert_bool(erstes.angenommen).is_true()
	assert_bool(zweites.angenommen).is_false()
	assert_str(zweites.grund).is_equal("takt_unveraendert")
	assert_int(kern.pruef_protokoll.size()).is_equal(2)
	assert_object(kern.pruef_protokoll[1]).is_same(annahme)


func test_kern_double_pruefen_vergibt_keine_id_und_aendert_kein_log() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var ergebnis: PruefErgebnis = kern.kommandos.kommando_pruefen(_kommando(&"takt_setzen", 1))
	assert_int(ergebnis.eingriff_id).is_equal(0)
	assert_int(kern.lesesicht.log_lesen(0, 100).size()).is_equal(0)
	assert_int(kern.sende_protokoll.size()).is_equal(0)


func test_kern_double_liefert_zustand_besuch_und_fensterzaehlung_nur_ueber_ports() -> void:
	# Arrange
	var kern: BmKernDouble = BmKernDouble.new()
	kern.zustand_setzen(&"nachholen", &"netz_holt_auf")
	kern.besuchsgrenze_setzen(1000)
	kern.eingriff_anhaengen(&"takt_setzen", 1, 1200)
	kern.eingriff_anhaengen(&"grundsatz_setzen", 1, 1300)
	var lesen: LesesichtPort = kern.lesesicht
	# Act
	var status: KernStatus = lesen.kern_status()
	var log: Array[LogEintrag] = lesen.log_lesen(0, 100)
	var ab_eins: Array[LogEintrag] = lesen.log_lesen(1, 100)
	var nur_eins: Array[LogEintrag] = lesen.log_lesen(0, 1)
	# Assert
	assert_str(status.zustand).is_equal("nachholen")
	assert_str(status.grund).is_equal("netz_holt_auf")
	assert_int(status.oeffnen_seit).is_equal(1000)
	assert_int(log.size()).is_equal(2)
	assert_int(log[0].log_index).is_equal(0)
	assert_int(log[1].log_index).is_equal(1)
	assert_bool(log[0].eingriff_id != 0 and log[0].eingriff_id != log[1].eingriff_id).is_true()
	assert_int(ab_eins.size()).is_equal(1)
	assert_int(nur_eins.size()).is_equal(1)
	assert_int(kern.fensterzaehlung()).is_equal(2)
	assert_int(kern.lesesicht_aufrufe(&"kern_status")).is_equal(1)
	assert_int(kern.lesesicht_aufrufe(&"log_lesen")).is_equal(3)
	assert_int(kern.lesesicht_aufrufe(&"snapshot")).is_equal(0)


func test_kern_double_log_ist_kopie_und_sicherung_ist_einstellbar() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	kern.eingriff_anhaengen(&"takt_setzen", 1, 1200)
	var log: Array[LogEintrag] = kern.lesesicht.log_lesen(0, 10)
	log[0].eingriff_id = 777
	assert_int(kern.lesesicht.log_lesen(0, 10)[0].eingriff_id).is_not_equal(777)
	kern.sicherung_setzen(&"nicht_gesichert", 250)
	assert_str(kern.sicherungsantwort).is_equal("nicht_gesichert")
	assert_int(kern.sicherungsverzoegerung_ms).is_equal(250)


func test_prognose_double_protokolliert_nur_die_uebergebenen_kommandos() -> void:
	# Arrange
	var prognose: BmPrognoseDouble = BmPrognoseDouble.new()
	var a: Kommando = _kommando(&"takt_setzen", 1)
	var b: Kommando = _kommando(&"schiffszahl_setzen", 1)
	# Act
	var erste: int = prognose.lauf_anfordern(&"brennpunkt", [a, b] as Array[Kommando], &"oeffnen")
	var zweite: int = prognose.lauf_anfordern(&"brennpunkt", [a] as Array[Kommando], &"wahl")
	prognose.lauf_verwerfen(&"schliessen")
	# Assert
	assert_bool(zweite > erste).is_true()
	assert_int(prognose.protokoll.size()).is_equal(3)
	assert_str(prognose.protokoll[0]["quelle"]).is_equal("brennpunkt")
	assert_array(prognose.protokoll[0]["kandidaten"]).contains_exactly([a, b])
	assert_array(prognose.protokoll[1]["kandidaten"]).contains_exactly([a])
	assert_str(prognose.protokoll[2]["aufruf"]).is_equal("lauf_verwerfen")
