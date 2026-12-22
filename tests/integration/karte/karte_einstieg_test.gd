## Karte Story 013: Einstieg mit Element-Rechtecken, Abdeckung und Führungsring; Ruf „Welt“ von System 19 (AC-27, AC-40).
## Die Rufe kommen wie von `FAKE_19` direkt an die Karte, die Treffer gehen an ein `FAKE_17`-Protokoll. KN_M-artige Lage:
## Hamburg, Rotterdam, Dakar; eigene Linie Hamburg–Rotterdam mit einem fahrenden und einem stehenden eigenen Rumpf.
extends GdUnitTestSuite

const SPIELER: int = 1
const HAMBURG: int = 1
const ROTTERDAM: int = 2
const DAKAR: int = 6
const LINIE: int = 10
const FAEHRT: int = 5
const STEHT: int = 7
const BILD_S: float = 0.05
const TOL: float = 0.01

var _rechtecke: Array[Dictionary] = []
var _treffer: Array[Array] = []


func _karte() -> Karte:
	_rechtecke.clear()
	_treffer.clear()
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(LINIE, SPIELER, [HAMBURG, ROTTERDAM])
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	schiffe.fahrend_dazu(FAEHRT, SPIELER, HAMBURG, ROTTERDAM)
	schiffe.liste[0].linie = LINIE
	var steht: SchiffeLesesicht.SchiffSicht = SchiffeLesesicht.SchiffSicht.new()
	steht.quelle = STEHT
	steht.besitzer = SPIELER
	steht.zustand = SchiffeLesesicht.ZUSTAND_AM_KAI
	steht.hafen = HAMBURG
	steht.linie = LINIE
	schiffe.liste.append(steht)
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe}
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), Callable(), KarteSeams.new(),
			KarteHostPort.new(), KarteFakes.werte())
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteFakes.weltdaten({HAMBURG: Vector2(190, 100), ROTTERDAM: Vector2(150, 300),
			DAKAR: Vector2(120, 600)}))
	karte.zeit_quelle_setzen(func() -> int: return 0)
	karte.platzwahl_messgeraet_setzen(func() -> int: return 0)
	karte.element_rechtecke.connect(func(r: Dictionary) -> void: _rechtecke.append(r))
	karte.treffer.connect(func(art: StringName, k: PackedInt64Array, _p: Vector2) -> void: _treffer.append([String(art), Array(k)]))
	_bilder(karte, 5)
	return karte


func _bilder(karte: Karte, n: int, delta: float = BILD_S) -> void:
	for i: int in n:
		karte._process(delta)


func _einstieg(karte: Karte, art: StringName, kennung: int = 0) -> Rect2:
	karte.einstieg({"art": art, "kennung": kennung})
	return _rechtecke.back()["einstieg"] as Rect2


# Einträge der Ebenen 3 bis 12 mit Abdeckung 0 (frei) als [Ebene, Quelle ohne Eigen-Bit].
func _freie(karte: Karte) -> Array:
	var aus: Array = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene >= 3 and e.ebene <= 12 and e.abdeckung == 0.0:
			aus.append([e.ebene, e.quelle & (EbeneRumpf.EIGENE_OBEN - 1)])
	return aus


func _ringe(karte: Karte) -> Array[Zeichenliste.Eintrag]:
	var aus: Array[Zeichenliste.Eintrag] = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_FUEHRUNGSRING:
			aus.append(e)
	return aus


func test_ac27_fuehrungsring_fuer_hamburg_liefert_rechteck_samt_ringen_und_name() -> void:
	var karte: Karte = _karte()
	karte.linienfilter(LINIE)
	_bilder(karte, 6)
	var r: Rect2 = _einstieg(karte, Karte.EINSTIEG_HAFEN, HAMBURG)
	var kern: Vector2 = karte.bild().transform.nach_bild(Vector2(190, 100))
	var stapel: Rect2 = Rect2(kern - Vector2.ONE * KarteFormeln.R_STAPEL, Vector2.ONE * 2.0 * KarteFormeln.R_STAPEL)
	assert_bool(r.encloses(stapel)).is_true()
	assert_bool(r.size.x > stapel.size.x or r.size.y > stapel.size.y).is_true()
	assert_str(String(karte.abdeckung().art)).is_equal("einstieg")
	_bilder(karte, 6)
	assert_array(_freie(karte)).contains_exactly_in_any_order([[Zeichenliste.EBENE_HAFEN, HAMBURG],
			[Zeichenliste.EBENE_BESCHRIFTUNG, HAMBURG]])
	var ringe: Array[Zeichenliste.Eintrag] = _ringe(karte)
	assert_int(ringe.size()).is_equal(1)
	assert_vector(ringe[0].punkte[0]).is_equal_approx(r.get_center(), Vector2.ONE * TOL)
	assert_float(ringe[0].strich).is_equal(2.0)
	# Der Linienfilter ist beendet (der letzte Ruf gilt): sein später End-Ruf wirkt nicht auf den Einstieg.
	karte.linienfilter(-1)
	_bilder(karte, 6)
	assert_str(String(karte.abdeckung().art)).is_equal("einstieg")


