## Rangfolge der Rechenarbeit in Live (Story 039): AC-64 (Verteilung des Restbudgets) und AC-83
## (Drosselung), dazu der Rückfall nach Nachholen. Ereigniszählend: Die Rechner zählen das angebotene Budget.
extends GdUnitTestSuite

const BUDGET: int = 1000
const LIVE_VERBRAUCH: int = 200
const REST: int = BUDGET - LIVE_VERBRAUCH
const ANTEIL: int = 25
const FENSTER: int = 60


## Zählender Rechner für Hauptverlauf und Kontrolle. [member versuche] zählt wie ein Versuch des
## Kontrollverlaufs den ersten Aufruf nach einem Start, [member fortschritt] die Summe des Budgets.
class ZaehlRechner extends RechenPlaner.Rechner:
	var name_: String = ""
	var verbrauch_us: int = -1
	var aufrufe: int = 0
	var fortschritt: int = 0
	var versuche: int = 0
	var reihenfolge: Array[String]

	func hat_arbeit() -> bool:
		return true

	func rechnen(budget_us: int) -> int:
		if aufrufe == 0:
			versuche += 1
		aufrufe += 1
		fortschritt += budget_us
		reihenfolge.append(name_)
		return budget_us if verbrauch_us < 0 else mini(verbrauch_us, budget_us)


## Prognose, die die Aufrufreihenfolge mitschreibt.
class FolgePrognose extends TestPrognoseRechner:
	var reihenfolge: Array[String]

	func rechnen(budget_us: int) -> int:
		reihenfolge.append("prognose")
		return super.rechnen(budget_us)


var _scheibe: FakeScheibe
var _planer: RechenPlaner
var _live: ZaehlRechner
var _kontrolle: ZaehlRechner
var _prognose: FolgePrognose
var _folge: Array[String] = []


func before_test() -> void:
	_scheibe = FakeScheibe.new(BUDGET)
	_planer = RechenPlaner.new(_scheibe, ANTEIL)
	_live = ZaehlRechner.new()
	_live.name_ = "live"
	_live.verbrauch_us = LIVE_VERBRAUCH
	_live.reihenfolge = _folge
	_kontrolle = ZaehlRechner.new()
	_kontrolle.name_ = "kontrolle"
	_kontrolle.reihenfolge = _folge
	_prognose = FolgePrognose.new()
	_prognose.reihenfolge = _folge
	_planer.live_setzen(_live)
	_planer.kontrolle_setzen(_kontrolle)


func _durchlaeufe(anzahl: int, sichtbar: bool = true) -> void:
	for i: int in anzahl:
		_planer.durchlauf(KernZustand.LIVE, sichtbar)


# AC-64: Live-Ereignisse rechnen zuerst; bis zur Erstanzeige erhält die Prognose das ganze Restbudget.
func test_ac64_live_zuerst_und_prognose_ganzes_restbudget_vor_erstanzeige() -> void:
	_prognose.erstanzeige_nach = 3
	_planer.prognose_setzen(_prognose)
	_durchlaeufe(2)
	assert_array(_folge).is_equal(["live", "prognose", "live", "prognose"])
	assert_int(_prognose.budget_summe_us).is_equal(2 * REST)
	assert_int(_kontrolle.aufrufe).is_equal(0)


# AC-64: Nach der Erstanzeige erhält der Kontrollverlauf in 60 Durchläufen mindestens den Anteil.
func test_ac64_kontrolle_erhaelt_nach_erstanzeige_mindestens_den_anteil() -> void:
	_planer.prognose_setzen(_prognose)
	_durchlaeufe(1)
	var kontrolle_vorher: int = _kontrolle.fortschritt
	var prognose_vorher: int = _prognose.budget_summe_us
	_durchlaeufe(FENSTER)
	var kontrolle: int = _kontrolle.fortschritt - kontrolle_vorher
	var prognose: int = _prognose.budget_summe_us - prognose_vorher
	assert_bool(kontrolle >= FENSTER * REST * ANTEIL / 100).is_true()
	assert_int(kontrolle + prognose).is_equal(FENSTER * REST)
	assert_bool(prognose > 0).is_true()


