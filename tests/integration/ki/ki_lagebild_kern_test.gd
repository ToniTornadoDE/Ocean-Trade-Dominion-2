## Lagebild und Lesezugriffe der KI im echten Kern (Story ki/005, AC-42, L-1). Integrationstest: liest Regeldaten.
extends GdUnitTestSuite

const KiWeltKlasse := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")
const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")
const LeseProtokoll := preload("res://tests/support/ki/lese_protokoll.gd")

const ERLAUBT: Array[StringName] = [&"liniennetz", &"schiffe", &"fracht", &"engpass", &"wirtschaft", &"investitionen",
		&"identitaet"]


func _ki(l: Szenarien.Lauf) -> KiReederei:
	return l.a.system(&"ki") as KiReederei


func _abschnitt(k: KiReederei) -> Array:
	var w: AbschnittSchreiber = AbschnittSchreiber.new()
	k.abschnitt_schreiben(w)
	return w.werte()


func test_ac42_vierundzwanzig_zuege_lesen_nur_besitzer_2_oder_0() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	var p: LeseProtokoll = LeseProtokoll.new()
	var k: KiReederei = _ki(l)
	k.lese_beobachter = func(sicht: StringName, methode: StringName, besitzer: int, argumente: Array) -> void:
		p.lesen(sicht, methode, besitzer, null, argumente)
	var lagen: Array[KiLage] = []
	k.lage_beobachter = func(_b: int, lage: KiLage) -> void:
		lagen.append(lage)
	Szenarien.laufen(l, s, 86_400)
	assert_int(lagen.size()).is_equal(24)
	assert_int(p.anzahl(&"identitaet", &"heimatregion", 1)).is_equal(24)
	for z: LeseProtokoll.Zugriff in p.zugriffe:
		assert_bool(ERLAUBT.has(z.sicht)).is_true()
		if z.sicht == &"identitaet":
			assert_int(z.besitzer).is_equal(1)
		else:
			assert_bool(z.besitzer == 2 or z.besitzer == 0).is_true()
	assert_int(k.fehlerzaehler()).is_equal(0)
	assert_int(lagen[0].besitzer).is_equal(2)
	assert_bool(lagen[0].hat_konto).is_true()
	# Heimathafen 1 des Spielers liegt in Region 1 (KI-Welt: Region r hat die Häfen 2r - 1 und 2r).
	assert_int(lagen[0].heimatregion_spieler).is_equal(KiWeltKlasse.region_von(KiWeltKlasse.HEIMATHAFEN_SPIELER))
	assert_int(lagen[0].heimatregion_spieler).is_greater(0)


func test_l1_zweiter_zug_liest_neu_und_ruhe_zug_aendert_abschnitt_nicht() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	s.aufkommen = 0
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	var k: KiReederei = _ki(l)
	var lagen: Array[KiLage] = []
	k.lage_beobachter = func(_b: int, lage: KiLage) -> void:
		lagen.append(lage)
	var vorher: Array = _abschnitt(k)
	Szenarien.laufen(l, s, 3600)
	assert_int(lagen.size()).is_equal(1)
	assert_array(_abschnitt(k)).is_equal(vorher)
	var wirtschaft: Wirtschaft = l.a.system(&"wirtschaft") as Wirtschaft
	var fracht: Fracht = l.a.system(&"fracht") as Fracht
	fracht.zustand().ladung_anlegen(7, 5, 70, 0, 7, l.a.kern.spielzeit_s())
	assert_bool(WirtschaftSeams.new(true).kasse_setzen(wirtschaft.konto(2), 1_234_567)).is_true()
	Szenarien.laufen(l, s, 7200)
	assert_int(lagen.size()).is_equal(2)
	assert_int(lagen[0].welt_wartend(7, 5)).is_equal(0)
	assert_int(lagen[1].welt_wartend(7, 5)).is_equal(70)
	assert_int(lagen[1].kasse).is_equal(1_234_567)
	assert_int(lagen[0].kasse).is_not_equal(1_234_567)
	assert_array(_abschnitt(k)).is_equal(vorher)
