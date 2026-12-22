## Karte Story 019 (Fracht und Nachfrage AC-57 bis AC-60 als Logik; Story 012 Linienfilter-Teil): Stufen, Umriss, Zahl,
## Lage auf dem Bogen, Platzmangel und Frachtpunkte nur der Linie.
extends GdUnitTestSuite

const TOL: float = 0.01
const SPIELER: int = 1
const KERN: Vector2 = Vector2(200, 300)

var _w: KarteWerte = null


func before_test() -> void:
	_w = KarteFakes.werte()


func _punkte(els: Array[Zeichenliste.Element]) -> Array[Zeichenliste.Element]:
	var aus: Array[Zeichenliste.Element] = []
	for e: Zeichenliste.Element in els:
		if e.form == Zeichenliste.FORM_KREIS:
			aus.append(e)
	return aus


func _zahl(els: Array[Zeichenliste.Element]) -> String:
	for e: Zeichenliste.Element in els:
		if e.form == Zeichenliste.FORM_TEXT:
			return e.text
	return ""


# AC-57: Tabelle `punkte = min(5, ab_div(wartend, 120))`, Zahl ab 720 auf 10 gerundet.
func test_ac57_stufen_der_tabelle() -> void:
	var faelle: Array = [[0, 0, -1], [119, 0, -1], [120, 1, -1], [239, 1, -1], [240, 2, -1], [600, 5, -1], [719, 5, -1],
			[720, 5, 720], [1304, 5, 1300], [1305, 5, 1310]]
	for f: Array in faelle:
		assert_int(EbeneFracht.punkte(f[0], 120)).is_equal(f[1])
		assert_int(EbeneFracht.zahl(f[0], 120)).is_equal(f[2])


# AC-58: Umriss anteilig, mindestens 1 ab `ohne_weg ≥ 120`; 1300 TEU davon 120 ohne Weg ergibt einen Umriss-Punkt.
func test_ac58_umriss_anteil() -> void:
	assert_int(EbeneFracht.umriss(5, 1300, 120, 120)).is_equal(1)
	assert_int(EbeneFracht.umriss(5, 600, 300, 120)).is_equal(3)
	assert_int(EbeneFracht.umriss(5, 600, 0, 120)).is_equal(0)
	assert_int(EbeneFracht.umriss(3, 360, 360, 120)).is_equal(3)
	assert_int(EbeneFracht.umriss(0, 100, 100, 120)).is_equal(0)


# AC-57: Kreise 5 dp in Knochen-Zwei, 2 dp Abstand auf dem Bogen, mindestens 3 dp vom äußersten Ring; Zahl hinter dem fünften.
func test_ac57_lage_auf_dem_bogen_und_zahl() -> void:
	var els: Array[Zeichenliste.Element] = EbeneFracht.bauen(3, KERN, 9, PlatzwahlHafen.FRACHT_FUENF, 720, 0, 0, _w)
	var p: Array[Zeichenliste.Element] = _punkte(els)
	assert_int(p.size()).is_equal(5)
	assert_str(_zahl(els)).is_equal("720")
	var r: float = p[0].punkte[0].distance_to(KERN)
	for i: int in p.size():
		var e: Zeichenliste.Element = p[i]
		assert_int(e.ebene).is_equal(Zeichenliste.EBENE_FRACHTPUNKTE)
		assert_int(e.quelle).is_equal(3)
		assert_float(e.groesse).is_equal(5.0)
		assert_object(e.farbe).is_equal(_w.knochen_2)
		assert_bool(e.umriss).is_false()
		assert_float(e.punkte[0].distance_to(KERN)).is_equal_approx(r, TOL)
		if i > 0:
			# Bogenlänge zwischen den Mitten 7 dp: 5 dp Punkt plus 2 dp Abstand.
			var winkel: float = absf(angle_difference((p[i].punkte[0] - KERN).angle(), (p[i - 1].punkte[0] - KERN).angle()))
			assert_float(winkel * r).is_equal_approx(7.0, TOL)
	assert_float(r - 2.5 - KarteFormeln.R_STAPEL).is_greater_equal(3.0)
	# Mitte der Gruppe auf der Winkelhalbierenden von Sektor 9 (285°).
	assert_float(rad_to_deg(fposmod((p[2].punkte[0] - KERN).angle(), TAU))).is_equal_approx(285.0, 0.01)


# AC-58: gefüllte Punkte zuerst, dann Umriss (Kontur 1,5 dp).
func test_ac58_gefuellte_zuerst() -> void:
	var p: Array[Zeichenliste.Element] = _punkte(EbeneFracht.bauen(1, KERN, 0, PlatzwahlHafen.FRACHT_FUENF, 600, 300, 0, _w))
	var umriss: Array[bool] = []
	for e: Zeichenliste.Element in p:
		umriss.append(e.umriss)
		assert_float(e.strich).is_equal(1.5)
	assert_array(umriss).is_equal([false, false, true, true, true])


