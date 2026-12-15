## Prüft Szenario EG live, in einem Stück nachgeholt und mit Speichern und Laden an Tag 12 (Engpass Story 033;
## GDD Regel 17, AC-30; TR-engpass-006). Echt sind Engpass, Fracht und Schiffe über [EngpassEreignisLauf], der
## Kern fehlt. "Live" läuft in Stücken von einer Stunde (jedes Stück setzt den Lauf fort), "nachgeholt" in einem
## Stück. Beim Speichern und Laden schreibt der Test die Abschnitte `engpass`, `fracht` und `schiffe` und liest
## sie in einen frisch gebauten Aufbau; danach läuft nur [method Fachsystem.nach_laden_ableiten], Engpass rechnet
## `stau_seit` nicht neu. P ist `abgeliefert_gesamt` je Besitzer.
extends GdUnitTestSuite

const T: int = EngpassSchiffeAufbau.T
const BESITZER: int = EngpassSchiffeAufbau.BESITZER
const TAG: int = 86400
const TAGE: int = 20
const LADE_TAG: int = 12
const ZUFLUSS_ABSTAND: int = 3600
const ZUFLUSS_TEU: int = 60
const ZUFLUSS_GRENZE_TEU: int = 600
const KLASSE_K: int = 1
const HAFEN_STAU: int = 3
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


# Speichert Engpass, Fracht und Schiffe von [param a] und lädt sie in einen frisch gebauten Aufbau.
func _speichern_und_laden(a: EngpassSchiffeAufbau) -> EngpassSchiffeAufbau:
	var se: AbschnittSchreiber = AbschnittSchreiber.new()
	var sf: AbschnittSchreiber = AbschnittSchreiber.new()
	var ss: AbschnittSchreiber = AbschnittSchreiber.new()
	a.engpass.abschnitt_schreiben(se)
	a.fracht.abschnitt_schreiben(sf)
	a.schiffe.abschnitt_schreiben(ss)
	var b: EngpassSchiffeAufbau = _aufbauen()
	b.register.zeit = a.register.zeit
	assert_bool(b.engpass.abschnitt_lesen(AbschnittLeser.new(se.werte()), a.engpass.version())).is_true()
	assert_bool(b.fracht.abschnitt_lesen(AbschnittLeser.new(sf.werte()), a.fracht.version())).is_true()
	assert_bool(b.schiffe.abschnitt_lesen(AbschnittLeser.new(ss.werte()), a.schiffe.version())).is_true()
	b.schiffe.nach_laden_ableiten(b.register)
	b.fracht.nach_laden_ableiten(b.register)
	b.engpass.nach_laden_ableiten(b.register)
	return b


# `stau_seit` des Paars von Besitzer 1 an [param hafen].
func _stau(a: EngpassSchiffeAufbau, hafen: int) -> int:
	return a.engpass.zustand().paar(BESITZER, hafen).stau_seit


# Läuft bis Tag 12 und danach in Stücken von 600 s weiter, bis an Hafen 3 eine Warteschlange steht. In EG steht an
# Tag 12 selbst keine (die Warteschlangen an Hafen 3 stehen um Tag 1, 7 bis 8, 14 bis 15); der Speicherpunkt ist
# darum die erste Sekunde ab Tag 12 (auf 600 s genau) mit Warteschlange. Gibt die Zeit zurück; [param log] sammelt die Ereignisse.
func _bis_stau_ab_tag_12(a: EngpassSchiffeAufbau, log: Array[String]) -> int:
	var ende: int = T + LADE_TAG * TAG
	_strecke(a, ende, 0, log)
	while ende < T + TAGE * TAG:
		var paar: EngpassZustand.EngpassPaar = a.engpass.zustand().paar(BESITZER, HAFEN_STAU)
		if paar != null and not paar.warteschlange.is_empty():
			return ende
		var von: int = ende + 1
		ende += 600
		_strecke(a, ende, von, log)
	return -1


