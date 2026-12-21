## Karte Story 002: Zeichenliste mit fester Ebenenfolge (AC-15), nur Positionen skalieren (AC-18), Stauchung (AC-10).
extends GdUnitTestSuite

const KN_M: GDScript = preload("res://tests/fixtures/karte/kn_m_zeichenarten.gd")
const TOL: float = 0.05


func _karte(port: LesesichtPort, karte: Karte = null) -> Karte:
	if karte == null:
		karte = Karte.new()
	auto_free(karte)
	var lage_quelle: Callable = func() -> PlattformLage: return null
	karte.einrichten(port, lage_quelle, NachweisSchliesszeiten.new(400, 1000, 1600), Callable(), KarteSeams.new(),
			KarteHostPort.new(), KarteFakes.werte())
	return karte


# AC-15: Ebenen folgen 1 bis 14, innerhalb einer Ebene steigt `quelle`; alle Einträge tragen die Kennung des Bildes.
func test_ebenen_folgen_der_ordnung_und_quelle_steigt() -> void:
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.ids = [42]
	var karte: KarteFakes.KarteMitElementen = KarteFakes.KarteMitElementen.new()
	karte.elemente = KN_M.elemente()
	_karte(port, karte)
	karte._process(0.0)
	var eintraege: Array[Zeichenliste.Eintrag] = karte.bild().zeichenliste.eintraege()
	assert_int(eintraege.size()).is_equal(KN_M.elemente().size())
	var ebenen: Dictionary = {}
	for i: int in eintraege.size():
		var e: Zeichenliste.Eintrag = eintraege[i]
		ebenen[e.ebene] = true
		assert_int(e.snapshot_id).is_equal(42)
		if i > 0:
			var vor: Zeichenliste.Eintrag = eintraege[i - 1]
			assert_bool(vor.ebene <= e.ebene).is_true()
			if vor.ebene == e.ebene:
				assert_bool(vor.quelle < e.quelle).is_true()
	assert_int(ebenen.size()).is_equal(KarteBild.EBENEN_ANZAHL)
	assert_int(eintraege[0].ebene).is_equal(Zeichenliste.EBENE_MEER)
	assert_int(eintraege[-1].ebene).is_equal(Zeichenliste.EBENE_FUEHRUNGSRING)


# Gleiche Ebene und Quelle: die Folge der Elemente bleibt (stabile Sortierung, nichts flackert).
func test_gleiche_quelle_bleibt_in_einfuegefolge() -> void:
	var elemente: Array[Zeichenliste.Element] = []
	for t: String in ["a", "b", "c", "d", "e", "f", "g", "h"]:
		var el: Zeichenliste.Element = Zeichenliste.Element.new()
		el.ebene = Zeichenliste.EBENE_BESCHRIFTUNG
		el.form = Zeichenliste.FORM_TEXT
		el.text = t
		el.punkte = PackedVector2Array([Vector2.ZERO])
		elemente.append(el)
	var liste: Zeichenliste = Zeichenliste.bauen(elemente, KarteTransform.new(), 1)
	var texte: String = ""
	for e: Zeichenliste.Eintrag in liste.eintraege():
		texte += e.text
	assert_str(texte).is_equal("abcdefgh")


func test_ebene_ausserhalb_fallt_weg() -> void:
	var el: Zeichenliste.Element = Zeichenliste.Element.new()
	el.ebene = 15
	el.form = Zeichenliste.FORM_KREIS
	el.punkte = PackedVector2Array([Vector2.ZERO])
	var liste: Zeichenliste = Zeichenliste.bauen([el] as Array[Zeichenliste.Element], KarteTransform.new(), 1)
	assert_int(liste.anzahl()).is_equal(0)


