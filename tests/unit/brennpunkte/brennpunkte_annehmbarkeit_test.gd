## Prüft die Annehmbarkeit der Katalog-Einträge über `kommando_pruefen` (Brennpunkte Story 010; GDD Regeln 3
## und 9, AC-8 Teil Gründe, AC-17, AC-18; TR-brennpunkte-002). Kern und besitzende Systeme sind Doubles.
extends GdUnitTestSuite

const A: int = 11
const B: int = 12
const C: int = 13


func _regeln() -> BrennpunkteRegeln:
	return BrennpunkteRegeln.new(3, 3, 1500, 250, 2)


## Frachtberg auf A mit 2/3 Schiffen, Stufe 1: Katalog `schiffszahl_setzen(A,3)`, `takt_setzen(A,2)`.
func _fb_welt() -> KatalogSichtenDouble:
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	s.linie_setzen(A, 1, 2, 3)
	return s


func _fb() -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.FRACHTBERG, 1, A, 2000, [])


func _pruefen(b: Brennpunkt, s: KatalogSichtenDouble, kern: BmKernDouble) -> Array[KatalogEintrag]:
	return BrennpunktKatalog.geprueft(b, s, _regeln(), kern.kommandos)


func test_ac17_zu_wenig_schiffe_gibt_gesperrt_mit_verweis_und_nichts_wird_gesendet() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	kern.pruefung_je_art_setzen(&"schiffszahl_setzen", &"zu_wenig_schiffe")
	var liste: Array[KatalogEintrag] = _pruefen(_fb(), _fb_welt(), kern)
	assert_int(liste.size()).is_equal(2)
	assert_int(liste[0].zustand).is_equal(KatalogEintrag.Zustand.GESPERRT)
	assert_str(liste[0].grund).is_equal("zu_wenig_schiffe")
	assert_array(liste[0].verweise).contains([&"schiff_kaufen"])
	assert_int(liste[1].zustand).is_equal(KatalogEintrag.Zustand.ANGEBOTEN)
	assert_str(liste[1].grund).is_equal("")
	assert_int(kern.sende_protokoll.size()).is_equal(0)
	assert_int(kern.fensterzaehlung()).is_equal(0)
	assert_int(kern.lesesicht_aufrufe(&"log_lesen")).is_equal(0)


func test_ac17_anderer_grund_laesst_den_eintrag_fehlen() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	kern.pruefung_je_art_setzen(&"schiffszahl_setzen", &"soll_unveraendert")
	var liste: Array[KatalogEintrag] = _pruefen(_fb(), _fb_welt(), kern)
	assert_int(liste.size()).is_equal(1)
	assert_str(liste[0].kommando.art).is_equal("takt_setzen")


func test_ac17_gesperrter_eintrag_zaehlt_zum_deckel_massnahmen_je_brennpunkt() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	kern.pruefung_je_art_setzen(&"schiffszahl_setzen", &"zu_wenig_schiffe")
	var s: KatalogSichtenDouble = _fb_welt()
	var regeln: BrennpunkteRegeln = BrennpunkteRegeln.new(3, 1, 1500, 250, 2)
	var liste: Array[KatalogEintrag] = BrennpunktKatalog.geprueft(_fb(), s, regeln, kern.kommandos)
	assert_int(liste.size()).is_equal(1)
	assert_int(liste[0].zustand).is_equal(KatalogEintrag.Zustand.GESPERRT)
	assert_int(kern.pruef_protokoll.size()).is_equal(1)


func test_ac17_nur_gesperrte_eintraege_heisst_ohne_gueltige_massnahme() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	kern.pruefung_je_art_setzen(&"schiffszahl_setzen", &"zu_wenig_schiffe")
	var s: KatalogSichtenDouble = _fb_welt()
	s.stufen = [86400, 43200]
	var liste: Array[KatalogEintrag] = _pruefen(_fb(), s, kern)
	assert_int(liste.size()).is_equal(1)
	assert_bool(BrennpunktKatalog.ohne_gueltige_massnahme(liste)).is_true()
	assert_bool(BrennpunktKatalog.ohne_gueltige_massnahme(_pruefen(_fb(), _fb_welt(), kern))).is_false()


