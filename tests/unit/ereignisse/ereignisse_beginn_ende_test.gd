## Prüft `ereignis_beginn`, `ereignis_ende` und das Aufräumen (Ereignisse Story 008; GDD AC-12, AC-14, AC-15, AC-16;
## Entscheidung TD 2026-12-14). Die Rechenlogik läuft ohne Kern; zwei Tests laufen über den echten Kern und den
## `FN-Double`. AC-B1 (Host-Verdrahtung) gehört der Lane H (Sprint 18, S18-05) und ist hier nicht Teil.
extends GdUnitTestSuite

const EV_R0_PFAD: String = "res://tests/fixtures/ereignisse/ev_r0.json"
const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const WELT_SEED: int = 20261214
const PHASEN: Dictionary = {&"ereignis_planen": 3, &"ereignis_beginn": 4, &"ereignis_ende": 4}
const S: int = 1794096000
const W: int = 8388608 + 4194304
const ART_PLANEN: int = 40
const HAEFEN_ZAHL: int = 12
const NACHLAUF_S: int = 259200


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


func _eintrag(kennung: int, hafen: int, zustand: int, beginn: int = S + 90000, dauer: int = 86400) -> EreignisEintrag:
	var e: EreignisEintrag = EreignisEintrag.new()
	e.kennung = kennung
	e.hafen = hafen
	e.anlass = &"hafenstreik"
	e.faktor = 550
	e.beginn = beginn
	e.dauer = dauer
	e.zustand = zustand
	return e


# Zustand nach AC-10: (W, 5) an Hafen 9, angekündigt, Beginn S + 176 400, Dauer 172 800.
func _nach_ac10() -> EreignisseZustand:
	var z: EreignisseZustand = EreignisseZustand.new()
	z.quelle = W
	z.k = 6
	z.eintrag_setzen(_eintrag(5, 9, EreignisEintrag.ANGEKUENDIGT, S + 176400, 172800))
	return z


# AC-14: Beginn setzt Aktiv, ruft Fracht genau einmal, plant das Ende zu jetzt + Dauer; F bleibt.
func test_ac14_beginn_setzt_aktiv_ruft_fracht_und_plant_ende() -> void:
	var z: EreignisseZustand = _nach_ac10()
	var fn: EvFnDouble = EvFnDouble.new()
	var f: Fehlerzaehler = Fehlerzaehler.new()
	var termine: Array[EreignisPlanung.Termin] = EreignisBeginnEnde.beginn(z, fn, 5, S + 176400, f)
	assert_int(z.eintrag(5).zustand).is_equal(EreignisEintrag.AKTIV)
	assert_int(z.eintrag(5).beginn).is_equal(S + 176400)
	assert_int(fn.aufrufe.size()).is_equal(1)
	assert_int(fn.aufrufe[0].hafen).is_equal(9)
	assert_int(fn.aufrufe[0].faktor_pm).is_equal(550)
	assert_int(fn.aufrufe[0].dauer_s).is_equal(172800)
	assert_int(termine.size()).is_equal(1)
	assert_that(termine[0].art).is_equal(Ereignisse.EREIGNIS_ENDE)
	assert_int(termine[0].zeit).is_equal(S + 349200)
	assert_int(termine[0].k).is_equal(5)
	assert_int(termine[0].quelle).is_equal(W)
	assert_int(f.wert).is_equal(0)


# Beginn läuft später als geplant: die tatsächliche Laufsekunde ist der Beginn, das Ende folgt ihr.
func test_beginn_nimmt_die_tatsaechliche_laufsekunde() -> void:
	var z: EreignisseZustand = _nach_ac10()
	var termine: Array[EreignisPlanung.Termin] = EreignisBeginnEnde.beginn(z, EvFnDouble.new(), 5, S + 176403, Fehlerzaehler.new())
	assert_int(z.eintrag(5).beginn).is_equal(S + 176403)
	assert_int(termine[0].zeit).is_equal(S + 176403 + 172800)


