## Prüft das Standardszenario SZ als Fixture (Story 012; GDD Einleitung der Acceptance Criteria,
## ADR-0008 §2, §3). Reiner Aufbau- und Datentest ohne Spiellogik.
extends GdUnitTestSuite


func _summe(aufbau: SzFabrik.SzAufbau) -> int:
	var ergebnis: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(aufbau.kern.abschnitte_schreiben())
	assert_bool(ergebnis.ok).is_true()
	return ergebnis.wert


# --- AC 1: Fabrik sz_bauen() ---

func test_sz_bauen_liefert_startbereiten_kern_mit_allen_teilen() -> void:
	var aufbau: SzFabrik.SzAufbau = SzFabrik.sz_bauen()

	assert_object(aufbau.kern).is_not_null()
	assert_object(aufbau.uhr).is_instanceof(FakeUhr)
	assert_object(aufbau.scheibe).is_instanceof(FakeScheibe)
	assert_object(aufbau.speicher).is_instanceof(FakeSpeicher)
	assert_object(aufbau.ki).is_instanceof(KiStub)
	assert_object(aufbau.regeln).is_instanceof(Regeldaten)
	assert_bool(aufbau.kern.starten()).is_true()
	assert_str(aufbau.kern.startfehler()).is_empty()
	assert_int(aufbau.kern.abschnitte_schreiben().size()).is_equal(Kern.SYSTEMORDNUNG.size() + 1)


func test_sz_bauen_nutzt_seed_und_r1_aus_den_dateien() -> void:
	var aufbau: SzFabrik.SzAufbau = SzFabrik.sz_bauen()

	assert_int(aufbau.welt_seed).is_equal(20261213)
	assert_int(aufbau.regeln.version()).is_equal(1)
	assert_int(aufbau.phasen[&"ki_zug"]).is_equal(60)
	assert_int(aufbau.regeln.welt.distanz(1, 4)).is_equal(100)


func test_sz_bauen_ersetzt_testsysteme_fuer_ereignisse_und_ki() -> void:
	var aufbau: SzFabrik.SzAufbau = SzFabrik.sz_bauen()

	assert_object(aufbau.termine).is_instanceof(TestSystemTermine)
	assert_int(aufbau.termine.geplante_ereignisse().size()).is_equal(5)
	assert_str(String(aufbau.ki.schluessel())).is_equal("ki")


# --- AC 2: Kommando-Log und Zeitleiste als Datei, zweimal gleiche Prüfsumme ---

func test_kommando_log_aus_datei_hat_feste_eintraege() -> void:
	var aufbau: SzFabrik.SzAufbau = SzFabrik.sz_bauen()

	assert_int(aufbau.kommandos.size()).is_equal(4)
	assert_int(aufbau.kommandos[0].zeitstempel).is_equal(5)
	assert_int(aufbau.kommandos[0].besitzer).is_equal(1)
	assert_str(String(aufbau.kommandos[1].art)).is_equal(String(KiStub.ART_STANDARD))
	assert_int(aufbau.kommandos[1].eingriff_id).is_equal(0)


func test_zeitleiste_aus_datei_treibt_die_fake_uhr() -> void:
	var aufbau: SzFabrik.SzAufbau = SzFabrik.sz_bauen()

	assert_array(aufbau.uhr_schritte_s).is_equal([1, 1, 60, 3600, 86400])
	assert_int(aufbau.uhr.jetzt_s()).is_equal(0)
	aufbau.uhr_schritt_anwenden(3)
	assert_int(aufbau.uhr.jetzt_s()).is_equal(62)


func test_zweimal_gebaut_ergibt_dieselbe_pruefsumme() -> void:
	var a: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var b: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	assert_bool(a.kern.starten()).is_true()
	assert_bool(b.kern.starten()).is_true()

	assert_int(_summe(a)).is_equal(_summe(b))


func test_aufbauten_teilen_keinen_zustand() -> void:
	var a: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var b: SzFabrik.SzAufbau = SzFabrik.sz_bauen()

	a.uhr.vorwaerts(100)
	a.kommandos[0].zeitstempel = 999

	assert_int(b.uhr.jetzt_s()).is_equal(0)
	assert_int(b.kommandos[0].zeitstempel).is_equal(5)


# --- AC 3: R2 und Klasse-B-Datei ---

func test_r2_hat_geaenderte_phase_und_version() -> void:
	var r1: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var r2: SzFabrik.SzAufbau = SzFabrik.sz_bauen(SzFabrik.REGELDATEN_R2)

	assert_int(r2.regeln.version()).is_equal(2)
	assert_int(r2.phasen[&"ki_zug"]).is_not_equal(r1.phasen[&"ki_zug"])
	assert_int(r2.regeln.welt.distanz(1, 4)).is_equal(r1.regeln.welt.distanz(1, 4))


func test_klasse_b_datei_hat_geaenderte_werte_gegenueber_kern_regeln() -> void:
	var geaendert: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.VORGABEN_GEAENDERT)
	var standard: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)

	assert_int(geaendert[&"live_rueckstand_max_s"]).is_equal(9)
	assert_int(standard[&"live_rueckstand_max_s"]).is_equal(5)
	assert_int(geaendert[&"live_rueckstand_max_s"]).is_not_equal(standard[&"live_rueckstand_max_s"])


func test_sz_bauen_gibt_klasse_b_werte_an_den_kern() -> void:
	var standard: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	var aufbau: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var schwelle: int = standard[&"uhr_plausibel_s"]
	aufbau.uhr.setzen(schwelle + 1)

	aufbau.kern.zeit_pruefen()

	assert_bool(aufbau.kern.uhr_rueckfrage_offen()).is_true()
