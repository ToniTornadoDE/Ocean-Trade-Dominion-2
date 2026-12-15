## Natürlicher Stopp des Besuchs (Brennpunkte Story 012; GDD Regel 11 letzter Satz, AC-21, AC-19 Teil Stopp,
## AC-17 letzter Satz; TR-brennpunkte-004). Kern und Katalog-Sichten sind Doubles.
extends GdUnitTestSuite

const B: int = 12
const C: int = 13


func _regeln() -> BrennpunkteRegeln:
	return BrennpunkteRegeln.new(3, 3, 1500, 250, 2)


## Kai-Welt wie in der Bearbeitet-Prüfung: Hafen 3 und 5 mit Kai-Grund, Linie B am Hafen 3.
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


func _engpass(hafen: int) -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.ENGPASS, hafen, 0, 1500, [&"kai"])


func _takt(linie: int) -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.TAKT, 0, linie, 1200, [&"hinkt"])


func _liste(eintraege: Array[Brennpunkt], gesamt: int = -1) -> BrennpunktListe:
	var l: BrennpunktListe = BrennpunktListe.new()
	l.eintraege = eintraege
	l.gesamt = eintraege.size() if gesamt < 0 else gesamt
	return l


func _stopp(liste: BrennpunktListe, kern: BmKernDouble, s: KatalogSichtenDouble) -> bool:
	return BrennpunkteLesesicht.stopp_erreicht(liste, s, _regeln(), kern.lesesicht, kern.kommandos)


func test_ac21_ohne_eigene_linie_ist_die_liste_leer_und_der_stopp_sofort_erreicht() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	assert_bool(_stopp(_liste([] as Array[Brennpunkt]), kern, KatalogSichtenDouble.new())).is_true()
	assert_int(kern.pruef_protokoll.size()).is_equal(0)


func test_ac21_nur_brennpunkte_ohne_gueltige_massnahme_erreichen_den_stopp() -> void:
	# Takt am Rand, Schiffszahl am Bedarf: kein Katalog-Eintrag entsteht.
	var kern: BmKernDouble = BmKernDouble.new()
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	s.linie_setzen(B, 0, 1, 1)
	assert_array(BrennpunktKatalog.eintraege(_takt(B), s, _regeln())).is_empty()
	assert_bool(_stopp(_liste([_takt(B)] as Array[Brennpunkt]), kern, s)).is_true()


func test_ac21_gemeldeter_brennpunkt_mit_gueltiger_massnahme_haelt_den_stopp_zurueck() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	assert_bool(_stopp(_liste([_takt(B)] as Array[Brennpunkt]), kern, _kai_welt())).is_false()
	assert_int(kern.sende_protokoll.size()).is_equal(0)


func test_ac19_nach_grundsatz_und_takt_setzen_ist_der_stopp_erreicht() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var s: KatalogSichtenDouble = _kai_welt()
	var liste: BrennpunktListe = _liste([_engpass(3), _engpass(5), _takt(B)] as Array[Brennpunkt])
	assert_bool(_stopp(liste, kern, s)).is_false()
	kern.eingriff_anhaengen(&"grundsatz_setzen", 1, 10, {"fach": &"bei_stau", "wahl": &"kurz_laden"})
	assert_bool(_stopp(liste, kern, s)).is_false()
	kern.eingriff_anhaengen(&"takt_setzen", 1, 20, {"linie": B, "stufe": 2})
	assert_bool(_stopp(liste, kern, s)).is_true()


func test_ac19_naechster_besuch_beginnt_ohne_stopp() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var s: KatalogSichtenDouble = _kai_welt()
	kern.eingriff_anhaengen(&"takt_setzen", 1, 20, {"linie": B, "stufe": 2})
	var liste: BrennpunktListe = _liste([_takt(B)] as Array[Brennpunkt])
	assert_bool(_stopp(liste, kern, s)).is_true()
	kern.besuch_log_beginn_setzen(kern.log_groesse())
	assert_bool(_stopp(liste, kern, s)).is_false()


func test_ac17_nur_gesperrte_eintraege_und_sonst_bearbeitete_erreichen_den_stopp() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var s: KatalogSichtenDouble = _kai_welt()
	# Takt(B): alle Einträge lehnt das besitzende System mit `zu_wenig_schiffe` ab, sie stehen gesperrt.
	kern.pruefung_setzen(false, &"zu_wenig_schiffe")
	var gesperrt: Array[KatalogEintrag] = BrennpunktKatalog.geprueft(_takt(B), s, _regeln(), kern.kommandos)
	assert_bool(gesperrt.is_empty()).is_false()
	assert_bool(gesperrt.all(func(e: KatalogEintrag) -> bool:
			return e.zustand == KatalogEintrag.Zustand.GESPERRT)).is_true()
	kern.eingriff_anhaengen(&"grundsatz_setzen", 1, 10, {"fach": &"bei_stau", "wahl": &"kurz_laden"})
	var liste: BrennpunktListe = _liste([_engpass(3), _takt(B)] as Array[Brennpunkt])
	assert_bool(_stopp(liste, kern, s)).is_true()
	# Ohne Sperre bleibt Takt(B) offen.
	var kern2: BmKernDouble = BmKernDouble.new()
	kern2.eingriff_anhaengen(&"grundsatz_setzen", 1, 10, {"fach": &"bei_stau", "wahl": &"kurz_laden"})
	assert_bool(_stopp(liste, kern2, s)).is_false()


func test_ablehnung_mit_anderem_grund_laesst_den_eintrag_fehlen_und_den_stopp_zu() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	kern.pruefung_setzen(false, &"soll_unveraendert")
	assert_bool(_stopp(_liste([_takt(B)] as Array[Brennpunkt]), kern, _kai_welt())).is_true()


func test_weitere_brennpunkte_ausserhalb_der_liste_zaehlen_nicht() -> void:
	# `gesamt` 3, gemeldet nur der bearbeitete Takt(B): die zwei weiteren halten den Stopp nicht zurück.
	var kern: BmKernDouble = BmKernDouble.new()
	kern.eingriff_anhaengen(&"takt_setzen", 1, 20, {"linie": B, "stufe": 2})
	var liste: BrennpunktListe = _liste([_takt(B)] as Array[Brennpunkt], 3)
	assert_bool(_stopp(liste, kern, _kai_welt())).is_true()


func test_stopp_ist_reine_funktion_ohne_zustand_und_ohne_senden() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	var s: KatalogSichtenDouble = _kai_welt()
	var liste: BrennpunktListe = _liste([_takt(B)] as Array[Brennpunkt])
	var erste: bool = _stopp(liste, kern, s)
	assert_bool(_stopp(liste, kern, s)).is_equal(erste)
	assert_int(kern.sende_protokoll.size()).is_equal(0)
	assert_int(liste.eintraege.size()).is_equal(1)
