## Prüft die Lesesicht `investitionen` und die Vorprüfung `kauf_vorpruefen` (Investitionen Story 010; GDD Regeln 11, 17, 19,
## Edge Case „Hafen nicht erschlossen“; AC-18, AC-26; ADR-0005 §3 und §7). Doubles aus Story 004, kein Kern, keine Dateien.
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")
const SichtSystem := preload("res://tests/support/nachweis/nw_sicht_system.gd")
const IN0: Dictionary = {
	&"linie_preis": 2000000, &"kai_preis": 3000000, &"region_basis": 6000000, &"region_faktor_pm": 1800,
	&"start_takt_stufe": 0, &"stil_min_linien": 4, &"stil_min_haefen": 4, &"stil_direkt_max_pm": 400,
	&"stil_hub_min_pm": 650, &"kais_max": 4, &"startladung_teu": 0,
}
const REGIONEN_ZAHL: int = 6
const T: int = 5000
const K: int = 1
const H: int = 2
const PREIS_K: int = 7_200_000
const PREIS_H: int = 24_000_000

var _g: Szenario.Geruest
var _huelle: Investitionen
var _zaehler: Fehlerzaehler


## Netz-Lesesicht mit festen Linien (Hafenfolgen je Besitzer und Status), ohne Liniennetz.
class NetzDouble:
	extends LiniennetzLesesicht

	var feste: Array[LiniennetzLesesicht.LinienSicht] = []

	func linien() -> Array[LiniennetzLesesicht.LinienSicht]:
		return feste


func before_test() -> void:
	_g = Szenario.geruest_bauen()
	# Besitzer 1 hat nur Region 1, Besitzer 2 die Regionen 1 und 3.
	_huelle = _huelle_bauen([2, 1, 1, 1, 2, 2, 1, 3], 3)
	_zaehler = Fehlerzaehler.new()
	_huelle.fehler_port_setzen(FehlerPort.new(_zaehler))
	_g.verdrahten(_huelle)


func _welt(regionen: int) -> WeltLeser:
	var liste_r: Array = []
	var liste_h: Array = []
	for r: int in range(1, regionen + 1):
		liste_r.append({"id": str(r)})
		liste_h.append({"id": str(2 * r - 1), "region_id": str(r)})
		liste_h.append({"id": str(2 * r), "region_id": str(r)})
	return WeltLeser.aus_abschnitt({"regionen": liste_r, "haefen": liste_h, "schiffsklassen": [
		{"id": str(K), "kaufpreis": str(PREIS_K)}, {"id": str(H), "kaufpreis": str(PREIS_H)}]})


# Hülle mit [param abschnitt] als Zustand und einer Welt mit [param regionen] Regionen.
func _huelle_bauen(abschnitt: Array, regionen: int) -> Investitionen:
	var start_kais: Array[int] = [1, 1, 1, 1]
	var p: InvestitionenRegeldaten.Pruefung = InvestitionenRegeldaten.pruefen(IN0, REGIONEN_ZAHL, start_kais, 4, 12, 120)
	assert_array(p.fehler).is_empty()
	var huelle: Investitionen = Investitionen.new([1, 2], p.regeldaten, _welt(regionen))
	assert_bool(huelle.abschnitt_lesen(AbschnittLeser.new(abschnitt), 1)).is_true()
	return huelle


# Wirtschafts-Sicht mit den Konten 1 (Kasse [param kasse]) und 2 (Kasse [param kasse_ki], −1: kein Konto); die Deckung je Klasse
# rechnet wie `kauf_pruefen` (Betrag über 0 und Kasse mindestens so hoch).
func _wirtschaft_sicht(kasse: int, kasse_ki: int = -1) -> WirtschaftLesesicht:
	var w: WirtschaftLesesicht = WirtschaftLesesicht.new()
	w.besitzer = 1
	w.kasse = kasse
	w.kassen[1] = kasse
	if kasse_ki >= 0:
		w.kassen[2] = kasse_ki
	for b: int in w.kassen:
		w.deckung_je_besitzer[b] = {K: w.kassen[b] >= PREIS_K, H: w.kassen[b] >= PREIS_H}
	return w


func _linie(besitzer: int, haefen: Array[int], status: Linie.Status = Linie.Status.AKTIV) -> LiniennetzLesesicht.LinienSicht:
	var l: LiniennetzLesesicht.LinienSicht = LiniennetzLesesicht.LinienSicht.new()
	l.besitzer = besitzer
	l.haefen = haefen
	l.status = status
	return l


