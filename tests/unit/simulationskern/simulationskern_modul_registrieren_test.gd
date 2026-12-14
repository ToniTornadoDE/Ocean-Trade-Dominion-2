## Prüft Fachsystem, Systemordnung und Kern.modul_registrieren (Story 008, ADR-0005 §1, §2,
## Key Interfaces; Nachtrag 2026-12-12). Die Testsysteme sind lokale Ableitungen von
## Fachsystem; die gemeinsamen Testsysteme liefert Story 011. Fachsystem selbst wird nie
## instanziiert und nie mit mock() gebaut (@abstract).
extends GdUnitTestSuite


## Konkretes Testsystem: schreibt jeden Aufruf mit Schlüssel in ein gemeinsames Protokoll.
class TestSystem extends Fachsystem:
	var _schluessel: StringName
	var _protokoll: Array[String]
	## Rollen, die das System in apis_verdrahten am Register anfragt: Array von [angerufener, rolle].
	var anfragen: Array[Array] = []
	var verdrahtet_zaehler: int = 0
	var geholt: Dictionary = {}

	func _init(schluessel_: StringName, protokoll: Array[String]) -> void:
		_schluessel = schluessel_
		_protokoll = protokoll

	func schluessel() -> StringName:
		return _schluessel

	func version() -> int:
		return 3

	func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
		_protokoll.append("schreiben:%s" % _schluessel)
		schreiber.ganzzahl(7)

	func abschnitt_lesen(_leser: AbschnittLeser, _version: int) -> bool:
		return true

	func kopieren() -> Fachsystem:
		return TestSystem.new(_schluessel, _protokoll)

	func ereignisarten() -> Array[StringName]:
		return []

	func kommandoarten() -> Array[StringName]:
		return []

	func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
		return PruefErgebnis.new()

	func kommando_anwenden(_kommando: Kommando) -> Wirkung:
		return Wirkung.new()

	func ereignis_behandeln(_ereignis: Ereignis) -> void:
		return

	func nach_laden_ableiten(_lesesichten: LesesichtRegister) -> void:
		_protokoll.append("ableiten:%s" % _schluessel)

	func invarianten() -> Array[Invariante]:
		_protokoll.append("invarianten:%s" % _schluessel)
		return []

	func apis_verdrahten(register: ApiRegister) -> void:
		verdrahtet_zaehler += 1
		_protokoll.append("verdrahten:%s" % _schluessel)
		for anfrage: Array in anfragen:
			geholt["%s:%s" % [anfrage[0], anfrage[1]]] = register.api(anfrage[0], anfrage[1])

	func nach_laden(ladekontext: Ladekontext) -> void:
		_protokoll.append("nach_laden:%s:%s" % [_schluessel, ladekontext.regeldaten_gewechselt])


## System, das nur die abstrakten Pflichtmethoden überschreibt: die Hooks bleiben Standard.
class MinimalSystem extends Fachsystem:
	func schluessel() -> StringName:
		return &"identitaet"

	func version() -> int:
		return 1

	func abschnitt_schreiben(_schreiber: AbschnittSchreiber) -> void:
		return

	func abschnitt_lesen(_leser: AbschnittLeser, _version: int) -> bool:
		return true

	func kopieren() -> Fachsystem:
		return MinimalSystem.new()

	func ereignisarten() -> Array[StringName]:
		return []

	func kommandoarten() -> Array[StringName]:
		return []

	func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
		return PruefErgebnis.new()

	func kommando_anwenden(_kommando: Kommando) -> Wirkung:
		return Wirkung.new()

	func ereignis_behandeln(_ereignis: Ereignis) -> void:
		return


## Ein beliebiges API-Objekt für das Register.
class TestApi extends RefCounted:
	pass


func _kern() -> Kern:
	return Kern.new(FakeUhr.new(), FakeScheibe.new(), FakeSpeicher.new(), Regeldaten.new(), null, KernEinstellungen.new())


