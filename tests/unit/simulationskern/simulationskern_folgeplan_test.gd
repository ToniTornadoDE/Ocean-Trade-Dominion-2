## Story 056 AC-1 und AC-2: Der Folgeplan reiht nach Identität `(art, quelle, nummer)` ein; die Warteschlange führt
## dafür einen Index.
extends GdUnitTestSuite

const SCHLUESSEL: StringName = &"plan"
const ART_X: StringName = &"x"
const ART_Y: StringName = &"y"
const ART_W: StringName = &"w"
const PHASE_X: int = 40
const PHASE_Y: int = 30
const QUELLE: int = 5

var _schlange: EreignisWarteschlange
var _zeit: Spielzeit
var _fehler: Fehlerzaehler
var _system: PlanSystem
var _gemeldet: Array[Array] = []


## Testsystem mit einem Plan, den der Test frei setzt.
class PlanSystem extends TestSystemBasis:
	var plan: Array[Ereignis] = []
	var gelaufen: Array[Ereignis] = []

	func ereignisarten() -> Array[StringName]:
		return [&"x", &"y", &"w"]

	func geplante_ereignisse() -> Array[Ereignis]:
		return plan

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		gelaufen.append(ereignis)


func before_test() -> void:
	_schlange = EreignisWarteschlange.new()
	_zeit = Spielzeit.new(0)
	_fehler = Fehlerzaehler.new()
	_system = PlanSystem.new(SCHLUESSEL)
	_gemeldet = []


func _ereignis(art: StringName, zeit: int, quelle: int, nummer: int) -> Ereignis:
	var e: Ereignis = Ereignis.new()
	e.art = art
	e.zeit = zeit
	e.quelle = quelle
	e.nummer = nummer
	return e


func _lauf(max_je_sekunde: int = 100, phasen: Dictionary = {ART_X: PHASE_X, ART_Y: PHASE_Y, ART_W: PHASE_X}) \
		-> EreignisLauf:
	var systeme: Array[Fachsystem] = [_system]
	var lauf: EreignisLauf = EreignisLauf.new(_schlange, _zeit, _fehler, systeme, max_je_sekunde)
	lauf.folgeplan_setzen([SCHLUESSEL])
	lauf.phasen_setzen(phasen, func(art: StringName, quelle: int) -> void: _gemeldet.append([art, quelle]))
	return lauf


# --- AC-1 ---

func test_ac1_folge_anderer_art_derselben_quelle_wird_eingereiht() -> void:
	var lauf: EreignisLauf = _lauf()
	_system.plan = [_ereignis(ART_Y, 20, QUELLE, 0)]
	lauf.ereignis_planen(_ereignis(ART_X, 10, QUELLE, 0), PHASE_X)
	lauf.bis(10)
	assert_bool(_schlange.enthaelt(ART_Y, QUELLE, 0)).is_true()
	assert_int(_schlange.groesse()).is_equal(1)
	assert_int(_schlange.naechster_schluessel().hoch & 255).is_equal(PHASE_Y)
	assert_int(_fehler.wert).is_equal(0)


func test_ac1_zwei_offene_eintraege_gleicher_art_und_quelle_stehen_je_einmal_in_der_schlange() -> void:
	var lauf: EreignisLauf = _lauf()
	_system.plan = [_ereignis(ART_W, 30, QUELLE, 3), _ereignis(ART_W, 40, QUELLE, 4)]
	lauf.ereignis_planen(_ereignis(ART_X, 10, QUELLE, 0), PHASE_X)
	lauf.ereignis_planen(_ereignis(ART_X, 11, QUELLE, 1), PHASE_X)
	lauf.bis(10)
	assert_int(_schlange.groesse()).is_equal(3)
	lauf.bis(11)
	assert_int(_schlange.groesse()).is_equal(2)
	assert_bool(_schlange.enthaelt(ART_W, QUELLE, 3)).is_true()
	assert_bool(_schlange.enthaelt(ART_W, QUELLE, 4)).is_true()
	assert_int(_fehler.wert).is_equal(0)


