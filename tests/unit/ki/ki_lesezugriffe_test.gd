## Lesezugriffe und Lagebild der KI (Story ki/005, AC-42, L-1, AC-49-Teil). Unit-Test ohne Kern und Dateizugriff.
extends GdUnitTestSuite

const Doubles := preload("res://tests/support/ki/ki_lese_doubles.gd")
const LeseProtokoll := preload("res://tests/support/ki/lese_protokoll.gd")

const KI: int = 2


func _linie(quelle: int, besitzer: int, haefen: Array[int]) -> LiniennetzLesesicht.LinienSicht:
	var l: LiniennetzLesesicht.LinienSicht = LiniennetzLesesicht.LinienSicht.new()
	l.quelle = quelle
	l.besitzer = besitzer
	l.haefen = haefen
	l.takt_s = 86_400
	l.lage = 1
	l.schiffe_bedarf = 2
	return l


func _schiff(quelle: int, besitzer: int, linie: int) -> SchiffeLesesicht.SchiffSicht:
	var s: SchiffeLesesicht.SchiffSicht = SchiffeLesesicht.SchiffSicht.new()
	s.quelle = quelle
	s.besitzer = besitzer
	s.linie = linie
	return s


func _welt() -> Doubles.Register:
	var r: Doubles.Register = Doubles.Register.new()
	r.zeit = 3600
	var netz: Doubles.NetzSicht = Doubles.NetzSicht.new()
	netz.liste = [_linie(10, 1, [1, 2] as Array[int]), _linie(20, KI, [5, 6] as Array[int])] as Array[LiniennetzLesesicht.LinienSicht]
	var schiffe: Doubles.SchiffeSicht = Doubles.SchiffeSicht.new()
	schiffe.liste = [_schiff(1, 1, 10), _schiff(2, KI, 20), _schiff(3, KI, 0)] as Array[SchiffeLesesicht.SchiffSicht]
	var fracht: Doubles.FrachtSicht = Doubles.FrachtSicht.new()
	fracht.welt = {5: {7: 70}, 7: {5: 50}}
	fracht.linie_teu = {"20:0:5": 30, "20:1:6": 12}
	var engpass: Doubles.EngpassFassade = Doubles.EngpassFassade.new()
	engpass.sicht = EngpassBesitzerSicht.new()
	engpass.sicht.gesamtzahl = 1
	var e: EngpassBesitzerSicht.Eintrag = EngpassBesitzerSicht.Eintrag.new()
	e.hafen = 6
	e.schwere_pm = 400
	e.gruende = [EngpassBesitzerSicht.Grund.KAI] as Array[EngpassBesitzerSicht.Grund]
	engpass.sicht.engpaesse = [e] as Array[EngpassBesitzerSicht.Eintrag]
	engpass.kais_je_hafen = {5: 1, 6: 2}
	var wirtschaft: WirtschaftLesesicht = WirtschaftLesesicht.new()
	wirtschaft.kassen = {1: 999, KI: 4_000_000}
	var inv: Doubles.InvestSicht = Doubles.InvestSicht.new()
	var bs: InvestitionenLesesicht.BesitzerSicht = InvestitionenLesesicht.BesitzerSicht.new()
	bs.besitzer = KI
	bs.regionen = [3] as Array[int]
	bs.preis_linie = 1_800_000
	inv.besitzer_eintragen(bs)
	inv.haefen_erschlossen = [5, 6]
	var ident: IdentitaetLesesicht = IdentitaetLesesicht.new()
	ident.heimatregion = 1
	r.sichten = {&"liniennetz": netz, &"schiffe": schiffe, &"fracht": fracht, &"engpass": engpass,
			&"wirtschaft": wirtschaft, &"investitionen": inv, &"identitaet": ident}
	return r


func _beobachter(p: LeseProtokoll) -> Callable:
	return func(sicht: StringName, methode: StringName, besitzer: int, argumente: Array) -> void:
		p.lesen(sicht, methode, besitzer, null, argumente)


func test_lagebild_nennt_nur_eigene_werte() -> void:
	var l: KiLage = KiLage.bauen(_welt(), KI)
	assert_int(l.linien.size()).is_equal(1)
	assert_int(l.linien[0].quelle).is_equal(20)
	assert_int(l.linien[0].schiffe_zugeteilt).is_equal(1)
	assert_int(l.linien[0].wartend_hin).is_equal(30)
	assert_int(l.linien[0].wartend_zurueck).is_equal(12)
	assert_int(l.schiffe.size()).is_equal(2)
	assert_int(l.welt_wartend(5, 7)).is_equal(70)
	assert_int(l.welt_wartend(7, 5)).is_equal(50)
	assert_int(l.welt_wartend(5, 6)).is_equal(0)
	assert_int(l.kasse).is_equal(4_000_000)
	assert_bool(l.im_dispo).is_false()
	assert_int(l.engpaesse[0].hafen).is_equal(6)
	assert_int(l.kais[6]).is_equal(2)
	assert_array(l.regionen).is_equal([3])
	assert_bool(l.erschlossen[5]).is_true()
	assert_bool(l.erschlossen[7]).is_false()
	assert_int(l.heimatregion_spieler).is_equal(1)


