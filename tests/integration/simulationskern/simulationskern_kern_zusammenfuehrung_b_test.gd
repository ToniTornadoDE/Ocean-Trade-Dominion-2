## Story simulationskern/054 Teil B (S15-01b): AC-B10 (Budget je Aufruf in [Nachholen]), AC-B11 (Halte und
## Fensterende im Nachholen am echten [Kern]) und AC-B12 (Hauptrechner in Live, Nachholen vor Kontrolle).
extends GdUnitTestSuite

const ART: StringName = TestSystemKommandos.ART_B
const BETRAG: int = 77
const JE_EREIGNIS_US: int = 100
const BUDGET_US: int = 400
const ART_ZUG: StringName = &"test_zug"


## Nachweis-Spion: ein Auftrag je Eingriff; merkt Fensterenden und die Spielzeit des Kerns bei jedem Halt-Aufruf.
class Spion extends TestNachweis:
	var kern: Kern
	var fensterenden: Array[int] = []
	var halt_spielzeiten: Array[int] = []

	func kommando_angenommen(_kommando: Kommando, log_index: int, zeit: int, _wirkung: Wirkung, _sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
		var auftrag: KontrollAuftrag = KontrollAuftrag.new()
		auftrag.t_z = zeit
		auftrag.eingriff_id = log_index + 1
		var liste: Array[KontrollAuftrag] = [auftrag]
		return liste

	func fensterende_erreicht(t_ende: int, _vor_log_index: int, _sichten: LesesichtRegister) -> void:
		fensterenden.append(t_ende)

	func kontrolle_am_halt(t_z: int, ohne_eingriff: int, t_ende: int, sichten: LesesichtRegister) -> void:
		halt_spielzeiten.append(kern.spielzeit_s())
		super.kontrolle_am_halt(t_z, ohne_eingriff, t_ende, sichten)


## Hauptrechner-Ersatz des Planers: ruft [method Nachholen.scheibe_rechnen] mit dem Budget des Planers.
class Haupt extends RechenPlaner.Rechner:
	var nachholen: Nachholen
	var budgets: Array[int] = []

	func hat_arbeit() -> bool:
		return nachholen.laeuft()

	func rechnen(budget_us: int) -> int:
		budgets.append(budget_us)
		nachholen.scheibe_rechnen(budget_us)
		return budget_us


## Vorlauf-Ersatz: hat immer Arbeit und verbraucht sein ganzes Budget.
class Vorlauf extends RechenPlaner.Rechner:
	func hat_arbeit() -> bool:
		return true

	func rechnen(budget_us: int) -> int:
		return budget_us


var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _spion: Spion
var _b: Dictionary


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	_spion = Spion.new()
	_spion.kern = _kern
	_kern.nachweis_anmelden(_spion)
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	_b = (daten["klasse_b"] as Dictionary).duplicate()
	assert_bool(_kern.klasse_b_uebernehmen(_b)).is_true()
	var a: Dictionary = daten["klasse_a"] as Dictionary
	_kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	var vorgaben: Dictionary = {&"wirtschaft": TestSystemKommandos.new(&"wirtschaft", BETRAG)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()


func _eingriff() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	return k


func _auftrag_anlegen() -> KontrollAuftrag:
	assert_bool(_kern.zwischenstand_ablauf().senden(_eingriff(), _sz.uhr.jetzt_s()).angenommen).is_true()
	return _kern.kontroll_verwaltung().offene_in_reihenfolge()[0]


# AC-B10: Ein Budget je Aufruf begrenzt die Scheibe; ohne Argument gilt das Budget des Ports.
func test_acb10_budget_je_aufruf_begrenzt_die_scheibe() -> void:
	var rahmen: Array = _nachholen_mit_ereignissen()
	var nachholen: Nachholen = rahmen[0] as Nachholen
	assert_int(nachholen.scheibe_rechnen(100)).is_equal(1)
	assert_int(nachholen.scheibe_rechnen()).is_equal(BUDGET_US / JE_EREIGNIS_US)  # Budget des Ports: 4 Ereignisse


# AC-B10: Bei vorlauf_anteil 50 rechnet der Hauptrechner je Scheibe höchstens die Hälfte des Budgets.
func test_acb10_bei_vorlauf_anteil_50_rechnet_der_hauptrechner_je_scheibe_hoechstens_die_haelfte() -> void:
	var rahmen: Array = _nachholen_mit_ereignissen()
	var nachholen: Nachholen = rahmen[0] as Nachholen
	var haupt: Haupt = Haupt.new()
	haupt.nachholen = nachholen
	var planer: RechenPlaner = RechenPlaner.new(_sz.scheibe, 25)
	planer.live_setzen(haupt)
	planer.vorlauf_setzen(Vorlauf.new(), 50)
	var durchlaeufe: int = 0
	while nachholen.laeuft() and durchlaeufe < 100:
		planer.durchlauf(KernZustand.NACHHOLEN, true)
		durchlaeufe += 1
	assert_bool(nachholen.laeuft()).is_false()
	for budget: int in haupt.budgets:
		assert_int(budget).is_equal(BUDGET_US / 2)
	assert_int(nachholen.ereignisse_je_scheibe().size()).is_greater(1)
	for n: int in nachholen.ereignisse_je_scheibe():
		assert_int(n * JE_EREIGNIS_US).is_less_equal(BUDGET_US / 2)


# Baut ein Nachholen über den Ereignissen der SZ-Fixture; die Fake-Scheibe zählt JE_EREIGNIS_US je Ereignis.
func _nachholen_mit_ereignissen() -> Array:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	assert_bool(sz.kern.starten()).is_true()
	var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
	var spielzeit: Spielzeit = Spielzeit.new(sz.uhr.jetzt_s())
	var lauf: EreignisLauf = EreignisLauf.new(schlange, spielzeit, Fehlerzaehler.new(), sz.kern.module_in_ordnung(), 7000)
	for ereignis: Ereignis in sz.termine.geplante_ereignisse():
		assert_bool(lauf.ereignis_planen(ereignis, sz.phasen[ART_ZUG] as int)).is_true()
	sz.scheibe.zuwachs_setzen(0, JE_EREIGNIS_US)
	sz.scheibe.budget_setzen(BUDGET_US)
	var ziel: int = sz.uhr.jetzt_s()
	for schritt: int in sz.uhr_schritte_s:
		ziel += schritt
	var zustand: KernZustand = KernZustand.new(KernStatus.new())
	zustand.geladen()
	var melden: Callable = func(_zeit_s: int) -> void: sz.scheibe.ereignis_melden(1)
	var nachholen: Nachholen = Nachholen.new(lauf, spielzeit, sz.scheibe, zustand, KernEinstellungen.new(),
			[], null, melden)
	assert_bool(nachholen.starten(ziel)).is_true()
	_sz = sz
	return [nachholen, zustand, schlange]


# AC-B11 (AC-70): Der Kern setzt den Halt selbst und schließt das Fenster im Nachholen an t_z + fenster_max_s.
func test_acb11_kern_setzt_halt_und_schliesst_fenster_im_nachholen() -> void:
	var auftrag: KontrollAuftrag = _auftrag_anlegen()
	var t_z: int = auftrag.t_z
	var max_s: int = Ganzzahl.lesen(_b["fenster_max_s"]).wert
	assert_object(auftrag.halt).is_null()
	assert_bool(_kern.fenster().ist_offen()).is_true()
	_sz.uhr.vorwaerts(max_s + 5000)
	_kern.zeit_pruefen()
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))
	var n: int = 0
	while _kern.zustand() == KernZustand.NACHHOLEN and n < 2000:
		_kern.bild()
		n += 1
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_bool(_kern.fenster().ist_offen()).is_false()
	assert_array(_spion.fensterenden).contains_exactly([t_z + max_s])
	assert_object(auftrag.halt).is_not_null()
	assert_int(auftrag.halt.t_s).is_equal(t_z + max_s)
	assert_int(auftrag.halt.vor_log_index).is_equal(-1)
	for i: int in 5:
		_kern.bild()
	assert_int(auftrag.versuche).is_greater(0)
	assert_bool(_spion.halt_aufrufe.size() > 0).is_true()