func test_ac1_verschobener_eintrag_wird_nicht_ein_zweites_mal_eingereiht() -> void:
	# Höchstens 1 je Sekunde: y@10 (Phase 30) läuft, w@10 (Phase 40) wird nach 11 verschoben.
	var lauf: EreignisLauf = _lauf(1)
	_system.plan = [_ereignis(ART_W, 10, QUELLE, 1)]
	lauf.ereignis_planen(_ereignis(ART_Y, 10, QUELLE, 0), PHASE_Y)
	lauf.ereignis_planen(_ereignis(ART_W, 10, QUELLE, 1), PHASE_X)
	lauf.bis(10)
	assert_int(_schlange.groesse()).is_equal(1)
	assert_int(_schlange.naechster_schluessel().hoch >> 8).is_equal(11)
	# Ein Ereignis des Systems läuft in Sekunde 11 vor dem verschobenen (Phase 30 < 40): `geplante_ereignisse()`
	# führt den verschobenen Eintrag weiter mit der alten Zeit.
	lauf.ereignis_planen(_ereignis(ART_Y, 11, QUELLE, 2), PHASE_Y)
	assert_int(lauf.schritt(11)).is_equal(EreignisLauf.SCHRITT_GELAUFEN)
	assert_int(_schlange.groesse()).is_equal(1)
	assert_bool(_schlange.enthaelt(ART_W, QUELLE, 1)).is_true()


func test_ac1_schluessel_kleiner_oder_gleich_dem_laufenden_erhoeht_e_nicht() -> void:
	var lauf: EreignisLauf = _lauf()
	_system.plan = [
		_ereignis(ART_Y, 5, QUELLE, 7),
		_ereignis(ART_X, 10, QUELLE, 0),
		# Gleicher Schlüssel (Phase 40, Quelle, Nummer), andere Art: Identität ist verschieden.
		_ereignis(ART_W, 10, QUELLE, 0),
	]
	lauf.ereignis_planen(_ereignis(ART_X, 10, QUELLE, 0), PHASE_X)
	lauf.bis(10)
	assert_int(_schlange.groesse()).is_equal(0)
	assert_int(_fehler.wert).is_equal(0)
	assert_int(_gemeldet.size()).is_equal(0)


func test_ac1_spaeterer_eintrag_derselben_identitaet_wie_das_laufende_ereignis_wird_eingereiht() -> void:
	var lauf: EreignisLauf = _lauf()
	_system.plan = [_ereignis(ART_X, 20, QUELLE, 0)]
	lauf.ereignis_planen(_ereignis(ART_X, 10, QUELLE, 0), PHASE_X)
	lauf.bis(10)
	assert_int(_schlange.groesse()).is_equal(1)
	assert_int(_fehler.wert).is_equal(0)


func test_ac1_fehlende_phase_wird_gemeldet_und_nichts_eingereiht() -> void:
	var lauf: EreignisLauf = _lauf(100, {ART_X: PHASE_X})
	_system.plan = [_ereignis(ART_Y, 20, QUELLE, 0)]
	lauf.ereignis_planen(_ereignis(ART_X, 10, QUELLE, 0), PHASE_X)
	lauf.bis(10)
	assert_int(_schlange.groesse()).is_equal(0)
	assert_int(_gemeldet.size()).is_equal(1)
	assert_str(String(_gemeldet[0][0])).is_equal("y")
	assert_int(_gemeldet[0][1]).is_equal(QUELLE)


func test_ac1_system_ohne_folgeplan_reiht_nichts_ein() -> void:
	var lauf: EreignisLauf = _lauf()
	lauf.folgeplan_setzen([])
	_system.plan = [_ereignis(ART_Y, 20, QUELLE, 0)]
	lauf.ereignis_planen(_ereignis(ART_X, 10, QUELLE, 0), PHASE_X)
	lauf.bis(10)
	assert_int(_schlange.groesse()).is_equal(0)


# --- AC-2 ---

