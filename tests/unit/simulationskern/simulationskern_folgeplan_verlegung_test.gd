## Story simulationskern/064: Im Testbau meldet der Kern die Diagnose `folgeplan_verlegung_verworfen`, wenn ein
## Folgeplan-Eintrag eine Identität trägt, die schon in der Schlange steht, und seine Zeit von der geplanten Zeit des
## eingereihten Eintrags abweicht (ADR-0005 §1, Nachtrag 2026-12-16, B4). Die Diagnose ändert weder E noch
## Schlange noch Prüfsumme.
extends GdUnitTestSuite

const ART_X: StringName = &"x"
const ART_Y: StringName = &"y"
const ART_Z: StringName = &"z"
const PHASEN: Dictionary = {&"x": 40, &"y": 20, &"z": 30}
const QUELLE: int = 7
const T0: int = 1000

## Liefert [member plan] als Folgeplan; das Ereignis `y` tauscht den Plan gegen [member plan_nach_y] aus.
class PlanSystem extends TestSystemBasis:
	var plan: Array[Ereignis] = []
	var plan_nach_y: Array[Ereignis] = []
	var gelaufen: int = 0

	func ereignisarten() -> Array[StringName]:
		return [&"x", &"y", &"z"]

	func geplante_ereignisse() -> Array[Ereignis]:
		return plan

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		gelaufen += 1
		if ereignis.art == &"y":
			plan = plan_nach_y


var _schlange: EreignisWarteschlange
var _zeit: Spielzeit
var _fehler: Fehlerzaehler
var _gemeldet: Array[String] = []


func before_test() -> void:
	_schlange = EreignisWarteschlange.new()
	_zeit = Spielzeit.new(0)
	_fehler = Fehlerzaehler.new()
	_gemeldet = []


func _ereignis(art: StringName, zeit: int, nummer: int = 0) -> Ereignis:
	var e: Ereignis = Ereignis.new()
	e.art = art
	e.zeit = zeit
	e.quelle = QUELLE
	e.nummer = nummer
	return e


func _liste(eintraege: Array[Ereignis]) -> Array[Ereignis]:
	return eintraege


func _diagnose(art: StringName, quelle: int, fork: bool) -> void:
	_gemeldet.append("%s/%d%s" % [art, quelle, "/fork" if fork else ""])


# Lauf mit Folgeplan-System; [param diagnose] schaltet den Testbau ein.
func _lauf(system: PlanSystem, max_je_sekunde: int, diagnose: bool) -> EreignisLauf:
	var systeme: Array[Fachsystem] = [system]
	var lauf: EreignisLauf = EreignisLauf.new(_schlange, _zeit, _fehler, systeme, max_je_sekunde)
	lauf.folgeplan_setzen([system.schluessel()])
	lauf.phasen_setzen(PHASEN)
	if diagnose:
		lauf.verlegung_diagnose_setzen(_diagnose)
	return lauf


func _einreihen(lauf: EreignisLauf, e: Ereignis) -> void:
	assert_bool(lauf.ereignis_planen(e, PHASEN[e.art] as int)).is_true()


# Ausgangslage: `x` steht bei T0 + 100 in der Schlange; `y` bei T0 tauscht den Plan gegen `x` bei [param neu_zeit].
func _verlegen(neu_zeit: int, diagnose: bool) -> EreignisLauf:
	var system: PlanSystem = PlanSystem.new(&"p")
	system.plan_nach_y = _liste([_ereignis(ART_X, neu_zeit)])
	var lauf: EreignisLauf = _lauf(system, 100, diagnose)
	_einreihen(lauf, _ereignis(ART_X, T0 + 100))
	_einreihen(lauf, _ereignis(ART_Y, T0))
	return lauf


func _abschnitt(schlange: EreignisWarteschlange) -> Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	KernAbschnitt.schreiben(schreiber, 0, Besitz.new(), schlange)
	return schreiber.werte().duplicate(true)


func _summe(schlange: EreignisWarteschlange) -> int:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	KernAbschnitt.schreiben(schreiber, 0, Besitz.new(), schlange)
	var kodiert: WertbaumKodierer.Ergebnis = schreiber.kodieren()
	assert_bool(kodiert.ok).is_true()
	return Pruefsumme.ueber_woerter(Pruefsumme.woerter_aus_bytes(kodiert.bytes))


