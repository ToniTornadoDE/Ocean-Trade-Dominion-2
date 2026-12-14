## Review Sprint 16, F1 (Story 025): Fensterenden der [KontrollVerwaltung] über das Laden hinweg und ihre Bereinigung.
## Befund: Die Fensterenden werden nicht gespeichert und nicht übernommen. Das ist gewollt, weil eine neu gebaute
## Verwaltung auch keine Zwischenstände hält (siehe die Tests unten); es braucht keinen Formatwechsel.
extends GdUnitTestSuite

const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
const T_Z: int = 30
const ENDE_S: int = 40
const EINGRIFF: int = 5

var _sz: SzFabrik.SzAufbau


func before_test() -> void:
	_sz = SzFabrik.sz_bauen(SzFabrik.REGELDATEN_R2)
	_sz.kern = _kern_bauen()


func _kern_bauen() -> Kern:
	var kern: Kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			"res://tests/fixtures/simulationskern/kern_regeln.json")) as Dictionary
	assert_bool(kern.klasse_b_uebernehmen(roh["klasse_b"] as Dictionary)).is_true()
	kern.ereignisse_je_sekunde_setzen(7000)
	kern.kontroll_grenzen_setzen(2, 3)
	kern.nachweis_anmelden(TestNachweis.new())
	var vorgaben: Dictionary = {_sz.termine.schluessel(): _sz.termine, _sz.ki.schluessel(): _sz.ki,
			SCHLUESSEL_KOMMANDOS: TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		kern.modul_registrieren(system)
	assert_bool(kern.starten()).is_true()
	return kern


func _kommando(zeit_s: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = &"x"
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.zeitstempel = zeit_s
	return k


func _stand(log_beginn: int, log_ende: int) -> LadeStand:
	var stand: LadeStand = LadeStand.new()
	for modul: Fachsystem in _sz.kern.module_in_ordnung():
		var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		schreiber.schluessel = modul.schluessel()
		schreiber.version = modul.version()
		modul.abschnitt_schreiben(schreiber)
		stand.abschnitte[String(modul.schluessel())] = LadeStand.Abschnitt.new(schreiber.version, schreiber.werte())
	stand.kopf.spielzeit_s = _sz.kern.spielzeit_s()
	stand.kopf.regeldaten_version = 2
	stand.kopf.journal_basis = 1
	stand.schlange = EreignisWarteschlange.new()
	stand.log_beginn = log_beginn
	stand.log_ende = log_ende
	stand.log = [_kommando(1), _kommando(2)]
	return stand


func _laden(stand: LadeStand) -> void:
	_sz.speicher.platz_schreiben({"x": [1]}, PlatzKopf.new())
	_sz.uhr.vorwaerts(60)
	assert_bool(_sz.kern.laden_starten(func() -> LadeStand: return stand)).is_true()


func _fork(t_z: int) -> KernFork:
	var v: KernFork.Verlauf = KernFork.Verlauf.new()
	v.systeme = [KiStub.new(null)]
	v.schlange = EreignisWarteschlange.new()
	v.spielzeit = Spielzeit.new(t_z)
	v.fehler = Fehlerzaehler.new()
	v.besitz = Besitz.new()
	v.log = KommandoLog.new()
	v.zufall = ZufallZustand.new()
	v.lauf = EreignisLauf.new(v.schlange, v.spielzeit, v.fehler, v.systeme, 100)
	return KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, v)


func _auftrag(t_z: int) -> KontrollAuftrag:
	var auftrag: KontrollAuftrag = KontrollAuftrag.new()
	auftrag.t_z = t_z
	auftrag.eingriff_id = EINGRIFF
	return auftrag


# Fenster geschlossen, dann derselbe Stand neu geladen: Die Verwaltung bleibt, ihr Fensterende mit ihr.
func test_f1_geschlossenes_fenster_gibt_nach_dem_laden_demselben_stand_den_halt() -> void:
	_sz.kern._maschine_bauen()
	while _sz.kern._log.groesse() < 4:
		_sz.kern._log.anhaengen(Kommando.platzhalter_neu())
	var verwaltung: KontrollVerwaltung = _sz.kern.kontroll_verwaltung()
	verwaltung.zwischenstand_anlegen(_fork(T_Z), 0)
	verwaltung.halte_setzen(T_Z, ENDE_S, -1)
	_laden(_stand(2, 4))
	assert_object(_sz.kern.kontroll_verwaltung()).is_same(verwaltung)
	var spaet: KontrollAuftrag = _auftrag(T_Z)
	verwaltung.auftrag_ablegen(spaet)
	assert_str(String(spaet.status)).is_equal(String(KontrollVerwaltung.STATUS_OFFEN))
	assert_object(spaet.halt).is_not_null()
	assert_int(spaet.halt.t_s).is_equal(ENDE_S)
	assert_int(spaet.halt.vor_log_index).is_equal(-1)


# Anderer Stand: Die Verwaltung ist neu, hält keinen Zwischenstand; der späte Auftrag endet sofort, ein Halt fehlt nicht.
func test_f1_nach_dem_laden_eines_anderen_stands_endet_der_spaete_auftrag_ohne_zwischenstand() -> void:
	_sz.kern._maschine_bauen()
	var alt: KontrollVerwaltung = _sz.kern.kontroll_verwaltung()
	alt.zwischenstand_anlegen(_fork(T_Z), 0)
	alt.halte_setzen(T_Z, ENDE_S, -1)
	_laden(_stand(1, 3))
	var neu: KontrollVerwaltung = _sz.kern.kontroll_verwaltung()
	assert_object(neu).is_not_same(alt)
	assert_int(neu.zwischenstand_anzahl()).is_equal(0)
	var spaet: KontrollAuftrag = _auftrag(T_Z)
	neu.auftrag_ablegen(spaet)
	assert_str(String(spaet.status)).is_equal(String(KontrollVerwaltung.STATUS_NICHT_ERMITTELT))


# Bereinigung: Fällt ein Zwischenstand weg, fällt sein Fensterende mit; ein später Auftrag bekommt dann keinen Halt.
func test_f1_verdraengter_zwischenstand_nimmt_sein_fensterende_mit() -> void:
	var verwaltung: KontrollVerwaltung = KontrollVerwaltung.new(2, 3, null)
	for t_z: int in [10, 20]:
		verwaltung.zwischenstand_anlegen(_fork(t_z), t_z)
		verwaltung.halte_setzen(t_z, t_z + 5, -1)
	assert_int(verwaltung._fensterenden.size()).is_equal(2)
	assert_int(verwaltung.zwischenstand_anlegen(_fork(30), 30)).is_equal(10)
	assert_array(verwaltung._fensterenden.keys()).contains_exactly([20])
	var spaet: KontrollAuftrag = _auftrag(10)
	verwaltung.auftrag_ablegen(spaet)
	assert_object(spaet.halt).is_null()
	assert_str(String(spaet.status)).is_equal(String(KontrollVerwaltung.STATUS_NICHT_ERMITTELT))
	var spaet_20: KontrollAuftrag = _auftrag(20)
	verwaltung.auftrag_ablegen(spaet_20)
	assert_int(spaet_20.halt.t_s).is_equal(25)
