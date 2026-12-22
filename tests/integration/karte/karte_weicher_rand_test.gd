## Karte Story 016: weicher Rand der Freistellung 16 dp (Regel 12, Übergangstabelle „Abdeckung ein oder aus“; AC-29).
## Fokus auf Rotterdam wie von `FAKE_17`: Linien, die an Rotterdam grenzen, sind am Hafen frei und erreichen die volle
## Deckkraft erst `abdeckung_rand` dp weiter; ferne Einträge tragen die volle Deckkraft.
extends GdUnitTestSuite

const SPIELER: int = 1
const HAMBURG: int = 1
const ROTTERDAM: int = 2
const DAKAR: int = 6
const L_HR: int = 10
const L_FREMD: int = 20
const BILD_S: float = 0.05
const TOL: float = 0.001


func _karte() -> Karte:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(L_HR, SPIELER, [HAMBURG, ROTTERDAM])
	netz.linie_dazu(L_FREMD, 2, [ROTTERDAM, DAKAR])
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz}
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), func() -> bool: return true,
			KarteSeams.new(), KarteHostPort.new(), KarteFakes.werte())
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteFakes.weltdaten({HAMBURG: Vector2(190, 100), ROTTERDAM: Vector2(150, 250),
			DAKAR: Vector2(120, 600)}))
	karte.zeit_quelle_setzen(func() -> int: return 0)
	karte.platzwahl_messgeraet_setzen(func() -> int: return 0)
	for i: int in 5:
		karte._process(BILD_S)
	return karte


func _eintrag(karte: Karte, ebene: int, quelle: int, form: StringName) -> Zeichenliste.Eintrag:
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == ebene and e.quelle == quelle and e.form == form:
			return e
	return null


func test_ac29_rand_der_freistellung_ist_weich_16_dp() -> void:
	var karte: Karte = _karte()
	karte.fokus([[ROTTERDAM, Karte.BRENNPUNKT_ORT_HAFEN]])
	karte._process(BILD_S)
	var werte: KarteWerte = KarteFakes.werte()
	var linie: Zeichenliste.Eintrag = _eintrag(karte, Zeichenliste.EBENE_FREMDE_LINIEN, L_FREMD, Zeichenliste.FORM_LINIE)
	var kern: Zeichenliste.Eintrag = _eintrag(karte, Zeichenliste.EBENE_HAFEN, ROTTERDAM, Zeichenliste.FORM_KREIS)
	assert_int(linie.abdeckung_punkte.size()).is_equal(linie.punkte.size())
	var rand_kern: float = werte.hafen_d * 0.5
	var zwischen: int = 0
	for i: int in linie.punkte.size():
		var a: float = linie.punkte[i].distance_to(kern.punkte[0]) - rand_kern
		var anteil: float = linie.abdeckung_punkte[i]
		if a <= 0.0:
			assert_float(anteil).is_equal_approx(0.0, TOL)
		elif a >= werte.abdeckung_rand:
			assert_float(anteil).is_equal_approx(werte.abdeckung_deckkraft, TOL)
		else:
			assert_float(anteil).is_between(0.0, werte.abdeckung_deckkraft)
			zwischen += 1
	# Mindestens zwei Punkte liegen im Rand (Verdichtung auf 8 dp): kein harter Sprung.
	assert_int(zwischen).is_greater_equal(2)
	# Ferner Hafen: volle Deckkraft.
	var hamburg: Zeichenliste.Eintrag = _eintrag(karte, Zeichenliste.EBENE_HAFEN, HAMBURG, Zeichenliste.FORM_KREIS)
	assert_float(hamburg.abdeckung).is_equal_approx(werte.abdeckung_deckkraft, TOL)
	# Freigestellter Hafen und Land/Meer unberührt.
	assert_float(kern.abdeckung).is_equal(0.0)
	assert_float(_eintrag(karte, Zeichenliste.EBENE_MEER, 0, Zeichenliste.FORM_FLAECHE).abdeckung).is_equal(0.0)


