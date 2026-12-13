## Prüft Umriss-Zerlegung und -Prüfung des Bauwerkzeugs (Weltdaten Story 016,
## TR-weltdaten-008, GDD Edge Case „Umriss nicht geschlossen oder selbstschneidend“).
extends GdUnitTestSuite

const A: Vector2i = Vector2i(192, 102)
const K: Vector2i = Vector2i(160, 120)
const B: Vector2i = Vector2i(175, 160)


func _segmente() -> int:
	return WerkzeugKonstanten.laden().segmente


func _umriss(punkte: Array[Vector2i]) -> Dictionary:
	var stuecke: Array = []
	for i: int in punkte.size():
		stuecke.append(GeometrieK.gerade(punkte[i], punkte[(i + 1) % punkte.size()]))
	return {"name": "T", "stuecke": stuecke}


# AC 1: geschlossen besteht
func test_geschlossener_umriss_besteht() -> void:
	assert_array(Umriss.umriss_pruefen(GeometrieK.umriss(), _segmente())).is_empty()


# AC 1: Endpunkt nicht auf dem Anfang
func test_offener_umriss_bricht_ab_und_nennt_landmasse() -> void:
	var u: Dictionary = GeometrieK.umriss()
	var stuecke: Array = u["stuecke"] as Array
	var letztes: Array[Vector2i] = []
	letztes.assign(stuecke[3] as Array)
	letztes[2] = Vector2i(100, 120)
	stuecke[3] = letztes
	var fehler: Array[String] = Umriss.umriss_pruefen(u, _segmente())
	assert_int(fehler.size()).is_equal(1)
	assert_str(fehler[0]).contains("\"K\"")
	assert_str(fehler[0]).contains("nicht geschlossen")


# AC 1: Lücke zwischen zwei Stücken
func test_luecke_zwischen_stuecken_bricht_ab() -> void:
	var u: Dictionary = GeometrieK.umriss()
	var stuecke: Array = u["stuecke"] as Array
	var zweites: Array[Vector2i] = []
	zweites.assign(stuecke[1] as Array)
	zweites[0] = Vector2i(201, 100)
	stuecke[1] = zweites
	var fehler: Array[String] = Umriss.umriss_pruefen(u, _segmente())
	assert_int(fehler.size()).is_greater_equal(1)
	assert_str(fehler[0]).contains("\"K\"")


# AC 2: Schleife, Kanten schneiden sich außerhalb der Eckpunkte
func test_schleife_bricht_ab_und_nennt_landmasse() -> void:
	var eck: Array[Vector2i] = [Vector2i(100, 100), Vector2i(200, 500), Vector2i(200, 100), Vector2i(100, 500)]
	var u: Dictionary = _umriss(eck)
	u["name"] = "Schleifeninsel"
	var fehler: Array[String] = Umriss.umriss_pruefen(u, _segmente())
	assert_int(fehler.size()).is_equal(1)
	assert_str(fehler[0]).contains("\"Schleifeninsel\"")
	assert_str(fehler[0]).contains("schneidet sich selbst")


# AC 2: Berührung einer Ecke an einer fremden Kante zählt
func test_beruehrung_bricht_ab() -> void:
	var eck: Array[Vector2i] = [
		Vector2i(0, 0), Vector2i(100, 0), Vector2i(100, 100), Vector2i(50, 0), Vector2i(0, 100)]
	var fehler: Array[String] = Umriss.umriss_pruefen(_umriss(eck), _segmente())
	assert_int(fehler.size()).is_equal(1)


# AC 2: Kante läuft auf sich zurück
func test_rueckfaltung_bricht_ab() -> void:
	var eck: Array[Vector2i] = [Vector2i(0, 0), Vector2i(100, 0), Vector2i(50, 0), Vector2i(50, 80)]
	var fehler: Array[String] = Umriss.umriss_pruefen(_umriss(eck), _segmente())
	assert_int(fehler.size()).is_equal(1)