# AC-64: Was die Prognose übrig lässt, geht an den Kontrollverlauf.
func test_ac64_ungenutztes_budget_der_prognose_geht_an_die_kontrolle() -> void:
	_prognose.verbrauch_prozent = 0
	_planer.prognose_setzen(_prognose)
	_durchlaeufe(1)
	_kontrolle.fortschritt = 0
	_durchlaeufe(1)
	assert_int(_kontrolle.fortschritt).is_equal(REST)


# AC-64: Ohne laufende Prognose erhält der Kontrollverlauf das ganze Restbudget.
func test_ac64_ohne_prognose_ganzes_restbudget_an_die_kontrolle() -> void:
	_durchlaeufe(FENSTER)
	assert_int(_kontrolle.fortschritt).is_equal(FENSTER * REST)
	_planer.prognose_setzen(_prognose)
	_prognose.verworfen = true
	_kontrolle.fortschritt = 0
	_durchlaeufe(1)
	assert_int(_kontrolle.fortschritt).is_equal(REST)
	assert_int(_prognose.aufrufe).is_equal(0)


# Kontrollverläufe rechnen nur bei sichtbarem Tab; die Prognose erhält dann das ganze Restbudget.
func test_kontrolle_rechnet_nur_bei_sichtbarem_tab() -> void:
	_planer.prognose_setzen(_prognose)
	_durchlaeufe(1)
	_prognose.budget_summe_us = 0
	_durchlaeufe(5, false)
	assert_int(_kontrolle.aufrufe).is_equal(0)
	assert_int(_prognose.budget_summe_us).is_equal(5 * REST)


# AC-83: Bei gedrosselt rechnet keine Kontrolle, der Versuchszähler bleibt, Hauptverlauf und Prognose
# rechnen weiter; nach dem Ende der Drosselung rechnet der Auftrag an seinem Stand weiter.
func test_ac83_gedrosselt_ruht_die_kontrolle_ohne_versuch() -> void:
	_planer.prognose_setzen(_prognose)
	_durchlaeufe(3)
	var versuche: int = _kontrolle.versuche
	var kontrolle_aufrufe: int = _kontrolle.aufrufe
	var live_aufrufe: int = _live.aufrufe
	var prognose_aufrufe: int = _prognose.aufrufe
	_scheibe.gedrosselt_setzen(true)
	_durchlaeufe(10)
	assert_int(_kontrolle.aufrufe).is_equal(kontrolle_aufrufe)
	assert_int(_kontrolle.versuche).is_equal(versuche)
	assert_int(_live.aufrufe).is_equal(live_aufrufe + 10)
	assert_int(_prognose.aufrufe).is_equal(prognose_aufrufe + 10)
	_scheibe.gedrosselt_setzen(false)
	var stand: int = _kontrolle.fortschritt
	_durchlaeufe(1)
	assert_int(_kontrolle.aufrufe).is_equal(kontrolle_aufrufe + 1)
	assert_int(_kontrolle.versuche).is_equal(versuche)
	assert_bool(_kontrolle.fortschritt > stand).is_true()


# Rückfall Live nach Nachholen: Die laufende Prognose wird verworfen, der Hauptverlauf rechnet allein.
func test_rueckfall_nach_nachholen_verwirft_die_prognose() -> void:
	_planer.prognose_setzen(_prognose)
	_durchlaeufe(2)
	_planer.durchlauf(KernZustand.NACHHOLEN, true)
	assert_bool(_prognose.verworfen).is_true()
	assert_object(_planer.prognose()).is_same(_prognose)
	var prognose_aufrufe: int = _prognose.aufrufe
	var kontrolle_aufrufe: int = _kontrolle.aufrufe
	_planer.durchlauf(KernZustand.NACHHOLEN, true)
	assert_int(_prognose.aufrufe).is_equal(prognose_aufrufe)
	assert_int(_kontrolle.aufrufe).is_equal(kontrolle_aufrufe)