func _register(kasse: int = 10_000_000, netz: Array[LiniennetzLesesicht.LinienSicht] = [], kasse_ki: int = -1) -> LesesichtRegister:
	var nd: NetzDouble = NetzDouble.new()
	nd.feste = netz
	var systeme: Array[Fachsystem] = [SichtSystem.new(&"wirtschaft", _wirtschaft_sicht(kasse, kasse_ki)),
			SichtSystem.new(&"liniennetz", nd), _huelle]
	return LesesichtRegister.new(Spielzeit.new(T), systeme)


func _sicht(kasse: int = 10_000_000, netz: Array[LiniennetzLesesicht.LinienSicht] = [], kasse_ki: int = -1) -> InvestitionenLesesicht:
	return _register(kasse, netz, kasse_ki).sicht(&"investitionen") as InvestitionenLesesicht


func _abschnitt() -> Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	_huelle.abschnitt_schreiben(schreiber)
	return schreiber.werte().duplicate(true)


func _linie_kommando(haefen: Array[int], besitzer: int = 1) -> Kommando:
	return Szenario.kommando(Szenario.T_W, besitzer, &"linie_kaufen", Investitionen.linie_nutzdaten(haefen, 0, 2_000_000))


func _schiff_kommando(hafen: int, besitzer: int = 1) -> Kommando:
	return Szenario.kommando(Szenario.T_W, besitzer, &"schiff_kaufen", InvestitionenKauf.schiff_nutzdaten(hafen, K))


func _kai_kommando(hafen: int, besitzer: int = 1) -> Kommando:
	return Szenario.kommando(Szenario.T_W, besitzer, &"kai_kaufen", Investitionen.kai_nutzdaten(hafen, 2, 3_000_000))


# --- Hook und Aufbau ---

func test_hook_liefert_sicht_mit_zeit_und_snapshot_minus_eins() -> void:
	var s: InvestitionenLesesicht = _sicht()
	assert_object(s).is_not_null()
	assert_int(s.snapshot_id).is_equal(-1)
	assert_int(s.gueltig_ab_s).is_equal(T)
	assert_array(s.besitzer()).is_equal([1, 2])


func test_fehlende_sichten_melden_einen_fehler() -> void:
	var systeme: Array[Fachsystem] = [_huelle]
	var s: InvestitionenLesesicht = _huelle.lesesicht(LesesichtRegister.new(Spielzeit.new(T), systeme)) as InvestitionenLesesicht
	assert_object(s).is_not_null()
	assert_int(_zaehler.wert).is_equal(1)
	assert_bool(s.besitzer_sicht(1).gedeckt_linie).is_false()
	assert_str(s.besitzer_sicht(1).stil_etikett).is_equal("zu klein")


func test_ohne_regeldaten_oder_welt_keine_sicht() -> void:
	var leer: Investitionen = Investitionen.new([1])
	assert_object(leer.lesesicht(LesesichtRegister.new())).is_null()


func test_sicht_gibt_kopien_heraus() -> void:
	var s: InvestitionenLesesicht = _sicht()
	var a: InvestitionenLesesicht.BesitzerSicht = s.besitzer_sicht(1)
	a.regionen.append(9)
	a.preis_schiff[K] = 1
	assert_array(s.besitzer_sicht(1).regionen).is_equal([1])
	assert_int(s.besitzer_sicht(1).preis_schiff[K]).is_equal(PREIS_K)
	assert_object(s.besitzer_sicht(7)).is_null()


# --- AC-26 ---

func test_ac26_startzustand_regionen_und_erschlossen() -> void:
	var b: InvestitionenLesesicht.BesitzerSicht = _sicht().besitzer_sicht(1)
	assert_array(b.regionen).is_equal([1])
	assert_bool(b.erschlossen(1)).is_true()
	assert_bool(b.erschlossen(2)).is_true()
	assert_bool(b.erschlossen(3)).is_false()
	assert_bool(b.erschlossen(99)).is_false()


func test_ac26_preise() -> void:
	var b: InvestitionenLesesicht.BesitzerSicht = _sicht().besitzer_sicht(1)
	assert_int(b.preis_schiff[K]).is_equal(7_200_000)
	assert_int(b.preis_schiff[H]).is_equal(24_000_000)
	assert_int(b.preis_linie).is_equal(2_000_000)
	assert_int(b.preis_kai).is_equal(3_000_000)
	assert_int(b.preis_naechste_region).is_equal(6_000_000)


func test_ac26_deckung_bei_zehn_millionen() -> void:
	var b: InvestitionenLesesicht.BesitzerSicht = _sicht(10_000_000).besitzer_sicht(1)
	assert_bool(b.kasse_bekannt).is_true()
	assert_bool(b.schiff_gedeckt(K)).is_true()
	assert_bool(b.schiff_gedeckt(H)).is_false()
	assert_bool(b.schiff_gedeckt(99)).is_false()
	assert_bool(b.gedeckt_linie).is_true()
	assert_bool(b.gedeckt_kai).is_true()
	assert_bool(b.gedeckt_region).is_true()


