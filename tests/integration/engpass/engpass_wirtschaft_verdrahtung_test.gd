## Engpass Story 037 (ADR-0005 §1 und §8, Nachtrag 2026-12-16): Engpass holt die [WirtschaftApi] in
## `apis_verdrahten` über das [ApiRegister], im Hauptverlauf wie in jeder Fork-Kopie (TR-engpass-004).
## Ohne das Angebot lehnt der Kern den Start ab. Im Kern läuft eine echte [Wirtschaft] als Fachsystem (Regeldaten
## `WA0`, Weltdaten `W1`: `erloes_je_teu` 12 000 für 2-3, 17 000 für 1-3, 2 000 für das fehlende Paar 2-4). Nur
## so liefert der Fork für sie die API der Kopie; ein Double bliebe im Fork dieselbe Instanz. Der Fall AC-1 über das
## Register nutzt ein [WaErloesDouble].
extends GdUnitTestSuite

const SchiffeDouble: GDScript = preload("res://tests/support/fakes/schiffe_api_double.gd")
const HAFEN: int = 2
const BESITZER: int = 1
const T: int = 1794096000
const ERLOES_GRUND: int = 2000
const ERLOES_JE_SM: int = 50
const PHASEN: Dictionary = {&"nachfrage_wandel": 5, &"fracht_entsteht": 10, &"fracht_start": 20,
		&"nachfrage_phase": 30}

var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _haus: Engpass
var _wirtschaft_haupt: Wirtschaft


func _haus_bauen() -> Engpass:
	var p: EngpassRegeldaten.Pruefung = EngpassRegeldaten.pruefen(7200, 600, 60, 1200, 6, 300, 120)
	assert_bool(p.ok()).is_true()
	return Engpass.new(KernEinstellungen.new(), p.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))


func _wirtschaft() -> WirtschaftApi:
	var distanzen: Array[Array] = [[2, 3, 200], [2, 4, 120], [1, 3, 300]]
	return WaErloesDouble.new(ERLOES_GRUND, ERLOES_JE_SM, distanzen)


# Kern mit echtem Engpass; die Wirtschaft meldet der Test nur an, wenn [param mit_wirtschaft] gilt.
func _kern_bauen(mit_wirtschaft: bool) -> void:
	_haus = _haus_bauen()
	var besitzer: Array[int] = [1, 2]
	_wirtschaft_haupt = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(), WeltdatenW1.new(),
			SrLesesichtDouble.new(), besitzer)
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, Regeldaten.new(1, null, PHASEN), null, KernEinstellungen.new())
	var vorgaben: Dictionary = {&"engpass": _haus}
	if mit_wirtschaft:
		vorgaben[&"wirtschaft"] = _wirtschaft_haupt
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	_kern.api_anmelden(&"schiffe", &"SchiffeApi", SchiffeDouble.new())
	_kern.api_anmelden(&"engpass", &"EngpassApi", _haus.api())
	if mit_wirtschaft:
		_kern.api_anmelden(&"wirtschaft", &"WirtschaftApi", _wirtschaft_haupt.api())


func _gruendung() -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = HAFEN
	g.welt_seed = 20261216
	return g


func _system_im_fork(fork: KernFork, schluessel: StringName) -> Fachsystem:
	for system: Fachsystem in fork.systeme():
		if system.schluessel() == schluessel:
			return system
	return null


func _engpass_im_fork(fork: KernFork) -> Engpass:
	return _system_im_fork(fork, &"engpass") as Engpass


# Ladung am Hafen 2: P1 2->3 (T + 100), P2 1->3 von Besitzer 1 (T + 200), P3 2->4 (T); je 60 TEU. Ohne Wert (0 für
# alle) lädt `wertvoll` wie `aelteste`: P3, P1. Mit Wert: P2 (17 000), P1 (12 000).
func _wartende_anlegen(zustand: FrachtZustand) -> Array[Ladung]:
	var ladungen: Array[Ladung] = []
	ladungen.append(zustand.ladung_anlegen(2, 3, 60, 0, HAFEN, T + 100))
	ladungen.append(zustand.ladung_anlegen(1, 3, 60, BESITZER, HAFEN, T + 200))
	ladungen.append(zustand.ladung_anlegen(2, 4, 60, 0, HAFEN, T))
	return ladungen


# Plan des Besitzers 1 über das Netz `WP`; Linie L (quelle 1) läuft über 1, 2, 3.
func _plan() -> Wegplan:
	var defs: Array[NetzWp.LinienDef] = NetzWp.linien()
	var sichten: Array[LiniennetzLesesicht.LinienSicht] = []
	for i: int in defs.size():
		if defs[i].besitzer != BESITZER:
			continue
		var s: LiniennetzLesesicht.LinienSicht = LiniennetzLesesicht.LinienSicht.new()
		s.quelle = i + 1
		s.besitzer = defs[i].besitzer
		s.haefen = defs[i].haefen.duplicate()
		sichten.append(s)
	return Wegplan.rechnen(sichten, WeltLeser.aus_abschnitt(NetzWp.welt_abschnitt()))