# AC-60: Platzmangel: 1 Punkt und die Zahl 720.
func test_ac60_platzmangel_ein_punkt_und_zahl() -> void:
	var els: Array[Zeichenliste.Element] = EbeneFracht.bauen(1, KERN, 0, PlatzwahlHafen.FRACHT_EINS, 720, 0, 0, _w)
	assert_int(_punkte(els).size()).is_equal(1)
	assert_str(_zahl(els)).is_equal("720")


# Ruhezustand: unter 120 TEU kein Punkt.
func test_unter_teu_je_punkt_nichts() -> void:
	assert_int(EbeneFracht.bauen(1, KERN, 0, PlatzwahlHafen.FRACHT_FUENF, 119, 0, 0, _w).size()).is_equal(0)


func _karte(fracht: KarteFakes.FakeFracht) -> Karte:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, SPIELER, [1, 2])
	netz.linie_dazu(20, 2, [2, 4])
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: KarteFakes.FakeSchiffe.new(), Karte.SICHT_FRACHT: fracht}
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), func() -> bool: return true,
			KarteSeams.new(), KarteHostPort.new(), _w)
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteFakes.weltdaten({1: Vector2(100, 150), 2: Vector2(300, 150), 4: Vector2(100, 600)}))
	_bilder(karte)
	return karte


func _bilder(karte: Karte) -> void:
	karte._process(0.0)
	var n: int = 0
	while karte.platzwahl_laeuft() and n < 50:
		karte._process(0.0)
		n += 1


func _je_hafen(karte: Karte) -> Dictionary:
	var aus: Dictionary = {}
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene != Zeichenliste.EBENE_FRACHTPUNKTE:
			continue
		if not aus.has(e.quelle):
			aus[e.quelle] = {"punkte": 0, "umriss": 0, "zahl": ""}
		if e.form == Zeichenliste.FORM_KREIS:
			aus[e.quelle]["punkte"] += 1
			if e.umriss:
				aus[e.quelle]["umriss"] += 1
		elif e.form == Zeichenliste.FORM_TEXT:
			aus[e.quelle]["zahl"] = e.text
	return aus


# AC-59 und AC-58 über die Karte: gezählt wird alles Wartende (Welt, eigen, fremd), Umriss nach Weg im Netz des Spielers;
# kein Punkt trägt Hausfarbe.
func test_karte_zeichnet_frachtpunkte_aus_der_sicht() -> void:
	var fracht: KarteFakes.FakeFracht = KarteFakes.FakeFracht.new()
	fracht.je_ziel = {1: {2: 360}, 2: {4: 240, 1: 120}, 4: {1: 100}}
	fracht.wege = {Vector2i(1, 2): true, Vector2i(2, 1): true}
	var karte: Karte = _karte(fracht)
	var je: Dictionary = _je_hafen(karte)
	assert_dict(je).is_equal({1: {"punkte": 3, "umriss": 0, "zahl": ""}, 2: {"punkte": 3, "umriss": 2, "zahl": ""}})
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_FRACHTPUNKTE:
			assert_bool(e.farbe == _w.hausfarbe_rueckfall).is_false()


# Story 012 (Linienfilter): Die Häfen der Linie zeigen nur die Ladung, deren Wegplan die Linie nennt, `hin` und `rueck`
# getrennt; übrige Häfen behalten ihre Punkte unter der Abdeckung.
func test_linienfilter_zeigt_nur_die_ladung_der_linie() -> void:
	var fracht: KarteFakes.FakeFracht = KarteFakes.FakeFracht.new()
	fracht.je_ziel = {1: {2: 600}, 2: {1: 360}, 4: {2: 240}}
	fracht.linie_teu = {Vector3i(10, Linie.Richtung.HIN, 1): 240, Vector3i(10, Linie.Richtung.ZURUECK, 2): 120}
	var karte: Karte = _karte(fracht)
	karte.linienfilter(10)
	_bilder(karte)
	var je: Dictionary = _je_hafen(karte)
	assert_int(je[1]["punkte"]).is_equal(2)
	assert_int(je[2]["punkte"]).is_equal(1)
	assert_int(je[4]["punkte"]).is_equal(2)
	# Rück liegt auf dem äußeren Bogen.
	var kern2: Vector2 = karte.bild().transform.nach_bild(Vector2(300, 150))
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_FRACHTPUNKTE and e.quelle == 2 and e.form == Zeichenliste.FORM_KREIS:
			assert_float(e.punkte[0].distance_to(kern2)).is_equal_approx(EbeneFracht.radius(_w) + 7.0, 0.01)
	karte.linienfilter(-1)
	for i: int in 30:
		karte._process(0.02)
	assert_int(_je_hafen(karte)[1]["punkte"]).is_equal(5)