func test_ac26_deckung_an_der_grenze() -> void:
	var b: InvestitionenLesesicht.BesitzerSicht = _sicht(2_999_999).besitzer_sicht(1)
	assert_bool(b.gedeckt_linie).is_true()
	assert_bool(b.gedeckt_kai).is_false()
	assert_bool(b.gedeckt_region).is_false()
	assert_bool(b.schiff_gedeckt(K)).is_false()
	b = _sicht(3_000_000).besitzer_sicht(1)
	assert_bool(b.gedeckt_kai).is_true()


func test_ac26_stilmass_startnetz_zu_klein() -> void:
	var b: InvestitionenLesesicht.BesitzerSicht = _sicht().besitzer_sicht(1)
	assert_int(b.hub_pm).is_equal(0)
	assert_str(b.stil_etikett).is_equal("zu klein")


func test_ac26_alle_regionen_erschlossen_heisst_keine() -> void:
	_huelle = _huelle_bauen([1, 1, 3, 1, 2, 3], 3)
	_g.verdrahten(_huelle)
	var b: InvestitionenLesesicht.BesitzerSicht = _sicht(100_000_000).besitzer_sicht(1)
	assert_int(b.preis_naechste_region).is_equal(InvestitionenLesesicht.KEIN_PREIS)
	assert_bool(b.gedeckt_region).is_false()


func test_ac26_tausend_lesungen_aendern_nichts() -> void:
	var vorher: Array = _abschnitt()
	var register: LesesichtRegister = _register()
	for i: int in 1000:
		var s: InvestitionenLesesicht = register.sicht(&"investitionen") as InvestitionenLesesicht
		s.kauf_vorpruefen(1, _linie_kommando([1, 3]))
	assert_array(_abschnitt()).is_equal(vorher)
	assert_int(_zaehler.wert).is_equal(0)
	assert_array(_g.protokoll.namen()).is_empty()
	assert_array(_g.wirtschaft.gebucht).is_empty()
	assert_int(_g.wirtschaft.kasse(1)).is_equal(10_000_000)


# --- Stilmaß ---

func test_stilmass_hub_aus_aktiven_eigenen_linien() -> void:
	var netz: Array[LiniennetzLesesicht.LinienSicht] = [
		_linie(1, [1, 2]), _linie(1, [1, 3]), _linie(1, [1, 4]), _linie(1, [1, 5]),
		_linie(1, [2, 5], Linie.Status.AUFGELOEST), _linie(2, [2, 3])]
	var b: InvestitionenLesesicht.BesitzerSicht = _sicht(10_000_000, netz).besitzer_sicht(1)
	assert_int(b.hub_pm).is_equal(1000)
	assert_str(b.stil_etikett).is_equal("Hub")
	assert_int(_sicht(10_000_000, netz).besitzer_sicht(2).hub_pm).is_equal(0)


func test_stilmass_unter_den_mindestgroessen_ist_null() -> void:
	var netz: Array[LiniennetzLesesicht.LinienSicht] = [_linie(1, [1, 2]), _linie(1, [1, 3]), _linie(1, [1, 4])]
	assert_int(_sicht(10_000_000, netz).besitzer_sicht(1).hub_pm).is_equal(0)


# --- Kasse anderer Besitzer (KI) ---

func test_besitzer_ohne_konto_hat_nichts_gedeckt() -> void:
	var b: InvestitionenLesesicht.BesitzerSicht = _sicht().besitzer_sicht(2)
	assert_bool(b.kasse_bekannt).is_false()
	assert_bool(b.gedeckt_linie).is_false()
	assert_bool(b.schiff_gedeckt(K)).is_false()
	assert_array(b.regionen).is_equal([1, 3])
	assert_int(b.preis_naechste_region).is_equal(10_800_000)


# Grenze Preis − 1, Preis, Preis + 1 für die KI (Besitzer 2): gedeckt genau ab dem Preis.
func test_ki_deckung_an_der_grenze_aller_kaufarten() -> void:
	var preise: Dictionary = {&"linie": 2_000_000, &"kai": 3_000_000, &"region": 10_800_000, &"schiff_k": PREIS_K, &"schiff_h": PREIS_H}
	for art: StringName in preise:
		var preis: int = preise[art]
		for abweichung: int in [-1, 0, 1]:
			var b: InvestitionenLesesicht.BesitzerSicht = _sicht(0, [], preis + abweichung).besitzer_sicht(2)
			var erwartet: bool = abweichung >= 0
			var ist: bool = {&"linie": b.gedeckt_linie, &"kai": b.gedeckt_kai, &"region": b.gedeckt_region,
					&"schiff_k": b.schiff_gedeckt(K), &"schiff_h": b.schiff_gedeckt(H)}[art]
			# Die anderen Arten sind je nach Preisabstand unabhängig; geprüft wird nur die Art an der Grenze.
			assert_bool(ist).override_failure_message("%s bei Preis%+d" % [art, abweichung]).is_equal(erwartet)
			assert_bool(b.kasse_bekannt).is_true()
			assert_int(b.kasse).is_equal(preis + abweichung)


