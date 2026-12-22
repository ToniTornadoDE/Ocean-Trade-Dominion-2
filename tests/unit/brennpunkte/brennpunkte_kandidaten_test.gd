## Prüft Kandidaten für die Prognose und die Neuprüfung vor dem Bestätigen (Brennpunkte Story 013; GDD Regeln
## 3 und 12, AC-22, AC-25, AC-17 Teil Prognose; TR-brennpunkte-007). Kern, Prognose und besitzende Systeme
## sind Doubles. Den Aufruf von `lauf_anfordern` spielt der Test als Entscheidungs-Oberfläche nach.
extends GdUnitTestSuite

const A: int = 11
const B: int = 12


func _regeln() -> BrennpunkteRegeln:
	return BrennpunkteRegeln.new(3, 3, 1500, 250, 2)


func _welt() -> KatalogSichtenDouble:
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	s.linie_setzen(A, 1, 2, 3)
	return s


func _fb() -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.FRACHTBERG, 1, A, 2000, [])


func _arten(liste: Array[Kommando]) -> Array[StringName]:
	var arten: Array[StringName] = []
	for k: Kommando in liste:
		arten.append(k.art)
	return arten


func test_ac22_liste_lesen_ruft_die_prognose_nicht_auf() -> void:
	var prognose: BmPrognoseDouble = BmPrognoseDouble.new()
	var roh: Array[Brennpunkt] = [_fb(),
			Brennpunkt.neu(Brennpunkt.Art.TAKT, 0, B, 1200, [&"hinkt"]),
			Brennpunkt.neu(Brennpunkt.Art.LEER, 0, A + 2, 1100, [])]
	var liste: BrennpunktListe = BrennpunkteLesesicht.ordnen(roh, _regeln())
	assert_int(liste.eintraege.size()).is_equal(3)
	assert_int(prognose.protokoll.size()).is_equal(0)


func test_ac22_kandidaten_sind_die_angebotenen_kommandos_mit_absolutem_ziel() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var prognose: BmPrognoseDouble = BmPrognoseDouble.new()
	var kandidaten: Array[Kommando] = BrennpunkteLesesicht.kandidaten(_fb(), _welt(), _regeln(), kern.kommandos)
	assert_int(prognose.protokoll.size()).is_equal(0)
	prognose.lauf_anfordern(&"brennpunkte", kandidaten, &"katalog_oeffnen")
	assert_int(prognose.protokoll.size()).is_equal(1)
	var uebergeben: Array = prognose.protokoll[0][&"kandidaten"]
	assert_int(uebergeben.size()).is_equal(2)
	assert_str((uebergeben[0] as Kommando).art).is_equal("schiffszahl_setzen")
	assert_int((uebergeben[0] as Kommando).nutzdaten["soll"]).is_equal(3)
	assert_int((uebergeben[0] as Kommando).nutzdaten["linie"]).is_equal(A)
	assert_str((uebergeben[1] as Kommando).art).is_equal("takt_setzen")
	assert_int(kern.sende_protokoll.size()).is_equal(0)


func test_kandidaten_sind_tiefe_kopien() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var kandidaten: Array[Kommando] = BrennpunkteLesesicht.kandidaten(_fb(), _welt(), _regeln(), kern.kommandos)
	kandidaten[0].nutzdaten["soll"] = 99
	kandidaten[0].besitzer = 7
	var neu: Array[Kommando] = BrennpunkteLesesicht.kandidaten(_fb(), _welt(), _regeln(), kern.kommandos)
	assert_int(neu[0].nutzdaten["soll"]).is_equal(3)
	assert_int(neu[0].besitzer).is_equal(1)
	assert_bool(neu[0] != kandidaten[0]).is_true()


func test_ac17_gesperrter_eintrag_ist_kein_kandidat() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	kern.pruefung_je_art_setzen(&"schiffszahl_setzen", &"zu_wenig_schiffe")
	var kandidaten: Array[Kommando] = BrennpunkteLesesicht.kandidaten(_fb(), _welt(), _regeln(), kern.kommandos)
	assert_array(_arten(kandidaten)).is_equal([&"takt_setzen"])


func test_ac25_soll_unveraendert_beim_bestaetigen_und_eintrag_faellt_aus_dem_katalog() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var t: Brennpunkt = Brennpunkt.neu(Brennpunkt.Art.TAKT, 0, A, 1200, [&"hinkt"])
	var vorher: Array[Kommando] = BrennpunkteLesesicht.kandidaten(t, _welt(), _regeln(), kern.kommandos)
	assert_array(_arten(vorher)).contains([&"schiffszahl_setzen"])
	kern.pruefung_je_art_setzen(&"schiffszahl_setzen", &"soll_unveraendert")
	var grund: StringName = BrennpunkteLesesicht.neu_pruefen(vorher[0], kern.kommandos)
	assert_str(grund).is_equal("soll_unveraendert")
	var danach: Array[Kommando] = BrennpunkteLesesicht.kandidaten(t, _welt(), _regeln(), kern.kommandos)
	assert_array(_arten(danach)).not_contains([&"schiffszahl_setzen"])
	assert_int(kern.sende_protokoll.size()).is_equal(0)