func test_ac2_index_folgt_planen_und_entnehmen() -> void:
	assert_bool(_schlange.enthaelt(ART_X, QUELLE, 1)).is_false()
	assert_bool(_schlange.planen(_ereignis(ART_X, 10, QUELLE, 1), PHASE_X, _fehler)).is_true()
	assert_bool(_schlange.enthaelt(ART_X, QUELLE, 1)).is_true()
	assert_bool(_schlange.enthaelt(ART_Y, QUELLE, 1)).is_false()
	assert_bool(_schlange.enthaelt(ART_X, QUELLE, 2)).is_false()
	assert_bool(_schlange.enthaelt(ART_X, QUELLE + 1, 1)).is_false()
	_schlange.entnehmen()
	assert_bool(_schlange.enthaelt(ART_X, QUELLE, 1)).is_false()


func test_ac2_abgelehntes_planen_traegt_nichts_in_den_index_ein() -> void:
	_schlange.planen(_ereignis(ART_X, 10, QUELLE, 1), PHASE_X, _fehler)
	_schlange.entnehmen()
	assert_bool(_schlange.planen(_ereignis(ART_Y, 5, QUELLE, 2), PHASE_Y, _fehler)).is_false()
	assert_bool(_schlange.enthaelt(ART_Y, QUELLE, 2)).is_false()


func test_ac2_gleiche_identitaet_zweimal_geplant_bleibt_bis_zum_zweiten_entnehmen_enthalten() -> void:
	_schlange.planen(_ereignis(ART_X, 10, QUELLE, 1), PHASE_X, _fehler)
	_schlange.planen(_ereignis(ART_X, 12, QUELLE, 1), PHASE_X, _fehler)
	_schlange.entnehmen()
	assert_bool(_schlange.enthaelt(ART_X, QUELLE, 1)).is_true()
	_schlange.entnehmen()
	assert_bool(_schlange.enthaelt(ART_X, QUELLE, 1)).is_false()


func test_ac2_index_des_forks_ist_unabhaengig_vom_hauptverlauf() -> void:
	_schlange.planen(_ereignis(ART_X, 10, QUELLE, 1), PHASE_X, _fehler)
	var fork: EreignisWarteschlange = _schlange.duplizieren()
	assert_bool(fork.enthaelt(ART_X, QUELLE, 1)).is_true()
	fork.entnehmen()
	assert_bool(fork.enthaelt(ART_X, QUELLE, 1)).is_false()
	assert_bool(_schlange.enthaelt(ART_X, QUELLE, 1)).is_true()
	_schlange.planen(_ereignis(ART_Y, 20, QUELLE, 2), PHASE_Y, _fehler)
	assert_bool(fork.enthaelt(ART_Y, QUELLE, 2)).is_false()
	fork.planen(_ereignis(ART_W, 30, QUELLE, 3), PHASE_X, Fehlerzaehler.new())
	assert_bool(_schlange.enthaelt(ART_W, QUELLE, 3)).is_false()


func test_ac2_schlange_neu_baut_den_index_mit_den_neuen_phasen() -> void:
	_schlange.planen(_ereignis(ART_X, 10, QUELLE, 1), PHASE_X, _fehler)
	var neu: EreignisWarteschlange = RegelWechsel.schlange_neu(_schlange, {ART_X: 50})
	assert_bool(neu.enthaelt(ART_X, QUELLE, 1)).is_true()


func test_ac2_index_geht_nicht_in_den_abschnitt_ein() -> void:
	_schlange.planen(_ereignis(ART_X, 10, QUELLE, 1), PHASE_X, _fehler)
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	KernAbschnitt.schreiben(schreiber, 0, Besitz.new(), _schlange)
	var gelesen: KernAbschnitt = KernAbschnitt.lesen(schreiber.werte())
	assert_object(gelesen).is_not_null()
	assert_bool(gelesen.schlange.enthaelt(ART_X, QUELLE, 1)).is_true()
	assert_int(gelesen.schlange.groesse()).is_equal(1)
