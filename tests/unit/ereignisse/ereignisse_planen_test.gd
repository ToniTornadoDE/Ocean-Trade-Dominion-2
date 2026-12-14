## Prüft Weltplan, erste Planung und `ereignis_planen` als reine Rechenlogik (Ereignisse Story 007;
## GDD AC-8, AC-10, AC-11 und der in Story 006 offene AC-19 mit dem Zustand nach AC-10).
## Der Anschluss an den echten Kern (Terminkalender) ist nicht Teil dieser Datei.
extends GdUnitTestSuite

const EV_R0_PFAD: String = "res://tests/fixtures/ereignisse/ev_r0.json"
const S: int = 1794096000
const W: int = 8388608 + 4194304
const ART_PLANEN: int = 40
const HAEFEN_ZAHL: int = 12


func _regeln() -> EreignisRegeln:
	var ev: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EV_R0_PFAD)) as Dictionary
	var welt: Dictionary = AbdruckHelfer.mit_abdruck(WeltMini.daten())
	welt.erase("regeldaten_version")
	var b: Dictionary = {"regeldaten_version": "1", "welt": welt, "ereignisse": AbdruckHelfer.mit_abdruck(ev)}
	var befund: LadeBefund = RegeldatenLader.new().laden(JSON.stringify(b), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	return befund.ereignis_regeln


func _haefen() -> Array[int]:
	var h: Array[int] = []
	for i: int in range(1, HAEFEN_ZAHL + 1):
		h.append(i)
	return h


func _eintrag(kennung: int, hafen: int, zustand: int) -> EreignisEintrag:
	var e: EreignisEintrag = EreignisEintrag.new()
	e.kennung = kennung
	e.hafen = hafen
	e.anlass = &"ernte"
	e.faktor = 1600
	e.beginn = S + 90000
	e.dauer = 86400
	e.zustand = zustand
	return e


func _stub_ac10() -> ZwStub:
	var stub: ZwStub = ZwStub.new()
	stub.setzen(W, ART_PLANEN, 40, 2555591991)
	stub.setzen(W, ART_PLANEN, 41, 2555591991)
	stub.setzen(W, ART_PLANEN, 42, 1234567890)
	stub.setzen(W, ART_PLANEN, 43, 3000000000)
	stub.setzen(W, ART_PLANEN, 44, 3000000000)
	return stub


# Zustand vor AC-10: k = 5, angekündigte Ereignisse an den Häfen 1, 2 und 3.
func _vor_ac10() -> EreignisseZustand:
	var z: EreignisseZustand = EreignisseZustand.new()
	z.quelle = W
	z.k = 5
	z.eintrag_setzen(_eintrag(2, 1, EreignisEintrag.ANGEKUENDIGT))
	z.eintrag_setzen(_eintrag(3, 2, EreignisEintrag.ANGEKUENDIGT))
	z.eintrag_setzen(_eintrag(4, 3, EreignisEintrag.ANGEKUENDIGT))
	return z


func _planen(z: EreignisseZustand, stub: ZwStub, fehler: Fehlerzaehler) -> Array[EreignisPlanung.Termin]:
	return EreignisPlanung.planen(z, _regeln(), _haefen(), S, ART_PLANEN, stub.zufall_wert, fehler)


# AC-8: Anlegen setzt k = 0, leere Liste und plant die erste Planung für S; die Planung legt (W, 0) an.
func test_ac8_anlegen_und_erste_planung() -> void:
	var z: EreignisseZustand = EreignisseZustand.new()
	var termine: Array[EreignisPlanung.Termin] = EreignisPlanung.anlegen(z, W, S)
	assert_int(z.quelle).is_equal(W)
	assert_bool(W > HAEFEN_ZAHL).is_true()
	assert_int(z.k).is_equal(0)
	assert_int(z.eintraege().size()).is_equal(0)
	assert_int(termine.size()).is_equal(1)
	assert_that(termine[0].art).is_equal(Ereignisse.EREIGNIS_PLANEN)
	assert_int(termine[0].zeit).is_equal(S)
	assert_int(termine[0].k).is_equal(0)
	assert_int(termine[0].quelle).is_equal(W)
	var f: Fehlerzaehler = Fehlerzaehler.new()
	_planen(z, ZwStub.new(), f)
	var e: EreignisEintrag = z.eintrag(0)
	assert_object(e).is_not_null()
	assert_int(e.zustand).is_equal(EreignisEintrag.ANGEKUENDIGT)
	assert_int(e.beginn).is_equal(S + 176400)
	assert_int(f.wert).is_equal(0)


# AC-10: Hafen 9, hafenstreik, 550, Dauer 172 800, k = 6, Termine, Indizes 40 bis 44.
func test_ac10_planen_legt_ereignis_an_und_plant() -> void:
	var z: EreignisseZustand = _vor_ac10()
	var stub: ZwStub = _stub_ac10()
	var f: Fehlerzaehler = Fehlerzaehler.new()
	var termine: Array[EreignisPlanung.Termin] = _planen(z, stub, f)
	var e: EreignisEintrag = z.eintrag(5)
	assert_object(e).is_not_null()
	assert_int(e.hafen).is_equal(9)
	assert_that(e.anlass).is_equal(&"hafenstreik")
	assert_int(e.faktor).is_equal(550)
	assert_int(e.beginn).is_equal(S + 176400)
	assert_int(e.dauer).is_equal(172800)
	assert_int(e.zustand).is_equal(EreignisEintrag.ANGEKUENDIGT)
	assert_int(z.k).is_equal(6)
	assert_int(z.naechste_planung).is_equal(S + 103550)
	assert_int(termine.size()).is_equal(2)
	assert_that(termine[0].art).is_equal(Ereignisse.EREIGNIS_BEGINN)
	assert_int(termine[0].zeit).is_equal(S + 176400)
	assert_int(termine[0].k).is_equal(5)
	assert_int(termine[0].quelle).is_equal(W)
	assert_that(termine[1].art).is_equal(Ereignisse.EREIGNIS_PLANEN)
	assert_int(termine[1].zeit).is_equal(S + 103550)
	assert_int(termine[1].k).is_equal(6)
	assert_array(stub.indizes(W, ART_PLANEN)).is_equal([40, 41, 42, 43, 44])
	assert_int(f.wert).is_equal(0)


# AC-11: Alle Häfen gesperrt: kein Ereignis, k = 8, nächste Planung S + 43 200, Indizes 56 bis 60.
func test_ac11_kein_hafen_frei_zieht_trotzdem() -> void:
	var gesperrt: EreignisseZustand = EreignisseZustand.new()
	gesperrt.quelle = W
	gesperrt.k = 7
	for h: int in range(1, HAEFEN_ZAHL + 1):
		gesperrt.eintrag_setzen(_eintrag(100 + h, h, EreignisEintrag.ANGEKUENDIGT if h % 2 == 0 else EreignisEintrag.AKTIV))
	var stub: ZwStub = ZwStub.new()
	stub.setzen(W, ART_PLANEN, 60, 0)
	var f: Fehlerzaehler = Fehlerzaehler.new()
	var termine: Array[EreignisPlanung.Termin] = _planen(gesperrt, stub, f)
	assert_int(gesperrt.eintraege().size()).is_equal(HAEFEN_ZAHL)
	assert_int(gesperrt.k).is_equal(8)
	assert_int(gesperrt.naechste_planung).is_equal(S + 43200)
	assert_int(termine.size()).is_equal(1)
	assert_that(termine[0].art).is_equal(Ereignisse.EREIGNIS_PLANEN)
	assert_int(termine[0].zeit).is_equal(S + 43200)
	assert_array(stub.indizes(W, ART_PLANEN)).is_equal([56, 57, 58, 59, 60])
	assert_int(f.wert).is_equal(0)
	# Vergleichslauf mit freiem Hafen 4: gleiches Protokoll, gleiche nächste Planung.
	var frei: EreignisseZustand = EreignisseZustand.new()
	frei.quelle = W
	frei.k = 7
	for h: int in range(1, HAEFEN_ZAHL + 1):
		if h != 4:
			frei.eintrag_setzen(_eintrag(100 + h, h, EreignisEintrag.AKTIV))
	var stub2: ZwStub = ZwStub.new()
	stub2.setzen(W, ART_PLANEN, 60, 0)
	_planen(frei, stub2, Fehlerzaehler.new())
	assert_array(stub2.protokoll).is_equal(stub.protokoll)
	assert_int(frei.naechste_planung).is_equal(S + 43200)
	assert_int(frei.eintrag(7).hafen).is_equal(4)


# Ein beendetes Ereignis sperrt den Hafen nicht.
func test_beendet_sperrt_nicht() -> void:
	var z: EreignisseZustand = EreignisseZustand.new()
	z.quelle = W
	for h: int in range(1, HAEFEN_ZAHL + 1):
		z.eintrag_setzen(_eintrag(100 + h, h, EreignisEintrag.BEENDET if h == 6 else EreignisEintrag.AKTIV))
	_planen(z, ZwStub.new(), Fehlerzaehler.new())
	assert_int(z.eintrag(0).hafen).is_equal(6)


# AC-19 (aus Story 006 hierher verschoben): Abschnitt mit dem echten Zustand nach AC-10.
func test_ac19_abschnitt_nach_echtem_ac10() -> void:
	var haus: Ereignisse = Ereignisse.new(KernEinstellungen.new(), null)
	var z: EreignisseZustand = _vor_ac10()
	haus.zustand().quelle = z.quelle
	haus.zustand().k = z.k
	haus.zustand().eintraege_ersetzen(z.eintraege())
	_planen(haus.zustand(), _stub_ac10(), Fehlerzaehler.new())
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(s)
	assert_array(s.werte()).is_equal([W, 6, S + 103550, 4,
			2, 1, "ernte", 1600, S + 90000, 86400, 0,
			3, 2, "ernte", 1600, S + 90000, 86400, 0,
			4, 3, "ernte", 1600, S + 90000, 86400, 0,
			5, 9, "hafenstreik", 550, S + 176400, 172800, 0,
			0])
	assert_int(haus.version()).is_equal(1)


func test_k_max_plant_nicht_weiter_und_zaehlt_f() -> void:
	var z: EreignisseZustand = EreignisseZustand.new()
	z.quelle = W
	z.k = EreignisFormeln.K_MAX
	z.naechste_planung = S
	var f: Fehlerzaehler = Fehlerzaehler.new()
	var termine: Array[EreignisPlanung.Termin] = _planen(z, ZwStub.new(), f)
	assert_int(z.k).is_equal(EreignisFormeln.K_MAX)
	assert_int(f.wert).is_equal(1)
	for t: EreignisPlanung.Termin in termine:
		assert_that(t.art).is_not_equal(Ereignisse.EREIGNIS_PLANEN)