func _systeme(protokoll: Array[String]) -> Array[TestSystem]:
	var liste: Array[TestSystem] = []
	for schluessel: StringName in Kern.SYSTEMORDNUNG:
		liste.append(TestSystem.new(schluessel, protokoll))
	return liste


func _registrieren(kern: Kern, systeme: Array[TestSystem], reihenfolge: Array[int]) -> void:
	for i: int in reihenfolge:
		kern.modul_registrieren(systeme[i])


func _erwartet_in_ordnung(praefix: String) -> Array[String]:
	var erwartet: Array[String] = []
	for schluessel: StringName in Kern.SYSTEMORDNUNG:
		erwartet.append("%s:%s" % [praefix, schluessel])
	return erwartet


func _nur(protokoll: Array[String], praefix: String) -> Array[String]:
	var treffer: Array[String] = []
	for zeile: String in protokoll:
		if zeile.begins_with(praefix + ":"):
			treffer.append(zeile)
	return treffer


# --- AC 1: Systemordnung unabhängig von der Registrierungsreihenfolge ---

func test_systemordnung_hat_neun_stellen_in_fester_reihenfolge() -> void:
	var erwartet: Array[StringName] = [&"identitaet", &"liniennetz", &"schiffe", &"engpass",
		&"fracht", &"wirtschaft", &"investitionen", &"ki", &"ereignisse"]

	assert_array(Kern.SYSTEMORDNUNG).is_equal(erwartet)


func test_zufaellige_registrierreihenfolge_schreiben_ableiten_invarianten_in_systemordnung() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 12345
	for durchlauf: int in 5:
		var protokoll: Array[String] = []
		var systeme: Array[TestSystem] = _systeme(protokoll)
		var reihenfolge: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7, 8]
		# Mischen mit festem Seed: bei jedem Lauf dieselbe Folge.
		for i: int in range(reihenfolge.size() - 1, 0, -1):
			var j: int = rng.randi_range(0, i)
			var t: int = reihenfolge[i]
			reihenfolge[i] = reihenfolge[j]
			reihenfolge[j] = t
		var kern: Kern = _kern()
		_registrieren(kern, systeme, reihenfolge)

		var gestartet: bool = kern.starten()
		kern.abschnitte_schreiben()
		kern.ableiten(LesesichtRegister.new())
		kern.invarianten_sammeln()

		assert_bool(gestartet).is_true()
		assert_array(_nur(protokoll, "schreiben")).is_equal(_erwartet_in_ordnung("schreiben"))
		assert_array(_nur(protokoll, "ableiten")).is_equal(_erwartet_in_ordnung("ableiten"))
		assert_array(_nur(protokoll, "invarianten")).is_equal(_erwartet_in_ordnung("invarianten"))


func test_abschnitte_schreiben_liefert_schluessel_und_version_in_systemordnung() -> void:
	var protokoll: Array[String] = []
	var kern: Kern = _kern()
	_registrieren(kern, _systeme(protokoll), [8, 7, 6, 5, 4, 3, 2, 1, 0])
	kern.starten()

	var abschnitte: Array[AbschnittSchreiber] = kern.abschnitte_schreiben()

	# Vorn steht der Abschnitt `kern` (Story spielstand/044).
	assert_int(abschnitte.size()).is_equal(10)
	assert_str(String(abschnitte[0].schluessel)).is_equal("kern")
	for i: int in 9:
		assert_str(String(abschnitte[i + 1].schluessel)).is_equal(String(Kern.SYSTEMORDNUNG[i]))
		assert_int(abschnitte[i + 1].version).is_equal(3)
		assert_array(abschnitte[i + 1].werte()).is_equal([7])


# --- AC 2: fehlende Stelle, doppelter Schlüssel ---

func test_fehlende_ordnungsstelle_laesst_start_scheitern() -> void:
	var protokoll: Array[String] = []
	var kern: Kern = _kern()
	_registrieren(kern, _systeme(protokoll), [0, 1, 2, 3, 4, 5, 6, 7])

	var gestartet: bool = kern.starten()

	assert_bool(gestartet).is_false()
	assert_str(kern.startfehler()).contains("ereignisse")
	assert_array(protokoll).is_empty()


