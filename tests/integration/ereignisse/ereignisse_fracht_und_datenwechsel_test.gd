## Ereignisse (klein) Story 013: Integration mit echter Fracht und geänderten Daten (GDD AC-29, AC-32, AC-33).
## Echte [Fracht] und echte [Ereignisse] laufen im [EreignisLauf]; der Test reiht die Termine nach jedem Schritt ein
## (wie der Host) und ersetzt nur die Ziehwerte durch `ZW-Stub`. Der "Ladeweg" der Fälle AC-32 und AC-33 ist der
## Abschnitt `ereignisse` (schreiben, in ein Modul mit anderen Regel- bzw. Weltdaten lesen); der Kern-Ladeweg selbst
## gehört Simulationskern Story 041 und ist dort belegt.
extends GdUnitTestSuite

const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const T0: int = 1794096000 - (1794096000 % 86400)
const W: int = 4711
const PHASE_PLANEN: int = 3
const PHASE_BEGINN_ENDE: int = 4
const PHASE_WANDEL: int = 5
const PHASE_ENTSTEHT: int = 10
const ART_PLANEN: int = 40
const HAMBURG: int = 1


## Gemeinsames Protokoll der Reihenfolge, in der Ereignisse und Fracht laufen.
class Protokoll extends RefCounted:
	var ablauf: Array[String] = []
	var aufkommen_bei_entsteht: int = -1
	var faktor_bei_entsteht: int = -1
	var aufkommen_nach_wandel: int = -1


class SpyFracht extends Fracht:
	var protokoll: Protokoll

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		if ereignis.art == Fracht.EREIGNIS_NACHFRAGE_WANDEL:
			super.ereignis_behandeln(ereignis)
			protokoll.ablauf.append("wandel")
			protokoll.aufkommen_nach_wandel = zustand().aufkommen(HAMBURG)
			return
		if ereignis.art == Fracht.EREIGNIS_FRACHT_ENTSTEHT and ereignis.quelle == HAMBURG:
			protokoll.ablauf.append("entsteht")
			protokoll.aufkommen_bei_entsteht = zustand().aufkommen(HAMBURG)
			protokoll.faktor_bei_entsteht = NachfrageFaktor.faktor(zustand(), HAMBURG, ereignis.zeit)
		super.ereignis_behandeln(ereignis)


class SpyEreignisse extends Ereignisse:
	var protokoll: Protokoll

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		super.ereignis_behandeln(ereignis)
		if ereignis.art == Ereignisse.EREIGNIS_BEGINN:
			protokoll.ablauf.append("beginn")


## Register, dessen Laufzeit die Spielzeit des Laufs ist.
class ZeitRegister extends LesesichtRegister:
	var spielzeit: Spielzeit

	func laufzeit_s() -> int:
		return spielzeit.sekunden()


class Aufbau extends RefCounted:
	var fracht: SpyFracht
	var haus: SpyEreignisse
	var schlange: EreignisWarteschlange
	var fehler: Fehlerzaehler
	var lauf: EreignisLauf
	var stub: ZwStub
	var protokoll: Protokoll
	var gesehen: Dictionary = {}


func _regeln(aendern: bool = false) -> EreignisRegeln:
	var text: String = FileAccess.get_file_as_string(REGELDATEN_PFAD)
	if aendern:
		var roh: Dictionary = JSON.parse_string(text) as Dictionary
		var e: Dictionary = roh["ereignisse"] as Dictionary
		e["ereignis_takt_s"] = "43200"
		var neu: Array = []
		for a: Variant in e["anlaesse"] as Array:
			if (a as Dictionary)["schluessel"] != "hafenstreik":
				neu.append(a)
		e["anlaesse"] = neu
		e.erase("abdruck")
		e["abdruck"] = Abdruck.rechnen(e)
		text = JSON.stringify(roh)
	var befund: LadeBefund = RegeldatenLader.new().laden(text, "", "", "")
	assert_bool(befund.ist_gueltig()).override_failure_message("Regeldaten laden: ungueltig").is_true()
	return befund.ereignis_regeln


