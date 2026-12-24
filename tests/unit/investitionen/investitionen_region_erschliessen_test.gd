## Prüft `region_erschliessen` und die Erschließung im Zustand (Investitionen Story 007; GDD Regeln 6, 10, 18, Kommandotabelle,
## Edge Cases „Erschließung und Weltdaten“; AC-13 Regionsteil, AC-17, AC-19, AC-25; ADR-0005 §2, §4). Doubles aus Story 004,
## kein Kern, keine Dateien.
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")
const IN0: Dictionary = {
	&"linie_preis": 2000000, &"kai_preis": 3000000, &"region_basis": 6000000, &"region_faktor_pm": 1800,
	&"start_takt_stufe": 0, &"stil_min_linien": 4, &"stil_min_haefen": 4, &"stil_direkt_max_pm": 400,
	&"stil_hub_min_pm": 650, &"kais_max": 4, &"startladung_teu": 0,
}
const REGIONEN_ZAHL: int = 6
const KASSE_ALLE: int = 134_217_600

var _g: Szenario.Geruest
var _huelle: Investitionen
var _zaehler: Fehlerzaehler


func before_test() -> void:
	_g = Szenario.geruest_bauen()
	_huelle = _huelle_bauen(_welt(REGIONEN_ZAHL))
	_zaehler = Fehlerzaehler.new()
	_huelle.fehler_port_setzen(FehlerPort.new(_zaehler))
	_g.verdrahten(_huelle)
	# Startzustand nach Regel 15 ohne Kern: Besitzer 1 in Region 1, Besitzer 2 in Region 3.
	assert_bool(_huelle.abschnitt_lesen(AbschnittLeser.new([2, 1, 1, 1, 2, 1, 3]), 1)).is_true()


# Welt mit Regionen 1 bis [param regionen] und je zwei Häfen (Region r hat die Häfen 2r−1 und 2r).
func _welt(regionen: int, ohne: Array[int] = []) -> WeltLeser:
	var liste_r: Array = []
	var liste_h: Array = []
	for r: int in range(1, regionen + 1):
		if ohne.has(r):
			continue
		liste_r.append({"id": str(r)})
		liste_h.append({"id": str(2 * r - 1), "region_id": str(r)})
		liste_h.append({"id": str(2 * r), "region_id": str(r)})
	return WeltLeser.aus_abschnitt({"regionen": liste_r, "haefen": liste_h})


func _regeldaten() -> InvestitionenRegeldaten:
	var start_kais: Array[int] = [1, 1, 1, 1]
	var p: InvestitionenRegeldaten.Pruefung = InvestitionenRegeldaten.pruefen(IN0, REGIONEN_ZAHL, start_kais, 4, 12, 120)
	assert_array(p.fehler).is_empty()
	return p.regeldaten


func _huelle_bauen(welt: WeltLeser) -> Investitionen:
	return Investitionen.new([1, 2], _regeldaten(), welt)


func _kommando(region: Variant, besitzer: int = 1) -> Kommando:
	return Szenario.kommando(Szenario.T_W, besitzer, &"region_erschliessen", {Szenario.NUTZ_REGION: region})


func _abschnitt(huelle: Investitionen) -> Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	huelle.abschnitt_schreiben(schreiber)
	return schreiber.werte().duplicate(true)


func _grund(region: Variant, besitzer: int = 1) -> String:
	return String(_huelle.kommando_pruefen(_kommando(region, besitzer)).grund)


# --- Hülle ---

func test_kommandoarten_melden_region_erschliessen_an() -> void:
	assert_array(_huelle.kommandoarten()).is_equal([&"schiff_kaufen", &"linie_kaufen", &"region_erschliessen", &"kai_kaufen"])


# --- AC-17 ---

func test_ac17_erschliessen_bucht_den_preis_und_traegt_die_region_ein() -> void:
	var w: Wirkung = _huelle.kommando_anwenden(_kommando(2))
	assert_int(w.betrag).is_equal(6_000_000)
	assert_int(w.alter_wert).is_equal(0)
	assert_int(_g.wirtschaft.kasse(1)).is_equal(4_000_000)
	assert_int(_g.wirtschaft.gebucht.size()).is_equal(1)
	assert_int(_g.wirtschaft.gebucht[0][&"betrag"] as int).is_equal(6_000_000)
	assert_int(_g.wirtschaft.gebucht[0][&"art"] as int).is_equal(Investitionen.KAUFART_REGION)
	assert_int(_g.wirtschaft.gebucht[0][&"klasse"] as int).is_equal(0)
	assert_array(_huelle.regionen(1)).is_equal([1, 2])
	assert_bool(_huelle.erschlossen(1, 3)).is_true()
	assert_bool(_huelle.erschlossen(1, 4)).is_true()
	assert_bool(_huelle.erschlossen(2, 3)).is_false()
	assert_int(_huelle.naechster_regionspreis(1)).is_equal(10_800_000)
	assert_int(_zaehler.wert).is_equal(0)


