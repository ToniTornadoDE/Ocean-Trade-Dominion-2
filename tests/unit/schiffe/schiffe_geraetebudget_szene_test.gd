## Prueft die Logik der Budget-Messszene (Schiffe-Story 033, AC-61): Urteil je Lauf, Median und Maximum, Zaehlung
## von `SR`, Startparameter und die Protokollzeile. Der Gerätelauf ist Beleg in
## production/qa/evidence/schiffe-geraetebudget-evidence.md.
extends GdUnitTestSuite

const Szene := preload("res://tests/web/geraetebudget_szene.gd")
const WebEinstieg := preload("res://tests/web/testgeruest_web.gd")
const SZENE_PFAD: String = "res://tests/web/geraetebudget_szene.tscn"


func _lauf(nummer: int, wand_ms: float, langsam: int) -> Dictionary:
	var intervalle: Array[float] = []
	for _i: int in langsam:
		intervalle.append(40.0)
	intervalle.append(16.0)
	return GeraetebudgetMessung.lauf_ergebnis(nummer, 7000, wand_ms, intervalle, 0)


func test_szene_ist_ueber_den_startparameter_erreichbar() -> void:
	assert_str(WebEinstieg.waehle_szene("?szene=budget")).is_equal(SZENE_PFAD)
	assert_bool(ResourceLoader.exists(SZENE_PFAD)).is_true()


func test_langsame_intervalle_zaehlen_ab_33_ms() -> void:
	var i: Array[float] = [16.0, 32.9, 33.0, 80.0]
	assert_int(GeraetebudgetMessung.langsame_intervalle(i)).is_equal(2)


func test_lauf_urteilt_gegen_die_vorschlagsschwellen() -> void:
	var gut: Dictionary = _lauf(1, 900.0, 3)
	assert_bool(gut["wand_ok"] as bool).is_true()
	assert_bool(gut["bilder_ok"] as bool).is_true()
	var langsam: Dictionary = _lauf(2, 1000.1, 4)
	assert_bool(langsam["wand_ok"] as bool).is_false()
	assert_bool(langsam["bilder_ok"] as bool).is_false()
	assert_float(langsam["groesstes_bild_ms"] as float).is_equal(40.0)


func test_median_und_maximum_ueber_fuenf_laeufe() -> void:
	var laeufe: Array[Dictionary] = []
	for i: int in 5:
		laeufe.append(_lauf(i + 1, [400.0, 500.0, 450.0, 900.0, 420.0][i], 0))
	var z: Dictionary = GeraetebudgetMessung.zusammenfassen(laeufe, 7000)
	assert_float(z["wand_median_ms"] as float).is_equal(450.0)
	assert_float(z["wand_max_ms"] as float).is_equal(900.0)
	assert_bool(z["alle_ereignisse_gelaufen"] as bool).is_true()
	assert_str(str(z["urteil"])).is_equal("innerhalb der Vorschlagsschwellen")
	assert_str(str(z["schwellen_status"])).is_equal("Vorschlag, nicht entschieden")


func test_zu_wenig_laeufe_oder_fehlende_ereignisse_sind_kein_gutes_urteil() -> void:
	var laeufe: Array[Dictionary] = [_lauf(1, 100.0, 0)]
	assert_str(str(GeraetebudgetMessung.zusammenfassen(laeufe, 7000)["urteil"])).starts_with("ausserhalb")
	var fehlt: Array[Dictionary] = []
	for i: int in 5:
		fehlt.append(GeraetebudgetMessung.lauf_ergebnis(i + 1, 6999, 100.0, [16.0] as Array[float], 0))
	var z: Dictionary = GeraetebudgetMessung.zusammenfassen(fehlt, 7000)
	assert_bool(z["alle_ereignisse_gelaufen"] as bool).is_false()
	assert_str(str(z["urteil"])).starts_with("ausserhalb")


func test_rueckstand_ohne_kern_ist_nicht_gemessen() -> void:
	var laeufe: Array[Dictionary] = []
	for i: int in 5:
		laeufe.append(GeraetebudgetMessung.lauf_ergebnis(i + 1, 7000, 100.0, [16.0] as Array[float], -1))
	assert_bool(GeraetebudgetMessung.zusammenfassen(laeufe, 7000)["rueckstand_gemessen"] as bool).is_false()


