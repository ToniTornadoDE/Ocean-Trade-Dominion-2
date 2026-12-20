## Testgerüst von Investitionen und Netzstile (Story investitionen/004, GDD "Testvoraussetzungen", ADR-0008 §3,
## ADR-0005 §8): `SR-Double`, `LT-Double`, `EG-Double` und die protokollierende Wirtschaft schreiben in ein gemeinsames Aufrufprotokoll;
## `KI-Double`, `MA-Double`, `FA-Double` und das Szenario `IN` stehen bereit. Ohne Datei-I/O; die Fixtures (T-1) prüft `tests/integration/investitionen/investitionen_fixtures_test.gd`.
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")
const MaDouble := preload("res://tests/support/investitionen/in_ma_double.gd")
const KiDouble := preload("res://tests/support/investitionen/in_ki_double.gd")
const LtDouble := preload("res://tests/support/investitionen/in_lt_double.gd")


## Nimmt Kommandos an und merkt sie.
class PortSpion extends KommandoPort:
	var gesendet: Array[Kommando] = []

	func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
		return PruefErgebnis.new()

	func kommando_senden(kommando: Kommando) -> PruefErgebnis:
		gesendet.append(kommando)
		var e: PruefErgebnis = PruefErgebnis.new()
		e.angenommen = true
		return e


# ---- T-2: Ziel-Doubles und Aufrufprotokoll --------------------------------------------------------------------

func test_t2_standardgrund_ok_und_leere_wirkung() -> void:
	var g: Szenario.Geruest = Szenario.geruest_bauen()
	var haefen: Array[int] = [1, 3]
	assert_bool(g.schiffe.schiff_anlegen_pruefen(1, 1, 1).angenommen).is_true()
	assert_bool(g.liniennetz.api.linie_anlegen_pruefen(1, haefen, 0).angenommen).is_true()
	assert_bool(g.liniennetz.api.linie_aufloesen_pruefen(7, 1).angenommen).is_true()
	assert_bool(g.engpass.kais_setzen_pruefen(1, 3, 2).angenommen).is_true()
	assert_str(String(g.schiffe.schiff_anlegen_pruefen(1, 1, 1).grund)).is_equal("")
	assert_int(g.engpass.kais_von(3)).is_equal(1)
	g.engpass.kais_setzen(1, 3, 2)
	assert_int(g.engpass.kais_von(3)).is_equal(1)


func test_t2_einstellbarer_pruefgrund() -> void:
	var g: Szenario.Geruest = Szenario.geruest_bauen()
	g.schiffe.pruefgrund = &"flotte_max"
	g.liniennetz.pruefgrund = &"linie_doppelt"
	g.engpass.pruefgrund = &"kais_unveraendert"
	var haefen: Array[int] = [2, 1]
	var s: PruefErgebnis = g.schiffe.schiff_anlegen_pruefen(1, 1, 1)
	assert_bool(s.angenommen).is_false()
	assert_str(String(s.grund)).is_equal("flotte_max")
	assert_str(String(g.liniennetz.api.linie_anlegen_pruefen(1, haefen, 0).grund)).is_equal("linie_doppelt")
	assert_str(String(g.liniennetz.api.linie_aufloesen_pruefen(1, 1).grund)).is_equal("linie_doppelt")
	assert_str(String(g.engpass.kais_setzen_pruefen(1, 1, 1).grund)).is_equal("kais_unveraendert")


func test_t2_gemeinsames_protokoll_in_aufrufreihenfolge_mit_argumenten() -> void:
	var g: Szenario.Geruest = Szenario.geruest_bauen()
	var haefen: Array[int] = [1, 2, 3]
	g.liniennetz.api.linie_anlegen_pruefen(1, haefen, 0)
	g.wirtschaft.kauf_pruefen(1, 2_000_000)
	g.wirtschaft.kauf_buchen(1, 2_000_000, 2, 0)
	g.liniennetz.api.linie_anlegen(8388609, 1, haefen, 0, Szenario.T_W)
	assert_array(g.protokoll.namen()).is_equal([&"linie_anlegen_pruefen", &"kauf_pruefen", &"kauf_buchen", &"linie_anlegen"])
	assert_array(g.protokoll.argumente_von(&"kauf_pruefen")).is_equal([1, 2_000_000])
	assert_array(g.protokoll.argumente_von(&"kauf_buchen")).is_equal([1, 2_000_000, 2, 0])
	assert_array(g.protokoll.argumente_von(&"linie_anlegen")).is_equal([8388609, 1, [1, 2, 3], 0, Szenario.T_W])
	assert_int(g.wirtschaft.kasse(1)).is_equal(8_000_000)


