## Prüft bitgleiche Doppelläufe des Szenarios EG (Engpass Story 032; GDD Regel 16, AC-29 headless; TR-engpass-005,
## TR-engpass-006). Zwei Läufe mit echtem Engpass, echter Fracht und echten Schiffen über [EngpassEreignisLauf];
## im zweiten Lauf werden die Schiffe in umgekehrter Folge angelegt, so dass gleichzeitige Ereignisse in anderer
## Einfügefolge geplant werden. Verglichen werden der Abschnitt `engpass`, das Ereignislog und P (abgeliefert).
## Der Web-Teil des AC (Chromium, Safari auf dem iPhone) gehört nicht hierher.
extends GdUnitTestSuite

const T: int = EngpassSchiffeAufbau.T
const BESITZER: int = EngpassSchiffeAufbau.BESITZER
const TAG: int = 86400
const TAGE: int = 20
const ZUFLUSS_ABSTAND: int = 3600
const ZUFLUSS_TEU: int = 60
const ZUFLUSS_GRENZE_TEU: int = 600
const KLASSE_K: int = 1
const X: int = 1
const Y: int = 2
const Z: int = 3


## Ergebnis eines Laufs.
class Lauf extends RefCounted:
	var abschnitt: Array = []
	var log: Array[String] = []
	var p: Array[int] = []
	var zufallswerte: int = -1
	var plant_ereignisse: bool = false
	var fehler: int = -1


func _aufbauen(umgekehrt: bool) -> EngpassSchiffeAufbau:
	var linien: Array[Array] = [[X, [1, 2] as Array[int]], [Y, [2, 3] as Array[int]], [Z, [3, 4] as Array[int]]]
	var a: EngpassSchiffeAufbau = EngpassSchiffeAufbau.bauen("kurz_laden", false, true, linien)
	# [Schiff, Starthafen, Linie]. Die Zuteilung der Linien bleibt X, Y, Z (sie wählt unter den freien Schiffen);
	# umgekehrt wird die Folge, in der die Schiffe angelegt und damit ihre Ereignisse eingefügt werden.
	var anlegen: Array[Array] = [[1, 1, X], [2, 2, X], [3, 2, Y], [4, 3, Y], [5, 3, Z]]
	if umgekehrt:
		anlegen.reverse()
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


func _laufen(umgekehrt: bool) -> Lauf:
	var a: EngpassSchiffeAufbau = _aufbauen(umgekehrt)
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	assert_bool(befund.ist_gueltig()).is_true()
	# Der Aufbau zieht die Zufallswerte der Fracht-Gründung; gezählt werden nur die Züge während des Laufs.
	var vor_lauf: int = a.stub.protokoll.size()
	var r: Lauf = Lauf.new()
	var treiber: Callable = func(_zeit: int) -> void:
		if _wartend(a, 1, 0) < ZUFLUSS_GRENZE_TEU:
			a.fracht.zustand().ladung_anlegen(1, 4, ZUFLUSS_TEU, 0, 1, a.register.zeit)
	var messen: Callable = func(e: Ereignis) -> void:
		r.log.append("%d|%s|%d|w2=%d|w3=%d|ab=%d" % [e.zeit, e.art, e.quelle, _wartend(a, 2, BESITZER),
				_wartend(a, 3, BESITZER), a.fracht.zustand().abgeliefert_gesamt(BESITZER)])
	EngpassEreignisLauf.laufen(a, befund.regeln.ereignisphasen(), T + TAGE * TAG, messen, treiber, ZUFLUSS_ABSTAND)
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	a.engpass.abschnitt_schreiben(s)
	r.abschnitt = s.werte()
	for b: int in a.fracht.zustand().abgeliefert_besitzer():
		r.p.append(b)
		r.p.append(a.fracht.zustand().abgeliefert_gesamt(b))
	r.zufallswerte = a.stub.protokoll.size() - vor_lauf
	r.plant_ereignisse = a.engpass.has_method("geplante_ereignisse") or a.engpass.has_method("zufall_setzen")
	r.fehler = a.fehler_e.wert + a.fehler_s.wert
	return r


# AC-29 (headless), Teil 1: engpass, Log und P sind bei umgekehrter Einfügefolge bitgleich.
func test_ac29_umgekehrte_einfuegefolge_gibt_gleichen_abschnitt_log_und_p() -> void:
	var a: Lauf = _laufen(false)
	var b: Lauf = _laufen(true)
	assert_int(a.log.size()).is_greater(100)
	assert_int(a.p.size()).is_greater(0)
	assert_array(b.abschnitt).is_equal(a.abschnitt)
	assert_array(b.log).is_equal(a.log)
	assert_array(b.p).is_equal(a.p)


# AC-29 (headless), Teil 2: Im Lauf fällt kein Zufallswert an (Engpass hat auch keinen Zufallsanschluss), Engpass
# plant 0 Ereignisse (keine `geplante_ereignisse`), E ist 0.
func test_ac29_engpass_zieht_keinen_zufall_plant_nichts_und_e_ist_0() -> void:
	var r: Lauf = _laufen(false)
	assert_int(r.zufallswerte).is_equal(0)
	assert_bool(r.plant_ereignisse).is_false()
	assert_int(r.fehler).is_equal(0)
