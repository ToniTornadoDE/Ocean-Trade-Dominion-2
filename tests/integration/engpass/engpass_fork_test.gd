## Prüft den Fork von Szenario EG an Tag 12 (Engpass Story 034; GDD Regel 17, AC-32; TR-engpass-006, -007).
## Echt sind Engpass, Fracht und Schiffe über [EngpassEreignisLauf]; der Kern fehlt, der Fork besteht aus den
## `kopieren()`-Kopien der drei Systeme, neu verdrahtet mit eigenem [LesesichtRegister] und eigenen Registern.
## `kai_kaufen` gehört Investitionen: der Test nutzt die Teilwirkung `Engpass.kais_setzen` und führt `kasse` als
## Zähler im Test (Wirtschaft-Double, ein Kai kostet [constant KAI_PREIS]). P ist `abgeliefert_gesamt` je Besitzer.
extends GdUnitTestSuite

const T: int = EngpassSchiffeAufbau.T
const BESITZER: int = EngpassSchiffeAufbau.BESITZER
const TAG: int = 86400
const FORK_TAG: int = 12
const FORK_TAGE: int = 5
const ZUFLUSS_ABSTAND: int = 3600
const ZUFLUSS_TEU: int = 60
const ZUFLUSS_GRENZE_TEU: int = 600
const KLASSE_K: int = 1
const HAFEN_KAI: int = 3
const KASSE_START: int = 50000
const KAI_PREIS: int = 1000
const X: int = 1
const Y: int = 2
const Z: int = 3

var _phasen: Dictionary = {}


func _aufbauen() -> EngpassSchiffeAufbau:
	var linien: Array[Array] = [[X, [1, 2] as Array[int]], [Y, [2, 3] as Array[int]], [Z, [3, 4] as Array[int]]]
	var a: EngpassSchiffeAufbau = EngpassSchiffeAufbau.bauen("kurz_laden", false, true, linien)
	var anlegen: Array[Array] = [[1, 1, X], [2, 2, X], [3, 2, Y], [4, 3, Y], [5, 3, Z]]
	for s: Array in anlegen:
		a.schiffe.api().schiff_anlegen(BESITZER * 8388608 + (s[0] as int), BESITZER, s[1] as int, KLASSE_K)
	a.schiffe.schiffszahl_teilwirkung(BESITZER, X, 2)
	a.schiffe.schiffszahl_teilwirkung(BESITZER, Y, 2)
	a.schiffe.schiffszahl_teilwirkung(BESITZER, Z, 1)
	return a


func _wartend(a: EngpassSchiffeAufbau, hafen: int, besitzer: int) -> int:
	var summe: int = 0
	for l: Ladung in a.fracht.zustand().wartende():
		if l.hafen == hafen and l.besitzer == besitzer:
			summe += l.menge
	return summe


# Läuft von [param von] bis [param ende]; die Zeile je Ereignis geht an [param log].
func _strecke(a: EngpassSchiffeAufbau, ende: int, von: int, log: Array[String]) -> void:
	if _phasen.is_empty():
		var befund: LadeBefund = EreignisseAufbau.regeln_befund()
		assert_bool(befund.ist_gueltig()).is_true()
		_phasen = befund.regeln.ereignisphasen()
	var treiber: Callable = func(_zeit: int) -> void:
		if _wartend(a, 1, 0) < ZUFLUSS_GRENZE_TEU:
			a.fracht.zustand().ladung_anlegen(1, 4, ZUFLUSS_TEU, 0, 1, a.register.zeit)
	var messen: Callable = func(e: Ereignis) -> void:
		log.append("%d|%s|%d|w2=%d|w3=%d|ab=%d" % [e.zeit, e.art, e.quelle, _wartend(a, 2, BESITZER),
				_wartend(a, 3, BESITZER), a.fracht.zustand().abgeliefert_gesamt(BESITZER)])
	EngpassEreignisLauf.laufen(a, _phasen, ende, messen, treiber, ZUFLUSS_ABSTAND, von)


