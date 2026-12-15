## Prüft die Randfälle des Ablaufs (Ereignisse Story 010; GDD AC-13, AC-30, AC-31). AC-13 läuft als reine Rechenlogik
## mit den Rückfallwerten des `ZW-Stub`; AC-30 und AC-31 laufen über den echten Kern, AC-30 mit der Höchstzahl-Seam des
## Kerns (`ereignisse_je_sekunde_setzen`) und dem `FN-Double`.
extends GdUnitTestSuite

const EV_R0_PFAD: String = "res://tests/fixtures/ereignisse/ev_r0.json"
const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const WELT_SEED: int = 20261214
const ART_TEST: StringName = &"test_zug"
const PHASEN: Dictionary = {&"ereignis_planen": 3, &"ereignis_beginn": 4, &"ereignis_ende": 4, &"test_zug": 2}
const ART_PLANEN: int = 40
const S: int = 1794096000
const W_REIN: int = 12582912
const PLANUNGEN: int = 2000
const SCHUB_VON: int = 1001
const SCHUB_BIS: int = 3000
const FLAUTE_VON: int = 250
const FLAUTE_BIS: int = 999


class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: Ereignisse
	var fn: EvFnDouble
	var start_s: int = 0


func _regeln_ev_r0() -> EreignisRegeln:
	var ev: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EV_R0_PFAD)) as Dictionary
	var welt: Dictionary = AbdruckHelfer.mit_abdruck(WeltMini.daten())
	welt.erase("regeldaten_version")
	var b: Dictionary = {"regeldaten_version": "1", "welt": welt, "ereignisse": AbdruckHelfer.mit_abdruck(ev)}
	var befund: LadeBefund = RegeldatenLader.new().laden(JSON.stringify(b), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	return befund.ereignis_regeln


func _haefen() -> Array[int]:
	var h: Array[int] = []
	for i: int in range(1, 13):
		h.append(i)
	return h


# AC-13: 2000 Planungen mit freien Häfen: Anlass, Faktor und Dauer liegen im Raster ihres Anlasses.
func test_ac13_verteilung_bleibt_im_raster_des_anlasses() -> void:
	var regeln: EreignisRegeln = _regeln_ev_r0()
	var stub: ZwStub = ZwStub.new()
	var gewichte: Dictionary = {}
	var anlaesse: Dictionary = {}
	for i: int in regeln.anlass_zahl():
		var a: Dictionary = regeln.anlass(i)
		anlaesse[StringName(a[&"schluessel"] as String)] = a
	var z: EreignisseZustand = EreignisseZustand.new()
	z.quelle = W_REIN
	var f: Fehlerzaehler = Fehlerzaehler.new()
	var entstanden: int = 0
	for k: int in PLANUNGEN:
		z.eintraege_ersetzen([] as Array[EreignisEintrag])
		z.k = k
		EreignisPlanung.planen(z, regeln, _haefen(), S, ART_PLANEN, stub.zufall_wert, f)
		var e: EreignisEintrag = z.eintrag(k)
		if e == null:
			continue
		entstanden += 1
		assert_bool(anlaesse.has(e.anlass)).is_true()
		var a: Dictionary = anlaesse[e.anlass]
		gewichte[e.anlass] = true
		assert_int(a[&"gewicht"] as int).is_greater(0)
		assert_int((e.faktor - (a[&"f_min"] as int)) % (a[&"f_schritt"] as int)).is_equal(0)
		assert_int((e.dauer - (a[&"d_min"] as int)) % (a[&"d_schritt"] as int)).is_equal(0)
		assert_int(e.faktor).is_between(a[&"f_min"] as int, a[&"f_max"] as int)
		assert_int(e.dauer).is_between(a[&"d_min"] as int, a[&"d_max"] as int)
		if a[&"richtung"] == WeltSchema.RICHTUNG_SCHUB:
			assert_int(e.faktor).is_between(SCHUB_VON, SCHUB_BIS)
		else:
			assert_int(e.faktor).is_between(FLAUTE_VON, FLAUTE_BIS)
	assert_int(entstanden).is_equal(PLANUNGEN)
	assert_int(f.wert).is_equal(0)
	assert_int(gewichte.size()).is_greater(1)


func _bauen(max_je_sekunde: int, blocker_zeit: int = -1) -> Aufbau:
	var befund: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(REGELDATEN_PFAD), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.haus = Ereignisse.new(KernEinstellungen.new(), befund.ereignis_regeln)
	a.haus.haefen_setzen(FnWelt12.haefen())
	a.fn = EvFnDouble.new()
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, Regeldaten.new(1, null, PHASEN), null, KernEinstellungen.new())
	if max_je_sekunde > 0:
		a.kern.ereignisse_je_sekunde_setzen(max_je_sekunde)
	a.kern.ereignisplan_anmelden(&"ereignisse")
	a.kern.api_anmelden(&"fracht", &"FrachtApi", a.fn)
	var vorgaben: Dictionary = {&"ereignisse": a.haus}
	if blocker_zeit >= 0:
		vorgaben[&"schiffe"] = TestSystemTermine.new(&"schiffe", ART_TEST, [] as Array[int])
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	assert_bool(a.kern.starten()).is_true()
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 1
	g.welt_seed = WELT_SEED
	a.start_s = a.sz.uhr.jetzt_s()
	assert_int(a.kern.welt_gruenden(g)).is_greater_equal(0)
	if blocker_zeit >= 0:
		var b: Ereignis = Ereignis.new()
		b.art = ART_TEST
		b.zeit = a.start_s + blocker_zeit
		assert_bool(a.kern.warteschlange().planen(b, 2, Fehlerzaehler.new())).is_true()
	return a