func test_ac17_zweites_erschliessen_unbekannt_und_je_besitzer_gezaehlt() -> void:
	_huelle.kommando_anwenden(_kommando(2))
	assert_str(_grund(2)).is_equal("region_erschlossen")
	assert_str(_grund(1)).is_equal("region_erschlossen")
	assert_str(_grund(99)).is_equal("region_unbekannt")
	# Besitzer 2 hat Region 3; n zählt je Besitzer, also 6 000 000.
	var w: Wirkung = _huelle.kommando_anwenden(_kommando(1, 2))
	assert_int(w.betrag).is_equal(6_000_000)
	assert_array(_huelle.regionen(2)).is_equal([1, 3])
	assert_array(_huelle.regionen(1)).is_equal([1, 2])


func test_ac17_kein_kommando_nimmt_eine_erschliessung_zurueck() -> void:
	_huelle.abschnitt_lesen(AbschnittLeser.new([2, 1, 1, 1, 2, 1, 3]), 1)
	_g.wirtschaft.kassen[1] = KASSE_ALLE
	_huelle.kommando_anwenden(_kommando(2))
	var vorher: int = _huelle.regionen(1).size()
	# Gültige Nutzdaten je Kommandoart: keine Anwendung senkt die Zahl der Erschließungen.
	var nutzdaten: Dictionary = {
		&"schiff_kaufen": InvestitionenKauf.schiff_nutzdaten(1, Szenario.KLASSE_K),
		&"linie_kaufen": Investitionen.linie_nutzdaten([1, 2], 0, 2_000_000),
		&"region_erschliessen": {Szenario.NUTZ_REGION: 3},
		&"kai_kaufen": Investitionen.kai_nutzdaten(1, 2, 3_000_000),
	}
	for art: StringName in _huelle.kommandoarten():
		assert_bool(nutzdaten.has(art)).is_true()
		var k: Kommando = Szenario.kommando(Szenario.T_W, 1, art, nutzdaten[art] as Dictionary)
		k.nutzdaten[InvestitionenKauf.NUTZ_NEUE_QUELLEN] = [8_388_608]
		_huelle.kommando_anwenden(k)
		assert_int(_huelle.regionen(1).size()).is_greater_equal(vorher)
		assert_bool(_huelle.regionen(1).has(1) and _huelle.regionen(1).has(2)).is_true()


# --- AC-13 (Regionsteil) ---

func test_ac13_fuenf_regionen_nacheinander_kosten_134_217_600() -> void:
	_g.wirtschaft.kassen[1] = KASSE_ALLE
	var erwartet: Array[int] = [6_000_000, 10_800_000, 19_440_000, 34_992_000, 62_985_600]
	var region: int = 2
	for preis: int in erwartet:
		assert_int(_huelle.naechster_regionspreis(1)).is_equal(preis)
		assert_int(_huelle.kommando_anwenden(_kommando(region)).betrag).is_equal(preis)
		region += 1
	assert_int(_g.wirtschaft.kasse(1)).is_equal(0)
	var summe: int = 0
	for zeile: Dictionary in _g.wirtschaft.gebucht:
		summe += zeile[&"betrag"] as int
	assert_int(summe).is_equal(KASSE_ALLE)
	assert_array(_huelle.regionen(1)).is_equal([1, 2, 3, 4, 5, 6])
	for r: int in range(1, 7):
		assert_str(_grund(r)).is_equal("region_erschlossen")
	assert_int(_huelle.naechster_regionspreis(1)).is_equal(InvestitionenFormeln.PREIS_UNGUELTIG)
	assert_int(_zaehler.wert).is_equal(0)


# --- Prüfkette ---

func test_pruefung_ist_wirkungsfrei_und_ruft_nur_kauf_pruefen() -> void:
	var vorher: Array = _abschnitt(_huelle)
	var e: PruefErgebnis = _huelle.kommando_pruefen(_kommando(2))
	assert_bool(e.angenommen).is_true()
	assert_array(_g.protokoll.namen()).is_equal([&"kauf_pruefen"])
	assert_array(_g.protokoll.argumente_von(&"kauf_pruefen")).is_equal([1, 6_000_000])
	assert_array(_abschnitt(_huelle)).is_equal(vorher)
	assert_int(_g.wirtschaft.kasse(1)).is_equal(10_000_000)
	assert_int(_zaehler.wert).is_equal(0)