# --- AC-1 ---

func test_ac1_testbau_meldet_verlegung_mit_art_und_quelle() -> void:
	var lauf: EreignisLauf = _verlegen(T0 + 200, true)

	lauf.bis(T0)

	assert_array(_gemeldet).is_equal(["x/%d" % QUELLE])


func test_ac1_gleiche_zeit_meldet_nichts() -> void:
	var lauf: EreignisLauf = _verlegen(T0 + 100, true)

	lauf.bis(T0)

	assert_array(_gemeldet).is_empty()
	assert_int(_schlange.groesse()).is_equal(1)


func test_ac1_ohne_testbau_gibt_es_keine_meldung_und_keinen_vergleich() -> void:
	# Lauf ohne Diagnose-Rückruf: Dieselbe Verlegung bleibt stumm.
	var lauf: EreignisLauf = _verlegen(T0 + 200, false)

	lauf.bis(T0)

	assert_array(_gemeldet).is_empty()
	assert_int(_fehler.wert).is_equal(0)
	assert_int(_schlange.vorschau().zeit).is_equal(T0 + 100)


func test_ac1_ungueltiger_rueckruf_gilt_als_ohne_diagnose() -> void:
	var lauf: EreignisLauf = _verlegen(T0 + 200, true)
	lauf.verlegung_diagnose_setzen(Callable())

	lauf.bis(T0)

	assert_array(_gemeldet).is_empty()


func test_ac1_echter_kern_meldet_nur_im_testbau() -> void:
	for fall: String in ["testbau", "spieler", "messbau"]:
		var testbau: bool = fall == "testbau"
		var einstellungen: KernEinstellungen = KernEinstellungen.new()
		einstellungen.testbau = testbau
		einstellungen.messbau = fall == "messbau"
		var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
		var regeln: Regeldaten = Regeldaten.new(1, null, PHASEN)
		var kern: Kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, regeln, null, einstellungen)
		var system: PlanSystem = PlanSystem.new(&"schiffe")
		kern.ereignisplan_anmelden(&"schiffe")
		for s: Fachsystem in TestsystemeFabrik.testsysteme_alle({&"schiffe": system}):
			kern.modul_registrieren(s)
		assert_bool(kern.starten()).is_true()
		var start_s: int = sz.uhr.jetzt_s()
		system.plan = _liste([_ereignis(ART_X, start_s + 100), _ereignis(ART_Y, start_s + 50)])
		system.plan_nach_y = _liste([_ereignis(ART_X, start_s + 200)])
		var gruendung: Gruendung = Gruendung.new()
		gruendung.name = "Nordsee Linie"
		gruendung.hausfarbe = &"blau"
		gruendung.heimathafen = 3
		gruendung.welt_seed = 20261216
		assert_int(kern.welt_gruenden(gruendung)).is_greater_equal(0)
		assert_int(kern.warteschlange().groesse()).is_equal(2)

		sz.uhr.vorwaerts(60)
		kern.zeit_pruefen()
		var n: int = 0
		while kern.arbeit_offen() and n < 1000:
			kern.bild()
			n += 1

		assert_int(system.gelaufen).is_equal(1)
		assert_int(kern.fehler_wert()).is_equal(0)
		assert_int(kern.warteschlange().groesse()).is_equal(1)
		assert_int(kern.warteschlange().vorschau().zeit).is_equal(start_s + 100)
		if testbau:
			assert_array(kern.folgeplan_diagnosen()).is_equal(
					["folgeplan_verlegung_verworfen art=x quelle=%d" % QUELLE])
		else:
			assert_array(kern.folgeplan_diagnosen()).is_empty()


# --- AC-2 ---