# AC-15: Fracht lehnt ab: Beendet, Dauer 0, Ende = Beginn, F + 1, kein Ende, Hafen frei, Aufräumen nach Nachlauf.
func test_ac15_ablehnung_beendet_sofort_und_zaehlt_f() -> void:
	var z: EreignisseZustand = _nach_ac10()
	var fn: EvFnDouble = EvFnDouble.new()
	fn.ablehnen = true
	var f: Fehlerzaehler = Fehlerzaehler.new()
	var termine: Array[EreignisPlanung.Termin] = EreignisBeginnEnde.beginn(z, fn, 5, S + 176400, f)
	var e: EreignisEintrag = z.eintrag(5)
	assert_int(e.zustand).is_equal(EreignisEintrag.BEENDET)
	assert_int(e.dauer).is_equal(0)
	assert_int(e.beginn).is_equal(S + 176400)
	assert_int(f.wert).is_equal(1)
	assert_int(termine.size()).is_equal(0)
	assert_int(fn.aufrufe.size()).is_equal(1)
	assert_int(_art_zaehlen(_geplant(z), Ereignisse.EREIGNIS_ENDE)).is_equal(0)
	# Hafen 9 ist bei der nächsten Planung frei: ein weiterer Aufruf von Fracht folgt nicht.
	assert_int(EreignisPlanung.freie_haefen(z, _haefen()).size()).is_equal(HAEFEN_ZAHL)
	assert_int(fn.aufrufe.size()).is_equal(1)
	# Bis S + 435 599 bleibt der Eintrag, die Planung ab S + 435 600 entfernt ihn.
	EreignisPlanung.aufraeumen(z, NACHLAUF_S, S + 435599)
	assert_object(z.eintrag(5)).is_not_null()
	EreignisPlanung.aufraeumen(z, NACHLAUF_S, S + 435600)
	assert_object(z.eintrag(5)).is_null()


# AC-16: Ende setzt Beendet, gibt den Hafen frei, ruft Fracht nicht; Entfernen bei ende + nachlauf_s.
func test_ac16_ende_gibt_hafen_frei_ohne_fracht_und_wird_aufgeraeumt() -> void:
	var z: EreignisseZustand = _nach_ac10()
	var fn: EvFnDouble = EvFnDouble.new()
	EreignisBeginnEnde.beginn(z, fn, 5, S + 176400, Fehlerzaehler.new())
	var aufrufe_vor: int = fn.aufrufe.size()
	var f: Fehlerzaehler = Fehlerzaehler.new()
	EreignisBeginnEnde.ende(z, 5, f)
	assert_int(z.eintrag(5).zustand).is_equal(EreignisEintrag.BEENDET)
	assert_int(f.wert).is_equal(0)
	assert_int(fn.aufrufe.size()).is_equal(aufrufe_vor)
	assert_bool(EreignisPlanung.freie_haefen(z, _haefen()).has(9)).is_true()
	EreignisPlanung.aufraeumen(z, NACHLAUF_S, S + 608399)
	assert_object(z.eintrag(5)).is_not_null()
	EreignisPlanung.aufraeumen(z, NACHLAUF_S, S + 608400)
	assert_object(z.eintrag(5)).is_null()


# AC-16, `nachlauf_s` 0: die nächste Planung entfernt das beendete Ereignis sofort.
func test_ac16_nachlauf_null_entfernt_bei_naechster_planung() -> void:
	var z: EreignisseZustand = _nach_ac10()
	EreignisBeginnEnde.beginn(z, EvFnDouble.new(), 5, S + 176400, Fehlerzaehler.new())
	EreignisBeginnEnde.ende(z, 5, Fehlerzaehler.new())
	EreignisPlanung.aufraeumen(z, 0, S + 349199)
	assert_object(z.eintrag(5)).is_not_null()
	EreignisPlanung.aufraeumen(z, 0, S + 349200)
	assert_object(z.eintrag(5)).is_null()


# Das Aufräumen entfernt nur Beendete; Angekündigte und Aktive bleiben, egal wie alt.
func test_aufraeumen_laesst_angekuendigte_und_aktive_stehen() -> void:
	var z: EreignisseZustand = EreignisseZustand.new()
	z.quelle = W
	z.eintrag_setzen(_eintrag(1, 1, EreignisEintrag.ANGEKUENDIGT, S, 10))
	z.eintrag_setzen(_eintrag(2, 2, EreignisEintrag.AKTIV, S, 10))
	z.eintrag_setzen(_eintrag(3, 3, EreignisEintrag.BEENDET, S, 10))
	EreignisPlanung.aufraeumen(z, 0, S + 1000000)
	assert_int(z.eintraege().size()).is_equal(2)
	assert_object(z.eintrag(3)).is_null()


