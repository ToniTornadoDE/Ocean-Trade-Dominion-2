## Lesesicht `investitionen` mit den echten Systemen (Investitionen Story 010; GDD Regel 19, AC-18, AC-26; Wirtschaft Regel 13):
## Die Deckung der KI (Besitzer 2) kommt aus der Wirtschafts-Lesesicht und gleicht `kauf_pruefen`; `kauf_vorpruefen` ist wirkungsfrei,
## und ein unbekannter Hafen scheitert danach im Kommando am echten Engpass mit `hafen_unbekannt`.
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")

const T_W: int = Szenario.T_W
const KLASSE_K: int = Szenario.KLASSE_K

## Der gebaute Aufbau mit den echten Systemen.
class Aufbau:
	extends RefCounted
	var spielzeit: Spielzeit
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var wirtschaft: Wirtschaft
	var schiffe: SchiffeSystem
	var netz: Liniennetz
	var huelle: Investitionen
	var register: LesesichtRegister
	var lauf: EreignisLauf
	var log: KommandoLog = KommandoLog.new()
	var dienst: KommandoDienst
	var entschieden: Array[PruefErgebnis] = []

	func entschieden_merken(e: PruefErgebnis) -> void:
		entschieden.append(e)

	## Löst die Verbindung des Dienstes, damit Aufbau und Dienst sich nicht gegenseitig halten.
	func trennen() -> void:
		if dienst.kommando_entschieden.is_connected(entschieden_merken):
			dienst.kommando_entschieden.disconnect(entschieden_merken)


