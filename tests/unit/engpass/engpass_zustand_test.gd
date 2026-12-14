## Prüft das Datenmodell von Engpass (Engpass Story 005; GDD AC-16 Teil Standard, AC-32 Teil Kopie).
extends GdUnitTestSuite


func _gefuellt() -> EngpassZustand.EngpassPaar:
	var p: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	p.kais = 3
	p.belegt = 2
	p.warteschlange.append(EngpassZustand.EngpassAnfrage.neu(11, 4, 1000))
	p.warteschlange.append(EngpassZustand.EngpassAnfrage.neu(12, 7, 1100))
	p.stau_seit = 1000
	return p


# AC-16 (Teil Standard): neuer Besitzer.
func test_ac16_standard_grundsaetze() -> void:
	var z: EngpassZustand = EngpassZustand.new()
	var g: EngpassZustand.EngpassGrundsaetze = z.grundsaetze(1)
	assert_that(g.am_kai).is_equal(&"zuerst_da")
	assert_that(g.beim_laden).is_equal(&"aelteste")
	assert_that(g.bei_stau).is_equal(&"voll_laden")
	assert_bool(z.grundsaetze(0) == null).is_true()
	assert_bool(z.grundsaetze(256) == null).is_true()
	assert_bool(z.grundsaetze(255) != null).is_true()


# Wertebereich der Wahlen, als Namen.
func test_wertebereich_als_namen() -> void:
	assert_array(EngpassZustand.AM_KAI_WAHLEN).is_equal([&"zuerst_da", &"dichter_takt", &"wenig_arbeit"])
	assert_array(EngpassZustand.BEIM_LADEN_WAHLEN).is_equal([&"aelteste", &"direkt", &"wertvoll"])
	assert_array(EngpassZustand.BEI_STAU_WAHLEN).is_equal([&"voll_laden", &"kurz_laden"])


# Kopie: Änderung am Original wirkt nicht auf die Kopie.
func test_kopie_original_aendern() -> void:
	var z: EngpassZustand = EngpassZustand.new()
	z.paar_setzen(1, 2, _gefuellt())
	z.grundsaetze(1).am_kai = &"dichter_takt"
	var k: EngpassZustand = z.kopieren()
	var o: EngpassZustand.EngpassPaar = z.paar(1, 2)
	o.kais = 9
	o.belegt = 0
	o.warteschlange[0].anfrage_t = 5
	o.warteschlange.append(EngpassZustand.EngpassAnfrage.neu(13, 8, 1200))
	o.stau_seit = EngpassZustand.KEINE
	z.grundsaetze(1).am_kai = &"wenig_arbeit"
	var p: EngpassZustand.EngpassPaar = k.paar(1, 2)
	assert_int(p.kais).is_equal(3)
	assert_int(p.belegt).is_equal(2)
	assert_int(p.warteschlange.size()).is_equal(2)
	assert_int(p.warteschlange[0].anfrage_t).is_equal(1000)
	assert_int(p.stau_seit).is_equal(1000)
	assert_that(k.grundsaetze(1).am_kai).is_equal(&"dichter_takt")


# Kopie: Änderung der Kopie wirkt nicht auf das Original.
func test_kopie_kopie_aendern() -> void:
	var z: EngpassZustand = EngpassZustand.new()
	z.paar_setzen(1, 2, _gefuellt())
	var k: EngpassZustand = z.kopieren()
	var p: EngpassZustand.EngpassPaar = k.paar(1, 2)
	p.kais = 1
	p.belegt = 7
	p.warteschlange.clear()
	p.stau_seit = EngpassZustand.KEINE
	k.grundsaetze(1).bei_stau = &"kurz_laden"
	k.paar_setzen(2, 5, _gefuellt())
	var o: EngpassZustand.EngpassPaar = z.paar(1, 2)
	assert_int(o.kais).is_equal(3)
	assert_int(o.belegt).is_equal(2)
	assert_int(o.warteschlange.size()).is_equal(2)
	assert_int(o.stau_seit).is_equal(1000)
	assert_that(z.grundsaetze(1).bei_stau).is_equal(&"voll_laden")
	assert_bool(z.paar(2, 5) == null).is_true()


# Anfrage: Felder als int, Zähler ohne Fließkomma.
func test_anfrage_felder_ganzzahlig() -> void:
	var a: EngpassZustand.EngpassAnfrage = EngpassZustand.EngpassAnfrage.neu(11, 4, 1000)
	assert_int(a.schiff).is_equal(11)
	assert_int(a.quelle).is_equal(4)
	assert_int(a.anfrage_t).is_equal(1000)
	assert_int(typeof(a.schiff)).is_equal(TYPE_INT)
	assert_int(typeof(a.quelle)).is_equal(TYPE_INT)
	assert_int(typeof(a.anfrage_t)).is_equal(TYPE_INT)
	var p: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	assert_int(typeof(p.belegt)).is_equal(TYPE_INT)
	assert_int(typeof(p.kais)).is_equal(TYPE_INT)
	assert_int(typeof(p.stau_seit)).is_equal(TYPE_INT)
	assert_int(p.stau_seit).is_equal(EngpassZustand.KEINE)
	assert_int(p.kais).is_equal(EngpassZustand.KEINE)


# Ein Paar ohne Eintrag ist null; Besitzer 0 hat keinen Eintrag.
func test_paar_ohne_eintrag() -> void:
	var z: EngpassZustand = EngpassZustand.new()
	assert_bool(z.paar(1, 2) == null).is_true()
	assert_int(z.paar_anzahl()).is_equal(0)
	z.paar_setzen(0, 2, _gefuellt())
	assert_int(z.paar_anzahl()).is_equal(0)