# AC-B11: Ein neuer Eingriff eines späteren Besuchs setzt den Halt in Form (b) auf den Log-Index des Eingriffs.
func test_acb11_neuer_besuch_setzt_halt_in_form_b() -> void:
	var erster: KontrollAuftrag = _auftrag_anlegen()
	var spaeter: int = erster.t_z + Ganzzahl.lesen(_b["besuch_pause_s"]).wert
	_kern.zwischenstand_ablauf().rechnen_bis(spaeter)
	assert_bool(_kern.besuch().oeffnen_feststellen(spaeter)).is_true()
	assert_bool(_kern.zwischenstand_ablauf().senden(_eingriff(), spaeter).angenommen).is_true()
	assert_object(erster.halt).is_not_null()
	assert_int(erster.halt.t_s).is_equal(spaeter)
	assert_int(erster.halt.vor_log_index).is_greater_equal(0)
	var liste: Array[KontrollAuftrag] = _kern.kontroll_verwaltung().offene_in_reihenfolge()
	assert_object(liste[liste.size() - 1].halt).is_null()


# AC-B12: In Live rechnet der Hauptverlauf über den Planer den Rückstand nach, bevor die Kontrolle rechnet.
func test_acb12_live_holt_vor_der_kontrolle_nach() -> void:
	var auftrag: KontrollAuftrag = _auftrag_anlegen()
	auftrag.halt = HaltMarke.new()
	auftrag.halt.t_s = auftrag.t_z
	auftrag.halt.vor_log_index = -1
	_kern.rechen_planer().prognose_setzen(null)
	var live_rueckstand: int = Ganzzahl.lesen(_b["live_rueckstand_max_s"]).wert
	_kern.rueckstand_max_setzen(live_rueckstand)
	_sz.uhr.vorwaerts(live_rueckstand - 1)
	_kern.zeit_pruefen()
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))
	var ziel: int = _kern.zielzeit_s()
	assert_int(_kern.spielzeit_s()).is_less(ziel)
	_kern.bild()
	assert_int(_kern.spielzeit_s()).is_equal(ziel)
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(auftrag.versuche).is_equal(1)
	assert_array(_spion.halt_spielzeiten).is_not_empty()
	for zeit: int in _spion.halt_spielzeiten:
		assert_int(zeit).is_equal(ziel)