# Die Planung räumt vor den Ziehungen auf: das alte Ereignis sperrt seinen Hafen dann nicht mehr und ist weg.
func test_planen_raeumt_vor_den_ziehungen_auf() -> void:
	var z: EreignisseZustand = EreignisseZustand.new()
	z.quelle = W
	z.k = 7
	for h: int in range(1, HAEFEN_ZAHL + 1):
		z.eintrag_setzen(_eintrag(100 + h, h, EreignisEintrag.BEENDET if h == 4 else EreignisEintrag.AKTIV, S - 1000000, 10))
	var stub: ZwStub = ZwStub.new()
	EreignisPlanung.planen(z, _regeln(), _haefen(), S, ART_PLANEN, stub.zufall_wert, Fehlerzaehler.new())
	assert_object(z.eintrag(104)).is_null()
	var neu: EreignisEintrag = z.eintrag(7)
	assert_object(neu).is_not_null()
	assert_int(neu.hafen).is_equal(4)


# AC-12: Ende und Planung in derselben Sekunde: nur Hafen 4 frei, das neue Ereignis liegt für jedes w_h dort;
# nach dem Ende ist Hafen 1 bei der nächsten Planung der einzige freie Hafen und wird gewählt.
func test_ac12_ende_und_planung_in_derselben_sekunde() -> void:
	for w_h: int in [0, 1, 123456789, 4294967295]:
		var z: EreignisseZustand = EreignisseZustand.new()
		z.quelle = W
		z.k = 20
		z.eintrag_setzen(_eintrag(1, 1, EreignisEintrag.AKTIV, S - 86400, 86400))
		for h: int in [2, 3, 5, 6, 7, 8, 9, 10, 11, 12]:
			z.eintrag_setzen(_eintrag(100 + h, h, EreignisEintrag.ANGEKUENDIGT, S + 500000, 86400))
		var stub: ZwStub = ZwStub.new()
		stub.setzen(W, ART_PLANEN, EreignisFormeln.index(20, 0), w_h)
		EreignisPlanung.planen(z, _regeln(), _haefen(), S, ART_PLANEN, stub.zufall_wert, Fehlerzaehler.new())
		assert_int(z.eintrag(20).hafen).is_equal(4)
		EreignisBeginnEnde.ende(z, 1, Fehlerzaehler.new())
		assert_int(z.eintrag(1).zustand).is_equal(EreignisEintrag.BEENDET)
		assert_array(EreignisPlanung.freie_haefen(z, _haefen())).is_equal([1])
		var stub2: ZwStub = ZwStub.new()
		stub2.setzen(W, ART_PLANEN, EreignisFormeln.index(21, 0), w_h)
		EreignisPlanung.planen(z, _regeln(), _haefen(), S + 43200, ART_PLANEN, stub2.zufall_wert, Fehlerzaehler.new())
		assert_int(z.eintrag(21).hafen).is_equal(1)


# Fehlaufrufe: unbekanntes k, falscher Zustand, fehlende Fracht. F steigt, der Zustand bleibt bzw. wird Beendet.
func test_fehlaufrufe_zaehlen_in_f() -> void:
	var z: EreignisseZustand = _nach_ac10()
	var f: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(EreignisBeginnEnde.beginn(z, EvFnDouble.new(), 99, S, f).size()).is_equal(0)
	assert_int(f.wert).is_equal(1)
	EreignisBeginnEnde.ende(z, 5, f)
	assert_int(f.wert).is_equal(2)
	assert_int(z.eintrag(5).zustand).is_equal(EreignisEintrag.ANGEKUENDIGT)
	EreignisBeginnEnde.beginn(z, null, 5, S + 176400, f)
	assert_int(f.wert).is_equal(3)
	assert_int(z.eintrag(5).zustand).is_equal(EreignisEintrag.BEENDET)
	assert_int(z.eintrag(5).dauer).is_equal(0)
	EreignisBeginnEnde.beginn(z, EvFnDouble.new(), 5, S + 176400, f)
	assert_int(f.wert).is_equal(4)


