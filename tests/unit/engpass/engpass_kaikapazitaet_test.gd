## Prüft die Auflösung der Kaikapazität und die Belegungsregel (Engpass Story 007; GDD Regeln 1
## und 2, AC-9 Teil 1).
extends GdUnitTestSuite

const WELT_HAEFEN: Array[int] = [1, 2, 3, 4, 5]


# Abschnitt `welt` mit fünf Häfen; `start_kais` je Hafen als Text (ADR-0004 §2).
func _welt(start_kais: Dictionary) -> WeltLeser:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for id: int in WELT_HAEFEN:
		haefen.append({
			"id": str(id), "name_key": "hafen.test_%d" % id, "region_id": "1",
			"start_kais": str(start_kais.get(id, 1)),
		})
	daten["haefen"] = haefen
	daten["distanzen"] = []
	return WeltLeser.aus_abschnitt(daten)


func _haus(start_kais: Dictionary) -> Engpass:
	return Engpass.new(KernEinstellungen.new(), null, _welt(start_kais))


func _paar(kais: int, belegt: int) -> EngpassZustand.EngpassPaar:
	var p: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	p.kais = kais
	p.belegt = belegt
	return p


func _werte(haus: Engpass) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(s)
	return s.werte()


# AC-9 Teil 1: E0, neuer Zustand: Besitzer 1 an Hafen 5 zwei Kais, sonst eins, Besitzer 0 keine.
func test_ac9_neuer_zustand_start_kais_und_keine_eintraege() -> void:
	var haus: Engpass = _haus({5: 2})
	var leer: Array = _werte(haus)
	for besitzer: int in [1, 2, 255]:
		for hafen: int in WELT_HAEFEN:
			var erwartet: int = 2 if hafen == 5 else 1
			assert_int(haus.kais_von(besitzer, hafen)).is_equal(erwartet)
	for hafen: int in WELT_HAEFEN:
		assert_int(haus.kais_von(0, hafen)).is_equal(0)
	assert_int(haus.zustand().paar_anzahl()).is_equal(0)
	assert_array(_werte(haus)).is_equal(leer)


# Ungültige Besitzer und unbekannte Häfen haben keine Kais.
func test_ungueltige_paare_haben_keine_kais() -> void:
	var haus: Engpass = _haus({})
	assert_int(haus.kais_von(256, 1)).is_equal(0)
	assert_int(haus.kais_von(-1, 1)).is_equal(0)
	assert_int(haus.kais_von(1, 99)).is_equal(0)
	assert_bool(haus.kai_frei(0, 1)).is_false()
	assert_bool(haus.kai_frei(1, 99)).is_false()


# Eine gespeicherte Abweichung gilt vor `start_kais`; sie hängt am Paar, nicht am Hafen.
func test_abweichung_gilt_vor_start_kais() -> void:
	var haus: Engpass = _haus({})
	haus.zustand().paar_setzen(1, 3, _paar(3, 1))
	assert_int(haus.kais_von(1, 3)).is_equal(3)
	assert_int(haus.kais_von(2, 3)).is_equal(1)
	assert_int(haus.kais_von(1, 2)).is_equal(1)


# Ein Paar mit Eintrag, aber ohne Abweichung, folgt `start_kais`.
func test_eintrag_ohne_abweichung_folgt_start_kais() -> void:
	var haus: Engpass = _haus({3: 2})
	haus.zustand().paar_setzen(1, 3, _paar(EngpassZustand.KEINE, 1))
	assert_int(haus.kais_von(1, 3)).is_equal(2)


# Steigt `start_kais` durch neue Regeldaten, bleibt die Abweichung; ohne Abweichung gilt der neue Wert.
func test_gestiegenes_start_kais_laesst_abweichung_gelten() -> void:
	var alt: Engpass = _haus({})
	alt.zustand().paar_setzen(1, 3, _paar(3, 1))
	alt.zustand().paar_setzen(1, 2, _paar(EngpassZustand.KEINE, 1))
	var gespeichert: Array = _werte(alt)
	var neu: Engpass = _haus({3: 2, 2: 2})
	assert_bool(neu.abschnitt_lesen(AbschnittLeser.new(gespeichert), 1)).is_true()
	assert_int(neu.kais_von(1, 3)).is_equal(3)
	assert_int(neu.kais_von(2, 3)).is_equal(2)
	assert_int(neu.kais_von(1, 2)).is_equal(2)
	assert_array(_werte(neu)).is_equal(gespeichert)


# `belegt` über der Kaizahl bleibt beim Lesen unverändert; frei wird erst bei `belegt < kais`.
func test_belegt_ueber_kais_bleibt_und_sperrt_zuweisung() -> void:
	var haus: Engpass = _haus({2: 2})
	haus.zustand().paar_setzen(1, 2, _paar(EngpassZustand.KEINE, 3))
	var vorher: Array = _werte(haus)
	assert_int(haus.kais_von(1, 2)).is_equal(2)
	assert_bool(haus.kai_frei(1, 2)).is_false()
	assert_int(haus.zustand().paar(1, 2).belegt).is_equal(3)
	assert_array(_werte(haus)).is_equal(vorher)
	haus.zustand().paar(1, 2).belegt = 2
	assert_bool(haus.kai_frei(1, 2)).is_false()
	haus.zustand().paar(1, 2).belegt = 1
	assert_bool(haus.kai_frei(1, 2)).is_true()


# Ohne Eintrag ist ein Kai frei, sofern der Besitzer Kais hat; Lesen legt keinen Eintrag an.
func test_lesen_legt_keinen_eintrag_an() -> void:
	var haus: Engpass = _haus({})
	assert_bool(haus.kai_frei(1, 1)).is_true()
	assert_int(haus.kais_von(1, 1)).is_equal(1)
	assert_int(haus.zustand().paar_anzahl()).is_equal(0)


# Ein leerer Eintrag (belegt 0, keine Warteschlange, keine Abweichung, kein Stau) wird entfernt.
func test_leerer_eintrag_wird_nicht_gehalten() -> void:
	var haus: Engpass = _haus({})
	var leer: Array = _werte(haus)
	haus.zustand().paar_setzen(1, 2, _paar(EngpassZustand.KEINE, 0))
	haus.eintrag_bereinigen(1, 2)
	assert_object(haus.zustand().paar(1, 2)).is_null()
	assert_array(_werte(haus)).is_equal(leer)


# Jeder Grund, einen Eintrag zu halten, bewahrt ihn.
func test_eintrag_mit_inhalt_bleibt() -> void:
	var haus: Engpass = _haus({})
	var mit_kais: EngpassZustand.EngpassPaar = _paar(2, 0)
	var mit_belegt: EngpassZustand.EngpassPaar = _paar(EngpassZustand.KEINE, 1)
	var mit_stau: EngpassZustand.EngpassPaar = _paar(EngpassZustand.KEINE, 0)
	mit_stau.stau_seit = 50
	var mit_schlange: EngpassZustand.EngpassPaar = _paar(EngpassZustand.KEINE, 0)
	mit_schlange.warteschlange.append(EngpassZustand.EngpassAnfrage.neu(7, 1, 10))
	var faelle: Array[EngpassZustand.EngpassPaar] = [mit_kais, mit_belegt, mit_stau, mit_schlange]
	for i: int in faelle.size():
		haus.zustand().paar_setzen(1, i + 1, faelle[i])
		haus.eintrag_bereinigen(1, i + 1)
		assert_object(haus.zustand().paar(1, i + 1)).is_not_null()
	haus.eintrag_bereinigen(1, 99)
	assert_int(haus.zustand().paar_anzahl()).is_equal(4)
