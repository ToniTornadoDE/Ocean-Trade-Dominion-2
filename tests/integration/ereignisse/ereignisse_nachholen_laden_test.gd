## Ereignisse (klein) Story 015: Nachholen und Spielstand laden (GDD AC-27, AC-28; Regel 12, Edge Cases "Nachholen"
## und "Spielstand laden"). Echte [Ereignisse] und echte [Fracht] laufen im [EreignisLauf]; der Test reiht die Termine
## nach jedem Ereignis ein (wie der Host). Das Nachholen ist die echte [Nachholen]-Maschine in Scheiben.
## Der "Spielstand" besteht aus den Abschnitten `ereignisse` und `fracht` (Schreiben, Lesen in eine frische Instanz)
## und einer Kopie des Terminkalenders (`EreignisWarteschlange.eintraege_kopieren`); der Kern-Ladeweg selbst gehört
## Simulationskern 041/049. Die Folge der drei Ereignisarten nimmt ein Spy in `ereignis_behandeln` auf, nicht der
## [Ereignisstrom] (dessen Einträge belegt Story 009, AC-21).
extends GdUnitTestSuite

const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const T0: int = 1794096000 - (1794096000 % 86400)
const S: int = T0
const Z_S: int = T0 + 86400
const TAGE_14_S: int = 14 * 86400
const SPEICHERN_S: int = S + 200000
const ENDE_28_S: int = S + 1209600
const ART_PLANEN: int = 40
const W: int = 4711
const PHASE_PLANEN: int = 3
const PHASE_BEGINN_ENDE: int = 4
const JE_EREIGNIS_US: int = 100
const NACHLAUF_S: int = 259200


## Hält die Folge `art/nummer/zeit` der Ereignisse, die das System behandelt hat.
class SpyEreignisse extends Ereignisse:
	var folge: Array[String] = []

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		super.ereignis_behandeln(ereignis)
		folge.append("%s/%d/%d" % [ereignis.art, ereignis.nummer, ereignis.zeit])


## Register, dessen Laufzeit die Spielzeit des Laufs ist.
class ZeitRegister extends LesesichtRegister:
	var spielzeit: Spielzeit

	func laufzeit_s() -> int:
		return spielzeit.sekunden()


class Aufbau extends RefCounted:
	var fracht: Fracht
	var haus: SpyEreignisse
	var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var lauf: EreignisLauf
	var stub: ZwStub = ZwStub.new()
	var zeit: Spielzeit
	var register: ZeitRegister
	var gesehen: Dictionary = {}


func _regeln() -> EreignisRegeln:
	var befund: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(REGELDATEN_PFAD), "", "", "")
	assert_bool(befund.ist_gueltig()).override_failure_message("Regeldaten laden: ungueltig").is_true()
	return befund.ereignis_regeln


# Bauen ohne Zustand; [param start_s] ist die Spielzeit des Laufs.
func _bauen(start_s: int) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.zeit = Spielzeit.new(start_s)
	a.register = ZeitRegister.new()
	a.register.spielzeit = a.zeit
	a.fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	a.fracht.zufall_setzen(a.stub.zufall_wert)
	a.fracht.zufall_rein_setzen(a.stub.zufall_wert)
	var regionen: Dictionary[int, int] = {}
	for h: int in FnWelt12.haefen():
		regionen[h] = FnWelt12.region(h)
	a.fracht.regionen_setzen(regionen)
	a.haus = SpyEreignisse.new(KernEinstellungen.new(), _regeln())
	var angebot: Dictionary = {ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): a.fracht.api()}
	a.haus.apis_verdrahten(ApiRegister.new(&"ereignisse", angebot))
	a.haus.haefen_setzen(FnWelt12.haefen())
	a.haus.zufall_setzen(a.stub.zufall_wert)
	var systeme: Array[Fachsystem] = [a.fracht, a.haus]
	a.lauf = EreignisLauf.new(a.schlange, a.zeit, a.fehler, systeme, 7000)
	return a


# Frischer Weltplan in S: Gründung der Fracht und der Ereignisse, erste Planung in S.
func _gegruendet() -> Aufbau:
	var a: Aufbau = _bauen(S)
	a.fracht.startzustand_anlegen(Gruendung.new(), a.register)
	a.haus.startzustand_anlegen(Gruendung.new(), a.register)
	a.haus.zustand().quelle = W
	_einreihen(a)
	return a


func _einreihen(a: Aufbau) -> void:
	for e: Ereignis in a.haus.geplante_ereignisse():
		var schluessel: String = "%s/%d/%d" % [e.art, e.nummer, e.zeit]
		if a.gesehen.has(schluessel):
			continue
		a.gesehen[schluessel] = true
		var phase: int = PHASE_PLANEN if e.art == Ereignisse.EREIGNIS_PLANEN else PHASE_BEGINN_ENDE
		assert_bool(a.lauf.ereignis_planen(e, phase)).is_true()


# Live: Sekunde für Sekunde bis [param bis_s]; nach jedem Ereignis wird eingereiht.
func _live(a: Aufbau, bis_s: int) -> void:
	for t: int in range(a.zeit.sekunden() + 1, bis_s + 1):
		if a.lauf.bis(t) > 0:
			_einreihen(a)
	assert_int(a.zeit.sekunden()).is_equal(bis_s)


