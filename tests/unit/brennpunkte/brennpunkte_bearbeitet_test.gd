## „Bearbeitet“ aus dem Log des laufenden Besuchs (Brennpunkte Story 011; GDD Regel 11; AC-19, AC-20, AC-38).
## Kern und Katalog-Sichten sind Doubles; das Log kommt aus dem [BmKernDouble].
extends GdUnitTestSuite

const A: int = 11
const B: int = 12
const C: int = 13


## Kai-Welt: Hafen 3 und Hafen 5 mit Kai-Grund, Staulinie und Taktlinie B (am Hafen 3), Linie C ohne Stau.
func _kai_welt() -> KatalogSichtenDouble:
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	s.linie_setzen(B, 1, 2, 3)
	s.linie_setzen(C, 2, 2, 3)
	s.am_hafen(3, [B])
	s.am_hafen(5, [])
	s.kai[3 * 1000 + B] = 2
	s.schweren[3 * 1000 + 0] = 1500
	s.schweren[5 * 1000 + 0] = 1400
	return s


func _engpass(hafen: int, grund: StringName) -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.ENGPASS, hafen, 0, 1500, [grund])


func _takt(linie: int) -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.TAKT, 0, linie, 1200, [&"hinkt"])


func _frachtberg(hafen: int, linie: int) -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.FRACHTBERG, hafen, linie, 1200, [])


func _bearbeitet(b: Brennpunkt, kern: BmKernDouble, s: KatalogSichtenDouble) -> bool:
	var m: BrennpunkteBearbeitet.BesuchsMassnahmen = BrennpunkteBearbeitet.lesen(kern.lesesicht)
	return BrennpunkteBearbeitet.ist_bearbeitet(b, m, s)


func _grundsatz(kern: BmKernDouble, fach: StringName, wahl: StringName) -> void:
	kern.eingriff_anhaengen(&"grundsatz_setzen", 1, 10, {"fach": fach, "wahl": wahl})


func test_ac19_grundsatz_bearbeitet_beide_engpaesse_nicht_den_takt_dann_takt_setzen() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var s: KatalogSichtenDouble = _kai_welt()
	_grundsatz(kern, &"bei_stau", &"kurz_laden")
	assert_bool(_bearbeitet(_engpass(3, &"kai"), kern, s)).is_true()
	assert_bool(_bearbeitet(_engpass(5, &"kai"), kern, s)).is_true()
	assert_bool(_bearbeitet(_takt(B), kern, s)).is_false()
	kern.eingriff_anhaengen(&"takt_setzen", 1, 20, {"linie": B, "stufe": 2})
	assert_bool(_bearbeitet(_takt(B), kern, s)).is_true()


func test_ac19_naechster_besuch_beginnt_ohne_bearbeitet_und_ohne_zustand() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var s: KatalogSichtenDouble = _kai_welt()
	_grundsatz(kern, &"bei_stau", &"kurz_laden")
	kern.eingriff_anhaengen(&"takt_setzen", 1, 20, {"linie": B, "stufe": 2})
	kern.besuch_log_beginn_setzen(kern.log_groesse())
	for b: Brennpunkt in [_engpass(3, &"kai"), _engpass(5, &"kai"), _takt(B)]:
		assert_bool(_bearbeitet(b, kern, s)).is_false()
	# Kein Zustand: weder Member der Klasse noch ein gemerktes Ergebnis.
	var zustand: int = 0
	for p: Dictionary in BrennpunkteBearbeitet.new().get_property_list():
		if (p["usage"] as int) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			zustand += 1
	assert_int(zustand).is_equal(0)


func test_ac19_schiffszahl_setzen_bearbeitet_den_takt() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	kern.eingriff_anhaengen(&"schiffszahl_setzen", 1, 10, {"linie": B, "soll": 1})
	assert_bool(_bearbeitet(_takt(B), kern, _kai_welt())).is_true()
	assert_bool(_bearbeitet(_takt(C), kern, _kai_welt())).is_false()


func test_ac20_dieselbe_massnahme_bearbeitet_beide_und_der_eintrag_fehlt_danach() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	s.linie_setzen(B, 1, 2, 3)
	var regeln: BrennpunkteRegeln = BrennpunkteRegeln.new(3, 3, 1500, 250, 2)
	var fb: Brennpunkt = _frachtberg(2, B)
	var takt: Brennpunkt = _takt(B)
	var vorher: Array[KatalogEintrag] = BrennpunktKatalog.eintraege(takt, s, regeln)
	assert_bool(vorher.any(func(e: KatalogEintrag) -> bool:
			return e.kommando.art == &"schiffszahl_setzen")).is_true()
	kern.eingriff_anhaengen(&"schiffszahl_setzen", 1, 10, {"linie": B, "soll": 3})
	s.linie_setzen(B, 1, 3, 3)
	assert_bool(_bearbeitet(fb, kern, s)).is_true()
	assert_bool(_bearbeitet(takt, kern, s)).is_true()
	var nachher: Array[KatalogEintrag] = BrennpunktKatalog.eintraege(takt, s, regeln)
	assert_bool(nachher.any(func(e: KatalogEintrag) -> bool:
			return e.kommando.art == &"schiffszahl_setzen")).is_false()


func test_ac38_kai_und_linienkauf_an_den_haefen_bearbeiten_beide() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var s: KatalogSichtenDouble = _kai_welt()
	var kai: Brennpunkt = _engpass(2, &"kai")
	var berg: Brennpunkt = _frachtberg(3, C)
	kern.eingriff_anhaengen(&"kai_kaufen", 1, 10, {"hafen": 2, "zahl": 2})
	kern.eingriff_anhaengen(&"linie_kaufen", 1, 20, {"haefen": [3, 4], "stufe": 1})
	assert_bool(_bearbeitet(kai, kern, s)).is_true()
	assert_bool(_bearbeitet(berg, kern, s)).is_true()