# AC-30, Teil 1: live (Stücke von einer Stunde) und in einem Stück nachgeholt geben gleiches P, Log und `engpass`.
func test_ac30_live_und_nachgeholt_geben_gleiches_p() -> void:
	var nachgeholt: EngpassSchiffeAufbau = _aufbauen()
	var log_n: Array[String] = []
	_strecke(nachgeholt, T + TAGE * TAG, 0, log_n)
	var live: EngpassSchiffeAufbau = _aufbauen()
	var log_l: Array[String] = []
	var ende: int = T
	while ende < T + TAGE * TAG:
		var von: int = ende + 1 if ende > T else 0
		ende = mini(ende + 3600, T + TAGE * TAG)
		_strecke(live, ende, von, log_l)
	assert_int(log_n.size()).is_greater(100)
	assert_array(_p(nachgeholt)).is_not_empty()
	assert_array(_p(live)).is_equal(_p(nachgeholt))
	assert_array(log_l).is_equal(log_n)
	assert_array(_engpass_abschnitt(live)).is_equal(_engpass_abschnitt(nachgeholt))


# AC-30, Teil 2: Ab Tag 12 steht die Warteschlange an Hafen 3; nach Speichern und Laden ist `stau_seit` der
# gespeicherte Wert, nicht neu berechnet, und der Abschnitt `engpass` ist bitgleich.
func test_ac30_stau_seit_nach_dem_laden_ist_der_gespeicherte_wert() -> void:
	var a: EngpassSchiffeAufbau = _aufbauen()
	var log: Array[String] = []
	var zeit: int = _bis_stau_ab_tag_12(a, log)
	assert_int(zeit).is_greater_equal(T + LADE_TAG * TAG)
	var paar: EngpassZustand.EngpassPaar = a.engpass.zustand().paar(BESITZER, HAFEN_STAU)
	assert_bool(paar != null and not paar.warteschlange.is_empty()).is_true()
	var gespeichert: int = paar.stau_seit
	assert_int(gespeichert).is_not_equal(EngpassZustand.KEINE)
	# Die Laufzeit nach dem Laden ist eine andere als `stau_seit`: eine Neuberechnung gäbe einen anderen Wert.
	a.register.zeit = zeit + 5000
	var b: EngpassSchiffeAufbau = _speichern_und_laden(a)
	assert_int(_stau(b, HAFEN_STAU)).is_equal(gespeichert)
	assert_array(_engpass_abschnitt(b)).is_equal(_engpass_abschnitt(a))
	assert_int(b.fehler_e.wert + b.fehler_s.wert).is_equal(0)


# AC-30, Teil 3: Mit Speichern und Laden bei der Warteschlange ab Tag 12 gibt der Lauf bis Tag 20 gleiches P, gleichen Abschnitt
# `engpass` und gleiches Log wie der Lauf ohne.
func test_ac30_speichern_und_laden_ab_tag_12_gibt_gleiches_p() -> void:
	var ohne: EngpassSchiffeAufbau = _aufbauen()
	var log_o: Array[String] = []
	_strecke(ohne, T + TAGE * TAG, 0, log_o)
	var vor: EngpassSchiffeAufbau = _aufbauen()
	var log_m: Array[String] = []
	var zeit: int = _bis_stau_ab_tag_12(vor, log_m)
	assert_int(zeit).is_greater_equal(T + LADE_TAG * TAG)
	var nach: EngpassSchiffeAufbau = _speichern_und_laden(vor)
	_strecke(nach, T + TAGE * TAG, zeit + 1, log_m)
	assert_array(_p(nach)).is_equal(_p(ohne))
	assert_array(log_m).is_equal(log_o)
	assert_array(_engpass_abschnitt(nach)).is_equal(_engpass_abschnitt(ohne))
	assert_int(nach.fehler_e.wert + nach.fehler_s.wert).is_equal(0)