# --- echter Kern ---

class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: Ereignisse
	var fn: EvFnDouble
	var stub: ZwStub = ZwStub.new()
	var start_s: int = 0


func _bauen() -> Aufbau:
	var befund: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(REGELDATEN_PFAD), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.haus = Ereignisse.new(KernEinstellungen.new(), befund.ereignis_regeln)
	a.haus.haefen_setzen(FnWelt12.haefen())
	a.fn = EvFnDouble.new()
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, Regeldaten.new(1, null, PHASEN), null, KernEinstellungen.new())
	a.kern.ereignisplan_anmelden(&"ereignisse")
	a.kern.api_anmelden(&"fracht", &"FrachtApi", a.fn)
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle({&"ereignisse": a.haus}):
		a.kern.modul_registrieren(system)
	assert_bool(a.kern.starten()).is_true()
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 1
	g.welt_seed = WELT_SEED
	a.start_s = a.sz.uhr.jetzt_s()
	assert_int(a.kern.welt_gruenden(g)).is_greater_equal(0)
	return a


func _laufen(a: Aufbau, sekunden: int) -> void:
	var rest: int = sekunden
	while rest > 0:
		var schritt: int = mini(rest, 3600)
		a.sz.uhr.vorwaerts(schritt)
		rest -= schritt
		a.kern.zeit_pruefen()
		var n: int = 0
		while a.kern.arbeit_offen() and n < 10000:
			a.kern.bild()
			n += 1


# Zustand nach AC-10 im echten Kern: (W, 5) an Hafen 9, die Planung von k = 5 läuft in S.
func _ac10_im_kern(a: Aufbau) -> void:
	var w: int = a.haus.zustand().quelle
	a.haus.zustand().k = 5
	# Häfen 1 bis 3 sind angekündigt (wie in AC-10); ihr Beginn liegt weit hinter den geprüften Sekunden.
	for i: int in 3:
		a.haus.zustand().eintrag_setzen(_eintrag(2 + i, 1 + i, EreignisEintrag.ANGEKUENDIGT, a.start_s + 900000, 86400))
	# Der Stub gehört dem Aufbau: Die Planungen nach S laufen weiter über ihn.
	a.stub.setzen(w, ART_PLANEN, 40, 2555591991)
	a.stub.setzen(w, ART_PLANEN, 41, 2555591991)
	a.stub.setzen(w, ART_PLANEN, 42, 1234567890)
	a.stub.setzen(w, ART_PLANEN, 43, 3000000000)
	a.stub.setzen(w, ART_PLANEN, 44, 3000000000)
	a.haus.zufall_setzen(a.stub.zufall_wert)
	_laufen(a, 1)


func _warte_liste(a: Aufbau, art: StringName, nummer: int) -> Array[Ereignis]:
	var treffer: Array[Ereignis] = []
	for e: Ereignis in a.kern.warteschlange().eintraege_kopieren():
		if e.art == art and e.nummer == nummer:
			treffer.append(e)
	return treffer