func test_pruefkette_je_grund_ein_fall() -> void:
	assert_str(_grund("2")).is_equal("nutzdaten_ungueltig")
	assert_str(String(_huelle.kommando_pruefen(
			Szenario.kommando(Szenario.T_W, 1, &"region_erschliessen", {})).grund)).is_equal("nutzdaten_ungueltig")
	assert_str(_grund(99)).is_equal("region_unbekannt")
	assert_str(_grund(0)).is_equal("region_unbekannt")
	assert_str(_grund(1)).is_equal("region_erschlossen")
	_g.wirtschaft.kassen[1] = 5_999_999
	assert_str(_grund(2)).is_equal("kasse_reicht_nicht")
	assert_int(_g.protokoll.anzahl(&"kauf_buchen")).is_equal(0)


func test_pruefkette_zwei_verstoesse_der_erste_gilt() -> void:
	_g.wirtschaft.kassen[1] = 0
	_g.protokoll.leeren()
	# Unbekannt und Kasse 0: die Region zuerst, kauf_pruefen läuft nicht.
	assert_str(_grund(99)).is_equal("region_unbekannt")
	# Erschlossen und Kasse 0: region_erschlossen vor der Kasse.
	assert_str(_grund(1)).is_equal("region_erschlossen")
	assert_int(_g.protokoll.anzahl(&"kauf_pruefen")).is_equal(0)
	# Falscher Typ und unbekannt: die Nutzdaten zuerst.
	assert_str(_grund("99")).is_equal("nutzdaten_ungueltig")


func test_ohne_weltdaten_ist_jede_region_unbekannt() -> void:
	var nackt: Investitionen = Investitionen.new([1], _regeldaten())
	_g.verdrahten(nackt)
	assert_str(String(nackt.kommando_pruefen(_kommando(2)).grund)).is_equal("region_unbekannt")


func test_ohne_regeldaten_gibt_es_keinen_preis() -> void:
	var ohne: Investitionen = Investitionen.new([1], null, _welt(REGIONEN_ZAHL))
	_g.verdrahten(ohne)
	var e: PruefErgebnis = ohne.kommando_pruefen(_kommando(2))
	assert_bool(e.angenommen).is_false()
	assert_str(String(e.grund)).is_equal("regeldaten_fehlen")
	assert_int(_g.protokoll.anzahl(&"kauf_pruefen")).is_equal(0)


# --- Wirkung: Scheitern ---

func test_wirkung_mit_gesunkener_kasse_bucht_nichts_und_zaehlt_e_nur_beim_spieler() -> void:
	_g.wirtschaft.kassen[1] = 5_999_999
	_g.wirtschaft.kassen[2] = 5_999_999
	var vorher: Array = _abschnitt(_huelle)
	assert_int(_huelle.kommando_anwenden(_kommando(2, 2)).betrag).is_equal(0)
	assert_int(_zaehler.wert).is_equal(0)
	assert_int(_huelle.kommando_anwenden(_kommando(2, 1)).betrag).is_equal(0)
	assert_int(_zaehler.wert).is_equal(1)
	assert_int(_g.protokoll.anzahl(&"kauf_buchen")).is_equal(0)
	assert_array(_abschnitt(_huelle)).is_equal(vorher)


func test_wirkung_auf_erschlossene_region_aendert_nichts_und_zaehlt_e() -> void:
	var vorher: Array = _abschnitt(_huelle)
	assert_int(_huelle.kommando_anwenden(_kommando(1)).betrag).is_equal(0)
	assert_int(_zaehler.wert).is_equal(1)
	assert_int(_g.protokoll.anzahl(&"kauf_buchen")).is_equal(0)
	assert_array(_abschnitt(_huelle)).is_equal(vorher)


func test_kaufrahmen_ruft_nur_erlaubte_fachaufrufe() -> void:
	_huelle.kommando_anwenden(_kommando(2))
	assert_array(_g.protokoll.unerlaubte()).is_empty()
	assert_array(_g.protokoll.namen()).is_equal([&"kauf_pruefen", &"kauf_buchen"])


# --- AC-19 ---