func test_ac18_umstieg_ohne_wartende_hl_bietet_nur_grundsatz_und_verweis() -> void:
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	s.linie_setzen(A, 2, 2, 3)
	s.linie_setzen(B, 2, 2, 3)
	s.am_hafen(2, [A, B])
	s.schweren[2 * 1000 + 1] = 1300
	var b: Brennpunkt = Brennpunkt.neu(Brennpunkt.Art.ENGPASS, 2, 0, 1300, [&"umstieg"])
	var kern: BmKernDouble = BmKernDouble.new()
	var liste: Array[KatalogEintrag] = _pruefen(b, s, kern)
	assert_int(liste.size()).is_equal(1)
	assert_str(liste[0].kommando.art).is_equal("grundsatz_setzen")
	assert_str(liste[0].kommando.nutzdaten["wahl"]).is_equal("direkt")
	assert_array(liste[0].verweise).contains([&"direkte_linie"])
	s.grundsaetze[&"beim_laden"] = &"direkt"
	var leer: Array[KatalogEintrag] = _pruefen(b, s, kern)
	assert_int(leer.size()).is_equal(0)
	assert_bool(BrennpunktKatalog.ohne_gueltige_massnahme(leer)).is_true()


func test_ac18_kai_ohne_linienschiffe_in_der_warteschlange_bietet_nur_grundsatz() -> void:
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	s.linie_setzen(B, 3, 2, 3)
	s.am_hafen(3, [B])
	s.schweren[3 * 1000 + 0] = 1500
	var b: Brennpunkt = Brennpunkt.neu(Brennpunkt.Art.ENGPASS, 3, 0, 1500, [&"kai"])
	var kern: BmKernDouble = BmKernDouble.new()
	var liste: Array[KatalogEintrag] = _pruefen(b, s, kern)
	assert_int(liste.size()).is_equal(1)
	assert_str(liste[0].kommando.art).is_equal("grundsatz_setzen")
	assert_array(liste[0].verweise).contains([&"kai_bauen"])
	s.grundsaetze[&"bei_stau"] = &"kurz_laden"
	assert_bool(BrennpunktKatalog.ohne_gueltige_massnahme(_pruefen(b, s, kern))).is_true()


func test_ac8_gruende_kommen_unveraendert_vom_besitzer_ohne_zusatzgrund() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	kern.pruefung_je_art_setzen(&"schiffszahl_setzen", &"zu_wenig_schiffe")
	kern.pruefung_je_art_setzen(&"takt_setzen", &"takt_unveraendert")
	var t: Brennpunkt = Brennpunkt.neu(Brennpunkt.Art.TAKT, 0, A, 1200, [])
	var liste: Array[KatalogEintrag] = _pruefen(t, _fb_welt(), kern)
	assert_int(liste.size()).is_equal(1)
	assert_str(liste[0].grund).is_equal("zu_wenig_schiffe")
	assert_int(kern.sende_protokoll.size()).is_equal(0)
	assert_int(kern.pruef_protokoll.size()).is_equal(2)
	assert_str(kern.pruef_protokoll[1].art).is_equal("takt_setzen")


func test_pruefaufrufe_hoechstens_neun_je_lesung_und_kein_senden() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	for linie: int in [A, B, C]:
		s.linie_setzen(linie, 1, 2, 3)
	var n: int = 0
	for linie: int in [A, B, C]:
		n += BrennpunktKatalog.geprueft(Brennpunkt.neu(Brennpunkt.Art.FRACHTBERG, 1, linie, 2000, []),
				s, _regeln(), kern.kommandos).size()
	assert_int(n).is_equal(6)
	assert_int(kern.pruef_protokoll.size()).is_less_equal(9)
	assert_int(kern.sende_protokoll.size()).is_equal(0)


func test_kommandos_haben_keine_eingriffs_id_und_besitzer_1_beim_pruefen() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	_pruefen(_fb(), _fb_welt(), kern)
	for k: Kommando in kern.pruef_protokoll:
		assert_int(k.besitzer).is_equal(1)
		assert_int(k.eingriff_id).is_equal(0)