func test_doppelter_schluessel_laesst_start_scheitern() -> void:
	var protokoll: Array[String] = []
	var kern: Kern = _kern()
	var systeme: Array[TestSystem] = _systeme(protokoll)
	_registrieren(kern, systeme, [0, 1, 2, 3, 4, 5, 6, 7, 8])
	kern.modul_registrieren(TestSystem.new(&"fracht", protokoll))

	var gestartet: bool = kern.starten()

	assert_bool(gestartet).is_false()
	assert_str(kern.startfehler()).contains("fracht")
	assert_array(protokoll).is_empty()


# --- AC 3: unbekannter Schlüssel ---

func test_schluessel_ausserhalb_der_ordnung_laesst_start_scheitern() -> void:
	var protokoll: Array[String] = []
	var kern: Kern = _kern()
	_registrieren(kern, _systeme(protokoll), [0, 1, 2, 3, 4, 5, 6, 7, 8])
	kern.modul_registrieren(TestSystem.new(&"hafenmeister", protokoll))

	var gestartet: bool = kern.starten()

	assert_bool(gestartet).is_false()
	assert_str(kern.startfehler()).contains("hafenmeister")


func test_modul_registrieren_speichert_nur_und_prueft_nicht() -> void:
	var protokoll: Array[String] = []
	var kern: Kern = _kern()

	kern.modul_registrieren(TestSystem.new(&"hafenmeister", protokoll))

	assert_str(kern.startfehler()).is_empty()


# --- AC 4: sieben Hooks mit Standardrumpf ---

func test_hooks_haben_standardrumpf() -> void:
	var system: MinimalSystem = MinimalSystem.new()

	system.startzustand_anlegen(Gruendung.new(), LesesichtRegister.new())
	system.nach_laden_ableiten(LesesichtRegister.new())
	system.abschluss_nach_aufruf()
	system.apis_verdrahten(ApiRegister.new(&"identitaet", {}))
	system.nach_laden(Ladekontext.new())

	assert_array(system.invarianten()).is_empty()
	assert_int(system.fehlerzaehler()).is_equal(0)


func test_ladekontext_hat_lesesichten_und_regeldaten_gewechselt() -> void:
	var ladekontext: Ladekontext = Ladekontext.new()

	assert_bool(ladekontext.regeldaten_gewechselt).is_false()
	assert_object(ladekontext.lesesichten).is_null()
	ladekontext.lesesichten = LesesichtRegister.new()
	ladekontext.regeldaten_gewechselt = true
	assert_bool(ladekontext.regeldaten_gewechselt).is_true()


# --- AC 5: apis_verdrahten genau einmal, in Systemordnung, vor Laden; Matrix ---

func test_apis_verdrahten_einmal_je_system_in_systemordnung_vor_allem_anderen() -> void:
	var protokoll: Array[String] = []
	var systeme: Array[TestSystem] = _systeme(protokoll)
	var kern: Kern = _kern()
	_registrieren(kern, systeme, [4, 0, 8, 2, 6, 1, 7, 3, 5])

	var gestartet: bool = kern.starten()
	kern.ableiten(LesesichtRegister.new())

	assert_bool(gestartet).is_true()
	var erwartet: Array[String] = _erwartet_in_ordnung("verdrahten")
	assert_array(protokoll.slice(0, 9)).is_equal(erwartet)
	for system: TestSystem in systeme:
		assert_int(system.verdrahtet_zaehler).is_equal(1)
	assert_str(protokoll[9]).starts_with("ableiten:")


