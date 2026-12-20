## Prüft den Zeitpunkt des Zugs (KI Story 004, GDD Formel „Zeitpunkt des Zugs“; AC-1, AC-3): erster Zug auf der nächsten
## vollen Stunde, Quelle des Zugs, Nachfolger mit dem beim Zug gültigen Takt. Ohne Kern und ohne Dateizugriff.
extends GdUnitTestSuite

const KiWeltKlasse := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")

const QUELLE_K2: int = 25_165_823


func _regeldaten(takt_s: int) -> KiRegeldaten:
	var regionen: Dictionary = {}
	for h: int in range(1, KiWeltKlasse.HAEFEN + 1):
		regionen[h] = KiWeltKlasse.region_von(h)
	var a: Dictionary = {"ki_takt_s": str(takt_s), "ki_reserve_tage": "2", "ki_hochsee_sm": "400",
		"ki_schwelle_teu": "120", "ki_last_pm": "1500", "ki_ruhe_s": "86400", "ki_heimathafen_ersatz": "1",
		"ki_heimathaefen": [{"besitzer": "2", "hafen": "5"}]}
	var p: KiRegeldaten.Pruefung = KiRegeldaten.aus_abschnitt(a, KiWeltKlasse.DECKEL_TEU, KiWeltKlasse.KAPAZITAET_H,
			KiWeltKlasse.STAU_DAUER_S, regionen)
	assert_bool(p.ok()).is_true()
	return p.regeldaten


func _register(t_s: int) -> LesesichtRegister:
	var systeme: Array[Fachsystem] = []
	return LesesichtRegister.new(Spielzeit.new(t_s), systeme)


func _huelle(takt_s: int, anlage_s: int, besitzer: Array[int] = [2]) -> KiReederei:
	var huelle: KiReederei = KiReederei.new(besitzer, _regeldaten(takt_s))
	huelle.startzustand_anlegen(Gruendung.new(), _register(anlage_s))
	return huelle


func _zug(huelle: KiReederei, besitzer: int = 2) -> Ereignis:
	for e: Ereignis in huelle.geplante_ereignisse():
		if e.quelle == Kennungen.konto_quelle(besitzer):
			return e
	return null


# AC-1: Anlage bei +0, +3599, +3600 ergibt den ersten Zug bei +3600, +3600, +7200, Phase 60 (Regeldaten), Quelle q(K2).
func test_ac1_erster_zug_liegt_auf_der_naechsten_vollen_stunde() -> void:
	var t0: int = KiWeltKlasse.T_W
	assert_int(KiTakt.erster_zug(t0)).is_equal(t0 + 3600)
	assert_int(KiTakt.erster_zug(t0 + 3599)).is_equal(t0 + 3600)
	assert_int(KiTakt.erster_zug(t0 + 3600)).is_equal(t0 + 7200)


func test_ac1_beispiel_des_gdd() -> void:
	assert_int(KiTakt.erster_zug(1_794_097_234)).is_equal(1_794_099_600)
	assert_int(KiTakt.naechster_zug(1_794_099_600, 3600)).is_equal(1_794_103_200)
	assert_int(KiTakt.erster_zug(1_794_096_000)).is_equal(1_794_099_600)


func test_ac1_nie_ein_erster_zug_in_der_anlagesekunde() -> void:
	for t: int in [0, 1, 3599, 3600, 3601, 7200, 86_399, 86_400]:
		assert_int(KiTakt.erster_zug(t)).is_greater(t)
		assert_int(KiTakt.erster_zug(t)).is_less_equal(t + 3600)
		assert_int(KiTakt.erster_zug(t) % 3600).is_equal(0)


