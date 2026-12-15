## Fracht Story 028, AC-52: Konkurrenz zweier Besitzer um dieselbe Welt-Ladung in einer Sekunde mit echtem Schiffe,
## Engpass und Fracht (GDD Regeln 9, 10; TR-fracht-007). Netz `WP`, Wirtschaft ist ein [WaDouble].
extends GdUnitTestSuite

const T0: int = FrachtSchiffeAufbau.T
const TAGE: int = 86400
const Q: int = FrachtSchiffeAufbau.WP_Q
const N: int = FrachtSchiffeAufbau.WP_N
## Kennung des Schiffs von Besitzer 1 auf Q: seine Ereignisse tragen die Quelle dieser Kennung.
const KENNUNG_Q: int = 8388609
## Kennung des Schiffs von Besitzer 2 auf N. Die Kennung trägt den Besitzer, also ist sie größer als die von Q;
## die Reihenfolge "Besitzer 2 zuerst" setzt der Test, indem er das Schiff in der Sekunde zuteilt (und damit laden
## lässt), bevor das Ereignis von Q läuft.
const KENNUNG_N: int = 16777217

# Ereignisphasen einmal laden und für alle Tests behalten.
var _phasen: Dictionary = {}


func before() -> void:
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	assert_bool(befund.ist_gueltig()).is_true()
	_phasen = befund.regeln.ereignisphasen()


func _wartende_an(a: FrachtSchiffeAufbau, hafen: int) -> Array[Ladung]:
	var r: Array[Ladung] = []
	for l: Ladung in a.basis.fracht.zustand().wartende():
		if l.hafen == hafen:
			r.append(l)
	return r


# AC-52 (Teil): Zwei Ladungen nach 6 an Hafen 5 (A 90 TEU, B 60 TEU, älter zuerst) und zwei Schiffe, die in derselben
# Sekunde T in Hafen 5 ankommen und laden: Q von Besitzer 1 (rueck) und N von Besitzer 2. Der Test legt die Ladungen an,
# sobald Q nach Hafen 5 fährt, und teilt N von Hafen 6 aus zu, so dass beide zur selben Sekunde ankommen. Wer zuerst
# lädt, bestimmt die Ereignisreihenfolge des Kerns (Zeit, Phase, Quelle): die Kennung trägt den Besitzer, also lädt
# Besitzer 1 vor Besitzer 2 (Abweichung vom AC, das Besitzer 2 zuerst nennt; siehe Completion Notes). Der Erste bekommt A
# ganz und 30 TEU von B, der Zweite die übrigen 30 TEU von B; danach wartet nichts nach 6.
func test_ac52_zwei_besitzer_laden_dieselbe_welt_ladung_aelteres_zuerst() -> void:
	var a: FrachtSchiffeAufbau = FrachtSchiffeAufbau.bauen_wp(_phasen)
	var schiff_q: Schiff = a.schiff_zuteilen_wp(KENNUNG_Q, 1, 1, Q, 1)
	var stand: Dictionary = {"stufe": 0, "t": 0, "schiff_n": null, "q_nach_ankunft": -1, "n_nach_ankunft": -1,
			"q_zeit": -1, "n_zeit": -2}
	var beobachter: Callable = func(e: Ereignis) -> void:
		# Stufe 1: Q liegt in Hafen 6 am Kai; N wird dort zugeteilt und hat dieselbe Liegezeit.
		if stand["stufe"] == 0 and schiff_q.hafen == 6 and schiff_q.zustand == SchiffZustand.Wert.AM_KAI \
				and schiff_q.richtung == Linie.Richtung.HIN:
			stand["schiff_n"] = a.schiff_zuteilen_wp(KENNUNG_N, 2, 6, N, 1)
			stand["stufe"] = 1
		# Stufe 2: Q ist nach Hafen 5 abgefahren; die Ladungen entstehen vor der gemeinsamen Ankunft.
		elif stand["stufe"] == 1 and schiff_q.hafen == 6 and schiff_q.zustand == SchiffZustand.Wert.FAEHRT:
			var t: int = schiff_q.t_ankunft
			stand["t"] = t
			var z: FrachtZustand = a.basis.fracht.zustand()
			z.ladung_anlegen(5, 6, 90, 0, 5, t - 1000)
			z.ladung_anlegen(5, 6, 60, 0, 5, t - 500)
			stand["stufe"] = 2
		elif stand["stufe"] == 2 and e.art == SchiffeSystem.EREIGNIS_ANKUNFT:
			if e.quelle == KENNUNG_Q and stand["q_nach_ankunft"] == -1:
				stand["q_nach_ankunft"] = schiff_q.ladung_teu()
				stand["q_zeit"] = e.zeit
			elif e.quelle == KENNUNG_N and stand["n_nach_ankunft"] == -1 and (stand["schiff_n"] as Schiff).hafen == 5:
				stand["n_nach_ankunft"] = (stand["schiff_n"] as Schiff).ladung_teu()
				stand["n_zeit"] = e.zeit
	a.laufen(T0 + 3 * TAGE, beobachter)
	assert_int(stand["t"] as int).is_greater(T0)
	assert_int(stand["n_zeit"] as int).is_equal(stand["q_zeit"] as int)
	assert_int(stand["q_zeit"] as int).is_equal(stand["t"] as int)
	assert_int(stand["q_nach_ankunft"] as int).is_equal(120)
	assert_int(stand["n_nach_ankunft"] as int).is_equal(30)
	assert_int(_wartende_an(a, 5).size()).is_equal(0)
	assert_int(a.basis.fehler_e.wert + a.basis.fehler_s.wert).is_equal(0)