func test_ac2_diagnose_aendert_weder_e_noch_schlange_noch_pruefsumme() -> void:
	var lauf_mit: EreignisLauf = _verlegen(T0 + 200, true)
	lauf_mit.bis(T0)
	assert_array(_gemeldet).is_equal(["x/%d" % QUELLE])
	var schlange_mit: EreignisWarteschlange = _schlange
	var fehler_mit: int = _fehler.wert

	before_test()
	var lauf_ohne: EreignisLauf = _verlegen(T0 + 200, false)
	lauf_ohne.bis(T0)

	assert_array(_gemeldet).is_empty()
	assert_int(fehler_mit).is_equal(0)
	assert_int(_fehler.wert).is_equal(0)
	assert_int(schlange_mit.groesse()).is_equal(1)
	assert_array(_abschnitt(schlange_mit)).is_equal(_abschnitt(_schlange))
	assert_int(_summe(schlange_mit)).is_equal(_summe(_schlange))
	assert_int(schlange_mit.vorschau().zeit).is_equal(T0 + 100)


# --- AC-3 ---

# Zwei `z` und ein `x` bei T0, Höchstzahl 1: Nach `z`#0 wandern `z`#1 und `x` nach T0 + 1; `z`#1 läuft dort,
# `x` wandert nach T0 + 2. Der Plan liefert `x` immer bei T0 (die geplante Zeit).
func _verschoben(plan_zeit: int) -> EreignisLauf:
	var system: PlanSystem = PlanSystem.new(&"p")
	system.plan = _liste([_ereignis(ART_X, plan_zeit)])
	var lauf: EreignisLauf = _lauf(system, 1, true)
	_einreihen(lauf, _ereignis(ART_Z, T0, 0))
	_einreihen(lauf, _ereignis(ART_Z, T0, 1))
	_einreihen(lauf, _ereignis(ART_X, T0))
	return lauf


func test_ac3_durch_hoechstzahl_verschobener_eintrag_loest_keine_diagnose_aus() -> void:
	var lauf: EreignisLauf = _verschoben(T0)

	lauf.bis(T0 + 1)

	assert_int(_schlange.groesse()).is_equal(1)
	var x: Ereignis = _schlange.eintrag_zur_identitaet(ART_X, QUELLE, 0)
	assert_object(x).is_not_null()
	assert_int(x.zeit).is_not_equal(T0)
	assert_int(x.geplante_zeit()).is_equal(T0)
	assert_array(_gemeldet).is_empty()
	assert_int(_fehler.wert).is_greater(0)  # E zählt die Verschiebungen, nicht die Diagnose


func test_ac3_plan_zeit_gleich_verschobener_zeit_weicht_von_geplanter_ab() -> void:
	# Der Plan folgt der Verschiebung nicht: x@T0 + 1 weicht von der geplanten Zeit T0 ab und wird gemeldet.
	var lauf: EreignisLauf = _verschoben(T0 + 1)

	lauf.bis(T0 + 1)

	assert_array(_gemeldet).is_not_empty()
	assert_str(_gemeldet[0]).is_equal("x/%d" % QUELLE)


# --- Ladefall ---

func test_ladefall_eintrag_mit_unbekannter_geplanter_zeit_gibt_keinen_fehlalarm() -> void:
	var system: PlanSystem = PlanSystem.new(&"p")
	system.plan_nach_y = _liste([_ereignis(ART_X, T0 + 200)])
	var lauf: EreignisLauf = _lauf(system, 100, true)
	# Wie nach dem Laden: Der Abschnitt `kern` speichert die geplante Zeit nicht.
	var geladen: Ereignis = _ereignis(ART_X, T0 + 100)
	geladen.geplant_s = Ereignis.GEPLANT_UNBEKANNT
	_einreihen(lauf, geladen)
	_einreihen(lauf, _ereignis(ART_Y, T0))

	lauf.bis(T0)

	assert_array(_gemeldet).is_empty()
	assert_int(_fehler.wert).is_equal(0)
	assert_int(_schlange.vorschau().zeit).is_equal(T0 + 100)


func test_ladefall_geladene_schlange_aus_dem_abschnitt_meldet_nichts() -> void:
	var lauf: EreignisLauf = _verlegen(T0 + 200, true)
	var quelle: EreignisWarteschlange = _schlange
	var kopie: EreignisWarteschlange = EreignisWarteschlange.new()
	var abschnitt: Array[Ereignis] = quelle.eintraege_kopieren()
	var phasen: PackedInt64Array = quelle.phasen()
	for i: int in abschnitt.size():
		abschnitt[i].geplant_s = Ereignis.GEPLANT_UNBEKANNT
		assert_bool(kopie.planen(abschnitt[i], phasen[i] as int, Fehlerzaehler.new())).is_true()
	var systeme: Array[Fachsystem] = [lauf._systeme[0]]
	var geladen: EreignisLauf = EreignisLauf.new(kopie, _zeit, _fehler, systeme, 100)
	geladen.folgeplan_setzen([&"p"])
	geladen.phasen_setzen(PHASEN)
	geladen.verlegung_diagnose_setzen(_diagnose)

	geladen.bis(T0)

	assert_array(_gemeldet).is_empty()