func test_zweiter_start_ruft_apis_verdrahten_nicht_noch_einmal_und_ist_ein_startfehler() -> void:
	var protokoll: Array[String] = []
	var systeme: Array[TestSystem] = _systeme(protokoll)
	var kern: Kern = _kern()
	_registrieren(kern, systeme, [0, 1, 2, 3, 4, 5, 6, 7, 8])
	kern.starten()

	var zweiter: bool = kern.starten()

	assert_bool(zweiter).is_false()
	assert_str(kern.startfehler()).is_not_empty()
	for system: TestSystem in systeme:
		assert_int(system.verdrahtet_zaehler).is_equal(1)


func test_register_gibt_angemeldete_api_in_matrixrichtung_heraus() -> void:
	var protokoll: Array[String] = []
	var systeme: Array[TestSystem] = _systeme(protokoll)
	systeme[2].anfragen = [[&"liniennetz", &"LiniennetzApi"], [&"engpass", &"EngpassApi"]]
	systeme[1].anfragen = [[&"schiffe", &"UmlaufQuelle"]]
	var liniennetz_api: TestApi = TestApi.new()
	var engpass_api: TestApi = TestApi.new()
	var umlauf: TestApi = TestApi.new()
	var kern: Kern = _kern()
	kern.api_anmelden(&"liniennetz", &"LiniennetzApi", liniennetz_api)
	kern.api_anmelden(&"engpass", &"EngpassApi", engpass_api)
	kern.api_anmelden(&"schiffe", &"UmlaufQuelle", umlauf)
	_registrieren(kern, systeme, [0, 1, 2, 3, 4, 5, 6, 7, 8])

	var gestartet: bool = kern.starten()

	assert_bool(gestartet).is_true()
	assert_object(systeme[2].geholt["liniennetz:LiniennetzApi"]).is_same(liniennetz_api)
	assert_object(systeme[2].geholt["engpass:EngpassApi"]).is_same(engpass_api)
	assert_object(systeme[1].geholt["schiffe:UmlaufQuelle"]).is_same(umlauf)


func test_anfrage_ausserhalb_der_matrix_laesst_start_scheitern() -> void:
	var protokoll: Array[String] = []
	var systeme: Array[TestSystem] = _systeme(protokoll)
	# Ereignisse -> Schiffe steht nicht in der Matrix.
	systeme[8].anfragen = [[&"schiffe", &"SchiffeApi"]]
	var kern: Kern = _kern()
	kern.api_anmelden(&"schiffe", &"SchiffeApi", TestApi.new())
	_registrieren(kern, systeme, [0, 1, 2, 3, 4, 5, 6, 7, 8])

	var gestartet: bool = kern.starten()

	assert_bool(gestartet).is_false()
	assert_str(kern.startfehler()).contains("ereignisse")
	assert_str(kern.startfehler()).contains("SchiffeApi")


func test_anfrage_in_matrixrichtung_ohne_angemeldete_api_laesst_start_scheitern() -> void:
	var protokoll: Array[String] = []
	var systeme: Array[TestSystem] = _systeme(protokoll)
	systeme[2].anfragen = [[&"liniennetz", &"LiniennetzApi"]]
	var kern: Kern = _kern()
	_registrieren(kern, systeme, [0, 1, 2, 3, 4, 5, 6, 7, 8])

	var gestartet: bool = kern.starten()

	assert_bool(gestartet).is_false()
	assert_str(kern.startfehler()).contains("LiniennetzApi")


func test_anmeldung_ausserhalb_der_matrix_oder_doppelt_ist_ein_startfehler() -> void:
	var kern_a: Kern = _kern()
	kern_a.api_anmelden(&"ki", &"KiApi", TestApi.new())
	var kern_b: Kern = _kern()
	kern_b.api_anmelden(&"engpass", &"EngpassApi", TestApi.new())
	kern_b.api_anmelden(&"engpass", &"EngpassApi", TestApi.new())

	assert_str(kern_a.startfehler()).contains("KiApi")
	assert_str(kern_b.startfehler()).contains("EngpassApi")
	assert_bool(kern_a.starten()).is_false()
	assert_bool(kern_b.starten()).is_false()