# --- AC-18 ---

func test_ac18_kommandopruefung_kennt_erschlossen_nicht() -> void:
	var e: PruefErgebnis = _huelle.kommando_pruefen(_linie_kommando([1, 3]))
	assert_bool(e.angenommen).is_true()
	assert_str(String(e.grund)).is_equal("")


func test_ac18_nicht_erschlossene_haefen_lauten_hafen_nicht_erschlossen() -> void:
	var s: InvestitionenLesesicht = _sicht()
	assert_str(String(s.kauf_vorpruefen(1, _linie_kommando([1, 3])))).is_equal("hafen_nicht_erschlossen")
	assert_str(String(s.kauf_vorpruefen(1, _linie_kommando([1, 2, 3])))).is_equal("hafen_nicht_erschlossen")
	assert_str(String(s.kauf_vorpruefen(1, _schiff_kommando(3)))).is_equal("hafen_nicht_erschlossen")
	assert_str(String(s.kauf_vorpruefen(1, _kai_kommando(3)))).is_equal("hafen_nicht_erschlossen")


func test_ac18_erschlossene_und_unbekannte_haefen_lauten_ok() -> void:
	var s: InvestitionenLesesicht = _sicht()
	assert_str(String(s.kauf_vorpruefen(1, _linie_kommando([1, 2])))).is_equal("ok")
	assert_str(String(s.kauf_vorpruefen(1, _linie_kommando([1, 99])))).is_equal("ok")
	assert_str(String(s.kauf_vorpruefen(1, _schiff_kommando(1)))).is_equal("ok")
	assert_str(String(s.kauf_vorpruefen(1, _kai_kommando(99)))).is_equal("ok")


func test_ac18_unbekannter_hafen_scheitert_danach_im_kommando() -> void:
	_g.engpass.pruefgrund = &"hafen_unbekannt"
	var e: PruefErgebnis = _huelle.kommando_pruefen(_kai_kommando(99))
	assert_bool(e.angenommen).is_false()
	assert_str(String(e.grund)).is_equal("hafen_unbekannt")


func test_ac18_vorpruefung_haengt_vom_besitzer_ab() -> void:
	var s: InvestitionenLesesicht = _sicht()
	assert_str(String(s.kauf_vorpruefen(2, _linie_kommando([5, 6], 2)))).is_equal("ok")
	assert_str(String(s.kauf_vorpruefen(2, _schiff_kommando(3, 2)))).is_equal("hafen_nicht_erschlossen")
	# Besitzer ohne Regionsliste: jeder bekannte Hafen ist nicht erschlossen.
	assert_str(String(s.kauf_vorpruefen(7, _schiff_kommando(1, 7)))).is_equal("hafen_nicht_erschlossen")


func test_ac18_vorpruefung_ohne_wirkung() -> void:
	var vorher: Array = _abschnitt()
	var s: InvestitionenLesesicht = _sicht()
	for hafen: int in [1, 3, 99]:
		s.kauf_vorpruefen(1, _schiff_kommando(hafen))
	assert_array(_abschnitt()).is_equal(vorher)
	assert_int(_zaehler.wert).is_equal(0)
	assert_array(_g.protokoll.namen()).is_empty()
	assert_array(_g.wirtschaft.gebucht).is_empty()


func test_andere_arten_und_kaputte_nutzdaten_laufen_durch() -> void:
	var s: InvestitionenLesesicht = _sicht()
	var region: Kommando = Szenario.kommando(Szenario.T_W, 1, &"region_erschliessen", {"region": 2})
	assert_str(String(s.kauf_vorpruefen(1, region))).is_equal("ok")
	var kaputt: Kommando = Szenario.kommando(Szenario.T_W, 1, &"linie_kaufen", {"haefen": [1, "x", 3.5]})
	assert_str(String(s.kauf_vorpruefen(1, kaputt))).is_equal("ok")
	var ohne: Kommando = Szenario.kommando(Szenario.T_W, 1, &"schiff_kaufen", {})
	assert_str(String(s.kauf_vorpruefen(1, ohne))).is_equal("ok")