func _aufbau() -> Aufbau:
	var befund: LadeBefund = RegeldatenLader.new().laden(Szenario.buendel_text(Szenario.PFAD_IN_WELT), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	var a: Aufbau = Aufbau.new()
	var systeme: Array[Fachsystem] = []
	for s: Fachsystem in HostSysteme.bauen(befund, KernEinstellungen.new()):
		if not [&"identitaet", &"ki", &"ereignisse"].has(s.schluessel()):
			systeme.append(s)
	var angebot: Dictionary = {}
	for s: Fachsystem in systeme:
		s.fehler_port_setzen(FehlerPort.new(a.fehler))
		if s is Wirtschaft:
			a.wirtschaft = s as Wirtschaft
			angebot[ApiRegister.angebot_schluessel(&"wirtschaft", &"WirtschaftApi")] = a.wirtschaft.api()
		elif s is SchiffeSystem:
			a.schiffe = s as SchiffeSystem
			angebot[ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi")] = a.schiffe.api()
			angebot[ApiRegister.angebot_schluessel(&"schiffe", &"UmlaufQuelle")] = a.schiffe.umlauf_quelle()
		elif s is Liniennetz:
			a.netz = s as Liniennetz
			angebot[ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi")] = a.netz.api()
		elif s is Engpass:
			angebot[ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi")] = (s as Engpass).api()
		elif s is Fracht:
			angebot[ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi")] = (s as Fracht).api()
		elif s is Investitionen:
			a.huelle = s as Investitionen
	assert_object(a.huelle).is_not_null()
	for s: Fachsystem in systeme:
		s.apis_verdrahten(ApiRegister.new(s.schluessel(), angebot))
	a.spielzeit = Spielzeit.new(T_W)
	a.register = LesesichtRegister.new(a.spielzeit, systeme)
	var besitz: Besitz = Besitz.new()
	var gruendung: Gruendung = Gruendung.new()
	gruendung.binden(besitz, FehlerPort.new(a.fehler))
	for s: Fachsystem in systeme:
		s.startzustand_anlegen(gruendung, a.register)
	var befund_ereignisse: LadeBefund = EreignisseAufbau.regeln_befund()
	var phase: int = befund_ereignisse.regeln.ereignisphasen()[Wirtschaft.EREIGNIS_STICHTAG]
	var lauf_systeme: Array[Fachsystem] = [a.wirtschaft, a.huelle, a.schiffe]
	a.lauf = EreignisLauf.new(EreignisWarteschlange.new(), a.spielzeit, a.fehler, lauf_systeme, 100)
	a.lauf.phasen_setzen({Wirtschaft.EREIGNIS_STICHTAG: phase})
	a.lauf.folgeplan_setzen([Wirtschaft.SCHLUESSEL])
	for ereignis: Ereignis in a.wirtschaft.geplante_ereignisse():
		a.lauf.ereignis_planen(ereignis, phase)
	a.dienst = KommandoDienst.new(lauf_systeme, a.lauf, a.spielzeit, besitz, a.log, a.fehler, null, null, 0,
			JournalWeg.new(FakeSpeicher.new()))
	a.dienst.kommando_entschieden.connect(a.entschieden_merken)
	return a



func _sicht(a: Aufbau) -> InvestitionenLesesicht:
	return a.register.sicht(&"investitionen") as InvestitionenLesesicht


func test_startzustand_aus_den_echten_systemen() -> void:
	var a: Aufbau = _aufbau()
	var b: InvestitionenLesesicht.BesitzerSicht = _sicht(a).besitzer_sicht(1)
	assert_bool(b.erschlossen(1)).is_true()
	assert_bool(b.erschlossen(3)).is_false()
	assert_int(b.preis_linie).is_equal(2_000_000)
	assert_bool(b.gedeckt_linie).is_true()
	assert_bool(b.schiff_gedeckt(KLASSE_K)).is_true()
	assert_int(a.fehler.wert).is_equal(0)
	a.trennen()


func test_ki_deckung_gleicht_kauf_pruefen_an_der_grenze() -> void:
	var a: Aufbau = _aufbau()
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	var preise: Dictionary = {&"linie": 2_000_000, &"kai": 3_000_000}
	for art: StringName in preise:
		var preis: int = preise[art]
		for abweichung: int in [-1, 0, 1]:
			assert_bool(seams.kasse_setzen(a.wirtschaft.konto(2), preis + abweichung)).is_true()
			var b: InvestitionenLesesicht.BesitzerSicht = _sicht(a).besitzer_sicht(2)
			var erwartet: bool = a.wirtschaft.kauf_pruefen(2, preis) == Wirtschaft.GRUND_OK
			var ist: bool = b.gedeckt_linie if art == &"linie" else b.gedeckt_kai
			assert_bool(ist).is_equal(erwartet)
			assert_bool(erwartet).is_equal(abweichung >= 0)
	for abweichung: int in [-1, 0, 1]:
		assert_bool(seams.kasse_setzen(a.wirtschaft.konto(2), 7_200_000 + abweichung)).is_true()
		var k: InvestitionenLesesicht.BesitzerSicht = _sicht(a).besitzer_sicht(2)
		assert_bool(k.schiff_gedeckt(KLASSE_K)).is_equal(a.wirtschaft.kauf_pruefen(2, 7_200_000) == Wirtschaft.GRUND_OK)
	assert_int(a.fehler.wert).is_equal(0)
	a.trennen()


func test_unbekannter_hafen_vorpruefung_ok_und_kommando_lehnt_ab() -> void:
	var a: Aufbau = _aufbau()
	var nutz: Dictionary = Investitionen.kai_nutzdaten(99, 2, 3_000_000)
	var k: Kommando = Szenario.kommando(T_W, 1, &"kai_kaufen", nutz)
	assert_str(String(_sicht(a).kauf_vorpruefen(1, k))).is_equal("ok")
	var e: PruefErgebnis = a.huelle.kommando_pruefen(k)
	assert_bool(e.angenommen).is_false()
	assert_str(String(e.grund)).is_equal("hafen_unbekannt")
	assert_int(a.wirtschaft.konto(1).kasse).is_equal(10_000_000)
	assert_int(a.fehler.wert).is_equal(0)
	a.trennen()