# Nachholen in einem Auftrag bis [param bis_s], in Scheiben zu [param je_scheibe] Ereignissen.
func _nachholen(a: Aufbau, bis_s: int, je_scheibe: int) -> void:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	sz.scheibe.zuwachs_setzen(0, JE_EREIGNIS_US)
	sz.scheibe.budget_setzen(je_scheibe * JE_EREIGNIS_US)
	var kz: KernZustand = KernZustand.new(KernStatus.new())
	kz.geladen()
	var melden: Callable = func(_zeit_s: int) -> void:
		sz.scheibe.ereignis_melden(1)
		_einreihen(a)
	var nach: Nachholen = Nachholen.new(a.lauf, a.zeit, sz.scheibe, kz, KernEinstellungen.new(),
			[] as Array[Invariante], null, melden)
	assert_bool(nach.starten(bis_s)).is_true()
	var scheiben: int = 0
	while nach.laeuft() and scheiben < 1000000:
		nach.scheibe_rechnen()
		scheiben += 1
	assert_bool(nach.laeuft()).is_false()
	assert_int(a.zeit.sekunden()).is_equal(bis_s)


func _abschnitt(system: Fachsystem) -> AbschnittSchreiber:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = system.schluessel()
	s.version = system.version()
	system.abschnitt_schreiben(s)
	return s


# P: Prüfsumme über die Abschnitte `ereignisse` und `fracht`.
func _summe(a: Aufbau) -> String:
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(
			[_abschnitt(a.haus), _abschnitt(a.fracht)] as Array[AbschnittSchreiber])
	assert_bool(e.ok).is_true()
	return e.als_text()


func _werte(a: Aufbau) -> Array:
	return _abschnitt(a.haus).werte()


# Weltplan nach AC-10: k = 5, drei angekündigte Ereignisse an den Häfen 1 bis 3, Ziehungen aus dem GDD.
func _nach_ac10() -> Aufbau:
	var a: Aufbau = _bauen(S)
	a.fracht.startzustand_anlegen(Gruendung.new(), a.register)
	a.haus.startzustand_anlegen(Gruendung.new(), a.register)
	var z: EreignisseZustand = a.haus.zustand()
	z.quelle = W
	z.k = 5
	for i: int in 3:
		var e: EreignisEintrag = EreignisEintrag.new()
		e.kennung = 2 + i
		e.hafen = 1 + i
		e.anlass = &"ernte"
		e.faktor = 1500
		e.beginn = S + 900000
		e.dauer = 86400
		e.zustand = EreignisEintrag.ANGEKUENDIGT
		z.eintrag_setzen(e)
	var w: int = z.quelle
	a.stub.setzen(w, ART_PLANEN, 40, 2555591991)
	a.stub.setzen(w, ART_PLANEN, 41, 2555591991)
	a.stub.setzen(w, ART_PLANEN, 42, 1234567890)
	a.stub.setzen(w, ART_PLANEN, 43, 3000000000)
	a.stub.setzen(w, ART_PLANEN, 44, 3000000000)
	_einreihen(a)
	return a


# Zeit des eingereihten Termins; -1, wenn er fehlt.
func _termin_zeit(a: Aufbau, art: StringName, nummer: int) -> int:
	for e: Ereignis in a.schlange.eintraege_kopieren():
		if e.art == art and e.nummer == nummer:
			return e.zeit
	return -1


# AC-27: Nachholen von Z in einem Aufruf (Scheiben zu 25 Ereignissen) gleich Sekunde für Sekunde.
func test_ac27_nachholen_14_tage_gleicht_live() -> void:
	var live: Aufbau = _gegruendet()
	_live(live, Z_S)
	var nach: Aufbau = _gegruendet()
	_live(nach, Z_S)
	assert_str(_summe(nach)).is_equal(_summe(live))
	var folge_z: int = live.haus.folge.size()
	_live(live, Z_S + TAGE_14_S)
	_nachholen(nach, Z_S + TAGE_14_S, 25)
	assert_int(live.fehler.wert).is_equal(0)
	assert_int(nach.fehler.wert).is_equal(0)
	# Nicht leer: in 14 Tagen laufen alle drei Arten.
	var arten: Dictionary = {}
	for eintrag: String in live.haus.folge.slice(folge_z):
		arten[eintrag.get_slice("/", 0)] = true
	assert_int(arten.size()).is_equal(3)
	assert_array(nach.haus.folge).is_equal(live.haus.folge)
	assert_array(_werte(nach)).is_equal(_werte(live))
	assert_str(_summe(nach)).is_equal(_summe(live))
	# Die Lesesicht nennt nur angekündigte, aktive und noch nicht verfallene beendete Ereignisse.
	var jetzt: int = Z_S + TAGE_14_S
	var sichten: Array[EreignisseLesesicht.EreignisSicht] = nach.haus.lesesicht(jetzt).ereignisse()
	assert_int(sichten.size()).is_greater(0)
	for sicht: EreignisseLesesicht.EreignisSicht in sichten:
		if sicht.zustand == EreignisEintrag.BEENDET:
			assert_int(sicht.ende + NACHLAUF_S).is_greater(jetzt)


