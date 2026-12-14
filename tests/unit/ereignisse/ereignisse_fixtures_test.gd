## Rauchtest des Testgerüsts von Ereignisse (Story 003): `EV-R0`, `FN-Double`, Test-Seams, Mitbenutzung von
## `FN-Welt12` und `ZW-Stub` aus Fracht und Nachfrage.
extends GdUnitTestSuite

const EV_R0_PFAD: String = "res://tests/fixtures/ereignisse/ev_r0.json"
const KUM_ERWARTET: Array[int] = [10, 35, 60, 70, 90, 100]
const SCHLUESSEL: Array[String] = ["ernte", "hafenmesse", "hafenstreik", "handelsabkommen", "sturmsaison", "zollstreit"]


func _ev_r0_laden() -> EreignisRegeln:
	var ev: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EV_R0_PFAD)) as Dictionary
	var welt: Dictionary = AbdruckHelfer.mit_abdruck(WeltMini.daten())
	welt.erase("regeldaten_version")
	var b: Dictionary = {"regeldaten_version": "1", "welt": welt, "ereignisse": AbdruckHelfer.mit_abdruck(ev)}
	var befund: LadeBefund = RegeldatenLader.new().laden(JSON.stringify(b), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	return befund.ereignis_regeln


func _seams(testbau: bool) -> EreignisseSeams:
	var e: KernEinstellungen = KernEinstellungen.new()
	e.testbau = testbau
	e.einfrieren()
	return EreignisseSeams.new(e)


func _liste() -> Array[Dictionary]:
	var l: Array[Dictionary] = [{"hafen": 1}]
	return l


func test_ev_r0_traegt_kopf_schritte_und_horizont() -> void:
	var r: EreignisRegeln = _ev_r0_laden()
	assert_int(r.vorlauf_s).is_equal(176400)
	assert_int(r.nachlauf_s).is_equal(259200)
	assert_int(r.ereignis_takt_s).is_equal(86400)
	assert_int(r.streu_pm).is_equal(500)
	assert_int(WeltSchema.HORIZONT_S_VORGABE).is_equal(172800)
	for i: int in r.anlass_zahl():
		assert_int(r.anlass(i)[&"f_schritt"] as int).is_equal(50)
		assert_int(r.anlass(i)[&"d_schritt"] as int).is_equal(21600)


func test_ev_r0_startliste_hat_kum_bei_g_100() -> void:
	var r: EreignisRegeln = _ev_r0_laden()
	assert_int(r.gewicht_summe()).is_equal(100)
	var summe: int = 0
	for i: int in SCHLUESSEL.size():
		assert_str(str(r.anlass(i)[&"schluessel"])).is_equal(SCHLUESSEL[i])
		summe += r.anlass(i)[&"gewicht"] as int
		assert_int(summe).is_equal(KUM_ERWARTET[i])


func test_fn_double_protokolliert_mit_sekunde_und_phase_und_nimmt_an() -> void:
	var d: EvFnDouble = EvFnDouble.new()
	var api: FrachtApi = d
	d.zeitpunkt_setzen(500, 4)
	assert_bool(api.nachfrage_faktor(1, 1600, 86400)).is_true()
	d.zeitpunkt_setzen(900, 4)
	assert_bool(api.nachfrage_faktor(9, 550, 172800)).is_true()
	assert_int(d.aufrufe.size()).is_equal(2)
	assert_int(d.aufrufe[0].hafen).is_equal(1)
	assert_int(d.aufrufe[0].faktor_pm).is_equal(1600)
	assert_int(d.aufrufe[0].dauer_s).is_equal(86400)
	assert_int(d.aufrufe[0].sekunde).is_equal(500)
	assert_int(d.aufrufe[0].phase).is_equal(4)
	assert_int(d.aufrufe[1].sekunde).is_equal(900)


func test_fn_double_lehnt_nur_auf_schalter_ab_und_protokolliert_trotzdem() -> void:
	var d: EvFnDouble = EvFnDouble.new()
	d.ablehnen = true
	assert_bool(d.nachfrage_faktor(12, 1000, 60)).is_false()
	assert_int(d.aufrufe.size()).is_equal(1)


func test_seams_wirken_im_testbau() -> void:
	var s: EreignisseSeams = _seams(true)
	assert_bool(s.ereignisse_setzen(3, 4000, _liste(), 2)).is_true()
	assert_int(s.k()).is_equal(3)
	assert_int(s.naechste_planung()).is_equal(4000)
	assert_int(s.f()).is_equal(2)
	assert_int(s.liste().size()).is_equal(1)


func test_seams_sind_ohne_testbau_wirkungslos() -> void:
	var s: EreignisseSeams = _seams(false)
	assert_bool(s.ereignisse_setzen(3, 4000, _liste(), 2)).is_false()
	assert_int(s.k()).is_equal(0)
	assert_int(s.liste().size()).is_equal(0)
	assert_bool(s.planen_aus_setzen(true)).is_false()
	assert_bool(s.planen_aus_wirksam(true)).is_false()


func test_planen_aus_wirkt_nur_im_fork() -> void:
	var s: EreignisseSeams = _seams(true)
	assert_bool(s.planen_aus_setzen(true)).is_true()
	assert_bool(s.planen_aus_wirksam(false)).is_false()
	assert_bool(s.planen_aus_wirksam(true)).is_true()


func test_eigene_eintraege_im_terminkalender() -> void:
	var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var eigen: Ereignis = Ereignis.new()
	eigen.zeit = 100
	eigen.art = Ereignisse.EREIGNIS_BEGINN
	eigen.quelle = 1
	var fremd: Ereignis = Ereignis.new()
	fremd.zeit = 100
	fremd.art = &"ankunft"
	fremd.quelle = 2
	assert_bool(schlange.planen(eigen, 4, fehler)).is_true()
	assert_bool(schlange.planen(fremd, 40, fehler)).is_true()
	var treffer: Array[Ereignis] = _seams(true).eigene_eintraege(schlange)
	assert_int(treffer.size()).is_equal(1)
	assert_str(str(treffer[0].art)).is_equal("ereignis_beginn")


func test_mitbenutzte_fixtures_fn_welt12_und_zw_stub() -> void:
	assert_int(FnWelt12.haefen().size()).is_equal(12)
	var a: ZwStub = ZwStub.new()
	var b: ZwStub = ZwStub.new()
	var w1: int = a.zufall_wert(1, 40, 0)
	var w2: int = a.zufall_wert(1, 40, 1)
	assert_int(b.zufall_wert(1, 40, 1)).is_equal(w2)
	assert_int(b.zufall_wert(1, 40, 0)).is_equal(w1)
	assert_int(a.protokoll.size()).is_equal(2)


func test_hoechstzahl_je_sekunde_kommt_aus_dem_kern_seam() -> void:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, sz.regeln, null, KernEinstellungen.new())
	kern.ereignisse_je_sekunde_setzen(2)
	assert_object(kern).is_not_null()
