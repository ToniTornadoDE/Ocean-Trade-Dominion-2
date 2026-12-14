## Weltdaten Story 024: Regeldaten-Wechsel im Standardszenario `SZ_M` (GDD weltdaten AC-23, AC-24, AC-26).
## Die Folgen für Warteschlange und Eingriffe prüft AC-47 des Simulationskerns, nicht diese Suite.
extends GdUnitTestSuite


func _pruefsumme(a: SzM.Aufbau) -> int:
	var ergebnis: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(a.kern.abschnitte_schreiben())
	assert_bool(ergebnis.ok).is_true()
	return ergebnis.wert


# Baut SZ_M mit R1_M und der Darstellung, legt einen Zwischenstand an, lädt den Stand aus R1_M und liefert die
# Beobachtungen nach dem Laden.
func _lauf_mit_darstellung(versatz: int) -> Dictionary:
	var a: SzM.Aufbau = SzM.bauen(RegeldatenVarianten.R1_M, RegeldatenVarianten.darstellung_roh(versatz))
	SzM.zwischenstand_anlegen(a)
	# Der Kern baut beim Laden eine neue Verwaltung; die Zwischenstände des Laufs vor dem Laden hält die alte.
	var verwaltung: KontrollVerwaltung = a.kern.kontroll_verwaltung()
	assert_bool(SzM.laden(a, SzM.stand_aus_r1_m(a))).is_true()
	assert_str(String(a.kern.lade_grund())).is_empty()
	return {
		"aufbau": a,
		"pruefsumme": _pruefsumme(a),
		"version": a.regeln.version(),
		"zwischenstaende": verwaltung.zwischenstand_anzahl(),
		"zeiten": verwaltung.zwischenstand_zeiten(),
		"abdruck": verwaltung.abdruck(),
	}


# AC-23: nur Darstellungsdaten geändert.
func test_geaenderte_darstellung_laesst_pruefsumme_zwischenstaende_und_version_gleich() -> void:
	var vorher: Dictionary = _lauf_mit_darstellung(0)
	var nachher: Dictionary = _lauf_mit_darstellung(20)
	var a_vorher: SzM.Aufbau = vorher["aufbau"] as SzM.Aufbau
	var a_nachher: SzM.Aufbau = nachher["aufbau"] as SzM.Aufbau
	# Die Darstellung unterscheidet sich wirklich ...
	assert_vector(a_vorher.darstellung.lage(1)).is_not_equal(a_nachher.darstellung.lage(1))
	assert_array(a_nachher.darstellung.protokoll()).is_empty()
	# ... und die Regeldaten tragen sie nicht.
	assert_object(a_nachher.regeln.abschnitt(&"darstellung")).is_null()
	assert_int(nachher["pruefsumme"] as int).is_equal(vorher["pruefsumme"] as int)
	assert_int(nachher["version"] as int).is_equal(vorher["version"] as int)
	assert_int(nachher["zwischenstaende"] as int).is_equal(1)
	assert_int(nachher["zwischenstaende"] as int).is_equal(vorher["zwischenstaende"] as int)
	assert_array(nachher["zeiten"] as Array).is_equal(vorher["zeiten"] as Array)
	assert_array(nachher["abdruck"] as Array).is_equal(vorher["abdruck"] as Array)
	assert_array(a_nachher.nachweis.nicht_ermittelt_aufrufe).is_empty()


# AC-24 Gegenprobe: Stand und Kern aus R1_M legen nach dem Nachholen weiter 60 ab.
func test_gleiche_regeldaten_legen_weiter_60_ab() -> void:
	var a: SzM.Aufbau = SzM.bauen(RegeldatenVarianten.R1_M)
	assert_bool(SzM.laden(a, SzM.stand_aus_r1_m(a))).is_true()
	assert_bool(a.kern.auf_zielzeit_vorruecken()).is_true()
	assert_array(a.leser.werte).is_equal([60, 60, 60, 60])


# AC-24: R2d (d(1,2) = 65): ab der gespeicherten Spielzeit nur noch 65, davor bleibt 60.
func test_r2d_legt_ab_der_gespeicherten_spielzeit_nur_noch_65_ab() -> void:
	var a: SzM.Aufbau = SzM.bauen(RegeldatenVarianten.R2D)
	assert_int(a.regeln.welt.distanz(1, 2)).is_equal(65)
	assert_bool(SzM.laden(a, SzM.stand_aus_r1_m(a))).is_true()
	assert_str(String(a.kern.lade_grund())).is_empty()
	assert_array(a.leser.werte).is_equal([60, 60])
	assert_bool(a.kern.auf_zielzeit_vorruecken()).is_true()
	assert_int(a.kern.spielzeit_s()).is_equal(a.kern.zielzeit_s())
	assert_int(a.kern.spielzeit_s()).is_greater(SzM.WARTENDE_ZEITEN_S[-1])
	assert_array(a.leser.werte).is_equal([60, 60, 65, 65])
	assert_int(a.kern.fehler_wert()).is_equal(0)


# AC-26: R2h ergänzt Hafen 5; alle Kennungen bleiben gültig, kennung_test bleibt gültig, Hafen 5 ist lesbar.
func test_r2h_ergaenzt_hafen_5_und_laesst_bestehende_kennungen_gueltig() -> void:
	var a: SzM.Aufbau = SzM.bauen(RegeldatenVarianten.R2H)
	var welt: WeltLeser = a.regeln.welt
	assert_bool(SzM.laden(a, SzM.stand_aus_r1_m(a))).is_true()
	assert_str(String(a.kern.lade_grund())).is_empty()
	for hafen: int in range(1, 6):
		assert_bool(welt.hat_kennung(WeltLeser.ART_HAFEN, hafen)).override_failure_message("Hafen %d" % hafen).is_true()
	assert_bool(a.kennung.gueltig()).is_true()
	assert_int(a.kennung.hafen).is_equal(4)
	assert_int(welt.feld(WeltLeser.ART_HAFEN, 5, &"region_id")).is_equal(1)
	assert_array(Array(welt.haefen())).is_equal([1, 2, 3, 4, 5])
	assert_int(welt.distanz(1, 5)).is_equal(50)
	assert_int(welt.distanz(4, 5)).is_equal(110)
	assert_int(welt.distanz_paare().size()).is_equal(10)
	assert_int(a.kern.fehler_wert()).is_equal(0)