# AC-27: Die Scheibengröße ändert das Ergebnis nicht.
func test_ac27_scheibengroesse_aendert_nichts() -> void:
	var gross: Aufbau = _gegruendet()
	_nachholen(gross, Z_S + TAGE_14_S, 1_000_000)
	var klein: Aufbau = _gegruendet()
	_nachholen(klein, Z_S + TAGE_14_S, 1)
	assert_array(klein.haus.folge).is_equal(gross.haus.folge)
	assert_str(_summe(klein)).is_equal(_summe(gross))


# AC-28: Speichern in S + 200 000, Laden in eine frische Instanz, Weiterrechnen bis S + 1 209 600.
func test_ac28_laden_in_frische_instanz_gleicht_ununterbrochenem_lauf() -> void:
	var ganz: Aufbau = _nach_ac10()
	_live(ganz, ENDE_28_S)
	var alt: Aufbau = _nach_ac10()
	_live(alt, SPEICHERN_S)
	var z: EreignisseZustand = alt.haus.zustand()
	assert_int(z.eintrag(5).zustand).is_equal(EreignisEintrag.AKTIV)
	assert_int(z.eintrag(6).zustand).is_equal(EreignisEintrag.ANGEKUENDIGT)
	var k_vorher: int = z.k
	var planung_vorher: int = z.naechste_planung
	var f_vorher: int = alt.haus.fehlerzaehler()
	var liste_vorher: Array = _werte(alt)
	# Spielstand: Abschnitte und Terminkalender.
	var ereignisse_abschnitt: AbschnittSchreiber = _abschnitt(alt.haus)
	var fracht_abschnitt: AbschnittSchreiber = _abschnitt(alt.fracht)
	var kalender: Array[Ereignis] = alt.schlange.eintraege_kopieren()
	# Frische Instanz mit gleicher Tabelle der Ziehungen.
	var neu: Aufbau = _bauen(SPEICHERN_S)
	neu.stub.setzen(z.quelle, ART_PLANEN, 40, 2555591991)
	neu.stub.setzen(z.quelle, ART_PLANEN, 41, 2555591991)
	neu.stub.setzen(z.quelle, ART_PLANEN, 42, 1234567890)
	neu.stub.setzen(z.quelle, ART_PLANEN, 43, 3000000000)
	neu.stub.setzen(z.quelle, ART_PLANEN, 44, 3000000000)
	assert_bool(neu.haus.abschnitt_lesen(AbschnittLeser.new(ereignisse_abschnitt.werte()),
			ereignisse_abschnitt.version)).is_true()
	assert_bool(neu.fracht.abschnitt_lesen(AbschnittLeser.new(fracht_abschnitt.werte()),
			fracht_abschnitt.version)).is_true()
	neu.fracht.nach_laden_ableiten(neu.register)
	neu.haus.nach_laden_ableiten(neu.register)
	for e: Ereignis in kalender:
		var phase: int = PHASE_PLANEN if e.art == Ereignisse.EREIGNIS_PLANEN else PHASE_BEGINN_ENDE
		neu.gesehen["%s/%d/%d" % [e.art, e.nummer, e.zeit]] = true
		assert_bool(neu.lauf.ereignis_planen(EreignisWarteschlange.ereignis_kopieren(e), phase)).is_true()
	_einreihen(neu)
	# Vor dem Weiterrechnen: k, Liste, F und nächste Planung gleich; der Terminkalender trägt beide Termine.
	assert_int(neu.haus.zustand().k).is_equal(k_vorher)
	assert_int(neu.haus.zustand().naechste_planung).is_equal(planung_vorher)
	assert_int(neu.haus.fehlerzaehler()).is_equal(f_vorher)
	assert_array(_werte(neu)).is_equal(liste_vorher)
	assert_int(_termin_zeit(neu, Ereignisse.EREIGNIS_ENDE, 5)).is_equal(S + 349200)
	assert_int(_termin_zeit(neu, Ereignisse.EREIGNIS_BEGINN, 6)).is_equal(S + 279950)
	assert_int(_termin_zeit(neu, Ereignisse.EREIGNIS_PLANEN, z.k)).is_equal(planung_vorher)
	# Weiterrechnen: P am Ende gleich dem ununterbrochenen Lauf.
	_live(neu, ENDE_28_S)
	assert_int(neu.fehler.wert).is_equal(0)
	assert_int(ganz.fehler.wert).is_equal(0)
	assert_int(neu.haus.zustand().k).is_greater(k_vorher)
	assert_int(neu.haus.zustand().k).is_equal(ganz.haus.zustand().k)
	assert_int(neu.haus.zustand().naechste_planung).is_equal(ganz.haus.zustand().naechste_planung)
	assert_int(neu.haus.fehlerzaehler()).is_equal(ganz.haus.fehlerzaehler())
	assert_array(_werte(neu)).is_equal(_werte(ganz))
	assert_str(_summe(neu)).is_equal(_summe(ganz))
