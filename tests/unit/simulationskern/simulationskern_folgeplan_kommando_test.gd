## Story 058: Der Folgeplan reiht auch nach angewendeten Kommandos und über Systemgrenzen ein (ADR-0005 §1).
extends GdUnitTestSuite

const ART_KMD: StringName = &"kmd"
const ART_PLAN: StringName = &"plan_art"
const PHASE_PLAN: int = 40
const QUELLE: int = 3
const T: int = 100

var _schlange: EreignisWarteschlange
var _zeit: Spielzeit
var _fehler: Fehlerzaehler
var _a: SystemA
var _b: SystemB
var _haken_gross: Array[int] = []


## Besitzt Kommando und Ereignis `kmd`; plant im Kommando bei sich und, wenn gesetzt, synchron bei B.
class SystemA extends TestSystemBasis:
	var plan: Array[Ereignis] = []
	var plan_zeit: int = -1
	var bei_b: SystemB = null

	func kommandoarten() -> Array[StringName]:
		return [ART_KMD]

	func ereignisarten() -> Array[StringName]:
		return [ART_KMD]

	func geplante_ereignisse() -> Array[Ereignis]:
		return plan

	func kommando_anwenden(kommando: Kommando) -> Wirkung:
		if plan_zeit >= 0:
			plan.append(SystemA.bauen(ART_PLAN, kommando.zeitstempel + plan_zeit, 1))
		if bei_b != null:
			bei_b.plan.append(SystemA.bauen(ART_PLAN, kommando.zeitstempel + 5, 2))
		return Wirkung.new()

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		if bei_b != null and ereignis.art == ART_KMD:
			bei_b.plan.append(SystemA.bauen(ART_PLAN, ereignis.zeit + 5, 2))

	static func bauen(art: StringName, zeit: int, nummer: int) -> Ereignis:
		var e: Ereignis = Ereignis.new()
		e.art = art
		e.zeit = zeit
		e.quelle = QUELLE
		e.nummer = nummer
		return e


## Besitzt `plan_art`; Plan wird von außen gefüllt; zeichnet gelaufene Ereignisse auf.
class SystemB extends TestSystemBasis:
	var plan: Array[Ereignis] = []
	var gelaufen: Array[int] = []

	func ereignisarten() -> Array[StringName]:
		return [ART_PLAN]

	func geplante_ereignisse() -> Array[Ereignis]:
		return plan

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		gelaufen.append(ereignis.zeit)


func before_test() -> void:
	_schlange = EreignisWarteschlange.new()
	_zeit = Spielzeit.new(0)
	_fehler = Fehlerzaehler.new()
	_a = SystemA.new(&"a")
	_b = SystemB.new(&"b")
	_haken_gross = []


func _lauf(a_im_plan: bool = true, b_im_plan: bool = true) -> EreignisLauf:
	var systeme: Array[Fachsystem] = [_a, _b]
	var lauf: EreignisLauf = EreignisLauf.new(_schlange, _zeit, _fehler, systeme, 100)
	var schluessel: Array[StringName] = []
	if a_im_plan:
		schluessel.append(&"a")
	if b_im_plan:
		schluessel.append(&"b")
	lauf.folgeplan_setzen(schluessel)
	lauf.phasen_setzen({ART_PLAN: PHASE_PLAN, ART_KMD: 50})
	lauf.kommando_haken_setzen(func(_k: Kommando, _i: int, _s: int, _w: Wirkung) -> void:
		_haken_gross.append(_schlange.groesse()))
	return lauf


func _kommando(zeit: int = T) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART_KMD
	k.zeitstempel = zeit
	k.quelle = QUELLE
	return k


# --- AC-1 ---

func test_ac1_kommando_plant_eintrag_er_laeuft_bei_t_plus_5_und_der_haken_sieht_ihn() -> void:
	var lauf: EreignisLauf = _lauf()
	_a.plan_zeit = 5
	_b.plan = []
	_a.bei_b = null
	# Plan von A gehört zu A: A muss als Plan-System angemeldet sein, die Art `plan_art` gehört B.
	assert_bool(lauf.kommando_einreihen(_kommando(), 0)).is_true()
	lauf.bis(T)
	assert_array(_haken_gross).contains_exactly([1])
	assert_bool(_schlange.enthaelt(ART_PLAN, QUELLE, 1)).is_true()
	lauf.bis(T + 5)
	assert_array(_b.gelaufen).contains_exactly([T + 5])
	assert_int(_fehler.wert).is_equal(0)


# --- AC-2 ---

func test_ac2_kommando_plant_ueber_systemgrenze_bei_b() -> void:
	var lauf: EreignisLauf = _lauf()
	_a.bei_b = _b
	lauf.kommando_einreihen(_kommando(), 0)
	lauf.bis(T)
	assert_bool(_schlange.enthaelt(ART_PLAN, QUELLE, 2)).is_true()
	lauf.bis(T + 5)
	assert_array(_b.gelaufen).contains_exactly([T + 5])
	assert_int(_fehler.wert).is_equal(0)


