## Prüft die Verdrahtung des Kodierens in Scheiben im Kern (Spielstand-Story 048, ADR-0002 §10, GDD Regeln 8 und 10):
## Standardverhalten des [SpeicherPort], Weg des [Laden] am Ereignisrand, Reihenfolge im [RechenPlaner] (nach Live,
## vor Prognose), [KodierRechner] und der Wert `c_max_us` des Kerns.
extends GdUnitTestSuite

const C_MAX_US: int = 2000


## Port, der die Aufrufe zählt; die Scheibenwege überschreibt er nicht (Standardverhalten).
class ZaehlPort extends SpeicherPort:
	var platz_aufrufe: int = 0

	func laden_starten(_regeln: Regeldaten) -> void:
		pass

	func platz_schreiben(_abschnitte: Dictionary, _kopf: PlatzKopf) -> int:
		platz_aufrufe += 1
		return 5

	func journal_anhaengen(_i: int, _k: Kommando) -> int:
		return 0

	func journal_kuerzen(_e: int) -> int:
		return 0

	func klein_schreiben(_s: StringName, _w: int) -> int:
		return 0

	func schreibt() -> bool:
		return false

	func generation() -> int:
		return 1

	func welt_anlegen(_a: Dictionary, _k: PlatzKopf) -> int:
		return 0


## Port mit eigenen Scheibenwegen; hält das Kodieren so lange offen, wie der Test es will.
class SchichtPort extends ZaehlPort:
	var scheiben_aufrufe: int = 0
	var letzte_c_max: int = -1
	var letztes_log_ende: int = -2
	var offen: bool = false
	var letztes_budget: int = -1

	func platz_schreiben_in_scheiben(_a: Dictionary, _k: PlatzKopf, c_max_us: int, log_ende: int) -> int:
		scheiben_aufrufe += 1
		letzte_c_max = c_max_us
		letztes_log_ende = log_ende
		offen = true
		return 9

	func kodieren_offen() -> bool:
		return offen

	func kodieren_scheibe(_scheiben: ScheibenPort, budget_us: int) -> bool:
		letztes_budget = budget_us
		return true


class LogRechner extends RechenPlaner.Rechner:
	var name: String
	var log: Array[String]
	var arbeit: bool = true
	var verbrauch: int = 0

	func _init(n: String, l: Array[String], v: int = 0) -> void:
		name = n
		log = l
		verbrauch = v

	func hat_arbeit() -> bool:
		return arbeit

	func rechnen(budget_us: int) -> int:
		log.append("%s:%d" % [name, budget_us])
		return verbrauch


class LogPrognose extends RechenPlaner.PrognoseRechner:
	var log: Array[String]

	func _init(l: Array[String]) -> void:
		log = l

	func hat_arbeit() -> bool:
		return true

	func rechnen(budget_us: int) -> int:
		log.append("prognose:%d" % budget_us)
		return 0


# Standardverhalten: Fakes ohne Scheibenweg bleiben unverändert
func test_der_standardweg_in_scheiben_schreibt_in_einem_zug() -> void:
	var port: ZaehlPort = ZaehlPort.new()

	var id: int = port.platz_schreiben_in_scheiben({}, PlatzKopf.new(), C_MAX_US, 3)

	assert_int(id).is_equal(5)
	assert_int(port.platz_aufrufe).is_equal(1)
	assert_bool(port.kodieren_offen()).is_false()
	assert_bool(port.kodieren_scheibe(FakeScheibe.new(), 100)).is_false()


# AC-1: Weg am Ereignisrand
func test_laden_nimmt_mit_c_max_den_scheibenweg_und_reicht_log_ende_durch() -> void:
	var port: SchichtPort = SchichtPort.new()
	var laden: Laden = Laden.new(port)

	laden.platz_sichern({}, PlatzKopf.new(), 12, C_MAX_US)

	assert_int(port.scheiben_aufrufe).is_equal(1)
	assert_int(port.platz_aufrufe).is_equal(0)
	assert_int(port.letzte_c_max).is_equal(C_MAX_US)
	assert_int(port.letztes_log_ende).is_equal(12)


# `c_max_us` 0 verlangt einen Zug. Das Log-Ende geht trotzdem mit, sonst kürzt der Spielstand das Journal nie (Story
# spielstand/053).
func test_laden_ohne_c_max_verlangt_einen_zug_und_nennt_das_log_ende() -> void:
	var port: SchichtPort = SchichtPort.new()

	Laden.new(port).platz_sichern({}, PlatzKopf.new(), 12)

	assert_int(port.scheiben_aufrufe).is_equal(1)
	assert_int(port.letzte_c_max).is_equal(0)
	assert_int(port.letztes_log_ende).is_equal(12)


func test_port_ohne_scheibenweg_schreibt_ohne_c_max_in_einem_zug() -> void:
	var port: ZaehlPort = ZaehlPort.new()

	Laden.new(port).platz_sichern({}, PlatzKopf.new(), 12)

	assert_int(port.platz_aufrufe).is_equal(1)


func test_laden_meldet_nicht_gesichert_wenn_der_scheibenweg_minus_eins_liefert() -> void:
	var laden: Laden = Laden.new(SchichtPortAbgelehnt.new())

	laden.platz_sichern({}, PlatzKopf.new(), 1, C_MAX_US)

	assert_bool(laden.nicht_gesichert()).is_true()


class SchichtPortAbgelehnt extends SchichtPort:
	func platz_schreiben_in_scheiben(_a: Dictionary, _k: PlatzKopf, _c: int, _l: int) -> int:
		return -1