# AC 2: zwei nicht benachbarte Kanten liegen auf derselben Geraden und überlappen
func test_kollineare_ueberlappung_bricht_ab() -> void:
	var eck: Array[Vector2i] = [
		Vector2i(0, 0), Vector2i(60, 0), Vector2i(60, 30), Vector2i(100, 30),
		Vector2i(100, 0), Vector2i(30, 0), Vector2i(30, -30), Vector2i(0, -30)]
	var fehler: Array[String] = Umriss.umriss_pruefen(_umriss(eck), _segmente())
	assert_int(fehler.size()).is_equal(1)
	assert_str(fehler[0]).contains("schneidet sich selbst")


# AC 2: Berührung nur im Endpunkt einer fremden Kante (T-Stoß)
func test_beruehrung_im_endpunkt_einer_kante_bricht_ab() -> void:
	var eck: Array[Vector2i] = [
		Vector2i(0, 0), Vector2i(100, 0), Vector2i(100, 100), Vector2i(100, 0), Vector2i(0, 100)]
	var fehler: Array[String] = Umriss.umriss_pruefen(_umriss(eck), _segmente())
	assert_int(fehler.size()).is_greater_equal(1)


# Alle Punkte fallen zusammen: kein Gebiet
func test_umriss_ohne_ausdehnung_bricht_ab() -> void:
	var eck: Array[Vector2i] = [Vector2i(5, 5), Vector2i(5, 5), Vector2i(5, 5)]
	var fehler: Array[String] = Umriss.umriss_pruefen(_umriss(eck), _segmente())
	assert_int(fehler.size()).is_equal(1)
	assert_str(fehler[0]).contains("ohne Ausdehnung")


# AC 2: gekrümmter, einfacher Umriss besteht
func test_gekruemmter_umriss_besteht() -> void:
	var u: Dictionary = {
		"name": "Bucht",
		"stuecke": [
			[Vector2i(0, 0), Vector2i(50, 60), Vector2i(100, 0)] as Array[Vector2i],
			GeometrieK.gerade(Vector2i(100, 0), Vector2i(100, 100)),
			GeometrieK.gerade(Vector2i(100, 100), Vector2i(0, 100)),
			GeometrieK.gerade(Vector2i(0, 100), Vector2i(0, 0)),
		],
	}
	assert_array(Umriss.umriss_pruefen(u, _segmente())).is_empty()


func test_leerer_umriss_bricht_ab() -> void:
	var fehler: Array[String] = Umriss.umriss_pruefen({"name": "Leer", "stuecke": []}, _segmente())
	assert_int(fehler.size()).is_equal(1)
	assert_str(fehler[0]).contains("\"Leer\"")


# AC 3: genau `segmente` Strecken
func test_bogen_wird_in_genau_segmente_strecken_zerlegt() -> void:
	var bogen: Array[Vector2i] = [A, K, B]
	var punkte: PackedFloat64Array = Umriss.zerlegen(bogen, _segmente())
	assert_int(punkte.size() / 2 - 1).is_equal(64)
	assert_float(punkte[0]).is_equal(192.0)
	assert_float(punkte[1]).is_equal(102.0)
	assert_float(punkte[punkte.size() - 2]).is_equal(175.0)
	assert_float(punkte[punkte.size() - 1]).is_equal(160.0)


# AC 3: Summe gleich Kartenlänge aus Story 014
func test_streckensumme_ist_die_kartenlaenge() -> void:
	var bogen: Array[Vector2i] = [A, K, B]
	var summe: float = Umriss.laenge(Umriss.zerlegen(bogen, _segmente()))
	assert_float(summe).is_equal(Geometrie.roh_laenge(bogen, _segmente()))
	assert_int(Geometrie.runden(100.0 * summe)).is_equal(Geometrie.kartenlaenge([bogen], _segmente()))
	assert_int(Geometrie.runden(100.0 * summe)).is_equal(6710)


# AC 3: andere Teilung
func test_zerlegung_folgt_segmente() -> void:
	var bogen: Array[Vector2i] = [A, K, B]
	assert_int(Umriss.zerlegen(bogen, 8).size() / 2 - 1).is_equal(8)


# Fixture K
func test_fixture_k_hat_vier_haefen_und_rechteck() -> void:
	assert_int(GeometrieK.haefen().size()).is_equal(4)
	assert_int((GeometrieK.umriss()["stuecke"] as Array).size()).is_equal(4)
