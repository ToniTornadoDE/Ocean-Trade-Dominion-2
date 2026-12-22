## Integration EO Story 011: Hafenwahl in drei Formen, Kaikauf, Verweis „Kai bauen“ und „Nach dem Schiffskauf“
## (GDD Entscheidungs-Oberfläche Regel 19, AC-23, AC-33, AC-34). Stapel, Kommandoweg, Streifen und Prognose-Steuerung
## sind echt; Karte, Kern und Prognose sind Doubles, `kauf_vorpruefen` kommt aus einer echten [InvestitionenLesesicht].
extends GdUnitTestSuite

const MasseFixture = preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd")
const StreifenTest = preload("res://tests/unit/entscheidungs_oberflaeche/bestaetigungsstreifen_test.gd")

const SPIELER: int = 0
const HAMBURG: int = 1
const ROTTERDAM: int = 2
const NEW_YORK: int = 3
const DAKAR: int = 4
const SAVANNAH: int = 5
const LISSABON: int = 6
const WESTAFRIKA: int = 7
const BM_R: int = 50
const BM_LINIE: int = 51
const HAEFEN_MIN: int = 2
const HAEFEN_MAX: int = 4
const LINIE: int = 21
const SCHIFFE: int = 3
const SCHIFFE_MAX: int = 8
const JETZT_MS: int = 1000
const TEXTE: Dictionary = {
	&"hafen_nicht_erschlossen": "Dieser Hafen ist noch nicht erschlossen.",
	&"haefen_zahl": "Eine Linie braucht 2 bis 4 Häfen.",
	&"oberflaeche.hafenwahl.nochmal_tippen": "Nochmal tippen entfernt.",
}

var _kern: EoFakeKern
var _karte: EoFakeKarteHafenwahl
var _prognose: EoFakePrognose
var _stapel: SheetStapel
var _wege: Dictionary = {}
var _ls: InvestitionenLesesicht
var _blatt: InvestierenBlatt


func before_test() -> void:
	_kern = EoFakeKern.new()
	_karte = auto_free(EoFakeKarteHafenwahl.new())
	_prognose = EoFakePrognose.new()
	var bild: Dictionary = MasseFixture.REF
	_stapel = SheetStapel.new(MasseFixture.masse(), bild, MasseFixture.kf_oben(bild))
	_wege = {}
	_ls = InvestitionenLesesicht.new()
	var sicht: InvestitionenLesesicht.BesitzerSicht = InvestitionenLesesicht.BesitzerSicht.new()
	sicht.besitzer = SPIELER
	for h: int in [HAMBURG, ROTTERDAM, NEW_YORK, DAKAR, LISSABON]:
		sicht._erschlossene_haefen[h] = true
	_ls.besitzer_eintragen(sicht)
	_ls.haefen_eintragen(PackedInt64Array([HAMBURG, ROTTERDAM, NEW_YORK, DAKAR, SAVANNAH, LISSABON]))
	var hw: Hafenwahl = Hafenwahl.new(_karte.ruf(), func(s: StringName) -> String: return TEXTE.get(s, String(s)),
		func(b: int) -> int: return ROTTERDAM if b == BM_R else Hafenwahl.KEIN_HAFEN)
	_blatt = InvestierenBlatt.new(_wurzel(), _quellen(), hw, PrognoseSteuerung.new(_prognose, 3))


func _wurzel() -> InvestierenBlatt.Wurzel:
	var w: InvestierenBlatt.Wurzel = InvestierenBlatt.Wurzel.new()
	w.ebene_aufsetzen = func(s: Sheet) -> void: _stapel.aufsetzen(s)
	w.ersetzen = func(s: Sheet) -> void: _stapel.ersetzen(s)
	w.zurueck = func() -> void: _stapel.zurueck()
	w.kommando_weg = _weg_zu
	w.eingabe_frei = func() -> bool: return true
	w.streifen_oeffnen = func(st: Bestaetigungsstreifen) -> void: st.oeffnen(_stapel.oben(), _weg_zu(_stapel.oben()))
	return w


func _weg_zu(s: Sheet) -> KommandoWeg:
	if not _wege.has(s):
		_wege[s] = KommandoWeg.new(_kern, KommandoWeg.Werte.aus_text(StreifenTest.WERTE_JSON), null,
			func(g: StringName) -> String: return String(g))
	return _wege[s]