func test_ac2_ereignis_plant_ueber_systemgrenze_bei_b() -> void:
	var lauf: EreignisLauf = _lauf()
	_a.bei_b = _b
	lauf.ereignis_planen(SystemA.bauen(ART_KMD, T, 9), 50)
	lauf.bis(T)
	assert_bool(_schlange.enthaelt(ART_PLAN, QUELLE, 2)).is_true()
	lauf.bis(T + 5)
	assert_array(_b.gelaufen).contains_exactly([T + 5])
	assert_int(_fehler.wert).is_equal(0)


func test_ac2_system_ohne_folgeplan_wird_nicht_gefragt() -> void:
	var lauf: EreignisLauf = _lauf(true, false)
	_a.bei_b = _b
	lauf.kommando_einreihen(_kommando(), 0)
	lauf.bis(T)
	assert_int(_schlange.groesse()).is_equal(0)


# --- AC-3 ---

func test_ac3_eintrag_in_der_sekunde_des_kommandos_entfaellt_ohne_e() -> void:
	var lauf: EreignisLauf = _lauf()
	_a.plan_zeit = 0
	lauf.kommando_einreihen(_kommando(), 0)
	lauf.bis(T)
	assert_int(_schlange.groesse()).is_equal(0)
	assert_int(_fehler.wert).is_equal(0)


func test_ac3_eintrag_bei_t_plus_1_wird_eingereiht() -> void:
	var lauf: EreignisLauf = _lauf()
	_a.plan_zeit = 1
	lauf.kommando_einreihen(_kommando(), 0)
	lauf.bis(T)
	assert_int(_schlange.groesse()).is_equal(1)
	assert_int(_fehler.wert).is_equal(0)


# --- AC-4 ---

func test_ac4_verworfenes_kommando_reiht_nichts_ein() -> void:
	var lauf: EreignisLauf = _lauf()
	_a.plan_zeit = 5
	var k: Kommando = _kommando()
	k.verworfen = true
	lauf.kommando_einreihen(k, 0)
	lauf.bis(T)
	assert_int(_schlange.groesse()).is_equal(0)
	assert_int(_haken_gross.size()).is_equal(0)


func test_ac4_journal_kommando_vom_vorpruefer_verworfen_reiht_nichts_ein() -> void:
	var lauf: EreignisLauf = _lauf()
	_a.plan_zeit = 5
	lauf.journal_pruefung_setzen(func(_k: Kommando, _i: int) -> bool: return false)
	lauf.kommando_einreihen(_kommando(), 0, true)
	lauf.bis(T)
	assert_int(_schlange.groesse()).is_equal(0)


func test_ac4_zweimal_geliefert_steht_einmal_in_der_schlange() -> void:
	var lauf: EreignisLauf = _lauf()
	_a.plan_zeit = 5
	lauf.kommando_einreihen(_kommando(), 0)
	lauf.kommando_einreihen(_kommando(T + 1), 1)
	lauf.bis(T + 1)
	assert_int(_schlange.groesse()).is_equal(1)
	assert_int(_fehler.wert).is_equal(0)


func test_ac4_neu_geplante_fahrt_mit_gleicher_nummer_in_spaeterer_zeit_kommt_nach_dem_lauf_wieder() -> void:
	# Die Nummer bleibt über Fahrten gleich: Nach dem Lauf des ersten Eintrags ist die Identität frei.
	var lauf: EreignisLauf = _lauf()
	_a.plan_zeit = 5
	lauf.kommando_einreihen(_kommando(), 0)
	lauf.bis(T + 5)
	_a.plan.clear()
	_a.plan_zeit = 5
	lauf.kommando_einreihen(_kommando(T + 10), 1)
	lauf.bis(T + 10)
	assert_bool(_schlange.enthaelt(ART_PLAN, QUELLE, 1)).is_true()
	assert_int(_fehler.wert).is_equal(0)


# --- AC-5 ---

func test_ac5_kommando_im_fork_reiht_nur_in_die_schlange_des_forks_ein() -> void:
	var lauf: EreignisLauf = _lauf()
	_a.plan_zeit = 5
	var schlange2: EreignisWarteschlange = _schlange.duplizieren()
	var zeit2: Spielzeit = Spielzeit.new(0)
	var fehler2: Fehlerzaehler = Fehlerzaehler.new()
	var a2: SystemA = SystemA.new(&"a")
	a2.plan_zeit = 5
	var systeme: Array[Fachsystem] = [a2, SystemB.new(&"b")]
	var fork: EreignisLauf = lauf.duplizieren(schlange2, zeit2, fehler2, systeme)
	fork.kommando_einreihen(_kommando(), 0)
	fork.bis(T)
	assert_int(schlange2.groesse()).is_equal(1)
	assert_int(_schlange.groesse()).is_equal(0)
	assert_int(_fehler.wert).is_equal(0)


# --- AC-6 ---

