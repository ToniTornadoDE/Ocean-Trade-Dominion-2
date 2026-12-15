## Prüft die Stabilität der Umsteige-Bremse über 60 Tage (Engpass Story 031; GDD Regel 11, AC-23; TR-engpass-004).
## Szenario EG ohne Entstehung: X = [1, 2] und Y = [2, 3] je 2 K, Z = [3, 4] 1 K, alle von Besitzer 1, alle Kais 1.
## Ein Treiber legt alle 3600 s 60 TEU Welt-Ladung 1 -> 4 an Hafen 1 an, solange dort weniger als 600 TEU davon
## warten. Echt sind Engpass, Fracht und Schiffe; der Lauf geht über [EngpassEreignisLauf] ohne Echtzeit-Warten.
## w ist die Ladung von Besitzer 1, die an Hafen 2 und 3 wartet; sie wird nach jedem Ereignis gelesen.
extends GdUnitTestSuite

const T: int = EngpassSchiffeAufbau.T
const BESITZER: int = EngpassSchiffeAufbau.BESITZER
const TAG: int = 86400
const TAGE: int = 60
const ZUFLUSS_ABSTAND: int = 3600
const ZUFLUSS_TEU: int = 60
const ZUFLUSS_GRENZE_TEU: int = 600
const KLASSE_K: int = 1
const KAPAZITAET_K: int = 120
const GRENZE_W2: int = 599 + 2 * KAPAZITAET_K
const GRENZE_W3: int = 599 + GRENZE_W2 + 2 * KAPAZITAET_K
const X: int = 1
const Y: int = 2
const Z: int = 3


## Das Ergebnis eines Laufs: Messreihen nach jedem Ereignis und Summen am Ende.
class Messung extends RefCounted:
	var w2_max: int = 0
	var w3_max: int = 0
	## Größtes w(3) in Tag 1 bis 30 und in Tag 31 bis 60.
	var w3_max_vorne: int = 0
	var w3_max_hinten: int = 0
	var ereignisse: int = 0
	var angelegt: int = 0
	## Abgeliefert (alle Besitzer) zu jedem Tagesende, Index = Tag (0 = Start).
	var abgeliefert_je_tag: Array[int] = []


func _aufbauen() -> EngpassSchiffeAufbau:
	var linien: Array[Array] = [[X, [1, 2] as Array[int]], [Y, [2, 3] as Array[int]], [Z, [3, 4] as Array[int]]]
	var a: EngpassSchiffeAufbau = EngpassSchiffeAufbau.bauen("kurz_laden", false, true, linien)
	# [Schiff, Starthafen, Linie]; zwei Schiffe auf X und Y laufen an den beiden Enden los.
	var anlegen: Array[Array] = [[1, 1, X], [2, 2, X], [3, 2, Y], [4, 3, Y], [5, 3, Z]]
	var zahl: Dictionary[int, int] = {X: 0, Y: 0, Z: 0}
	for s: Array in anlegen:
		a.schiffe.api().schiff_anlegen(BESITZER * 8388608 + (s[0] as int), BESITZER, s[1] as int, KLASSE_K)
		zahl[s[2] as int] += 1
		a.schiffe.schiffszahl_teilwirkung(BESITZER, s[2] as int, zahl[s[2] as int])
	return a


func _wartend(a: EngpassSchiffeAufbau, hafen: int, besitzer: int) -> int:
	var summe: int = 0
	for l: Ladung in a.fracht.zustand().wartende():
		if l.hafen == hafen and l.besitzer == besitzer:
			summe += l.menge
	return summe


func _abgeliefert_alle(a: EngpassSchiffeAufbau) -> int:
	var summe: int = 0
	for b: int in a.fracht.zustand().abgeliefert_besitzer():
		summe += a.fracht.zustand().abgeliefert_gesamt(b)
	return summe


func _lauf(a: EngpassSchiffeAufbau) -> Messung:
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	assert_bool(befund.ist_gueltig()).is_true()
	var m: Messung = Messung.new()
	m.abgeliefert_je_tag.resize(TAGE + 1)
	m.abgeliefert_je_tag.fill(0)
	var treiber: Callable = func(_zeit: int) -> void:
		if _wartend(a, 1, 0) < ZUFLUSS_GRENZE_TEU:
			a.fracht.zustand().ladung_anlegen(1, 4, ZUFLUSS_TEU, 0, 1, a.register.zeit)
			m.angelegt += ZUFLUSS_TEU
	var messen: Callable = func(e: Ereignis) -> void:
		var w2: int = _wartend(a, 2, BESITZER)
		var w3: int = _wartend(a, 3, BESITZER)
		var tag: int = (e.zeit - T) / TAG
		m.ereignisse += 1
		m.w2_max = maxi(m.w2_max, w2)
		m.w3_max = maxi(m.w3_max, w3)
		if tag < TAGE / 2:
			m.w3_max_vorne = maxi(m.w3_max_vorne, w3)
		else:
			m.w3_max_hinten = maxi(m.w3_max_hinten, w3)
		# Stand am Ende von Tag `tag`: spätere Ereignisse überschreiben den Wert bis zum Tageswechsel.
		for t: int in range(tag + 1, TAGE + 1):
			m.abgeliefert_je_tag[t] = _abgeliefert_alle(a)
		assert_int(w2).is_less_equal(GRENZE_W2)
		assert_int(w3).is_less_equal(GRENZE_W3)
	EngpassEreignisLauf.laufen(a, befund.regeln.ereignisphasen(), T + TAGE * TAG, messen, treiber, ZUFLUSS_ABSTAND)
	return m


# AC-23, Teil 1: w bleibt nach jedem Ereignis unter den Obergrenzen (die Prüfung steht im Messer) und das Niveau
# wächst nicht: das Maximum von w(3) in Tag 31 bis 60 übersteigt das in Tag 1 bis 30 nicht.
func test_ac23_w_bleibt_unter_den_grenzen_und_das_niveau_waechst_nicht() -> void:
	var a: EngpassSchiffeAufbau = _aufbauen()
	var m: Messung = _lauf(a)
	assert_int(m.ereignisse).is_greater(0)
	assert_int(m.w2_max).is_less_equal(GRENZE_W2)
	assert_int(m.w3_max).is_less_equal(GRENZE_W3)
	assert_int(m.w3_max_hinten).is_less_equal(m.w3_max_vorne)


# AC-23, Teil 2: In jedem 10-Tage-Fenster ab Tag 11 kommen mindestens 600 TEU an Hafen 4 an.
func test_ac23_jedes_10_tage_fenster_ab_tag_11_liefert_mindestens_600_teu() -> void:
	var a: EngpassSchiffeAufbau = _aufbauen()
	var m: Messung = _lauf(a)
	for ende: int in [20, 30, 40, 50, 60]:
		assert_int(m.abgeliefert_je_tag[ende] - m.abgeliefert_je_tag[ende - 10]).is_greater_equal(600)


# AC-23, Teil 3: Keine Ladung verschwindet (angelegt = wartend + fahrend + abgeliefert) und E ist 0.
func test_ac23_keine_ladung_verschwindet_und_e_ist_0() -> void:
	var a: EngpassSchiffeAufbau = _aufbauen()
	var m: Messung = _lauf(a)
	var unterwegs: int = 0
	for l: Ladung in a.fracht.zustand().ladungen():
		unterwegs += l.menge
	assert_int(m.angelegt).is_greater(0)
	assert_int(unterwegs + _abgeliefert_alle(a)).is_equal(m.angelegt)
	assert_int(a.fehler_e.wert + a.fehler_s.wert).is_equal(0)