# AC-2: Reihenfolge im Planer
func test_der_planer_kodiert_nach_live_und_vor_der_prognose_hoechstens_mit_seinem_anteil() -> void:
	var log: Array[String] = []
	var planer: RechenPlaner = RechenPlaner.new(FakeScheibe.new(1000), 25)
	planer.live_setzen(LogRechner.new("live", log, 300))
	planer.kodierer_setzen(LogRechner.new("kodieren", log, 200), 25)
	planer.prognose_setzen(LogPrognose.new(log))

	planer.durchlauf(KernZustand.LIVE, true)

	# Der Hauptverlauf rechnet mit dem Rest nach dem Anteil (750, verbraucht 300); der Kodierer erhält höchstens 250 (verbraucht 200), die Prognose den Rest (500).
	assert_array(log).is_equal(["live:750", "kodieren:250", "prognose:500"] as Array[String])


# Stillstand im Nachholen: Der Hauptverlauf verbraucht alles, das Kodieren bekommt trotzdem seinen Anteil
func test_der_kodierer_bekommt_seinen_anteil_auch_wenn_der_hauptverlauf_alles_verbraucht() -> void:
	var log: Array[String] = []
	var planer: RechenPlaner = RechenPlaner.new(FakeScheibe.new(1000), 25)
	planer.live_setzen(LogRechner.new("haupt", log, 100000))
	planer.kodierer_setzen(LogRechner.new("kodieren", log, 250), 25)

	planer.durchlauf(KernZustand.NACHHOLEN, true)

	assert_array(log).is_equal(["haupt:750", "kodieren:250"] as Array[String])


func test_die_prognose_verhungert_nicht_wenn_der_kodierer_alles_verbrauchen_will() -> void:
	var log: Array[String] = []
	var planer: RechenPlaner = RechenPlaner.new(FakeScheibe.new(1000), 25)
	planer.kodierer_setzen(LogRechner.new("kodieren", log, 100000), 25)
	planer.prognose_setzen(LogPrognose.new(log))

	planer.durchlauf(KernZustand.LIVE, true)

	assert_array(log).is_equal(["kodieren:250", "prognose:750"] as Array[String])


func test_ohne_anteil_kodiert_der_planer_nicht() -> void:
	var log: Array[String] = []
	var planer: RechenPlaner = RechenPlaner.new(FakeScheibe.new(1000), 25)
	planer.kodierer_setzen(LogRechner.new("kodieren", log), 0)

	planer.durchlauf(KernZustand.LIVE, true)

	assert_array(log).is_empty()


func test_der_planer_ruft_den_kodierer_ohne_arbeit_nicht_auf() -> void:
	var log: Array[String] = []
	var planer: RechenPlaner = RechenPlaner.new(FakeScheibe.new(1000), 25)
	var kodierer: LogRechner = LogRechner.new("kodieren", log)
	kodierer.arbeit = false
	planer.kodierer_setzen(kodierer, 25)

	planer.durchlauf(KernZustand.LIVE, true)

	assert_array(log).is_empty()


func test_der_planer_kodiert_auch_im_nachholen() -> void:
	var log: Array[String] = []
	var planer: RechenPlaner = RechenPlaner.new(FakeScheibe.new(1000), 25)
	planer.live_setzen(LogRechner.new("haupt", log, 100))
	planer.kodierer_setzen(LogRechner.new("kodieren", log, 0), 25)

	planer.durchlauf(KernZustand.NACHHOLEN, true)

	assert_array(log).is_equal(["haupt:750", "kodieren:250"] as Array[String])


# AC-2: Der Rechner reicht das Budget an den Port, höchstens c_max_us je Scheibe deckelt der Kodierer selbst
func test_der_kodier_rechner_folgt_dem_port() -> void:
	var port: SchichtPort = SchichtPort.new()
	var scheiben: FakeScheibe = FakeScheibe.new(1000, 40)
	var rechner: KodierRechner = KodierRechner.new(port, scheiben)

	assert_bool(rechner.hat_arbeit()).is_false()
	port.offen = true
	assert_bool(rechner.hat_arbeit()).is_true()
	var verbraucht: int = rechner.rechnen(500)

	assert_int(port.letztes_budget).is_equal(500)
	# Zwei Aufrufe von messen_us() mit je 40 µs der Fake-Scheibe: genau ein Zuwachs.
	assert_int(verbraucht).is_equal(40)


# AC-1: Der Kern liest c_max_us aus Klasse B
func test_der_kern_kennt_c_max_us_aus_klasse_b() -> void:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, SchichtPort.new(), sz.regeln, null, KernEinstellungen.new())

	assert_int(kern.c_max_us()).is_equal(0)
	assert_bool(kern.klasse_b_uebernehmen(Fracht30Lauf.klasse_b_lesen())).is_true()
	assert_int(kern.c_max_us()).is_equal(C_MAX_US)


func test_kodier_anteil_gilt_standard_25_und_muss_zwischen_1_und_100_liegen() -> void:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, SchichtPort.new(), sz.regeln, null, KernEinstellungen.new())
	var block: Dictionary = Fracht30Lauf.klasse_b_lesen()
	block.erase("kodier_anteil")
	assert_bool(kern.klasse_b_uebernehmen(block)).is_true()

	block["kodier_anteil"] = "0"
	assert_bool(kern.klasse_b_uebernehmen(block)).is_false()
	block["kodier_anteil"] = "101"
	assert_bool(kern.klasse_b_uebernehmen(block)).is_false()
	block["kodier_anteil"] = "40"
	assert_bool(kern.klasse_b_uebernehmen(block)).is_true()
