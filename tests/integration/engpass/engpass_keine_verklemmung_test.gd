## Prüft, dass die Umsteige-Bremse nicht verklemmt (Engpass Story 030; GDD Regel 11, AC-22; TR-engpass-004).
## EG-Netz ohne Zufluss: X = [1, 2], Y = [2, 3], Z = [3, 4] von Besitzer 1, je ein K. An Hafen 2 und 3 warten
## je 600 TEU von Besitzer 1 und 60 TEU Welt-Ladung. Echt sind Engpass, Fracht und Schiffe; die Ereignisse der
## Schiffe laufen in der Reihenfolge ihrer Zeit und der Ereignisphase, 20 simulierte Tage im Nachholen.
extends GdUnitTestSuite

const T: int = EngpassSchiffeAufbau.T
const BESITZER: int = EngpassSchiffeAufbau.BESITZER
const TAGE: int = 20
const X: int = 1
const Y: int = 2
const Z: int = 3
const SCHIFF_X: int = 1 * 8388608 + 1
const SCHIFF_Y: int = 1 * 8388608 + 2
const SCHIFF_Z: int = 1 * 8388608 + 3
const KLASSE_K: int = 1
const GRENZE_TEU: int = 600
const GESAMT_TEU: int = 1320


## Ein gelaufenes Ereignis mit dem Stand der Fracht danach.
class Spur extends RefCounted:
	var zeit: int = 0
	var art: StringName = &""
	var quelle: int = 0
	var w2: int = 0
	var w3: int = 0
	var welt2: int = 0
	var welt3: int = 0
	var geladen: int = 0


func _aufbauen() -> EngpassSchiffeAufbau:
	var linien: Array[Array] = [[X, [1, 2] as Array[int]], [Y, [2, 3] as Array[int]], [Z, [3, 4] as Array[int]]]
	var a: EngpassSchiffeAufbau = EngpassSchiffeAufbau.bauen("kurz_laden", false, true, linien)
	var anlegen: Array[Array] = [[SCHIFF_X, 1, X], [SCHIFF_Y, 2, Y], [SCHIFF_Z, 3, Z]]
	for s: Array in anlegen:
		a.schiffe.api().schiff_anlegen(s[0] as int, BESITZER, s[1] as int, KLASSE_K)
		a.schiffe.schiffszahl_teilwirkung(BESITZER, s[2] as int, 1)
	var z: FrachtZustand = a.fracht.zustand()
	z.ladung_anlegen(2, 4, GRENZE_TEU, BESITZER, 2, T)
	z.ladung_anlegen(2, 4, 60, 0, 2, T)
	z.ladung_anlegen(3, 1, GRENZE_TEU, BESITZER, 3, T)
	z.ladung_anlegen(3, 1, 60, 0, 3, T)
	return a


func _wartend(a: EngpassSchiffeAufbau, hafen: int, besitzer: int) -> int:
	var summe: int = 0
	for l: Ladung in a.fracht.zustand().wartende():
		if l.hafen == hafen and l.besitzer == besitzer:
			summe += l.menge
	return summe


func _naechstes(a: EngpassSchiffeAufbau, phasen: Dictionary) -> Ereignis:
	var best: Ereignis = null
	for e: Ereignis in a.schiffe.geplante_ereignisse():
		if best == null or e.zeit < best.zeit \
				or (e.zeit == best.zeit and (phasen[e.art] as int) < (phasen[best.art] as int)) \
				or (e.zeit == best.zeit and phasen[e.art] == phasen[best.art] and e.quelle < best.quelle):
			best = e
	return best


func _lauf(a: EngpassSchiffeAufbau) -> Array[Spur]:
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	assert_bool(befund.ist_gueltig()).is_true()
	var phasen: Dictionary = befund.regeln.ereignisphasen()
	var spuren: Array[Spur] = []
	var ende: int = T + TAGE * 86400
	while true:
		var e: Ereignis = _naechstes(a, phasen)
		if e == null or e.zeit > ende:
			break
		a.register.zeit = e.zeit
		a.schiffe.ereignis_behandeln(e)
		var s: Spur = Spur.new()
		s.zeit = e.zeit
		s.art = e.art
		s.quelle = e.quelle
		s.w2 = _wartend(a, 2, BESITZER)
		s.w3 = _wartend(a, 3, BESITZER)
		s.welt2 = _wartend(a, 2, 0)
		s.welt3 = _wartend(a, 3, 0)
		for p: Posten in a.schiffe.zustand().schiff(e.quelle).posten:
			s.geladen += p.menge_teu
		spuren.append(s)
		if spuren.size() > 5000:
			break
	return spuren


# AC-22, Teil 1: Solange w an Hafen 3 (Hafen 2) bei 600 steht, bleibt die Welt-Ladung 2 -> 4 (3 -> 1) liegen. Das
# erste Y-Schiff an Hafen 3 lädt min(frei 120, eigene Ladung 600) = 120 TEU der eigenen Ladung; w fällt auf 480.
func test_ac22_welt_ladung_wartet_und_y_laedt_eigene_ladung_zuerst() -> void:
	var a: EngpassSchiffeAufbau = _aufbauen()
	var spuren: Array[Spur] = _lauf(a)
	assert_int(spuren.size()).is_greater(0)
	var erstes_y: Spur = null
	var davor: Spur = null
	for i: int in spuren.size():
		var s: Spur = spuren[i]
		if s.w3 >= GRENZE_TEU:
			assert_int(s.welt2).is_equal(60)
		if s.w2 >= GRENZE_TEU:
			assert_int(s.welt3).is_equal(60)
		if erstes_y == null and s.art == SchiffeSystem.EREIGNIS_ANKUNFT and s.quelle == SCHIFF_Y and s.zeit > T:
			erstes_y = s
			davor = spuren[i - 1]
	assert_object(erstes_y).is_not_null()
	assert_int(erstes_y.geladen).is_equal(120)
	assert_int(davor.w3 - erstes_y.w3).is_equal(120)
	assert_int(erstes_y.welt3).is_equal(60)


# AC-22, Teil 2: Nach 20 Tagen ohne Zufluss sind alle 1320 TEU abgeliefert, nichts wartet oder fährt mehr, E ist 0.
func test_ac22_nach_20_tagen_sind_alle_1320_teu_abgeliefert() -> void:
	var a: EngpassSchiffeAufbau = _aufbauen()
	var spuren: Array[Spur] = _lauf(a)
	assert_int(spuren.size()).is_less(5000)
	assert_int(a.fracht.zustand().abgeliefert_gesamt(BESITZER)).is_equal(GESAMT_TEU)
	assert_int(a.fracht.zustand().ladungen_anzahl()).is_equal(0)
	assert_int(a.fehler_e.wert + a.fehler_s.wert).is_equal(0)