func _quellen() -> InvestierenBlatt.Quellen:
	var q: InvestierenBlatt.Quellen = InvestierenBlatt.Quellen.new()
	q.vorpruefen = func(k: Kommando) -> StringName: return _ls.kauf_vorpruefen(SPIELER, k)
	q.kai_kommando = func(h: int) -> Kommando: return _kommando(Investitionen.ART_KAI_KAUFEN, {Investitionen.NUTZ_HAFEN: h})
	q.region_kommando = func(r: int) -> Kommando:
		return _kommando(Investitionen.ART_REGION_ERSCHLIESSEN, {Investitionen.NUTZ_REGION: r})
	q.region_haefen = func(_r: int) -> PackedInt64Array: return PackedInt64Array([DAKAR, SAVANNAH])
	q.streifen_zu = func(_k: Kommando) -> Bestaetigungsstreifen:
		var st: Bestaetigungsstreifen = Bestaetigungsstreifen.new()
		st.ausfuehren_text = "Kaufen"
		return st
	q.schiffszahl_zu = func(_k: Kommando) -> Dictionary:
		return {"aktuell": SCHIFFE, "min": 1, "max": SCHIFFE_MAX, "kommando_zu": func(z: int) -> Kommando:
			return _kommando(SchiffeApi.ART_SCHIFFSZAHL_SETZEN, {"zahl": z})}
	q.linien = func(_h: int) -> Array[Dictionary]:
		return [{"linie": LINIE, "name": "Nord", "schiffe": SCHIFFE, "bedarf": -1}] as Array[Dictionary]
	q.grund_text = func(g: StringName) -> String: return TEXTE.get(g, String(g))
	return q