func _bauen(regeln: EreignisRegeln, haefen: Array[int], fracht_leer: bool) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.protokoll = Protokoll.new()
	a.fehler = Fehlerzaehler.new()
	a.schlange = EreignisWarteschlange.new()
	a.stub = ZwStub.new()
	var zeit: Spielzeit = Spielzeit.new(T0)
	var register: ZeitRegister = ZeitRegister.new()
	register.spielzeit = zeit
	a.fracht = SpyFracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	a.fracht.protokoll = a.protokoll
	a.fracht.zufall_setzen(a.stub.zufall_wert)
	if fracht_leer:
		# Weltdaten ohne Hafen 12: Fracht kennt nur die Häfen 1 bis 11.
		a.fracht.lesesichten_setzen(register)
		for h: int in haefen:
			a.fracht.zustand().aufkommen_setzen(h, 100)
			a.fracht.zustand().anziehung_setzen(h, 100)
	else:
		var regionen: Dictionary[int, int] = {}
		for h: int in FnWelt12.haefen():
			regionen[h] = FnWelt12.region(h)
		a.fracht.regionen_setzen(regionen)
		a.fracht.startzustand_anlegen(Gruendung.new(), register)
	a.haus = SpyEreignisse.new(KernEinstellungen.new(), regeln)
	a.haus.protokoll = a.protokoll
	var angebot: Dictionary = {ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): a.fracht.api()}
	a.haus.apis_verdrahten(ApiRegister.new(&"ereignisse", angebot))
	a.haus.haefen_setzen(haefen)
	a.haus.zufall_setzen(a.stub.zufall_wert)
	a.haus.zustand().quelle = W
	var systeme: Array[Fachsystem] = [a.fracht, a.haus]
	a.lauf = EreignisLauf.new(a.schlange, zeit, a.fehler, systeme, 7000)
	return a


func _einreihen(a: Aufbau) -> void:
	for e: Ereignis in a.haus.geplante_ereignisse():
		var schluessel: String = "%s/%d/%d" % [e.art, e.nummer, e.zeit]
		if a.gesehen.has(schluessel):
			continue
		a.gesehen[schluessel] = true
		var phase: int = PHASE_PLANEN if e.art == Ereignisse.EREIGNIS_PLANEN else PHASE_BEGINN_ENDE
		assert_bool(a.lauf.ereignis_planen(e, phase)).is_true()


func _laufen(a: Aufbau, bis: int) -> void:
	_einreihen(a)
	while a.lauf.schritt(bis) != EreignisLauf.SCHRITT_NICHTS:
		_einreihen(a)


func _eintrag(kennung: int, hafen: int, anlass: StringName, faktor: int, beginn: int, dauer: int) -> EreignisEintrag:
	var e: EreignisEintrag = EreignisEintrag.new()
	e.kennung = kennung
	e.hafen = hafen
	e.anlass = anlass
	e.faktor = faktor
	e.beginn = beginn
	e.dauer = dauer
	e.zustand = EreignisEintrag.ANGEKUENDIGT
	return e


# Schreibt den Abschnitt von [param von] und liest ihn in [param nach] (anderes Regel- oder Weltdatenbündel).
func _uebertragen(von: Ereignisse, nach: Ereignisse) -> void:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = von.schluessel()
	s.version = von.version()
	von.abschnitt_schreiben(s)
	assert_bool(nach.abschnitt_lesen(AbschnittLeser.new(s.werte()), s.version)).is_true()


# AC-29: Phase 4, 5, 10 in der Sekunde um 00:00; f = 1600 auf dem Aufkommen nach dem Wachstum; ab T + 86 400 f = 1000.
func test_ac29_beginn_wandel_entsteht_in_einer_sekunde_mit_f_1600() -> void:
	var a: Aufbau = _bauen(_regeln(), FnWelt12.haefen(), false)
	a.haus.zustand().eintrag_setzen(_eintrag(0, HAMBURG, &"ernte", 1600, T0, 86400))
	a.haus.zustand().k = 1
	a.haus.zustand().naechste_planung = EreignisPlanung.KEINE_PLANUNG
	a.fracht.wandel_planen(T0)
	a.fracht.entsteht_planen(HAMBURG, T0)
	var aufkommen_vor: int = a.fracht.zustand().aufkommen(HAMBURG)
	# Fracht reiht der Test nur für Hamburg ein: Wandel (Phase 5) und Entsteht (Phase 10), dazu Ereignisse in Phase 4.
	for e: Ereignis in a.fracht.geplante_ereignisse():
		if e.art == Fracht.EREIGNIS_NACHFRAGE_WANDEL:
			assert_bool(a.lauf.ereignis_planen(e, PHASE_WANDEL)).is_true()
		elif e.quelle == HAMBURG:
			assert_bool(a.lauf.ereignis_planen(e, PHASE_ENTSTEHT)).is_true()
	a.gesehen["ereignis_planen"] = true
	var beginn: Ereignis = a.haus.geplante_ereignisse()[0]
	assert_str(String(beginn.art)).is_equal(String(Ereignisse.EREIGNIS_BEGINN))
	assert_int(beginn.zeit).is_equal(T0)
	assert_bool(a.lauf.ereignis_planen(beginn, PHASE_BEGINN_ENDE)).is_true()
	a.gesehen["%s/%d/%d" % [beginn.art, beginn.nummer, beginn.zeit]] = true
	while a.lauf.schritt(T0) != EreignisLauf.SCHRITT_NICHTS:
		pass
	assert_array(a.protokoll.ablauf).is_equal(["beginn", "wandel", "entsteht"])
	assert_int(a.protokoll.faktor_bei_entsteht).is_equal(1600)
	assert_int(a.protokoll.aufkommen_bei_entsteht).is_equal(a.protokoll.aufkommen_nach_wandel)
	assert_int(a.protokoll.aufkommen_bei_entsteht).is_greater_equal(aufkommen_vor)
	assert_int(NachfrageFaktor.auf_eff(a.fracht.zustand(), HAMBURG, T0, Fehlerzaehler.new())) \
			.is_equal(Festkomma.rund_div(a.protokoll.aufkommen_bei_entsteht * 1600, 1000, Fehlerzaehler.new()))
	assert_int(NachfrageFaktor.faktor(a.fracht.zustand(), HAMBURG, T0 + 86399)).is_equal(1600)
	assert_int(NachfrageFaktor.faktor(a.fracht.zustand(), HAMBURG, T0 + 86400)).is_equal(1000)
	assert_int(a.haus.fehlerzaehler()).is_equal(0)
	# Das Ende steht als Termin bei T + 86 400; Ereignisse ruft dafür Fracht nicht.
	var ende: Ereignis = a.haus.geplante_ereignisse()[0]
	assert_str(String(ende.art)).is_equal(String(Ereignisse.EREIGNIS_ENDE))
	assert_int(ende.zeit).is_equal(T0 + 86400)