func test_ac40_welt_dann_einstieg_mit_rumpf_frachtpunkten_und_ohne_element() -> void:
	var karte: Karte = _karte()
	karte.nah()
	_bilder(karte, 8)
	var m_ue: float = karte.bild().massstab
	karte.welt()
	_bilder(karte, 1)
	_bilder(karte, 5)
	_bilder(karte, 3, 0.0)
	assert_bool(karte.ausschnitt().nah).is_false()
	assert_float(karte.bild().transform.massstab).is_equal_approx(m_ue, TOL)
	assert_bool(karte.platzwahl_laeuft()).is_false()
	var laeufe: int = karte.platzwahl_laeufe()
	var t: KarteTransform = karte.bild().transform

	var r_faehrt: Rect2 = _einstieg(karte, Karte.EINSTIEG_RUMPF, FAEHRT)
	var ort: Vector2 = t.nach_bild((Vector2(190, 100) + Vector2(150, 300)) * 0.5)
	assert_vector(r_faehrt.get_center()).is_equal_approx(ort, Vector2.ONE * 0.5)
	_bilder(karte, 6)
	assert_array(_freie(karte)).contains([[Zeichenliste.EBENE_FAHRENDE_EIGENE, FAEHRT]])
	assert_bool(_freie(karte).has([Zeichenliste.EBENE_HAFEN, HAMBURG])).is_false()
	assert_bool(_freie(karte).has([Zeichenliste.EBENE_STEHENDE_RUEMPFE, STEHT])).is_false()

	var r_steht: Rect2 = _einstieg(karte, Karte.EINSTIEG_RUMPF, STEHT)
	assert_bool(r_steht.has_area()).is_true()
	_bilder(karte, 2)
	assert_array(_freie(karte)).contains_exactly([[Zeichenliste.EBENE_STEHENDE_RUEMPFE, STEHT]])

	var r_hamburg: Rect2 = _einstieg(karte, Karte.EINSTIEG_FRACHTPUNKTE, HAMBURG)
	var erg: PlatzwahlHafen.Ergebnis = karte.platzwahl().ergebnisse[HAMBURG]
	var w: KarteWerte = KarteFakes.werte()
	# Platz der Platzwahl auf dem Bogen (Story 026: Bogen statt Rechteck).
	var huelle: Rect2 = EbeneFracht.platz_huelle(t.nach_bild(Vector2(190, 100)), erg.fracht_sektor, erg.fracht_form,
			erg.fracht_radius, w)
	assert_vector(r_hamburg.size).is_equal_approx(huelle.size, Vector2.ONE * TOL)
	assert_vector(r_hamburg.get_center()).is_equal_approx(huelle.get_center(), Vector2.ONE * TOL)

	var r_rotterdam: Rect2 = _einstieg(karte, Karte.EINSTIEG_FRACHTPUNKTE, ROTTERDAM)
	assert_bool(r_rotterdam.has_area()).is_true()
	_bilder(karte, 4)
	# Die Menge liest die Karte für den Platz nicht: Ein späterer Ruf (anderer Stand) liefert dasselbe Rechteck.
	assert_vector(_einstieg(karte, Karte.EINSTIEG_FRACHTPUNKTE, ROTTERDAM).position).is_equal(r_rotterdam.position)

	var r_keins: Rect2 = _einstieg(karte, Karte.EINSTIEG_KEINS)
	assert_bool(r_keins.has_area()).is_false()
	_bilder(karte, 6)
	assert_array(_freie(karte)).is_empty()
	assert_int(_ringe(karte).size()).is_equal(0)
	var abgedeckt: int = 0
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene >= 3 and e.ebene <= 12:
			assert_float(e.abdeckung).is_equal_approx(0.82, TOL)
			abgedeckt += 1
	assert_int(abgedeckt).is_greater(0)
	assert_int(karte.platzwahl_laeufe()).is_equal(laeufe)

	# Tipp auf Rumpf und auf Frachtpunkte: nur Ziele nach Regel 15.
	karte._tipp(r_faehrt.get_center())
	karte._tipp(r_hamburg.get_center())
	for tr: Array in _treffer:
		assert_array(["kerbe", "brennpunkt", "hafen", "eigene_linie", "fremde_linie", "leer"]).contains([tr[0]])
	assert_array(_treffer[0]).is_equal(["eigene_linie", [LINIE]])


func test_einstieg_ende_blendet_in_200_ms_aus() -> void:
	var karte: Karte = _karte()
	_einstieg(karte, Karte.EINSTIEG_HAFEN, ROTTERDAM)
	_bilder(karte, 6)
	karte.einstieg({})
	_bilder(karte, 3)
	assert_str(String(karte.abdeckung().art)).is_equal("einstieg")
	_bilder(karte, 3)
	assert_str(String(karte.abdeckung().art)).is_empty()
	assert_int(_ringe(karte).size()).is_equal(0)
	assert_bool(karte.einstieg_rechteck().has_area()).is_false()


func test_fuehrungsring_ist_offen_oben_rechts() -> void:
	var punkte: PackedVector2Array = Karte.fuehrungsring_punkte(Vector2.ZERO, Vector2(10, 10), 60.0)
	for p: Vector2 in punkte:
		var grad: float = rad_to_deg(p.angle())
		assert_bool(grad > -75.0 + 0.01 and grad < -15.0 - 0.01).is_false()
	assert_float(punkte[0].distance_to(punkte[punkte.size() - 1])).is_greater(5.0)