# AC-18: Übersicht → Nahsicht: Rumpflängen 14 und 22, Ringstärke 1,5, Routenstärke und Schrift gleich; nur die Positionen
# sind mit `nah_faktor` skaliert.
func test_nahsicht_skaliert_nur_positionen() -> void:
	var nah_faktor: float = KarteFakes.werte().nah_faktor
	var ue: KarteTransform = KarteTransform.neu(0.790, Vector2(40.9, 71.0))
	var ue_liste: Array[Zeichenliste.Eintrag] = Zeichenliste.bauen(KN_M.elemente(), ue, 1).eintraege()
	var nah_liste: Array[Zeichenliste.Eintrag] = Zeichenliste.bauen(KN_M.elemente(), ue.mit_faktor(nah_faktor), 1).eintraege()
	assert_int(nah_liste.size()).is_equal(ue_liste.size())
	var laengen: Dictionary = {}
	for i: int in ue_liste.size():
		var a: Zeichenliste.Eintrag = ue_liste[i]
		var b: Zeichenliste.Eintrag = nah_liste[i]
		assert_float(b.strich).is_equal(a.strich)
		assert_float(b.groesse).is_equal(a.groesse)
		assert_str(b.text).is_equal(a.text)
		if a.form == Zeichenliste.FORM_RUMPF:
			laengen[a.groesse] = true
			assert_vector(b.punkte[1]).is_equal(a.punkte[1])
		# Lage relativ zum Versatz wächst genau um nah_faktor.
		var rel_a: Vector2 = a.punkte[0] - ue.versatz
		var rel_b: Vector2 = b.punkte[0] - ue.versatz
		assert_vector(rel_b).is_equal_approx(rel_a * nah_faktor, Vector2(TOL, TOL))
	assert_bool(laengen.has(KN_M.RUMPF_KURZ) and laengen.has(KN_M.RUMPF_LANG)).is_true()
	assert_bool(_hat_strich(nah_liste, Zeichenliste.FORM_RING, KN_M.RING_STAERKE)).is_true()
	assert_bool(_hat_strich(nah_liste, Zeichenliste.FORM_LINIE, KN_M.ROUTE_STAERKE)).is_true()


# AC-10: 390 dp im Lauf: Faktor 0,856; Bild-x 0 der Übersicht bei 56 dp, Referenz-x 0 bei 91,0 dp; Strichstärken und
# Zeichengrößen unverändert.
func test_stauchung_im_lauf() -> void:
	assert_float(KarteTransform.stauchung_faktor(390.0)).is_equal_approx(0.856, 0.001)
	var ue: KarteTransform = KarteTransform.neu(0.790, Vector2(40.9, 71.0))
	var lauf: KarteTransform = ue.gestaucht(390.0)
	assert_float(lauf.bild_aus_uebersicht(Vector2.ZERO).x).is_equal_approx(56.0, 0.5)
	assert_float(lauf.nach_bild(Vector2.ZERO).x).is_equal_approx(91.0, 0.5)
	assert_float(lauf.nach_bild(Vector2(0, 100)).y).is_equal_approx(ue.nach_bild(Vector2(0, 100)).y, TOL)
	var a: Array[Zeichenliste.Eintrag] = Zeichenliste.bauen(KN_M.elemente(), ue, 1).eintraege()
	var b: Array[Zeichenliste.Eintrag] = Zeichenliste.bauen(KN_M.elemente(), lauf, 1).eintraege()
	for i: int in a.size():
		assert_float(b[i].strich).is_equal(a[i].strich)
		assert_float(b[i].groesse).is_equal(a[i].groesse)


# Die echte Karte zeichnet das Meer in Petrol-Grund über das ganze Bild (Ebene 1).
func test_meer_deckt_das_bild_in_petrol() -> void:
	var karte: Karte = _karte(KarteFakes.FakePort.new())
	karte.size = Vector2(390, 844)
	karte._process(0.0)
	var eintraege: Array[Zeichenliste.Eintrag] = karte.bild().zeichenliste.eintraege()
	assert_int(eintraege.size()).is_equal(1)
	assert_int(eintraege[0].ebene).is_equal(Zeichenliste.EBENE_MEER)
	assert_vector(eintraege[0].punkte[1]).is_equal(Vector2(390, 844))
	assert_object(eintraege[0].farbe).is_equal(KarteFakes.werte().petrol)


func test_werte_ohne_nah_faktor_sind_ungueltig() -> void:
	assert_object(KarteWerte.aus_text('{"hausfarbe_rueckfall": "#40D0B0", "petrol": "#0C3440"}')).is_null()
	assert_object(KarteWerte.aus_text('{"hausfarbe_rueckfall": "#40D0B0", "petrol": "#0C3440", "nah_faktor": 0}')).is_null()


func _hat_strich(liste: Array[Zeichenliste.Eintrag], form: StringName, strich: float) -> bool:
	for e: Zeichenliste.Eintrag in liste:
		if e.form == form and is_equal_approx(e.strich, strich):
			return true
	return false