func test_ac38_kai_kaufen_an_anderem_hafen_laesst_beide_gemeldet() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var s: KatalogSichtenDouble = _kai_welt()
	kern.eingriff_anhaengen(&"kai_kaufen", 1, 10, {"hafen": 4, "zahl": 2})
	assert_bool(_bearbeitet(_engpass(2, &"kai"), kern, s)).is_false()
	assert_bool(_bearbeitet(_frachtberg(3, C), kern, s)).is_false()


func test_ac38_schiff_kaufen_allein_setzt_nichts() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var s: KatalogSichtenDouble = _kai_welt()
	kern.eingriff_anhaengen(&"schiff_kaufen", 1, 10, {"hafen": 3, "linie": C})
	assert_bool(_bearbeitet(_engpass(3, &"kai"), kern, s)).is_false()
	assert_bool(_bearbeitet(_frachtberg(3, C), kern, s)).is_false()


func test_ki_kommandos_mit_id_0_zaehlen_nie() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var s: KatalogSichtenDouble = _kai_welt()
	kern.ki_kommando_anhaengen(&"takt_setzen", 2, 10, {"linie": B, "stufe": 2})
	kern.ki_kommando_anhaengen(&"kai_kaufen", 2, 11, {"hafen": 3, "zahl": 2})
	kern.ki_kommando_anhaengen(&"grundsatz_setzen", 2, 12, {"fach": "bei_stau", "wahl": "kurz_laden"})
	assert_bool(_bearbeitet(_takt(B), kern, s)).is_false()
	assert_bool(_bearbeitet(_engpass(3, &"kai"), kern, s)).is_false()


func test_eintraege_vor_der_besuchsgrenze_zaehlen_nicht() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	kern.eingriff_anhaengen(&"takt_setzen", 1, 10, {"linie": B, "stufe": 2})
	kern.besuch_log_beginn_setzen(1)
	kern.eingriff_anhaengen(&"takt_setzen", 1, 20, {"linie": C, "stufe": 2})
	assert_bool(_bearbeitet(_takt(B), kern, _kai_welt())).is_false()
	assert_bool(_bearbeitet(_takt(C), kern, _kai_welt())).is_true()


func test_ungefilterter_katalog_zaehlt_auch_wenn_der_eintrag_entfiel() -> void:
	# Das Fach `bei_stau` steht schon auf `kurz_laden` und Linie B hat 1 Schiff: beide Einträge entfallen.
	var kern: BmKernDouble = BmKernDouble.new()
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	s.linie_setzen(B, 0, 1, 3)
	s.am_hafen(3, [B])
	s.kai[3 * 1000 + B] = 2
	s.schweren[3 * 1000 + 0] = 1500
	s.grundsaetze[&"bei_stau"] = &"kurz_laden"
	var kai: Brennpunkt = _engpass(3, &"kai")
	assert_array(BrennpunktKatalog.eintraege(kai, s, BrennpunkteRegeln.new(3, 3, 1500, 250, 2))).is_empty()
	_grundsatz(kern, &"bei_stau", &"kurz_laden")
	assert_bool(_bearbeitet(kai, kern, s)).is_true()


func test_umstieg_zaehlt_beim_laden_und_weiterlinie_nicht_bei_stau() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	s.linie_setzen(A, 3, 2, 3)
	s.linie_setzen(B, 2, 2, 3)
	s.am_hafen(2, [A, B])
	s.hl[2 * 1000 + A] = 100
	s.hl[2 * 1000 + B] = 300
	var umstieg: Brennpunkt = _engpass(2, &"umstieg")
	_grundsatz(kern, &"bei_stau", &"kurz_laden")
	assert_bool(_bearbeitet(umstieg, kern, s)).is_false()
	kern.eingriff_anhaengen(&"schiffszahl_setzen", 1, 20, {"linie": B, "soll": 3})
	assert_bool(_bearbeitet(umstieg, kern, s)).is_true()
	var kern2: BmKernDouble = BmKernDouble.new()
	_grundsatz(kern2, &"beim_laden", &"direkt")
	assert_bool(_bearbeitet(umstieg, kern2, s)).is_true()


func test_nutzdaten_mit_stringname_schluessel_und_typisierter_hafenfolge() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var folge: Array[int] = [3, 4]
	kern.eingriff_anhaengen(&"linie_kaufen", 1, 10, {&"haefen": folge})
	assert_bool(_bearbeitet(_frachtberg(4, C), kern, _kai_welt())).is_true()


func test_langes_log_wird_seitenweise_bis_zum_ende_gelesen() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	for i: int in BrennpunkteBearbeitet.SEITE + 5:
		kern.ki_kommando_anhaengen(&"takt_setzen", 2, i, {"linie": C})
	kern.eingriff_anhaengen(&"takt_setzen", 1, 999, {"linie": B, "stufe": 2})
	assert_bool(_bearbeitet(_takt(B), kern, _kai_welt())).is_true()
	assert_int(kern.lesesicht_aufrufe(&"log_lesen")).is_equal(2)


func test_leeres_log_und_standardgrenze_0_ergeben_nichts() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	assert_bool(_bearbeitet(_takt(B), kern, _kai_welt())).is_false()
	assert_int(kern.sende_protokoll.size()).is_equal(0)
	assert_int(kern.lesesicht_aufrufe(&"besuch_log_beginn")).is_equal(1)