func _laufen(a: Aufbau, sekunden: int) -> void:
	a.sz.uhr.vorwaerts(sekunden)
	a.kern.zeit_pruefen()
	var n: int = 0
	while a.kern.arbeit_offen() and n < 10000:
		a.kern.bild()
		n += 1


func _eintrag(kennung: int, hafen: int, zustand: int) -> EreignisEintrag:
	var e: EreignisEintrag = EreignisEintrag.new()
	e.kennung = kennung
	e.hafen = hafen
	e.anlass = &"hafenstreik"
	e.faktor = 550
	e.beginn = S + 176400
	e.dauer = 172800
	e.zustand = zustand
	return e


# Der Test setzt `k` am Zustand vorbei an der Warteschlange. Seit Story 058 fragt der Kern nach jedem Schritt alle
# Systeme nach ihrem Plan; die Warteschlange muss deshalb zum gesetzten `k` passen. Ersetzt den Planungseintrag
# (Nummer = altes k) durch einen mit Nummer [param k] zur selben Zeit.
func _planung_auf_k_umstellen(a: Aufbau, k: int) -> void:
	var schlange: EreignisWarteschlange = a.kern.warteschlange()
	var rest: Array[Ereignis] = []
	var phasen: Array[int] = []
	var planung: Ereignis = null
	while not schlange.ist_leer():
		var phase: int = schlange.naechster_schluessel().hoch & 255
		var e: Ereignis = schlange.entnehmen()
		if e.art == Ereignisse.EREIGNIS_PLANEN:
			planung = e
		else:
			rest.append(e)
			phasen.append(phase)
	schlange.laufendes_beenden()
	assert_object(planung).is_not_null()
	planung.nummer = k
	rest.append(planung)
	phasen.append(PHASEN[Ereignisse.EREIGNIS_PLANEN] as int)
	for i: int in rest.size():
		assert_bool(schlange.planen(rest[i], phasen[i], Fehlerzaehler.new())).is_true()


func _warte(a: Aufbau, art: StringName, nummer: int) -> Ereignis:
	for e: Ereignis in a.kern.warteschlange().eintraege_kopieren():
		if e.art == art and e.nummer == nummer:
			return e
	return null


# AC-30, erster Fall: Beginn (W, 5) steht mit einem Ereignis kleineren Schlüssels in S + 176 400; die Höchstzahl 1
# schiebt den Beginn um eine Sekunde, der Beginn im Zustand ist die tatsächliche Laufsekunde.
func test_ac30_hoechstzahl_schiebt_beginn_um_eine_sekunde() -> void:
	var a: Aufbau = _bauen(1, 176400)
	var z: EreignisseZustand = a.haus.zustand()
	var w: int = z.quelle
	z.k = 6
	# Alle Häfen gesperrt: die erste Planung legt nichts an, Hafen 9 trägt (W, 5) als angekündigt.
	for h: int in FnWelt12.haefen():
		z.eintrag_setzen(_eintrag(100 + h, h, EreignisEintrag.AKTIV))
	z.eintrag_setzen(_eintrag(5, 9, EreignisEintrag.ANGEKUENDIGT))
	var beginn: Ereignis = Ereignis.new()
	beginn.art = Ereignisse.EREIGNIS_BEGINN
	beginn.zeit = a.start_s + 176400
	beginn.quelle = w
	beginn.nummer = 5
	assert_bool(a.kern.warteschlange().planen(beginn, 4, Fehlerzaehler.new())).is_true()
	var stub: ZwStub = ZwStub.new()
	a.haus.zufall_setzen(stub.zufall_wert)
	_laufen(a, 176400)
	assert_int(z.eintrag(5).zustand).is_equal(EreignisEintrag.ANGEKUENDIGT)
	assert_int(a.fn.aufrufe.size()).is_equal(0)
	assert_int(a.kern.fehler_wert()).is_greater_equal(1)
	var verschoben: Ereignis = _warte(a, Ereignisse.EREIGNIS_BEGINN, 5)
	assert_object(verschoben).is_not_null()
	assert_int(verschoben.zeit).is_equal(a.start_s + 176401)
	assert_int(verschoben.quelle).is_equal(w)
	_laufen(a, 1)
	assert_int(z.eintrag(5).zustand).is_equal(EreignisEintrag.AKTIV)
	assert_int(z.eintrag(5).beginn).is_equal(a.start_s + 176401)
	assert_int(a.fn.aufrufe.size()).is_equal(1)
	assert_int(a.fn.aufrufe[0].hafen).is_equal(9)
	assert_int(a.fn.aufrufe[0].faktor_pm).is_equal(550)
	assert_int(a.fn.aufrufe[0].dauer_s).is_equal(172800)
	var ende: Ereignis = _warte(a, Ereignisse.EREIGNIS_ENDE, 5)
	assert_object(ende).is_not_null()
	assert_int(ende.zeit).is_equal(a.start_s + 349201)
	assert_int(a.haus.fehlerzaehler()).is_equal(0)