# Ladereihenfolge als Nummern 1 bis 3 der Ladungen aus `_wartende_anlegen`, geladen mit [param api] und `wertvoll`.
func _ladereihenfolge(api: EngpassApi) -> Array[int]:
	var zustand: FrachtZustand = FrachtZustand.new()
	var ladungen: Array[Ladung] = _wartende_anlegen(zustand)
	var namen: Dictionary[int, int] = {}
	for i: int in ladungen.size():
		namen[FrachtLaden.posten_kennung(ladungen[i].kennung_quelle, ladungen[i].kennung_zaehler)] = i + 1
	var regeln: LadeRegeln = LadeRegeln.new()
	regeln.wahl = LadeRegeln.Wahl.WERTVOLL
	var posten: Array[Posten] = FrachtLaden.holen(zustand, _plan(), BESITZER, HAFEN, 1, LiniennetzApi.Richtung.HIN,
			120, regeln, api)
	var r: Array[int] = []
	for p: Posten in posten:
		r.append(namen[p.kennung])
	return r


# AC-1: Der Hook holt die WirtschaftApi über das Register; `wert_ersatz` liest `erloes_je_teu` daraus.
func test_ac1_apis_verdrahten_holt_die_wirtschaft_api_ueber_das_register() -> void:
	var haus: Engpass = _haus_bauen()
	assert_int(haus.api().wert_ersatz(2, 3)).is_equal(0)
	var angebot: Dictionary = {
		ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): SchiffeDouble.new(),
		ApiRegister.angebot_schluessel(&"wirtschaft", &"WirtschaftApi"): _wirtschaft(),
	}
	var register: ApiRegister = ApiRegister.new(&"engpass", angebot)
	haus.apis_verdrahten(register)
	assert_str(register.fehler()).is_empty()
	assert_int(haus.api().wert_ersatz(2, 3)).is_equal(ERLOES_GRUND + ERLOES_JE_SM * 200)
	assert_int(haus.api().wert_ersatz(1, 3)).is_equal(ERLOES_GRUND + ERLOES_JE_SM * 300)


# AC-1: Im Kern ohne jede Setzmethode liefert der Hauptverlauf die Werte der Wirtschaft.
func test_ac1_im_kern_liest_engpass_die_wirtschaft_ohne_setzaufruf() -> void:
	_kern_bauen(true)
	assert_bool(_kern.starten()).is_true()
	assert_int(_haus.api().wert_ersatz(2, 3)).is_equal(12000)
	assert_int(_haus.api().wert_ersatz(2, 4)).is_equal(2000)
	assert_int(_haus.api().wert_ersatz(1, 3)).is_equal(17000)
	assert_object(_haus._wirtschaft).is_same(_wirtschaft_haupt.api())


# AC-2: Im Fork liefert `wert_ersatz` für dieselben Paare dieselben Werte wie im Hauptverlauf, und sie sind nicht 0.
func test_ac2_wert_ersatz_im_fork_gleich_hauptverlauf() -> void:
	_kern_bauen(true)
	assert_bool(_kern.starten()).is_true()
	assert_int(_kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	var fork: KernFork = _kern.fork(&"prognose", 0)
	var im_fork: Engpass = _engpass_im_fork(fork)
	assert_object(im_fork).is_not_null()
	assert_object(im_fork).is_not_same(_haus)
	# Der Fork liest die Wirtschaft seiner Kopie, nicht die des Hauptverlaufs.
	var wirtschaft_im_fork: Wirtschaft = _system_im_fork(fork, &"wirtschaft") as Wirtschaft
	assert_object(wirtschaft_im_fork).is_not_null()
	assert_object(wirtschaft_im_fork).is_not_same(_wirtschaft_haupt)
	assert_object(im_fork._wirtschaft).is_same(wirtschaft_im_fork.api())
	assert_object(im_fork._wirtschaft).is_not_same(_wirtschaft_haupt.api())
	var paare: Array[Vector2i] = [Vector2i(2, 3), Vector2i(2, 4), Vector2i(1, 3)]
	for paar: Vector2i in paare:
		var haupt: int = _haus.api().wert_ersatz(paar.x, paar.y)
		assert_int(haupt).is_greater(0)
		assert_int(im_fork.api().wert_ersatz(paar.x, paar.y)).is_equal(haupt)


# AC-2: Mit `wertvoll` ergibt der Ladevorgang im Fork dieselbe Reihenfolge wie im Hauptverlauf: P2 (17 000),
# P1 (12 000); das Schiff fasst 120 TEU, P3 (2 000) bleibt liegen. Ohne Wirtschaft im Fork wäre es P3, P1.
func test_ac2_wertvoll_laedt_im_fork_wie_im_hauptverlauf() -> void:
	_kern_bauen(true)
	assert_bool(_kern.starten()).is_true()
	assert_int(_kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	var fork: KernFork = _kern.fork(&"prognose", 0)
	var haupt: Array[int] = _ladereihenfolge(_haus.api())
	assert_array(haupt).is_equal([2, 1])
	assert_array(_ladereihenfolge(_engpass_im_fork(fork).api())).is_equal(haupt)
	assert_array(_ladereihenfolge(_haus_bauen().api())).is_equal([3, 1])


# AC-3: Ohne das Angebot `WirtschaftApi` lehnt der Kern den Start ab, mit Grund.
func test_ac3_ohne_wirtschaft_api_lehnt_der_kern_den_start_ab() -> void:
	_kern_bauen(false)
	assert_bool(_kern.starten()).is_false()
	assert_str(_kern.startfehler()).is_not_empty()
	assert_str(_kern.startfehler()).contains("wirtschaft")