func test_t2_schiff_und_kai_im_selben_protokoll() -> void:
	var g: Szenario.Geruest = Szenario.geruest_bauen()
	g.schiffe.schiff_anlegen_pruefen(1, 1, 1)
	g.wirtschaft.kauf_pruefen(1, 7_200_000)
	g.schiffe.schiff_anlegen(8388608, 1, 1, 1)
	g.engpass.kais_setzen_pruefen(1, 3, 2)
	g.engpass.kais_setzen(1, 3, 2)
	assert_array(g.protokoll.namen()).is_equal([&"schiff_anlegen_pruefen", &"kauf_pruefen", &"schiff_anlegen",
			&"kais_setzen_pruefen", &"kais_setzen"])
	assert_int(g.protokoll.anzahl(&"kauf_buchen")).is_equal(0)


func test_t2_wirtschaft_lehnt_bei_zu_kleiner_kasse_ab() -> void:
	var g: Szenario.Geruest = Szenario.geruest_bauen()
	g.wirtschaft.kassen[1] = 0
	assert_bool(g.wirtschaft.kauf_pruefen(1, 1)).is_false()
	assert_bool(g.wirtschaft.kauf_buchen(1, 1, 1, 1)).is_false()
	assert_int(g.wirtschaft.kasse(1)).is_equal(0)
	assert_int(g.wirtschaft.kasse(2)).is_equal(10_000_000)


func test_t2_register_gibt_die_doubles_nur_in_den_richtungen_der_matrix_heraus() -> void:
	var g: Szenario.Geruest = Szenario.geruest_bauen()
	var r: ApiRegister = g.register()
	assert_object(r.api(&"schiffe", &"SchiffeApi")).is_same(g.schiffe)
	assert_object(r.api(&"liniennetz", &"LiniennetzApi")).is_same(g.liniennetz.api)
	assert_object(r.api(&"engpass", &"EngpassApi")).is_same(g.engpass)
	assert_object(r.api(&"wirtschaft", &"WirtschaftApi")).is_same(g.wirtschaft)
	assert_str(r.fehler()).is_empty()
	var fremd: ApiRegister = g.register(&"ereignisse")
	assert_object(fremd.api(&"wirtschaft", &"WirtschaftApi")).is_null()
	assert_str(fremd.fehler()).is_not_empty()


func test_t2_lt_double_als_system_besitzt_linie_aufloesen() -> void:
	var g: Szenario.Geruest = Szenario.geruest_bauen()
	var lt: LtDouble = g.liniennetz
	assert_array(lt.kommandoarten()).is_equal([&"linie_aufloesen"])
	assert_str(String(lt.schluessel())).is_equal("liniennetz")
	var k: Kommando = Szenario.kommando(1, 1, &"linie_aufloesen", {&"linie": 8388609})
	assert_bool(lt.kommando_pruefen(k).angenommen).is_true()
	var w: Wirkung = lt.kommando_anwenden(k)
	assert_int(w.betrag).is_equal(0)
	assert_array(g.protokoll.argumente_von(&"linie_aufloesen")).is_equal([8388609])
	lt.pruefgrund = &"linie_unbekannt"
	assert_str(String(lt.kommando_pruefen(k).grund)).is_equal("linie_unbekannt")
	var kopie: LtDouble = lt.kopieren() as LtDouble
	assert_object(kopie).is_not_same(lt)
	assert_str(String(kopie.pruefgrund)).is_equal("linie_unbekannt")


func test_t2_frische_geruest_teilen_keinen_zustand() -> void:
	var a: Szenario.Geruest = Szenario.geruest_bauen()
	var b: Szenario.Geruest = Szenario.geruest_bauen()
	a.schiffe.schiff_anlegen_pruefen(1, 1, 1)
	a.wirtschaft.kauf_buchen(1, 5, 1, 1)
	assert_int(b.protokoll.aufrufe.size()).is_equal(0)
	assert_int(b.wirtschaft.kasse(1)).is_equal(10_000_000)


# ---- T-3: KI-, Maßnahmen-, Fracht-Double und Szenario IN ------------------------------------------------------

func test_t3_ki_double_sendet_als_besitzer_2_zu_vorgegebenen_sekunden() -> void:
	var port: PortSpion = PortSpion.new()
	var ki: KiDouble = Szenario.ki_double_bauen(port)
	assert_str(String(ki.schluessel())).is_equal("ki")
	var geplant: Array[Ereignis] = ki.geplante_ereignisse()
	assert_int(geplant.size()).is_equal(1)
	assert_int(geplant[0].zeit).is_equal(Szenario.tag_beginn(3))
	ki.ereignis_behandeln(geplant[0])
	assert_int(port.gesendet.size()).is_equal(1)
	var k: Kommando = port.gesendet[0]
	assert_int(k.besitzer).is_equal(2)
	assert_int(k.eingriff_id).is_equal(0)
	assert_int(k.zeitstempel).is_equal(Szenario.T_W + 2 * 86_400)
	assert_str(String(k.art)).is_equal("region_erschliessen")
	assert_int(k.nutzdaten[Szenario.NUTZ_REGION]).is_equal(1)