func test_ac6_zwei_laeufe_mit_demselben_kommando_haben_dieselbe_schlange() -> void:
	var lauf: EreignisLauf = _lauf()
	_a.plan_zeit = 5
	_a.bei_b = _b
	lauf.kommando_einreihen(_kommando(), 0)
	lauf.bis(T)
	var erste: Array[Ereignis] = _schlange.eintraege_kopieren()
	before_test()
	var lauf2: EreignisLauf = _lauf()
	_a.plan_zeit = 5
	_a.bei_b = _b
	lauf2.kommando_einreihen(_kommando(), 0)
	lauf2.bis(T)
	var zweite: Array[Ereignis] = _schlange.eintraege_kopieren()
	assert_int(erste.size()).is_equal(zweite.size())
	for i: int in erste.size():
		assert_int(erste[i].zeit).is_equal(zweite[i].zeit)
		assert_int(erste[i].nummer).is_equal(zweite[i].nummer)


# --- AC-8 ---

## Uhr des Messlaufs: echte Wanduhr; Zusicherungen hängen nie an ihr.
class WanduhrScheibe extends FakeScheibe:
	func messen_us() -> int:
		return Time.get_ticks_usec()


func _sonde(messbau: bool, scheibe: ScheibenPort) -> EreignisKostenSonde:
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	einstellungen.messbau = messbau
	einstellungen.einfrieren()
	var sonde: EreignisKostenSonde = EreignisKostenSonde.new(einstellungen, scheibe, 10000, 2000)
	sonde.einreihen_messung_setzen(true)
	return sonde


func test_ac8_sonde_bucht_jedes_einreihen_im_messbau_mit_virtueller_uhr() -> void:
	var sonde: EreignisKostenSonde = _sonde(true, FakeScheibe.new(8667, 7, 0))
	var lauf: EreignisLauf = _lauf()
	lauf.sonde_setzen(sonde)
	_a.plan_zeit = 5
	lauf.kommando_einreihen(_kommando(), 0)
	lauf.bis(T + 5)
	# Ein Kommando und ein Ereignis (plan_art): zwei Einreihungen, je 7 us auf der virtuellen Uhr.
	assert_int(sonde.einreihen_anzahl()).is_equal(2)
	assert_int(sonde.einreihen_summe_us()).is_equal(14)
	assert_int(sonde.einreihen_maximum_us()).is_equal(7)


func test_ac8_ohne_messbau_keine_uhrlesung_und_keine_werte() -> void:
	var sonde: EreignisKostenSonde = _sonde(false, FakeScheibe.new(8667, 7, 0))
	var lauf: EreignisLauf = _lauf()
	lauf.sonde_setzen(sonde)
	_a.plan_zeit = 5
	lauf.kommando_einreihen(_kommando(), 0)
	lauf.bis(T + 5)
	assert_int(sonde.einreihen_anzahl()).is_equal(0)
	assert_int(sonde.einreihen_summe_us()).is_equal(0)


# Messlauf mit der Wanduhr: 300 Kommandos je ein Folgeeintrag (die Planliste des Testsystems wächst mit; Einreihen ist je Aufruf linear in ihr). Gedruckt wird für die Completion Notes; kein Grenzwert.
func test_ac8_messlauf_wanduhr_gibt_anteil_des_einreihens_aus() -> void:
	var sonde: EreignisKostenSonde = _sonde(true, WanduhrScheibe.new())
	var lauf: EreignisLauf = _lauf()
	lauf.sonde_setzen(sonde)
	_a.plan_zeit = 5
	var n: int = 300
	for i: int in n:
		var k: Kommando = _kommando(T + i)
		lauf.kommando_einreihen(k, i)
	lauf.bis(T + n + 10)
	print("MESS058 einreihen anzahl=%d summe_us=%d max_us=%d" % [sonde.einreihen_anzahl(),
			sonde.einreihen_summe_us(), sonde.einreihen_maximum_us()])
	for art: StringName in sonde.arten():
		print("MESS058 art=%s anzahl=%d summe_us=%d max_us=%d" % [art, sonde.anzahl(art),
				sonde.summe_us(art), sonde.maximum_us(art)])
	assert_int(sonde.einreihen_anzahl()).is_greater(0)


func test_ac8_ohne_eingeschaltete_messung_bleibt_die_uhr_unberuehrt() -> void:
	var scheibe: FakeScheibe = FakeScheibe.new(8667, 7, 0)
	var sonde: EreignisKostenSonde = _sonde(true, scheibe)
	sonde.einreihen_messung_setzen(false)
	var lauf: EreignisLauf = _lauf()
	lauf.sonde_setzen(sonde)
	_a.plan_zeit = 5
	lauf.kommando_einreihen(_kommando(), 0)
	lauf.bis(T + 5)
	assert_int(sonde.einreihen_anzahl()).is_equal(0)
	# Nur das Ereignis `plan_art` liest die Uhr (zwei Lesungen zu je 7 us), das Einreihen nicht.
	assert_int(sonde.summe_us(ART_PLAN)).is_equal(7)