# --- Fork und Dauermeldung ---

func test_fork_erbt_die_diagnose_und_meldet_mit_zusatz_ohne_den_hauptverlauf_zu_aendern() -> void:
	var lauf: EreignisLauf = _verlegen(T0 + 200, true)
	var system: PlanSystem = lauf._systeme[0] as PlanSystem
	var fork_schlange: EreignisWarteschlange = _schlange.duplizieren()
	var fork_fehler: Fehlerzaehler = Fehlerzaehler.new()
	var fork_systeme: Array[Fachsystem] = [system]
	var fork: EreignisLauf = lauf.duplizieren(fork_schlange, _zeit.duplizieren(), fork_fehler, fork_systeme)
	var vorher: Array = _abschnitt(_schlange)

	fork.bis(T0)

	assert_array(_gemeldet).is_equal(["x/%d/fork" % QUELLE])
	assert_int(fork_fehler.wert).is_equal(0)
	assert_array(_abschnitt(_schlange)).is_equal(vorher)
	assert_int(_schlange.groesse()).is_equal(2)
	assert_int(_fehler.wert).is_equal(0)
	assert_int(_zeit.sekunden()).is_equal(0)


func test_stehender_verlegter_eintrag_wird_nur_einmal_gemeldet() -> void:
	var system: PlanSystem = PlanSystem.new(&"p")
	system.plan = _liste([_ereignis(ART_X, T0 + 200)])
	var lauf: EreignisLauf = _lauf(system, 100, true)
	_einreihen(lauf, _ereignis(ART_X, T0 + 100))
	for i: int in 5:
		_einreihen(lauf, _ereignis(ART_Z, T0 + i, i))

	lauf.bis(T0 + 10)

	assert_int(system.gelaufen).is_equal(5)
	assert_array(_gemeldet).is_equal(["x/%d" % QUELLE])


func test_meldungen_je_lauf_sind_begrenzt() -> void:
	var system: PlanSystem = PlanSystem.new(&"p")
	var lauf: EreignisLauf = _lauf(system, 100000, true)
	var plan: Array[Ereignis] = []
	for i: int in EreignisLauf.DIAGNOSE_MAX + 20:
		_einreihen(lauf, _ereignis(ART_X, T0 + 100000, i))
		plan.append(_ereignis(ART_X, T0 + 200000, i))
	system.plan = plan
	_einreihen(lauf, _ereignis(ART_Z, T0))

	lauf.bis(T0)

	assert_int(_gemeldet.size()).is_equal(EreignisLauf.DIAGNOSE_MAX)


func test_kern_liste_ist_nach_neubau_leer_und_bei_256_gekappt() -> void:
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	einstellungen.testbau = true
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, Regeldaten.new(1, null, PHASEN), null, einstellungen)
	for s: Fachsystem in TestsystemeFabrik.testsysteme_alle({}):
		kern.modul_registrieren(s)
	assert_bool(kern.starten()).is_true()

	for i: int in EreignisLauf.DIAGNOSE_MAX + 44:
		kern._verlegung_diagnose_melden(ART_X, i, false)

	assert_int(kern.folgeplan_diagnosen().size()).is_equal(EreignisLauf.DIAGNOSE_MAX)
	kern.folgeplan_diagnosen().clear()
	assert_int(kern.folgeplan_diagnosen().size()).is_equal(EreignisLauf.DIAGNOSE_MAX)
	var gruendung: Gruendung = Gruendung.new()
	gruendung.name = "Nordsee Linie"
	gruendung.hausfarbe = &"blau"
	gruendung.heimathafen = 3
	gruendung.welt_seed = 20261217
	assert_int(kern.welt_gruenden(gruendung)).is_greater_equal(0)

	assert_array(kern.folgeplan_diagnosen()).is_empty()