func test_sr_zaehlung_je_tag_und_art() -> void:
	var t: int = 1000
	var protokoll: Array[String] = [
		"%d|liegezeit_ende|1|0" % t,
		"%d|abfahrt|1|0" % (t + 10),
		"%d|ankunft|1|0" % (t + 86400 + 5),
		"%d|kommando|takt_setzen|3" % (t + 86400),
		"%d|anderes|2|0" % (t + 86400 * 2),
		"%d|abfahrt|1|0" % (t + 86400 * 9),
	]
	var z: Dictionary = GeraetebudgetMessung.sr_zaehlung(protokoll, t, 7)
	assert_int(z["ereignisse_gesamt"] as int).is_equal(4)
	assert_array(z["ereignisse_pro_tag"] as Array).is_equal([2, 1, 1, 0, 0, 0, 0])
	assert_int((z["je_art"] as Dictionary)["abfahrt"] as int).is_equal(1)
	assert_int(z["anteil_schiffe_pm"] as int).is_equal(750)
	assert_str(str(z["schwellen_status"])).is_equal("Vorschlag, nicht entschieden")
	assert_int(((z["gdd_rechnung"] as Dictionary)["dauer_us"]) as int).is_equal(516677)


func test_sr_ueber_sieben_tage_liefert_zaehlwerte() -> void:
	var sr: SrLauf = SrLauf.bauen()
	sr.kommandos_planen()
	sr.bis(SrLauf.ENDE_S)
	var z: Dictionary = GeraetebudgetMessung.sr_zaehlung(sr.protokoll, SrLauf.T, 7)
	assert_int(z["ereignisse_gesamt"] as int).is_greater(0)
	assert_int(z["anteil_schiffe_pm"] as int).is_between(1, 1000)
	assert_str(JSON.stringify(z)).is_not_empty()


func test_anzeige_nennt_werte_und_platzhalter() -> void:
	var laeufe: Array[Dictionary] = []
	for i: int in 5:
		laeufe.append(_lauf(i + 1, 300.0, 0))
	var ergebnis: Dictionary = {
		"umgebung": "chrome",
		"zusammenfassung": GeraetebudgetMessung.zusammenfassen(laeufe, 7000),
		"laeufe": laeufe,
		"sr": GeraetebudgetMessung.sr_zaehlung([] as Array[String], 0, 7),
	}
	var text: String = Szene.anzeige_text(ergebnis)
	assert_str(text).contains("Median 300")
	assert_str(text).contains("Platzhalter 26000 und 700")
	assert_str(text).contains("Vorschlag, nicht entschieden")


func test_protokollzeile_traegt_gueltige_id() -> void:
	var zeile: Dictionary = GeraeteBericht.protokollzeile("budget-gesamt", "safari", {}, 1765800000)
	assert_str(str(zeile["versuch"])).is_equal("budget-gesamt-safari-1765800000")
	var muster: RegEx = RegEx.create_from_string("^[A-Za-z0-9_-]{1,80}$")
	assert_object(muster.search(str(zeile["versuch"]))).is_not_null()


func test_umgebung_nach_user_agent() -> void:
	assert_str(GeraeteBericht.umgebung_aus_user_agent("Mozilla/5.0 (iPhone; CPU iPhone OS 18_0) AppleWebKit/605 Safari/604")).is_equal("safari")
	assert_str(GeraeteBericht.umgebung_aus_user_agent("Mozilla/5.0 (X11) AppleWebKit/537 Chrome/130 Safari/537")).is_equal("chrome")


func test_leerer_lauf_ist_keine_werte_und_nie_ein_bestehen() -> void:
	var leer: Array[Dictionary] = []
	for i: int in 5:
		leer.append(GeraetebudgetMessung.lauf_ergebnis(i + 1, 0, 0.0, [] as Array[float], -1))
	assert_bool(leer[0]["keine_werte"] as bool).is_true()
	var z: Dictionary = GeraetebudgetMessung.zusammenfassen(leer, 7000)
	assert_str(str(z["urteil"])).is_equal("KEINE WERTE")
	assert_bool(z["keine_werte"] as bool).is_true()
	assert_str(str(GeraetebudgetMessung.zusammenfassen([] as Array[Dictionary], 7000)["urteil"])).is_equal("KEINE WERTE")


func test_ein_leerer_lauf_unter_fuenf_reicht_fuer_keine_werte() -> void:
	var laeufe: Array[Dictionary] = []
	for i: int in 4:
		laeufe.append(_lauf(i + 1, 400.0, 0))
	laeufe.append(GeraetebudgetMessung.lauf_ergebnis(5, 7000, 0.0, [] as Array[float], -1))
	assert_str(str(GeraetebudgetMessung.zusammenfassen(laeufe, 7000)["urteil"])).is_equal("KEINE WERTE")


func test_fixture_plant_ereignisse_auch_ohne_assert_nebenwirkung() -> void:
	# Das Export-Release wertet `assert` nicht aus; der Aufbau muss die Ereignisse trotzdem einreihen.
	var l: Last3500Schiffe = Last3500Schiffe.bauen(20)
	assert_bool(l.schlange.ist_leer()).is_false()
	var n: int = 0
	while not l.schlange.ist_leer() and l.schlange.vorschau().zeit <= Last3500Schiffe.T:
		if l.lauf.schritt(Last3500Schiffe.T) == EreignisLauf.SCHRITT_GELAUFEN:
			n += 1
	assert_int(n).is_equal(40)