# AC-32: Regeldaten ohne `hafenstreik`, Takt 43 200: Lesesicht nennt die Flaute, Beginn setzt 550 für 172 800 s,
# die Planung läuft bei S + 103 550, die folgende liegt bei S + 155 325.
func test_ac32_andere_regeldaten_anlass_fehlt_und_anderer_takt() -> void:
	var s: int = T0
	var alt: Ereignisse = Ereignisse.new(KernEinstellungen.new(), _regeln())
	alt.zustand().quelle = W
	alt.zustand().k = 6
	alt.zustand().naechste_planung = s + 103550
	alt.zustand().eintrag_setzen(_eintrag(5, 9, &"hafenstreik", 550, s + 176400, 172800))
	var a: Aufbau = _bauen(_regeln(true), FnWelt12.haefen(), false)
	_uebertragen(alt, a.haus)
	assert_int(a.haus.zustand().naechste_planung).is_equal(s + 103550)
	a.stub.setzen(W, ART_PLANEN, EreignisFormeln.index(6, 4), 3000000000)
	var sicht: EreignisseLesesicht.EreignisSicht = a.haus.lesesicht(s).ereignis_je_hafen(9)
	assert_object(sicht).is_not_null()
	assert_int(sicht.kennung).is_equal(5)
	assert_str(sicht.anlass_key).is_equal("ereignis.richtung.flaute")
	_laufen(a, s + 176400)
	var f: FrachtZustand = a.fracht.zustand()
	assert_int(f.faktor_pm(9)).is_equal(550)
	assert_int(f.faktor_ende_s(9)).is_equal(s + 176400 + 172800)
	assert_int(a.haus.zustand().k).is_greater_equal(8)
	assert_int(a.stub.indizes(W, ART_PLANEN).size()).is_greater_equal(5)
	assert_int(a.haus.zustand().eintrag(5).zustand).is_equal(EreignisEintrag.AKTIV)
	# Die erste Planung lief bei S + 103 550 (k = 6 gezogen), die folgende bei S + 155 325 (k = 7).
	assert_bool(a.gesehen.has("%s/%d/%d" % [Ereignisse.EREIGNIS_PLANEN, 7, s + 155325])).is_true()


# AC-33: Angekündigtes Ereignis an Hafen 12, Weltdaten ohne Hafen 12: n_f = 11, Fracht lehnt den Beginn ab,
# das Ereignis ist Beendet, F steigt um 1, kein `ereignis_ende` ist geplant.
func test_ac33_hafen_unbekannt_fracht_lehnt_ab() -> void:
	var haefen: Array[int] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]
	var s: int = T0
	var a: Aufbau = _bauen(_regeln(), haefen, true)
	var alt: Ereignisse = Ereignisse.new(KernEinstellungen.new(), _regeln())
	alt.zustand().quelle = W
	alt.zustand().k = 3
	alt.zustand().naechste_planung = s + 100
	alt.zustand().eintrag_setzen(_eintrag(2, 12, &"ernte", 1500, s + 5000, 86400))
	_uebertragen(alt, a.haus)
	assert_int(EreignisPlanung.freie_haefen(a.haus.zustand(), haefen).size()).is_equal(11)
	_laufen(a, s + 5000)
	assert_int(a.haus.zustand().eintrag(3).hafen).is_between(1, 11)
	var e: EreignisEintrag = a.haus.zustand().eintrag(2)
	assert_int(e.zustand).is_equal(EreignisEintrag.BEENDET)
	assert_int(e.dauer).is_equal(0)
	assert_int(a.haus.fehlerzaehler()).is_equal(1)
	assert_int(a.fehler.wert).is_equal(0)
	for t: Ereignis in a.haus.geplante_ereignisse():
		assert_str(String(t.art)).is_not_equal(String(Ereignisse.EREIGNIS_ENDE))
	assert_bool(a.fracht.zustand().faktor_haefen().has(12)).is_false()