# Einstieg-GDD Visual, EI-UX-OQ-17: Schritt 1 zeigt Hamburg. Die Route neben dem Namen liegt im Rechteck des Hafens und
# bleibt trotzdem abgedeckt; ihre Deckkraft steigt ab Kern und Name linear über den Ringabstand.
func test_einstieg_rand_steigt_linear_ab_dem_element_bis_zum_ring() -> void:
	var karte: Karte = _karte()
	karte.einstieg({"art": Karte.EINSTIEG_HAFEN, "kennung": HAMBURG})
	karte._process(BILD_S)

	_pruefe_einstieg_rand(karte)
	var im_rechteck: int = 0
	var linie: Zeichenliste.Eintrag = _eintrag(karte, Zeichenliste.EBENE_EIGENE_ROUTEN, L_HR, Zeichenliste.FORM_LINIE)
	for i: int in linie.punkte.size():
		if karte.einstieg_rechteck().has_point(linie.punkte[i]) and linie.abdeckung_punkte[i] > 0.0:
			im_rechteck += 1
	assert_int(im_rechteck).is_greater(0)


func test_wechsel_zwischen_fokus_und_einstieg_setzt_den_rand_der_art() -> void:
	var karte: Karte = _karte()
	for _i: int in 2:
		karte.fokus([[HAMBURG, Karte.BRENNPUNKT_ORT_HAFEN]])
		karte._process(BILD_S)
		_pruefe_rand(karte, KarteFakes.werte().abdeckung_rand, KarteFakes.werte().abdeckung_deckkraft, false)
		karte.einstieg({"art": Karte.EINSTIEG_HAFEN, "kennung": HAMBURG})
		karte._process(BILD_S)
		_pruefe_einstieg_rand(karte)


func _pruefe_einstieg_rand(karte: Karte) -> void:
	_pruefe_rand(karte, KarteFakes.werte().ring_abstand, KarteFakes.werte().einstieg_deckkraft, true)


# Prüft die Route Hamburg–Rotterdam: Anteil je Punkt nach seinem Abstand zu den freien Einträgen von Hamburg.
func _pruefe_rand(karte: Karte, breite: float, voll: float, linear: bool) -> void:
	var freie: Array[Zeichenliste.Eintrag] = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene >= Zeichenliste.EBENE_FREMDE_LINIEN and e.ebene <= Zeichenliste.EBENE_ENGPASS and e.abdeckung == 0.0:
			freie.append(e)
	var linie: Zeichenliste.Eintrag = _eintrag(karte, Zeichenliste.EBENE_EIGENE_ROUTEN, L_HR, Zeichenliste.FORM_LINIE)
	assert_int(linie.abdeckung_punkte.size()).is_equal(linie.punkte.size())
	var zwischen: int = 0
	var volle: int = 0
	for i: int in linie.punkte.size():
		var x: float = clampf(KarteAbdeckung.abstand_zu(linie.punkte[i], freie) / breite, 0.0, 1.0)
		assert_float(linie.abdeckung_punkte[i]).is_equal_approx(voll * (x if linear else smoothstep(0.0, 1.0, x)), TOL)
		zwischen += 1 if x > 0.0 and x < 1.0 else 0
		volle += 1 if x >= 1.0 else 0
	assert_int(zwischen).is_greater(0)
	assert_int(volle).is_greater(0)


func test_ohne_abdeckung_keine_anteile_je_punkt() -> void:
	var karte: Karte = _karte()
	var linie: Zeichenliste.Eintrag = _eintrag(karte, Zeichenliste.EBENE_FREMDE_LINIEN, L_FREMD, Zeichenliste.FORM_LINIE)
	assert_int(linie.abdeckung_punkte.size()).is_equal(0)


func test_weich_und_verdichten() -> void:
	assert_float(KarteAbdeckung.weich(0.0, 16.0)).is_equal(0.0)
	assert_float(KarteAbdeckung.weich(8.0, 16.0)).is_equal_approx(0.5, TOL)
	assert_float(KarteAbdeckung.weich(16.0, 16.0)).is_equal(1.0)
	assert_float(KarteAbdeckung.weich(3.0, 0.0)).is_equal(1.0)
	var p: PackedVector2Array = KarteAbdeckung.verdichten(PackedVector2Array([Vector2.ZERO, Vector2(20, 0)]), 8.0)
	assert_int(p.size()).is_equal(4)
	assert_vector(p[3]).is_equal(Vector2(20, 0))