## Kennung des Blockers X von Besitzer 2: er hält den Kai von Besitzer 2 an Hafen 5, bis seine Liegezeit in T endet.
const KENNUNG_X: int = 16777218
## Umfang der Hilfsladungen, die Q in 3 lädt, in 6 löscht und in 6 neu lädt (je 100 TEU): sie strecken die Liegezeit von Q.
const FRACHT_Q: int = 100


# AC-52 (vollständig): Besitzer 2 lädt in der Sekunde T zuerst. Das Schiff N von Besitzer 2 wartet an Hafen 5 auf den
# einzigen Kai von Besitzer 2, den der Blocker X hält. In T endet die Liegezeit von X (`liegezeit_ende`, Phase 20), der
# Kai geht aus der Warteschlange an N, und N lädt dabei. Das Schiff Q von Besitzer 1 kommt in T an (`ankunft`, Phase 40)
# und hat seinen eigenen freien Kai; es lädt danach.
# Zeitplan: Q kommt um c in Hafen 6 an. Q lädt in 3 100 TEU (3 nach 6), löscht sie in 6 und lädt dort 100 TEU (6 nach 5):
# Liegezeit in 6 = 1200 + 6 * 200 = 2400 s, Fahrt 18000 s, Ankunft in 5 = c + 20400 = T. X (Klasse 1) wird zu Qs Ankunft
# in 6 angelegt (Liegezeit 1200 s ohne Ladung), fährt 18000 s und liegt in 5 wieder 1200 s: Ende c + 20400 = T. Die
# Ladungen A und B und das Schiff N entstehen erst nach der Ankunft von X in 5, damit X sie nicht lädt.
func test_ac52_besitzer_zwei_laedt_aus_der_kai_warteschlange_vor_besitzer_eins() -> void:
	var a: FrachtSchiffeAufbau = FrachtSchiffeAufbau.bauen_wp(_phasen)
	var q: Schiff = a.schiff_zuteilen_wp(KENNUNG_Q, 1, 1, Q, 1)
	var stand: Dictionary = {"stufe": 0, "n": null, "x_ende_zeit": -1, "n_nach_x_ende": -1,
			"n_zustand_vorher": -1, "q_zeit": -2, "q_nach_ankunft": -1}
	var beobachter: Callable = func(e: Ereignis) -> void:
		var z: FrachtZustand = a.basis.fracht.zustand()
		if stand["stufe"] == 0:
			z.ladung_anlegen(3, 6, FRACHT_Q, 0, 3, e.zeit - 1000)
			z.ladung_anlegen(6, 5, FRACHT_Q, 0, 6, e.zeit - 1000)
			stand["stufe"] = 10
		elif stand["stufe"] == 10 and e.art == SchiffeSystem.EREIGNIS_ANKUNFT and e.quelle == KENNUNG_Q \
				and q.hafen == 6:
			a.schiff_zuteilen_wp(KENNUNG_X, 2, 6, N, 1)
			stand["stufe"] = 1
		elif stand["stufe"] == 1 and e.art == SchiffeSystem.EREIGNIS_ANKUNFT and e.quelle == KENNUNG_X:
			z.ladung_anlegen(5, 6, 90, 0, 5, e.zeit - 1000)
			z.ladung_anlegen(5, 6, 60, 0, 5, e.zeit - 500)
			stand["n"] = a.schiff_zuteilen_wp(KENNUNG_N, 2, 5, N, 2)
			stand["n_zustand_vorher"] = (stand["n"] as Schiff).zustand
			stand["stufe"] = 2
		elif stand["stufe"] == 2 and e.art == SchiffeSystem.EREIGNIS_LIEGEZEIT_ENDE and e.quelle == KENNUNG_X:
			stand["x_ende_zeit"] = e.zeit
			stand["n_nach_x_ende"] = (stand["n"] as Schiff).ladung_teu()
			stand["stufe"] = 3
		elif stand["stufe"] == 3 and e.art == SchiffeSystem.EREIGNIS_ANKUNFT and e.quelle == KENNUNG_Q:
			stand["q_zeit"] = e.zeit
			stand["q_nach_ankunft"] = q.ladung_teu()
			stand["stufe"] = 4
	a.laufen(T0 + 3 * TAGE, beobachter)
	assert_int(stand["stufe"] as int).is_equal(4)
	assert_int(stand["n_zustand_vorher"] as int).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	assert_int(stand["q_zeit"] as int).is_equal(stand["x_ende_zeit"] as int)
	assert_int(stand["n_nach_x_ende"] as int).is_equal(120)
	assert_int(stand["q_nach_ankunft"] as int).is_equal(30)
	assert_int(_wartende_an(a, 5).size()).is_equal(0)
	assert_int(a.basis.fehler_e.wert + a.basis.fehler_s.wert).is_equal(0)