# P: je Besitzer `besitzer, abgeliefert_gesamt`.
func _p(a: EngpassSchiffeAufbau) -> Array[int]:
	var r: Array[int] = []
	for b: int in a.fracht.zustand().abgeliefert_besitzer():
		r.append(b)
		r.append(a.fracht.zustand().abgeliefert_gesamt(b))
	return r


func _engpass_abschnitt(a: EngpassSchiffeAufbau) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	a.engpass.abschnitt_schreiben(s)
	return s.werte()


func _fracht_abschnitt(a: EngpassSchiffeAufbau) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	a.fracht.abschnitt_schreiben(s)
	return s.werte()


func _schiffe_abschnitt(a: EngpassSchiffeAufbau) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	a.schiffe.abschnitt_schreiben(s)
	return s.werte()


# Der Zustand der drei Systeme in einem Wert, zum Vergleich.
func _alles(a: EngpassSchiffeAufbau) -> Array:
	return [_engpass_abschnitt(a), _fracht_abschnitt(a), _schiffe_abschnitt(a)]


# Fork von [param a]: `kopieren()` der drei Systeme, verdrahtet mit eigenem Register und eigenen Registern
# (ADR-0005 §2: der Fork liest über das Register seines Verlaufs). Nichts davon zeigt auf [param a].
func _fork(a: EngpassSchiffeAufbau) -> EngpassSchiffeAufbau:
	var f: EngpassSchiffeAufbau = _aufbauen()
	f.register.zeit = a.register.zeit
	f.fracht = a.fracht.kopieren() as Fracht
	f.engpass = a.engpass.kopieren() as Engpass
	f.schiffe = a.schiffe.kopieren() as SchiffeSystem
	f.register.schiffe = f.schiffe
	f.fracht.fehler_port_setzen(f.port_e)
	f.engpass.fehler_port_setzen(f.port_e)
	f.schiffe.fehler_port_setzen(f.port_s)
	f.engpass.kais_max_setzen(4)
	f.engpass.lesesichten_setzen(f.register)
	f.fracht.engpass_setzen(f.engpass.api())
	var angebot: Dictionary = {
		ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi"): EngpassSchiffeAufbau.LiniennetzFake.new(),
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): f.fracht.api(),
		ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): f.engpass.api(),
	}
	f.register_schiffe = ApiRegister.new(&"schiffe", angebot)
	f.schiffe.apis_verdrahten(f.register_schiffe)
	var fuer_engpass: Dictionary = {ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): f.schiffe.api()}
	f.register_engpass = ApiRegister.new(&"engpass", fuer_engpass)
	f.engpass.apis_verdrahten(f.register_engpass)
	f.schiffe.nach_laden_ableiten(f.register)
	f.fracht.nach_laden_ableiten(f.register)
	f.engpass.nach_laden_ableiten(f.register)
	return f


# EG bis Tag 12 (Sekunde `T + 12 * TAG`).
func _eg_bis_tag_12() -> EngpassSchiffeAufbau:
	var a: EngpassSchiffeAufbau = _aufbauen()
	var log: Array[String] = []
	_strecke(a, T + FORK_TAG * TAG, 0, log)
	return a


# Der Fork wählt `bei_stau` = `voll_laden` und kauft einen Kai an Hafen 3 für [constant KAI_PREIS]; gibt die neue Kasse zurück.
func _fork_handelt(f: EngpassSchiffeAufbau, kasse: int) -> int:
	var k: Kommando = Kommando.new()
	k.art = &"grundsatz_setzen"
	k.besitzer = BESITZER
	k.nutzdaten = {"fach": "bei_stau", "wahl": "voll_laden"}
	assert_bool(f.engpass.kommando_pruefen(k).angenommen).is_true()
	f.engpass.kommando_anwenden(k)
	var zahl: int = f.engpass.kais_von(BESITZER, HAFEN_KAI) + 1
	assert_bool(f.engpass.kais_setzen_pruefen(BESITZER, HAFEN_KAI, zahl).angenommen).is_true()
	f.engpass.kais_setzen(BESITZER, HAFEN_KAI, zahl)
	return kasse - KAI_PREIS


