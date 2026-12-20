## Datenmodell Konto, Periode, Kaufmarke, Hauptbuch (Wirtschaft Story 006).
extends GdUnitTestSuite

const BETRIEB: int = HauptbuchZeile.Art.BETRIEB


func _konto() -> Konto:
	return Konto.neu(1, 0, 0)


# AC-1: Kontoquelle
func test_konto_quelle_besitzer_1_und_2() -> void:
	assert_int(Konto.konto_quelle(1)).is_equal(16777215)
	assert_int(Konto.konto_quelle(2)).is_equal(25165823)
	assert_bool(Konto.konto_quelle(1) < Konto.konto_quelle(2)).is_true()
	assert_int(Konto.neu(1, 0, 0).quelle).is_equal(16777215)


func test_besitzer_0_hat_kein_konto() -> void:
	assert_int(Konto.konto_quelle(0)).is_equal(Kennungen.KEINE_QUELLE)
	assert_object(Konto.neu(0, 0, 0)).is_null()


# AC-2: eine Zeile je Periode und Art
func test_zwei_erloese_und_ein_kauf_ergeben_zwei_zeilen() -> void:
	var k: Konto = _konto()
	var senke: FehlerPort = FehlerPort.new()
	assert_bool(k.buchen(HauptbuchZeile.Art.ERLOES, 70000, 10, senke)).is_true()
	assert_bool(k.buchen(HauptbuchZeile.Art.ERLOES, 85000, 5, senke)).is_true()
	assert_bool(k.buchen(HauptbuchZeile.Art.KAUF, 40000, 0, senke)).is_true()
	assert_int(k.hauptbuch.size()).is_equal(2)
	var e: HauptbuchZeile = k.zeile_suchen(0, HauptbuchZeile.Art.ERLOES)
	assert_int(e.betrag).is_equal(155000)
	assert_int(e.teu).is_equal(15)
	assert_int(k.zeile_suchen(0, HauptbuchZeile.Art.KAUF).betrag).is_equal(40000)
	assert_object(k.zeile_suchen(0, BETRIEB)).is_null()
	assert_int(k.periode.erloese).is_equal(155000)
	assert_int(k.periode.teu).is_equal(15)
	assert_int(k.periode.kaeufe).is_equal(40000)
	for z: HauptbuchZeile in k.hauptbuch:
		assert_bool(z.betrag > 0).is_true()


func test_betrag_null_oder_negativ_bucht_nichts() -> void:
	var k: Konto = _konto()
	var senke: FehlerPort = FehlerPort.new()
	assert_bool(k.buchen(HauptbuchZeile.Art.KAUF, 0, 0, senke)).is_false()
	assert_bool(k.buchen(HauptbuchZeile.Art.KAUF, -5, 0, senke)).is_false()
	assert_int(k.hauptbuch.size()).is_equal(0)


func test_neue_periode_neue_zeile() -> void:
	var k: Konto = _konto()
	var senke: FehlerPort = FehlerPort.new()
	k.buchen(HauptbuchZeile.Art.KAUF, 10, 0, senke)
	k.periode.nummer = 1
	k.buchen(HauptbuchZeile.Art.KAUF, 20, 0, senke)
	assert_int(k.hauptbuch.size()).is_equal(2)


# AC-3: Richtung der Arten, siebte Art abgelehnt
func test_richtung_bestimmt_die_art() -> void:
	var senke: FehlerPort = FehlerPort.new()
	var erwartet: Array[int] = [100, -100, -100, -100, 100, -100]
	for art: int in HauptbuchZeile.ART_ANZAHL:
		var k: Konto = _konto()
		assert_bool(k.kasse_anwenden(art, 100, senke)).is_true()
		assert_int(k.kasse).is_equal(erwartet[art])


func test_siebte_art_wird_abgelehnt() -> void:
	var k: Konto = _konto()
	var senke: FehlerPort = FehlerPort.new()
	assert_bool(k.buchen(6, 100, 0, senke)).is_false()
	assert_bool(k.buchen(-1, 100, 0, senke)).is_false()
	assert_bool(k.kasse_anwenden(6, 100, senke)).is_false()
	assert_int(k.kasse).is_equal(0)
	assert_int(k.hauptbuch.size()).is_equal(0)