func _kommando(art: StringName, nutzdaten: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.besitzer = SPIELER
	k.art = art
	k.nutzdaten = nutzdaten
	return k


func _kontor() -> Sheet:
	var s: Sheet = Sheet.new(&"kontor")
	_stapel.oeffnen(s)
	return s


func _p(werte: Array) -> PackedInt64Array:
	return PackedInt64Array(werte)


func _hafen(h: int) -> void:
	_blatt.treffer(Hafenwahl.TREFFER_HAFEN, _p([h]))


# AC-23, Form „Wählen“


func test_ac23_waehlen_folgen_an_fake_karte_mit_satz_bei_nicht_erschlossen() -> void:
	_kontor()
	_blatt.oeffnen()
	_blatt.linie_anlegen(_p([HAMBURG, ROTTERDAM, NEW_YORK, DAKAR]), _p([SAVANNAH]), _p([]), HAEFEN_MIN, HAEFEN_MAX)
	var start: int = _karte.hafenwahl_folgen().size()
	var saetze: Array[String] = []
	var frei: Array[bool] = []
	for h: int in [HAMBURG, NEW_YORK, SAVANNAH, DAKAR, ROTTERDAM, NEW_YORK]:
		_hafen(h)
		saetze.append(_blatt.hafenwahl().satz())
		frei.append(_blatt.hafenwahl().weiter_frei())
	var folgen: Array[PackedInt64Array] = _karte.hafenwahl_folgen().slice(start)
	assert_array(folgen).is_equal([_p([HAMBURG]), _p([HAMBURG, NEW_YORK]), _p([HAMBURG, NEW_YORK]),
		_p([HAMBURG, NEW_YORK, DAKAR]), _p([HAMBURG, NEW_YORK, DAKAR, ROTTERDAM]), _p([HAMBURG, DAKAR, ROTTERDAM])])
	assert_str(saetze[2]).is_equal("Dieser Hafen ist noch nicht erschlossen.")
	assert_str(saetze[3]).is_empty()
	assert_array(frei).is_equal([false, true, true, true, true, true])
	assert_bool(_blatt.sheet().unterablauf == Sheet.UNTERABLAUF_HAFENWAHL).is_true()
	assert_int(_stapel.tiefe()).is_equal(2)


func test_ac23_fuenfter_waehlbarer_hafen_bei_vier_aendert_nichts_mit_satz_haefen_zahl() -> void:
	_kontor()
	_blatt.oeffnen()
	_blatt.linie_anlegen(_p([HAMBURG, ROTTERDAM, NEW_YORK, DAKAR, LISSABON]), _p([SAVANNAH]),
		_p([HAMBURG, ROTTERDAM, NEW_YORK, DAKAR]), HAEFEN_MIN, HAEFEN_MAX)
	_hafen(LISSABON)
	assert_array(Array(_blatt.hafenwahl().folge())).is_equal([HAMBURG, ROTTERDAM, NEW_YORK, DAKAR])
	assert_str(_blatt.hafenwahl().satz()).is_equal("Eine Linie braucht 2 bis 4 Häfen.")


# AC-23, Form „ein Hafen“ (IV10)


func test_ac23_kai_kaufen_ein_hafen_hamburg_hohl_wahl_ersetzt_und_weiter_oeffnet_streifen_fuer_dakar() -> void:
	_kontor()
	_blatt.oeffnen()
	_blatt.kai_kaufen_tippen(_p([ROTTERDAM, NEW_YORK, DAKAR]), _p([HAMBURG]))
	var erster: Array = _karte.formen[-1]
	assert_str(String(erster[0])).is_equal(String(Hafenwahl.FORM_EIN_HAFEN))
	assert_array(Array(erster[2])).is_equal([HAMBURG])
	_hafen(ROTTERDAM)
	assert_int(_blatt.hafenwahl().gewaehlt()).is_equal(ROTTERDAM)
	_hafen(DAKAR)
	assert_int(_blatt.hafenwahl().gewaehlt()).is_equal(DAKAR)
	_hafen(HAMBURG)
	assert_int(_blatt.hafenwahl().gewaehlt()).is_equal(DAKAR)
	assert_array(Array(_karte.formen[-1][1])).is_equal([DAKAR])
	assert_bool(_blatt.weiter()).is_true()
	var st: Bestaetigungsstreifen = _blatt.sheet().streifen
	assert_object(st).is_not_null()
	assert_int(st.kommando.nutzdaten[Investitionen.NUTZ_HAFEN]).is_equal(DAKAR)
	assert_bool(_blatt.hafenwahl().aktiv()).is_false()
	assert_int(_kern.gesendet.size()).is_equal(0)


func test_ac23_kauf_vorpruefen_haelt_nicht_erschlossenen_hafen_ohne_streifen() -> void:
	_kontor()
	_blatt.oeffnen()
	assert_bool(_blatt.verweis_kai(SAVANNAH)).is_false()
	assert_str(_blatt.satz()).is_equal("Dieser Hafen ist noch nicht erschlossen.")
	assert_object(_blatt.sheet().streifen).is_null()


# AC-23, „Direkte Linie planen“ mit Brennpunkt-Treffern


func test_ac23_direkte_linie_brennpunkt_am_hafen_nimmt_heraus_und_haengt_an_andere_treffer_wirkungslos() -> void:
	var bm: Sheet = Sheet.new(Oberflaeche.BRENNPUNKT, _p([BM_R]))
	_stapel.oeffnen(bm)
	_blatt.direkte_linie_planen(ROTTERDAM, _p([HAMBURG, ROTTERDAM, NEW_YORK, DAKAR]), _p([SAVANNAH]), HAEFEN_MIN, HAEFEN_MAX)
	assert_array(Array(_blatt.hafenwahl().folge())).is_equal([ROTTERDAM])
	_blatt.treffer(Hafenwahl.TREFFER_BRENNPUNKT, _p([BM_R]))
	assert_array(Array(_blatt.hafenwahl().folge())).is_empty()
	_blatt.treffer(Hafenwahl.TREFFER_BRENNPUNKT, _p([BM_R]))
	assert_array(Array(_blatt.hafenwahl().folge())).is_equal([ROTTERDAM])
	var rufe_vorher: int = _karte.rufe.size()
	assert_bool(_blatt.treffer(Karte.TREFFER_LEER, _p([]))).is_false()
	assert_bool(_blatt.treffer(Hafenwahl.TREFFER_BRENNPUNKT, _p([BM_LINIE]))).is_false()
	assert_array(Array(_blatt.hafenwahl().folge())).is_equal([ROTTERDAM])
	assert_int(_karte.rufe.size()).is_equal(rufe_vorher)
	assert_int(_stapel.tiefe()).is_equal(2)
	assert_bool(_blatt.hafenwahl().aktiv()).is_true()


# AC-23, Form „nur zeigen“


func test_ac23_naechste_region_nur_zeigen_treffer_ohne_wirkung_bis_abbrechen() -> void:
	_kontor()
	_blatt.oeffnen()
	assert_bool(_blatt.region_tippen(WESTAFRIKA)).is_true()
	var ruf: Array = _karte.formen[-1]
	assert_str(String(ruf[0])).is_equal(String(Hafenwahl.FORM_NUR_ZEIGEN))
	assert_array(Array(ruf[2])).is_equal([DAKAR, SAVANNAH])
	assert_bool(_blatt.nimmt_treffer()).is_true()
	var n: int = _karte.formen.size()
	for h: int in [DAKAR, SAVANNAH, HAMBURG]:
		assert_bool(_blatt.treffer(Hafenwahl.TREFFER_HAFEN, _p([h]))).is_false()
	assert_int(_karte.formen.size()).is_equal(n)
	_blatt.sheet().streifen.abbrechen()
	assert_str(String(_karte.formen[-1][0])).is_equal(String(Hafenwahl.FORM_KEINE))
	assert_bool(_blatt.hafenwahl().aktiv()).is_false()


func test_ac23_naechste_region_kaufen_beendet_den_ruf() -> void:
	_kontor()
	_blatt.oeffnen()
	_blatt.region_tippen(WESTAFRIKA)
	_blatt.sheet().streifen.ausfuehren(JETZT_MS)
	assert_int(_kern.gesendet.size()).is_equal(1)
	assert_bool(_blatt.hafenwahl().aktiv()).is_false()
	assert_array(Array(_karte.hafenwahl_folgen()[-1])).is_empty()
	# Karte: das Ende trägt die leere Form, sonst gleicht es „Wählen ohne Startfolge und ohne hohle Häfen“.
	assert_str(String(_karte.hafenwahl_formen[-1][0])).is_equal(String(Hafenwahl.FORM_KEINE))


# AC-33


func test_ac33_kai_bauen_oeffnet_investieren_als_ebene_2_mit_streifen_und_brennpunkt_bleibt() -> void:
	var bm: Sheet = Sheet.new(Oberflaeche.BRENNPUNKT, _p([BM_R]))
	_stapel.oeffnen(bm)
	assert_bool(_blatt.verweis_kai(ROTTERDAM)).is_true()
	assert_int(_stapel.tiefe()).is_equal(2)
	assert_object(_stapel.oben()).is_same(_blatt.sheet())
	var st: Bestaetigungsstreifen = _blatt.sheet().streifen
	assert_object(st).is_not_null()
	assert_str(String(st.kommando.art)).is_equal(String(Investitionen.ART_KAI_KAUFEN))
	assert_int(st.kommando.nutzdaten[Investitionen.NUTZ_HAFEN]).is_equal(ROTTERDAM)
	st.ausfuehren(JETZT_MS)
	assert_int(_kern.gesendet.size()).is_equal(1)
	assert_object(_blatt.sheet().streifen).is_null()
	assert_object(_stapel.ebenen()[0]).is_same(bm)
	assert_array(Array(bm.kennungen)).is_equal([BM_R])


# AC-34


func test_ac34_angenommenes_schiff_kaufen_ersetzt_ebene_2_durch_nach_dem_schiffskauf() -> void:
	_kontor()
	_blatt.oeffnen()
	var kauf: Kommando = _kommando(InvestitionenKauf.ART_SCHIFF_KAUFEN, InvestitionenKauf.schiff_nutzdaten(HAMBURG, 0))
	assert_bool(_blatt.kauf_oeffnen(kauf)).is_true()
	_blatt.sheet().streifen.ausfuehren(JETZT_MS)
	assert_int(_stapel.tiefe()).is_equal(2)
	assert_str(String(_stapel.oben().art)).is_equal(String(Oberflaeche.NACH_SCHIFFSKAUF))
	assert_object(_stapel.oben()).is_same(_blatt.nach_schiffskauf())


func test_ac34_schiffszahl_wahl_ist_genau_ein_kandidat_der_prognose() -> void:
	_kontor()
	_blatt.oeffnen()
	_blatt.kauf_oeffnen(_kommando(InvestitionenKauf.ART_SCHIFF_KAUFEN, InvestitionenKauf.schiff_nutzdaten(HAMBURG, 0)))
	_blatt.sheet().streifen.ausfuehren(JETZT_MS)
	assert_bool(_blatt.linie_tippen(LINIE, JETZT_MS)).is_true()
	var letzte: Array = _prognose.anforderungen[-1]
	var kandidaten: Array = letzte[1]
	assert_int(kandidaten.size()).is_equal(1)
	assert_str(String((kandidaten[0] as Kommando).art)).is_equal(String(SchiffeApi.ART_SCHIFFSZAHL_SETZEN))
	assert_int((kandidaten[0] as Kommando).nutzdaten["zahl"]).is_equal(SCHIFFE + 1)


func test_ac34_spaeter_schliesst_ohne_kommando() -> void:
	_kontor()
	_blatt.oeffnen()
	_blatt.kauf_oeffnen(_kommando(InvestitionenKauf.ART_SCHIFF_KAUFEN, InvestitionenKauf.schiff_nutzdaten(HAMBURG, 0)))
	_blatt.sheet().streifen.ausfuehren(JETZT_MS)
	_blatt.linie_tippen(LINIE, JETZT_MS)
	var gesendet: int = _kern.gesendet.size()
	_blatt.spaeter()
	assert_int(_kern.gesendet.size()).is_equal(gesendet)
	assert_int(_stapel.tiefe()).is_equal(1)
	assert_object(_blatt.nach_schiffskauf()).is_null()