# AC-32, Teil 1: Der Fork startet mit bitgleicher Kopie und teilt keine Referenz mit dem Hauptverlauf.
func test_ac32_fork_startet_mit_bitgleicher_kopie() -> void:
	var a: EngpassSchiffeAufbau = _eg_bis_tag_12()
	assert_array(_p(a)).is_not_empty()
	var f: EngpassSchiffeAufbau = _fork(a)
	assert_array(_engpass_abschnitt(f)).is_equal(_engpass_abschnitt(a))
	assert_array(_fracht_abschnitt(f)).is_equal(_fracht_abschnitt(a))
	assert_array(_schiffe_abschnitt(f)).is_equal(_schiffe_abschnitt(a))
	assert_array(_p(f)).is_equal(_p(a))
	assert_bool(f.engpass.zustand() != a.engpass.zustand()).is_true()
	assert_bool(f.fracht.zustand() != a.fracht.zustand()).is_true()
	assert_bool(f.schiffe.zustand() != a.schiffe.zustand()).is_true()
	assert_bool(f.register != a.register).is_true()


# AC-32, Teil 2: Der Fork setzt den Grundsatz, kauft einen Kai und rechnet 5 Tage; P, `engpass` und `kasse` des
# Hauptverlaufs bleiben unverändert, der Fork weicht ab.
func test_ac32_hauptverlauf_bleibt_unveraendert() -> void:
	var a: EngpassSchiffeAufbau = _eg_bis_tag_12()
	var vorher: Array = _alles(a)
	var p_vorher: Array[int] = _p(a)
	var zeit_vorher: int = a.register.zeit
	var kasse_haupt: int = KASSE_START
	var f: EngpassSchiffeAufbau = _fork(a)
	var kasse_fork: int = _fork_handelt(f, kasse_haupt)
	var log_f: Array[String] = []
	_strecke(f, T + (FORK_TAG + FORK_TAGE) * TAG, T + FORK_TAG * TAG + 1, log_f)
	assert_int(log_f.size()).is_greater(10)
	assert_array(_alles(a)).is_equal(vorher)
	assert_array(_p(a)).is_equal(p_vorher)
	assert_int(a.register.zeit).is_equal(zeit_vorher)
	assert_int(kasse_haupt).is_equal(KASSE_START)
	assert_int(a.engpass.kais_von(BESITZER, HAFEN_KAI)).is_not_equal(f.engpass.kais_von(BESITZER, HAFEN_KAI))
	assert_int(kasse_fork).is_equal(KASSE_START - KAI_PREIS)
	assert_array(_engpass_abschnitt(f)).is_not_equal(vorher[0])
	assert_array(_p(f)).is_not_equal(p_vorher)
	assert_int(f.fehler_e.wert + f.fehler_s.wert).is_equal(0)
	assert_int(a.fehler_e.wert + a.fehler_s.wert).is_equal(0)


# AC-32, Teil 3: Läuft der Hauptverlauf nach dem Fork weiter, gleicht er dem Lauf, der nie einen Fork sah.
func test_ac32_hauptverlauf_laeuft_nach_dem_fork_wie_ohne_fork() -> void:
	var ohne: EngpassSchiffeAufbau = _aufbauen()
	var log_o: Array[String] = []
	_strecke(ohne, T + (FORK_TAG + FORK_TAGE) * TAG, 0, log_o)
	var a: EngpassSchiffeAufbau = _eg_bis_tag_12()
	var f: EngpassSchiffeAufbau = _fork(a)
	_fork_handelt(f, KASSE_START)
	var log_f: Array[String] = []
	_strecke(f, T + (FORK_TAG + FORK_TAGE) * TAG, T + FORK_TAG * TAG + 1, log_f)
	var log_a: Array[String] = []
	_strecke(a, T + (FORK_TAG + FORK_TAGE) * TAG, T + FORK_TAG * TAG + 1, log_a)
	assert_array(_p(a)).is_equal(_p(ohne))
	assert_array(_alles(a)).is_equal(_alles(ohne))
	assert_int(a.fehler_e.wert + a.fehler_s.wert).is_equal(0)