# AC-4: Zustand aus kasse
func test_zustand_aus_kasse() -> void:
	var k: Konto = _konto()
	k.kasse = -1
	assert_int(k.zustand()).is_equal(Konto.Zustand.IM_DISPO)
	k.kasse = 0
	assert_int(k.zustand()).is_equal(Konto.Zustand.GEDECKT)
	k.kasse = 1
	assert_int(k.zustand()).is_equal(Konto.Zustand.GEDECKT)


# AC-5: keine Tag-Felder
func test_zeile_hat_keine_tag_felder() -> void:
	var namen: Array[String] = []
	for p: Dictionary in HauptbuchZeile.new().get_property_list():
		namen.append(String(p["name"]).to_lower())
	for n: String in namen:
		assert_bool(n.contains("tag")).is_false()
	assert_bool(namen.has("tags_gekappt")).is_false()


# Kopie ist tief
func test_kopie_ist_tief() -> void:
	var k: Konto = _konto()
	var senke: FehlerPort = FehlerPort.new()
	k.buchen(HauptbuchZeile.Art.ERLOES, 50, 2, senke)
	k.kaufmarken.append(Kaufmarke.neu(&"klein", 99))
	k.summe.addieren(HauptbuchZeile.Art.ERLOES, 7, 1, senke)
	var c: Konto = k.kopie()
	c.hauptbuch[0].betrag = 1
	c.kaufmarken[0].kaufsekunde = 1
	c.summe.betraege[0] = 1
	c.periode.erloese = 1
	assert_int(k.hauptbuch[0].betrag).is_equal(50)
	assert_int(k.kaufmarken[0].kaufsekunde).is_equal(99)
	assert_int(k.summe.betraege[0]).is_equal(7)
	assert_int(k.periode.erloese).is_equal(50)


func test_summe_saettigt_und_zaehlt() -> void:
	var s: SummeSeitBeginn = SummeSeitBeginn.new()
	var senke: FehlerPort = FehlerPort.new()
	s.addieren(HauptbuchZeile.Art.KAUF, GeldRechnung.GRENZE, 0, senke)
	s.addieren(HauptbuchZeile.Art.KAUF, 1, 0, senke)
	assert_int(s.betraege[HauptbuchZeile.Art.KAUF]).is_equal(GeldRechnung.GRENZE)
	assert_int(senke.wert()).is_equal(1)


# Hauptbuch in kanonischer Reihenfolge (Periodennummer, dann Art aufsteigend), unabhängig von der Buchungsreihenfolge:
# so gleicht der Speicher nach dem Buchen dem nach dem Laden (Investitionen Story 017).
func test_buchen_haelt_das_hauptbuch_nach_periode_und_art_geordnet() -> void:
	var k: Konto = _konto()
	var senke: FehlerPort = FehlerPort.new()
	k.periode.nummer = 5
	k.buchen(HauptbuchZeile.Art.KAUF, 10, 0, senke)
	k.buchen(HauptbuchZeile.Art.ERLOES, 20, 1, senke)
	k.buchen(HauptbuchZeile.Art.BETRIEB, 30, 0, senke)
	k.periode.nummer = 6
	k.buchen(HauptbuchZeile.Art.TILGUNG, 40, 0, senke)
	k.buchen(HauptbuchZeile.Art.ZINS, 50, 0, senke)
	var ist: Array[String] = []
	for z: HauptbuchZeile in k.hauptbuch:
		ist.append("%d:%d" % [z.periodennummer, z.art])
	var erwartet: Array[String] = [
		"5:%d" % HauptbuchZeile.Art.ERLOES, "5:%d" % HauptbuchZeile.Art.BETRIEB, "5:%d" % HauptbuchZeile.Art.KAUF,
		"6:%d" % HauptbuchZeile.Art.ZINS, "6:%d" % HauptbuchZeile.Art.TILGUNG]
	assert_array(ist).is_equal(erwartet)
	# Eine weitere Buchung in eine bestehende Zeile ändert die Reihenfolge nicht.
	k.periode.nummer = 5
	k.buchen(HauptbuchZeile.Art.ERLOES, 5, 0, senke)
	assert_int(k.hauptbuch.size()).is_equal(5)
	assert_int(k.hauptbuch[0].betrag).is_equal(25)