func test_t3_ki_double_zwei_kommandos_in_einer_sekunde() -> void:
	var port: PortSpion = PortSpion.new()
	var liste: Array[Kommando] = [
		Szenario.kommando(3600, 9, &"schiff_kaufen", {Szenario.NUTZ_HAFEN: 5}),
		Szenario.kommando(3600, 9, &"schiff_kaufen", {Szenario.NUTZ_HAFEN: 5}),
	]
	var ki: KiDouble = KiDouble.new(port, liste)
	for e: Ereignis in ki.geplante_ereignisse():
		ki.ereignis_behandeln(e)
	assert_int(port.gesendet.size()).is_equal(2)
	assert_int(port.gesendet[1].zeitstempel).is_equal(3600)
	assert_int(port.gesendet[0].besitzer).is_equal(2)


func test_t3_ma_double_ist_eine_massnahme_ohne_kosten() -> void:
	var ma: MaDouble = MaDouble.new()
	var k: Kommando = Szenario.kommando(60, 1, MaDouble.ART, {})
	k.eingriff_id = 5
	assert_array(ma.kommandoarten()).is_equal([MaDouble.ART])
	assert_bool(ma.kommando_pruefen(k).angenommen).is_true()
	assert_int(ma.kommando_anwenden(k).betrag).is_equal(0)
	assert_array(ma.angewendet).is_equal([{&"besitzer": 1, &"eingriff_id": 5}])
	assert_bool(ma.kommando_pruefen(Szenario.kommando(1, 1, &"andere", {})).angenommen).is_false()


func test_t3_fa_double_ruft_fracht_abgeliefert_in_phase_30() -> void:
	var g: Szenario.Geruest = Szenario.geruest_bauen()
	g.wirtschaft.erloes = 2_100_000
	var fa: FaDouble = FaDouble.new([Szenario.T_W + 60], 1, 1, 2, 400)
	fa.empfaenger = g.wirtschaft.fracht_abgeliefert
	assert_int(FaDouble.PHASE).is_equal(30)
	var ereignis: Ereignis = fa.geplante_ereignisse()[0]
	fa.ereignis_behandeln(ereignis)
	assert_int(fa.protokoll.size()).is_equal(1)
	assert_int(g.wirtschaft.kasse(1)).is_equal(12_100_000)


func test_t3_szenario_in_kaufkommandos_und_dauer() -> void:
	var s: Dictionary = Szenario.szenario_in()
	assert_int(s[&"dauer_s"]).is_equal(7 * 86_400)
	assert_int(s[&"aufkommen"]).is_equal(0)
	assert_array(s[&"besitzer"]).is_equal([1, 2])
	var kommandos: Array[Kommando] = s[&"spieler_kommandos"]
	var zeiten: Array[int] = []
	var arten: Array[StringName] = []
	for k: Kommando in kommandos:
		assert_int(k.besitzer).is_equal(1)
		zeiten.append(k.zeitstempel - Szenario.T_W)
		arten.append(k.art)
	assert_array(zeiten).is_equal([3600, 7200, 10_800, 86_400])
	assert_array(arten).is_equal([&"region_erschliessen", &"linie_kaufen", &"kai_kaufen", &"schiff_kaufen"])
	assert_array(kommandos[1].nutzdaten[Szenario.NUTZ_HAEFEN]).is_equal([1, 3])
	assert_int(kommandos[2].nutzdaten[Szenario.NUTZ_ZAHL]).is_equal(2)
	assert_int(kommandos[3].nutzdaten[Szenario.NUTZ_KLASSE]).is_equal(Szenario.KLASSE_K)


func test_t3_szenario_in_liefert_frische_objekte() -> void:
	var a: Array[Kommando] = Szenario.spieler_kommandos()
	a[0].nutzdaten[Szenario.NUTZ_REGION] = 5
	assert_int(Szenario.spieler_kommandos()[0].nutzdaten[Szenario.NUTZ_REGION]).is_equal(2)


func test_kopie_des_lt_doubles_teilt_das_protokoll() -> void:
	var g: Szenario.Geruest = Szenario.geruest_bauen()
	var kopie: LtDouble = (g.liniennetz as LtDouble).kopieren() as LtDouble
	assert_object(kopie.protokoll).is_same(g.protokoll)
	kopie.kommando_anwenden(Szenario.kommando(1, 1, &"linie_aufloesen", {&"linie": 3}))
	assert_int(g.protokoll.anzahl(&"linie_aufloesen")).is_equal(1)


func test_kopie_des_ki_doubles_teilt_den_port() -> void:
	var port: PortSpion = PortSpion.new()
	var ki: KiDouble = Szenario.ki_double_bauen(port)
	var kopie: KiDouble = ki.kopieren() as KiDouble
	kopie.ereignis_behandeln(kopie.geplante_ereignisse()[0])
	assert_int(port.gesendet.size()).is_equal(1)
	var anderer: PortSpion = PortSpion.new()
	kopie.fork_verdrahten(anderer)
	kopie.ereignis_behandeln(kopie.geplante_ereignisse()[0])
	assert_int(anderer.gesendet.size()).is_equal(1)
	assert_int(port.gesendet.size()).is_equal(1)