func test_ac25_takt_unveraendert_wird_unveraendert_geliefert() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var vorher: Array[Kommando] = BrennpunkteLesesicht.kandidaten(_fb(), _welt(), _regeln(), kern.kommandos)
	kern.pruefung_je_art_setzen(&"takt_setzen", &"takt_unveraendert")
	var takt: Kommando = vorher[1]
	assert_str(takt.art).is_equal("takt_setzen")
	assert_str(BrennpunkteLesesicht.neu_pruefen(takt, kern.kommandos)).is_equal("takt_unveraendert")
	var danach: Array[Kommando] = BrennpunkteLesesicht.kandidaten(_fb(), _welt(), _regeln(), kern.kommandos)
	assert_array(_arten(danach)).not_contains([&"takt_setzen"])


func test_ac25_wahl_unveraendert_wird_unveraendert_geliefert() -> void:
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	s.linie_setzen(A, 2, 2, 3)
	s.linie_setzen(B, 2, 2, 3)
	s.am_hafen(2, [A, B])
	s.schweren[2 * 1000 + 1] = 1300
	var b: Brennpunkt = Brennpunkt.neu(Brennpunkt.Art.ENGPASS, 2, 0, 1300, [&"umstieg"])
	var kern: BmKernDouble = BmKernDouble.new()
	var vorher: Array[Kommando] = BrennpunkteLesesicht.kandidaten(b, s, _regeln(), kern.kommandos)
	assert_array(_arten(vorher)).is_equal([&"grundsatz_setzen"])
	kern.pruefung_je_art_setzen(&"grundsatz_setzen", &"wahl_unveraendert")
	assert_str(BrennpunkteLesesicht.neu_pruefen(vorher[0], kern.kommandos)).is_equal("wahl_unveraendert")
	assert_int(BrennpunkteLesesicht.kandidaten(b, s, _regeln(), kern.kommandos).size()).is_equal(0)


func test_neu_pruefen_liefert_leeren_grund_bei_annahme() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var k: Array[Kommando] = BrennpunkteLesesicht.kandidaten(_fb(), _welt(), _regeln(), kern.kommandos)
	assert_str(BrennpunkteLesesicht.neu_pruefen(k[0], kern.kommandos)).is_equal("")


# --- Verweise auf Investitionen (GDD Regel 9, Tabellenspalte „Verweis auf Investitionen“; Edge Case ohne Eintrag) ----

func _verweise(b: Brennpunkt, s: KatalogSichtenDouble, kern: BmKernDouble) -> Array[StringName]:
	return BrennpunkteLesesicht.verweise(b, s, _regeln(), kern.kommandos)


func test_verweise_je_art_stehen_auch_ohne_gueltigen_eintrag() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	for art: StringName in [&"schiffszahl_setzen", &"takt_setzen", &"grundsatz_setzen"]:
		kern.pruefung_je_art_setzen(art, &"andere")
	var s: KatalogSichtenDouble = _welt()
	assert_array(_verweise(_fb(), s, kern)).is_equal([&"schiff_kaufen"])
	assert_array(_verweise(Brennpunkt.neu(Brennpunkt.Art.TAKT, 0, A, 1200, [&"hinkt"]), s, kern)).is_equal([&"schiff_kaufen"])
	assert_array(_verweise(Brennpunkt.neu(Brennpunkt.Art.LEER, 0, A, 1100, []), s, kern)).is_empty()
	assert_array(_verweise(Brennpunkt.neu(Brennpunkt.Art.ENGPASS, 2, 0, 1300, [&"kai"]), s, kern)).is_equal([&"kai_bauen"])
	assert_array(_verweise(Brennpunkt.neu(Brennpunkt.Art.ENGPASS, 2, 0, 1300, [&"umstieg"]), s, kern)) \
			.is_equal([&"direkte_linie", &"groessere_klasse"])
	assert_int(kern.sende_protokoll.size()).is_equal(0)


func test_verweise_zu_wenig_schiffe_ergaenzt_den_schiffskauf_einmal() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	kern.pruefung_je_art_setzen(&"schiffszahl_setzen", &"zu_wenig_schiffe")
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	s.linie_setzen(A, 1, 2, 3)
	s.am_hafen(2, [A])
	s.hl[2 * 1000 + A] = 50
	var b: Brennpunkt = Brennpunkt.neu(Brennpunkt.Art.ENGPASS, 2, 0, 1300, [&"umstieg"])
	assert_array(_verweise(b, s, kern)).is_equal([&"direkte_linie", &"groessere_klasse", &"schiff_kaufen"])
	assert_array(_verweise(_fb(), _welt(), kern)).is_equal([&"schiff_kaufen"])