# AC-14 im Kern und TD-Entscheidung: nach dem Beginn steht genau ein `ereignis_ende` (W, 5) in der Schlange und
# kein zweites `ereignis_beginn`; Fracht sieht genau einen Aufruf für Hafen 9.
func test_ac14_im_kern_nach_beginn_steht_genau_ein_ende_und_kein_zweiter_beginn() -> void:
	var a: Aufbau = _bauen()
	_ac10_im_kern(a)
	var w: int = a.haus.zustand().quelle
	assert_int(_warte_liste(a, Ereignisse.EREIGNIS_BEGINN, 5).size()).is_equal(1)
	assert_int(_warte_liste(a, Ereignisse.EREIGNIS_ENDE, 5).size()).is_equal(0)
	_laufen(a, 176400 - 2)
	assert_int(a.fn.aufrufe.size()).is_equal(0)
	_laufen(a, 1)
	var e: EreignisEintrag = a.haus.zustand().eintrag(5)
	assert_int(e.zustand).is_equal(EreignisEintrag.AKTIV)
	assert_int(e.beginn).is_equal(a.start_s + 176400)
	assert_int(a.fn.aufrufe.size()).is_equal(1)
	assert_int(a.fn.aufrufe[0].hafen).is_equal(9)
	assert_int(a.fn.aufrufe[0].faktor_pm).is_equal(550)
	assert_int(a.fn.aufrufe[0].dauer_s).is_equal(172800)
	var ende: Array[Ereignis] = _warte_liste(a, Ereignisse.EREIGNIS_ENDE, 5)
	assert_int(ende.size()).is_equal(1)
	assert_int(ende[0].zeit).is_equal(a.start_s + 349200)
	assert_int(ende[0].quelle).is_equal(w)
	assert_int(_warte_liste(a, Ereignisse.EREIGNIS_BEGINN, 5).size()).is_equal(0)
	assert_int(a.haus.fehlerzaehler()).is_equal(0)
	assert_int(a.kern.fehler_wert()).is_equal(0)


# AC-16 im Kern: das Ende läuft ohne Fracht-Aufruf, danach liefert das System nichts mehr für k = 5.
func test_ac16_im_kern_ende_laeuft_ohne_fracht_und_danach_nichts_mehr() -> void:
	var a: Aufbau = _bauen()
	_ac10_im_kern(a)
	_laufen(a, 176400 - 1)
	# Andere Ereignisse (k = 6 beginnt in S + 279 950) rufen Fracht weiter; das Ende von (W, 5) tut es nicht.
	assert_int(_aufrufe_hafen(a, 9)).is_equal(1)
	_laufen(a, 172800)
	assert_int(a.haus.zustand().eintrag(5).zustand).is_equal(EreignisEintrag.BEENDET)
	assert_int(_aufrufe_hafen(a, 9)).is_equal(1)
	assert_int(_warte_liste(a, Ereignisse.EREIGNIS_ENDE, 5).size()).is_equal(0)
	assert_int(_warte_liste(a, Ereignisse.EREIGNIS_BEGINN, 5).size()).is_equal(0)
	for e: Ereignis in a.haus.geplante_ereignisse():
		assert_bool(e.nummer == 5 and e.art != Ereignisse.EREIGNIS_PLANEN).is_false()
	assert_int(a.haus.fehlerzaehler()).is_equal(0)
	assert_int(a.kern.fehler_wert()).is_equal(0)


# AC-15 im Kern: Fracht lehnt ab; F + 1, Beendet mit Dauer 0, kein Ende in der Schlange.
func test_ac15_im_kern_ablehnung_plant_kein_ende() -> void:
	var a: Aufbau = _bauen()
	a.fn.ablehnen = true
	_ac10_im_kern(a)
	_laufen(a, 176400 - 1)
	var e: EreignisEintrag = a.haus.zustand().eintrag(5)
	assert_int(e.zustand).is_equal(EreignisEintrag.BEENDET)
	assert_int(e.dauer).is_equal(0)
	assert_int(e.beginn).is_equal(a.start_s + 176400)
	assert_int(a.haus.fehlerzaehler()).is_equal(1)
	assert_int(a.kern.fehler_wert()).is_equal(0)
	assert_int(_warte_liste(a, Ereignisse.EREIGNIS_ENDE, 5).size()).is_equal(0)
	assert_int(a.fn.aufrufe.size()).is_equal(1)


func _geplant(z: EreignisseZustand) -> Array[Ereignis]:
	var haus: Ereignisse = Ereignisse.new(KernEinstellungen.new(), null)
	haus._zustand = z
	return haus.geplante_ereignisse()


func _art_zaehlen(liste: Array[Ereignis], art: StringName) -> int:
	var n: int = 0
	for e: Ereignis in liste:
		if e.art == art:
			n += 1
	return n


func _aufrufe_hafen(a: Aufbau, hafen: int) -> int:
	var n: int = 0
	for aufruf: EvFnDouble.Aufruf in a.fn.aufrufe:
		if aufruf.hafen == hafen:
			n += 1
	return n