func test_ac42_jeder_zugriff_nennt_besitzer_2_oder_0_ausser_heimatregion() -> void:
	var p: LeseProtokoll = LeseProtokoll.new()
	KiLage.bauen(_welt(), KI, _beobachter(p))
	assert_bool(p.zugriffe.is_empty()).is_false()
	for z: LeseProtokoll.Zugriff in p.zugriffe:
		if z.sicht == &"identitaet":
			assert_int(z.besitzer).is_equal(1)
			assert_str(z.methode).is_equal("heimatregion")
		else:
			assert_bool(z.besitzer == KI or z.besitzer == 0).is_true()
	assert_int(p.anzahl(&"identitaet", &"heimatregion", 1)).is_equal(1)
	assert_int(p.anzahl(&"identitaet", &"heimatregion")).is_equal(1)


func test_ac42_keine_verbotene_sicht() -> void:
	var r: Doubles.Register = _welt()
	KiLage.bauen(r, KI)
	for k: StringName in [&"brennpunkte", &"prognose", &"nachweis", &"ereignisse", &"log"]:
		assert_bool(r.gelesen.has(k)).is_false()
	for k: StringName in r.gelesen:
		assert_bool([&"liniennetz", &"schiffe", &"fracht", &"engpass", &"wirtschaft", &"investitionen",
				&"identitaet"].has(k)).is_true()


func test_ac49_leere_heimatregion_bleibt_ein_zugriff() -> void:
	var r: Doubles.Register = _welt()
	(r.sichten[&"identitaet"] as IdentitaetLesesicht).heimatregion = 0
	var p: LeseProtokoll = LeseProtokoll.new()
	var l: KiLage = KiLage.bauen(r, KI, _beobachter(p))
	assert_int(l.heimatregion_spieler).is_equal(0)
	assert_int(p.anzahl(&"identitaet", &"heimatregion", 1)).is_equal(1)


func test_l1_zweites_bild_zeigt_neue_werte_und_nichts_bleibt_haengen() -> void:
	var r: Doubles.Register = _welt()
	var a: KiLage = KiLage.bauen(r, KI)
	(r.sichten[&"fracht"] as Doubles.FrachtSicht).welt = {7: {5: 99}}
	(r.sichten[&"wirtschaft"] as WirtschaftLesesicht).kassen = {KI: -5}
	var b: KiLage = KiLage.bauen(r, KI)
	assert_int(a.welt_wartend(7, 5)).is_equal(50)
	assert_int(b.welt_wartend(7, 5)).is_equal(99)
	assert_int(b.welt_wartend(5, 7)).is_equal(0)
	assert_int(b.kasse).is_equal(-5)
	assert_bool(b.im_dispo).is_true()


func test_huelle_baut_lagebild_je_zug_ohne_zustand() -> void:
	var huelle: KiReederei = KiReederei.new([KI] as Array[int])
	assert_int(huelle.lage_bauen(KI).linien.size()).is_equal(0)
	var r: Doubles.Register = _welt()
	huelle.nach_laden_ableiten(r)
	assert_int(huelle.lage_bauen(KI).kasse).is_equal(4_000_000)
	(r.sichten[&"wirtschaft"] as WirtschaftLesesicht).kassen = {KI: 7}
	assert_int(huelle.lage_bauen(KI).kasse).is_equal(7)
	var w: AbschnittSchreiber = AbschnittSchreiber.new()
	huelle.abschnitt_schreiben(w)
	assert_bool(huelle.besitzer().is_empty()).is_true()


# Jede `paar_sicht` baut die ganze Fracht-Sicht neu (TD-006): Das Lagebild liest die Kaizahl nur an Häfen mit Kai-Engpass.
func test_die_kaizahl_wird_nur_an_haefen_mit_kai_engpass_gelesen() -> void:
	var p: LeseProtokoll = LeseProtokoll.new()
	var l: KiLage = KiLage.bauen(_welt(), KI, _beobachter(p))
	assert_int(p.anzahl(&"engpass", &"paar_sicht")).is_equal(1)
	assert_dict(l.kais).is_equal({6: 2})
	var r: Doubles.Register = _welt()
	(r.sichten[&"engpass"] as Doubles.EngpassFassade).sicht.engpaesse[0].gruende = \
			[EngpassBesitzerSicht.Grund.UMSTIEG] as Array[EngpassBesitzerSicht.Grund]
	var ohne: LeseProtokoll = LeseProtokoll.new()
	KiLage.bauen(r, KI, _beobachter(ohne))
	assert_int(ohne.anzahl(&"engpass", &"paar_sicht")).is_equal(0)
