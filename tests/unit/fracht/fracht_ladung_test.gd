## Prüft Ladung und FrachtZustand (Fracht Story 001, GDD Regeln 2, 12, 13 und Test-Seams).
extends GdUnitTestSuite


func _kennungen(liste: Array[Ladung]) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	for l: Ladung in liste:
		r.append(Vector2i(l.kennung_quelle, l.kennung_zaehler))
	return r


# AC-1: genau diese Felder, Kennung aus Ursprungs-quelle und Zähler, keine Tag-Liste.
func test_ac1_ladung_traegt_genau_die_felder() -> void:
	var z: FrachtZustand = FrachtZustand.new()
	var l: Ladung = z.ladung_anlegen(7, 9, 12, 3, 7, 500)
	assert_int(l.kennung_quelle).is_equal(7)
	assert_int(l.kennung_zaehler).is_equal(0)
	assert_int(l.herkunft).is_equal(7)
	assert_int(l.ziel).is_equal(9)
	assert_int(l.menge).is_equal(12)
	assert_int(l.besitzer).is_equal(3)
	assert_int(l.hafen).is_equal(7)
	assert_int(l.warten_seit).is_equal(500)
	assert_int(l.lade_hafen).is_equal(0)
	var erwartet: Array[String] = ["kennung_quelle", "kennung_zaehler", "herkunft", "ziel", "menge",
			"besitzer", "hafen", "warten_seit", "lade_hafen"]
	var gefunden: Array[String] = []
	for p: Dictionary in l.get_property_list():
		if (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0:
			gefunden.append(String(p["name"]))
			assert_int(int(p["type"])).is_equal(TYPE_INT)
	assert_array(gefunden).contains_exactly(erwartet)


# AC-1: Kennungszähler laufen je Ursprungshafen getrennt.
func test_ac1_kennungszaehler_je_hafen() -> void:
	var z: FrachtZustand = FrachtZustand.new()
	z.ladung_anlegen(7, 9, 1, 0, 7, 0)
	var zweite: Ladung = z.ladung_anlegen(7, 9, 1, 0, 7, 0)
	var andere: Ladung = z.ladung_anlegen(4, 9, 1, 0, 4, 0)
	assert_int(zweite.kennung_zaehler).is_equal(1)
	assert_int(andere.kennung_zaehler).is_equal(0)
	assert_int(z.naechster_kennungszaehler(7)).is_equal(2)
	assert_int(z.naechster_kennungszaehler(4)).is_equal(1)
	assert_int(z.naechster_kennungszaehler(99)).is_equal(0)


# AC-2: Einfügen in beliebiger Reihenfolge ergibt Ordnung nach (quelle, zähler).
func test_ac2_liste_ist_nach_kennung_geordnet() -> void:
	var z: FrachtZustand = FrachtZustand.new()
	z.ladung_einfuegen(Ladung.neu(9, 1, 9, 2, 1, 0, 9, 0))
	z.ladung_einfuegen(Ladung.neu(4, 2, 4, 2, 1, 0, 0, 0))
	z.ladung_einfuegen(Ladung.neu(9, 0, 9, 2, 1, 0, 9, 0))
	z.ladung_einfuegen(Ladung.neu(4, 0, 4, 2, 1, 0, 4, 0))
	z.ladung_einfuegen(Ladung.neu(4, 1, 4, 2, 1, 0, 4, 0))
	var soll: Array[Vector2i] = [Vector2i(4, 0), Vector2i(4, 1), Vector2i(4, 2), Vector2i(9, 0), Vector2i(9, 1)]
	assert_array(_kennungen(z.ladungen())).is_equal(soll)
	var wartend: Array[Vector2i] = [Vector2i(4, 0), Vector2i(4, 1), Vector2i(9, 0), Vector2i(9, 1)]
	assert_array(_kennungen(z.wartende())).is_equal(wartend)
	var fahrend: Array[Vector2i] = [Vector2i(4, 2)]
	assert_array(_kennungen(z.fahrende())).is_equal(fahrend)


# AC-2: Ordnung bleibt nach Entfernen und im Fork erhalten.
func test_ac2_ordnung_nach_entfernen_und_kopie() -> void:
	var z: FrachtZustand = FrachtZustand.new()
	for q: int in [5, 3, 8, 3]:
		z.ladung_anlegen(q, 1, 1, 0, q, 0)
	assert_bool(z.ladung_entfernen(5, 0)).is_true()
	assert_bool(z.ladung_entfernen(5, 0)).is_false()
	var soll: Array[Vector2i] = [Vector2i(3, 0), Vector2i(3, 1), Vector2i(8, 0)]
	assert_array(_kennungen(z.kopieren().ladungen())).is_equal(soll)


# AC-3: Seam wendet Regel 7 nicht an; Lesezugriff auf Index n, Zähler und F.
func test_ac3_seam_und_lesezugriff() -> void:
	var z: FrachtZustand = FrachtZustand.new()
	var l: Ladung = z.ladung_anlegen(2, 5, 30, 8, 2, 77)
	assert_int(l.besitzer).is_equal(8)
	assert_int(l.herkunft).is_equal(2)
	assert_object(z.ladung_an(0)).is_same(l)
	assert_object(z.ladung_an(1)).is_null()
	assert_object(z.ladung_an(-1)).is_null()
	assert_int(z.index_n(2)).is_equal(0)
	z.index_n_setzen(2, 4)
	assert_int(z.index_n(2)).is_equal(4)
	var port: FehlerPort = FehlerPort.new()
	z.fehler_port_setzen(port)
	assert_int(port.wert()).is_equal(0)
	z.fehler_melden(&"unbekannte_kennung", 7)
	assert_int(port.wert()).is_equal(1)


# Gewichte und tiefe Kopie: Änderung an der Kopie lässt das Original unberührt.
func test_kopie_ist_unabhaengig() -> void:
	var z: FrachtZustand = FrachtZustand.new()
	z.ladung_anlegen(1, 2, 10, 0, 1, 0)
	z.aufkommen_setzen(1, 100)
	z.anziehung_setzen(2, 50)
	z.index_n_setzen(1, 3)
	var k: FrachtZustand = z.kopieren()
	k.ladung_an(0).menge = 99
	k.aufkommen_setzen(1, 1)
	k.ladung_anlegen(1, 2, 1, 0, 1, 0)
	assert_int(z.ladung_an(0).menge).is_equal(10)
	assert_int(z.aufkommen(1)).is_equal(100)
	assert_int(z.ladungen_anzahl()).is_equal(1)
	assert_int(z.naechster_kennungszaehler(1)).is_equal(1)
	assert_int(k.anziehung(2)).is_equal(50)
	assert_int(k.index_n(1)).is_equal(3)
	var haefen: Array[int] = [1, 2]
	assert_array(z.gewichts_haefen()).is_equal(haefen)


# Einfügen mit bereits vorhandener Kennung ersetzt die Ladung, die Liste wächst nicht.
func test_einfuegen_gleicher_kennung_ersetzt() -> void:
	var z: FrachtZustand = FrachtZustand.new()
	z.ladung_einfuegen(Ladung.neu(4, 0, 4, 2, 10, 0, 4, 0))
	z.ladung_einfuegen(Ladung.neu(4, 0, 4, 2, 77, 0, 4, 0))
	assert_int(z.ladungen_anzahl()).is_equal(1)
	assert_int(z.ladung_an(0).menge).is_equal(77)