func test_ac19_entfernte_region_bleibt_im_zustand_zaehlt_aber_nicht_in_n() -> void:
	assert_bool(_huelle.abschnitt_lesen(AbschnittLeser.new([1, 1, 3, 1, 2, 3]), 1)).is_true()
	assert_int(_huelle.naechster_regionspreis(1)).is_equal(19_440_000)
	# Neue Regeldaten-Version: Region 3 entfällt, Region 7 mit zwei Häfen kommt dazu.
	var neu: Investitionen = Investitionen.new([1, 2], _regeldaten(), _welt_ohne_drei_mit_sieben())
	_g.verdrahten(neu)
	assert_bool(neu.abschnitt_lesen(AbschnittLeser.new([1, 1, 3, 1, 2, 3]), 1)).is_true()
	assert_array(neu.regionen(1)).is_equal([1, 2, 3])
	assert_array(_abschnitt(neu)).is_equal([1, 1, 3, 1, 2, 3])
	assert_int(neu.naechster_regionspreis(1)).is_equal(10_800_000)
	assert_bool(neu.erschlossen(1, 5)).is_false()
	assert_bool(neu.erschlossen(1, 6)).is_false()
	# Region 7 ist für alle Besitzer nicht erschlossen und zu diesem Preis kaufbar; Region 3 ist unbekannt.
	assert_bool(neu.erschlossen(1, 13)).is_false()
	assert_bool(neu.erschlossen(2, 13)).is_false()
	assert_str(String(neu.kommando_pruefen(_kommando(3)).grund)).is_equal("region_unbekannt")
	_g.wirtschaft.kassen[1] = KASSE_ALLE
	_g.protokoll.leeren()
	assert_bool(neu.kommando_pruefen(_kommando(7)).angenommen).is_true()
	assert_array(_g.protokoll.argumente_von(&"kauf_pruefen")).is_equal([1, 10_800_000])
	assert_int(neu.kommando_anwenden(_kommando(7)).betrag).is_equal(10_800_000)
	assert_array(neu.regionen(1)).is_equal([1, 2, 3, 7])
	assert_bool(neu.erschlossen(1, 13)).is_true()
	assert_bool(neu.erschlossen(1, 14)).is_true()


func test_ac19_entfernte_heimatregion_gibt_n_gleich_eins() -> void:
	var neu: Investitionen = Investitionen.new([1], _regeldaten(), _welt(REGIONEN_ZAHL, [1]))
	_g.verdrahten(neu)
	assert_bool(neu.abschnitt_lesen(AbschnittLeser.new([1, 1, 1, 1]), 1)).is_true()
	assert_int(neu.naechster_regionspreis(1)).is_equal(6_000_000)


func _welt_ohne_drei_mit_sieben() -> WeltLeser:
	var liste_r: Array = []
	var liste_h: Array = []
	for r: int in [1, 2, 4, 5, 6, 7]:
		liste_r.append({"id": str(r)})
		liste_h.append({"id": str(2 * r - 1), "region_id": str(r)})
		liste_h.append({"id": str(2 * r), "region_id": str(r)})
	return WeltLeser.aus_abschnitt({"regionen": liste_r, "haefen": liste_h})


# --- AC-25 ---

func test_ac25_abschnitt_haengt_nicht_von_der_kaufreihenfolge_ab() -> void:
	_g.wirtschaft.kassen[1] = KASSE_ALLE
	_huelle.kommando_anwenden(_kommando(3))
	_huelle.kommando_anwenden(_kommando(2))
	var andere: Investitionen = _huelle_bauen(_welt(REGIONEN_ZAHL))
	var g2: Szenario.Geruest = Szenario.geruest_bauen()
	g2.verdrahten(andere)
	andere.abschnitt_lesen(AbschnittLeser.new([2, 1, 1, 1, 2, 1, 3]), 1)
	g2.wirtschaft.kassen[1] = KASSE_ALLE
	andere.kommando_anwenden(_kommando(2))
	andere.kommando_anwenden(_kommando(3))
	assert_array(_abschnitt(_huelle)).is_equal(_abschnitt(andere))
	# Format v1: je Besitzer aufsteigend, nur Regionskennungen.
	assert_array(_abschnitt(_huelle)).is_equal([2, 1, 3, 1, 2, 3, 2, 1, 3])
	# Eine weitere Region ändert den Abschnitt.
	andere.kommando_anwenden(_kommando(4))
	assert_array(_abschnitt(andere)).is_not_equal(_abschnitt(_huelle))
	assert_array(andere.regionen(1)).is_equal([1, 2, 3, 4])


func test_ac25_speichern_und_laden_ergibt_denselben_abschnitt() -> void:
	_huelle.kommando_anwenden(_kommando(3))
	var werte: Array = _abschnitt(_huelle)
	var geladen: Investitionen = _huelle_bauen(_welt(REGIONEN_ZAHL))
	assert_bool(geladen.abschnitt_lesen(AbschnittLeser.new(werte), Investitionen.VERSION)).is_true()
	assert_array(_abschnitt(geladen)).is_equal(werte)
	assert_int(geladen.naechster_regionspreis(1)).is_equal(10_800_000)


func test_kopie_erschliesst_unabhaengig_vom_original() -> void:
	var kopie: Investitionen = _huelle.kopieren() as Investitionen
	kopie.fehler_port_setzen(FehlerPort.new(Fehlerzaehler.new()))
	var g2: Szenario.Geruest = Szenario.geruest_bauen()
	g2.verdrahten(kopie)
	assert_int(kopie.kommando_anwenden(_kommando(2)).betrag).is_equal(6_000_000)
	assert_array(kopie.regionen(1)).is_equal([1, 2])
	assert_array(_huelle.regionen(1)).is_equal([1])