func test_register_gilt_je_aufrufer_nicht_fuer_andere() -> void:
	# Schiffe -> Liniennetz ist erlaubt; Wirtschaft -> Liniennetz nicht.
	var protokoll: Array[String] = []
	var systeme: Array[TestSystem] = _systeme(protokoll)
	systeme[5].anfragen = [[&"liniennetz", &"LiniennetzApi"]]
	var kern: Kern = _kern()
	kern.api_anmelden(&"liniennetz", &"LiniennetzApi", TestApi.new())
	_registrieren(kern, systeme, [0, 1, 2, 3, 4, 5, 6, 7, 8])

	assert_bool(kern.starten()).is_false()
	assert_str(kern.startfehler()).contains("wirtschaft")


# --- AC 6: nach_laden nur beim Laden, in Systemordnung ---

func test_nach_laden_laeuft_in_systemordnung_nach_allen_ableitungen() -> void:
	var protokoll: Array[String] = []
	var kern: Kern = _kern()
	_registrieren(kern, _systeme(protokoll), [3, 1, 4, 0, 8, 5, 2, 7, 6])
	kern.starten()
	protokoll.clear()
	var ladekontext: Ladekontext = Ladekontext.new()
	ladekontext.lesesichten = LesesichtRegister.new()
	ladekontext.regeldaten_gewechselt = true

	kern.ableiten(ladekontext.lesesichten)
	kern.nach_laden(ladekontext)

	var erwartet: Array[String] = _erwartet_in_ordnung("ableiten")
	for schluessel: StringName in Kern.SYSTEMORDNUNG:
		erwartet.append("nach_laden:%s:true" % schluessel)
	assert_array(protokoll).is_equal(erwartet)


func test_ableiten_nach_gruendung_oder_fork_ruft_nach_laden_nicht() -> void:
	var protokoll: Array[String] = []
	var kern: Kern = _kern()
	_registrieren(kern, _systeme(protokoll), [0, 1, 2, 3, 4, 5, 6, 7, 8])
	kern.starten()
	protokoll.clear()

	kern.ableiten(LesesichtRegister.new())

	assert_array(_nur(protokoll, "nach_laden")).is_empty()
	assert_array(_nur(protokoll, "ableiten")).is_equal(_erwartet_in_ordnung("ableiten"))


func test_hooks_vor_dem_start_sind_wirkungslos() -> void:
	var protokoll: Array[String] = []
	var kern: Kern = _kern()
	_registrieren(kern, _systeme(protokoll), [0, 1, 2, 3, 4, 5, 6, 7, 8])

	kern.ableiten(LesesichtRegister.new())
	kern.nach_laden(Ladekontext.new())

	assert_array(protokoll).is_empty()


# --- Abschnittsschreiber und -leser (Wertbaum, Story 001) ---

func test_schreiber_werte_lassen_sich_kodieren_und_vom_leser_lesen() -> void:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	schreiber.ganzzahl(-5)
	schreiber.text("Kai")
	schreiber.liste([1, 2, 3])
	schreiber.tabelle({2: 20, 1: 10})

	var kodiert: WertbaumKodierer.Ergebnis = schreiber.kodieren()
	var leser: AbschnittLeser = AbschnittLeser.new(schreiber.werte())

	assert_bool(kodiert.ok).is_true()
	assert_int(leser.ganzzahl()).is_equal(-5)
	assert_str(leser.text()).is_equal("Kai")
	assert_array(leser.liste()).is_equal([1, 2, 3])
	assert_dict(leser.tabelle()).is_equal({2: 20, 1: 10})
	assert_bool(leser.ok()).is_true()
	assert_bool(leser.am_ende()).is_true()


func test_leser_meldet_falsche_art_und_zu_wenige_werte_als_nicht_ok() -> void:
	var leser: AbschnittLeser = AbschnittLeser.new([5])

	var falsch: String = leser.text()
	var danach: int = leser.ganzzahl()

	assert_str(falsch).is_empty()
	assert_int(danach).is_equal(0)
	assert_bool(leser.ok()).is_false()