func test_ac1_huelle_plant_den_zug_mit_quelle_von_k2() -> void:
	var t0: int = KiWeltKlasse.T_W
	for anlage: Array in [[0, 3600], [3599, 3600], [3600, 7200]]:
		var huelle: KiReederei = _huelle(3600, t0 + (anlage[0] as int))
		var zug: Ereignis = _zug(huelle)
		assert_object(zug).is_not_null()
		assert_int(zug.zeit).is_equal(t0 + (anlage[1] as int))
		assert_int(zug.quelle).is_equal(QUELLE_K2)
		assert_str(String(zug.art)).is_equal("ki_zug")
	assert_int(_huelle(3600, 0).geplante_ereignisse().size()).is_equal(1)


func test_ohne_regeldaten_plant_die_huelle_nichts() -> void:
	var huelle: KiReederei = KiReederei.new([2] as Array[int])
	huelle.startzustand_anlegen(Gruendung.new(), _register(0))
	assert_array(huelle.geplante_ereignisse()).is_empty()


# Jeder Zug plant genau einen Nachfolger `ki_takt_s` später (AC-2, Formel).
func test_jeder_zug_plant_genau_einen_nachfolger_3600_s_spaeter() -> void:
	var huelle: KiReederei = _huelle(3600, 0)
	var zug: Ereignis = _zug(huelle)
	for i: int in 24:
		assert_int(zug.zeit).is_equal(3600 * (i + 1))
		huelle.ereignis_behandeln(zug)
		assert_int(huelle.geplante_ereignisse().size()).is_equal(1)
		zug = _zug(huelle)
	assert_int(zug.zeit).is_equal(90_000)
	assert_int(huelle.fehlerzaehler()).is_equal(0)


# AC-3: Der Zug +7200 bleibt; die Regeldaten mit `ki_takt_s` 7200 gelten ab ihm (neues Modul nach dem Laden).
func test_ac3_neuer_takt_gilt_ab_dem_bestehenden_zug() -> void:
	var alt: KiReederei = _huelle(3600, 0)
	alt.ereignis_behandeln(_zug(alt))
	assert_int(_zug(alt).zeit).is_equal(7200)
	var neu: KiReederei = KiReederei.new([2] as Array[int], _regeldaten(7200))
	neu.startzustand_anlegen(Gruendung.new(), _register(0))
	neu.abschnitt_lesen(_leser(alt), 1)
	assert_array(neu.geplante_ereignisse()).is_empty()
	var bestehend: Ereignis = Ereignis.new()
	bestehend.art = KiReederei.EREIGNIS_ZUG
	bestehend.quelle = QUELLE_K2
	bestehend.zeit = 7200
	var erwartet: Array[int] = [14_400, 21_600, 28_800]
	for soll: int in erwartet:
		neu.ereignis_behandeln(bestehend)
		bestehend = _zug(neu)
		assert_int(bestehend.zeit).is_equal(soll)


func test_fremde_art_und_fremde_quelle_sind_fehlaufrufe() -> void:
	var huelle: KiReederei = _huelle(3600, 0)
	var e: Ereignis = Ereignis.new()
	e.art = KiReederei.EREIGNIS_ZUG
	e.quelle = 5
	huelle.ereignis_behandeln(e)
	e.art = &"stichtag"
	huelle.ereignis_behandeln(e)
	assert_int(huelle.fehlerzaehler()).is_equal(0)  # ohne FehlerPort zählt die Hülle nichts
	assert_int(huelle.geplante_ereignisse().size()).is_equal(1)


func test_laden_leert_den_fluechtigen_terminspiegel() -> void:
	var huelle: KiReederei = _huelle(3600, 0)
	huelle.abschnitt_lesen(_leser(huelle), 1)
	assert_array(huelle.geplante_ereignisse()).is_empty()


func test_kopie_behaelt_den_naechsten_zug() -> void:
	var huelle: KiReederei = _huelle(3600, 0)
	var kopie: KiReederei = huelle.kopieren() as KiReederei
	assert_int(_zug(kopie).zeit).is_equal(3600)


func _leser(huelle: KiReederei) -> AbschnittLeser:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	huelle.abschnitt_schreiben(schreiber)
	return AbschnittLeser.new(schreiber.werte())