# AC-30, zweiter Fall: `ereignis_planen` (k 5) läuft durch die Höchstzahl erst in S + 1; die Kette rückt nach.
func test_ac30_hoechstzahl_schiebt_planung_und_kette_rueckt_nach() -> void:
	var a: Aufbau = _bauen(1, 0)
	var z: EreignisseZustand = a.haus.zustand()
	var w: int = z.quelle
	z.k = 5
	_planung_auf_k_umstellen(a, 5)
	z.eintrag_setzen(_eintrag(2, 1, EreignisEintrag.ANGEKUENDIGT))
	z.eintrag_setzen(_eintrag(3, 2, EreignisEintrag.ANGEKUENDIGT))
	z.eintrag_setzen(_eintrag(4, 3, EreignisEintrag.ANGEKUENDIGT))
	var stub: ZwStub = ZwStub.new()
	stub.setzen(w, ART_PLANEN, 40, 2555591991)
	stub.setzen(w, ART_PLANEN, 41, 2555591991)
	stub.setzen(w, ART_PLANEN, 42, 1234567890)
	stub.setzen(w, ART_PLANEN, 43, 3000000000)
	stub.setzen(w, ART_PLANEN, 44, 3000000000)
	a.haus.zufall_setzen(stub.zufall_wert)
	_laufen(a, 2)
	var e: EreignisEintrag = z.eintrag(5)
	assert_object(e).is_not_null()
	assert_int(e.beginn).is_equal(a.start_s + 176401)
	assert_int(z.k).is_equal(6)
	assert_int(z.naechste_planung).is_equal(a.start_s + 103551)
	var folge: Ereignis = _warte(a, Ereignisse.EREIGNIS_PLANEN, 6)
	assert_object(folge).is_not_null()
	assert_int(folge.zeit).is_equal(a.start_s + 103551)
	var beginn: Ereignis = _warte(a, Ereignisse.EREIGNIS_BEGINN, 5)
	assert_object(beginn).is_not_null()
	assert_int(beginn.zeit).is_equal(a.start_s + 176401)
	assert_array(stub.indizes(w, ART_PLANEN)).is_equal([40, 41, 42, 43, 44])
	assert_int(a.kern.fehler_wert()).is_greater_equal(1)


# AC-31: k = 2^29 - 1 mit freiem Hafen über den echten Kern: Indizes 4 294 967 288 bis 292, Ereignis angelegt,
# keine weitere Planung, k bleibt, F + 1, Fehlerzähler des Kerns unberührt.
func test_ac31_k_grenze_im_echten_kern() -> void:
	var a: Aufbau = _bauen(0)
	var z: EreignisseZustand = a.haus.zustand()
	var w: int = z.quelle
	z.k = EreignisFormeln.K_MAX
	var indizes: Array[int] = []
	# Das Protokoll des ZW-Stub ist ein Vector3i und kürzt Indizes ab 2^31; der Test führt sein eigenes.
	var zufall: Callable = func(q: int, art: int, i: int) -> int:
		if q == w and art == ART_PLANEN:
			indizes.append(i)
		return ZwStub.rueckfall(q, art, i)
	a.haus.zufall_setzen(zufall)
	_laufen(a, 1)
	assert_array(indizes).is_equal([4294967288, 4294967289, 4294967290, 4294967291, 4294967292])
	assert_object(z.eintrag(EreignisFormeln.K_MAX)).is_not_null()
	assert_int(z.eintrag(EreignisFormeln.K_MAX).zustand).is_equal(EreignisEintrag.ANGEKUENDIGT)
	assert_int(z.k).is_equal(EreignisFormeln.K_MAX)
	assert_int(a.haus.fehlerzaehler()).is_equal(1)
	assert_int(a.kern.fehler_wert()).is_equal(0)
	assert_int(z.naechste_planung).is_equal(EreignisPlanung.KEINE_PLANUNG)
	assert_int(a.haus.geplante_ereignisse().size()).is_equal(1)
	for e: Ereignis in a.kern.warteschlange().eintraege_kopieren():
		assert_that(e.art).is_not_equal(Ereignisse.EREIGNIS_PLANEN)
	assert_object(_warte(a, Ereignisse.EREIGNIS_BEGINN, EreignisFormeln.K_MAX)).is_not_null()
