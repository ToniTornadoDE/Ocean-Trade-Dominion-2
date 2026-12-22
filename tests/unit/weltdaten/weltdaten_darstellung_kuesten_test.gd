## Prüft `Darstellung.kuesten()` und den nicht blockierenden Fehlerpfad der Küstenlinien (Nachtrag 2026-12-22 zu ADR-0004
## Abschnitt 1, Anlass Karte story-016): Fehlt `kuesten.json`, ist sie leer, kein Objekt oder ohne Liste `umrisse`, ist
## `kuesten()` leer und ein Eintrag `darstellung_fehlt`, Feld `kuesten`, steht im Protokoll der Stufe 6. Ein fehlerhafter
## Umriss entfällt allein (`darstellung_fehlerhaft`, Feld `kuesten`, Kennung gleich dem Namen).
extends GdUnitTestSuite


func _welt() -> WeltLeser:
	return WeltLeser.aus_abschnitt(WeltMini.daten())


func _p(x: Variant, y: Variant) -> Dictionary:
	return {"x": x, "y": y}


# Geschlossenes Viereck um (x, y) mit Kantenlänge 20 dp, gerade Kanten (Kontrollpunkt in der Mitte).
func _umriss(name: String, x: int, y: int) -> Dictionary:
	var e: Array[Vector2i] = [Vector2i(x, y), Vector2i(x + 20, y), Vector2i(x + 20, y + 20), Vector2i(x, y + 20)]
	var stuecke: Array = []
	for i: int in 4:
		var a: Vector2i = e[i]
		var b: Vector2i = e[(i + 1) % 4]
		var m: Vector2i = (a + b) / 2
		stuecke.append({"a": _p(str(a.x), str(a.y)), "k": _p(str(m.x), str(m.y)), "b": _p(str(b.x), str(b.y))})
	return {"name": name, "stuecke": stuecke}


func _lesen(kuesten_roh: String) -> Darstellung:
	return Darstellung.aus_text("", _welt(), "", kuesten_roh)


func _kuesten_text(umrisse: Array) -> String:
	return JSON.stringify({"umrisse": umrisse})


func test_gueltige_umrisse_liefern_namen_und_stuecke_in_dp() -> void:
	var d: Darstellung = _lesen(_kuesten_text([_umriss("nordland", 10, 20), _umriss("suedland", -60, 760)]))
	var k: Array = d.kuesten()
	assert_int(k.size()).is_equal(2)
	assert_str(k[0][Darstellung.UMRISS_NAME] as String).is_equal("nordland")
	assert_str(k[1][Darstellung.UMRISS_NAME] as String).is_equal("suedland")
	var stuecke: Array = k[0][Darstellung.UMRISS_STUECKE] as Array
	assert_int(stuecke.size()).is_equal(4)
	var erstes: Array = stuecke[0] as Array
	assert_that(erstes[0]).is_equal(Vector2i(10, 20))
	assert_that(erstes[1]).is_equal(Vector2i(20, 20))
	assert_that(erstes[2]).is_equal(Vector2i(30, 20))
	# Umrisse dürfen über den Kartenrand reichen (Weltdaten: „schließt außerhalb des Bildes“).
	assert_that((((k[1][Darstellung.UMRISS_STUECKE] as Array)[0]) as Array)[0]).is_equal(Vector2i(-60, 760))
	assert_array(d.kuesten_protokoll()).is_empty()


func test_kuesten_liefert_eine_frische_kopie() -> void:
	var d: Darstellung = _lesen(_kuesten_text([_umriss("nordland", 10, 20)]))
	var k: Array = d.kuesten()
	(k[0] as Dictionary)[Darstellung.UMRISS_NAME] = "anders"
	(((k[0] as Dictionary)[Darstellung.UMRISS_STUECKE] as Array)[0] as Array)[0] = Vector2i(999, 999)
	k.clear()
	var neu: Array = d.kuesten()
	assert_int(neu.size()).is_equal(1)
	assert_str(neu[0][Darstellung.UMRISS_NAME] as String).is_equal("nordland")
	assert_that((((neu[0][Darstellung.UMRISS_STUECKE] as Array)[0]) as Array)[0]).is_equal(Vector2i(10, 20))


func test_fehlende_leere_oder_falsche_datei_ergibt_leere_kuesten_und_einen_eintrag_fehlt() -> void:
	for roh: String in ["", "kein json", "[]", "{}", "{\"umrisse\": {}}", "{\"umrisse\": \"x\"}"]:
		var d: Darstellung = _lesen(roh)
		var kontext: String = "roh=%s" % roh
		assert_array(d.kuesten()).override_failure_message(kontext).is_empty()
		var p: Array[Verstoss] = d.kuesten_protokoll()
		assert_int(p.size()).override_failure_message(kontext).is_equal(1)
		assert_int(p[0].stufe).is_equal(6)
		assert_str(String(p[0].art)).is_equal(String(Darstellung.ART_FEHLT))
		assert_str(String(p[0].feld)).is_equal("kuesten")


func test_leere_liste_ist_gueltig_und_ohne_eintrag() -> void:
	var d: Darstellung = _lesen(_kuesten_text([]))
	assert_array(d.kuesten()).is_empty()
	assert_array(d.kuesten_protokoll()).is_empty()


func test_fehlerhafter_umriss_entfaellt_allein_mit_eintrag_und_namen() -> void:
	var ohne_k: Dictionary = _umriss("ohne_k", 100, 100)
	((ohne_k["stuecke"] as Array)[1] as Dictionary).erase("k")
	var typ: Dictionary = _umriss("typ", 100, 200)
	(((typ["stuecke"] as Array)[2] as Dictionary)["b"] as Dictionary)["x"] = 120
	var bereich: Dictionary = _umriss("bereich", 100, 300)
	(((bereich["stuecke"] as Array)[0] as Dictionary)["a"] as Dictionary)["x"] = "651"
	var leer: Dictionary = {"name": "leer", "stuecke": []}
	var kein_name: Dictionary = _umriss("", 100, 400)
	var d: Darstellung = _lesen(_kuesten_text([ohne_k, _umriss("gut", 200, 500), typ, bereich, leer, kein_name, 7]))
	var k: Array = d.kuesten()
	assert_int(k.size()).is_equal(1)
	assert_str(k[0][Darstellung.UMRISS_NAME] as String).is_equal("gut")
	var kennungen: Array[String] = []
	for v: Verstoss in d.kuesten_protokoll():
		assert_int(v.stufe).is_equal(6)
		assert_str(String(v.art)).is_equal(String(Darstellung.ART_FEHLERHAFT))
		assert_str(String(v.feld)).is_equal("kuesten")
		kennungen.append(v.kennung)
	assert_array(kennungen).contains_exactly(["ohne_k", "typ", "bereich", "leer", "", ""])


func test_bereich_der_punkte_ist_der_kontrollpunktbereich() -> void:
	# Grenzen eingeschlossen: x -250 bis 650, y -200 bis 1100.
	var rand: Dictionary = {"name": "rand", "stuecke": [
		{"a": _p("-250", "-200"), "k": _p("650", "-200"), "b": _p("650", "1100")},
		{"a": _p("650", "1100"), "k": _p("-250", "1100"), "b": _p("-250", "-200")}]}
	var aussen: Dictionary = _umriss("aussen", 100, 100)
	(((aussen["stuecke"] as Array)[0] as Dictionary)["k"] as Dictionary)["y"] = "1101"
	var d: Darstellung = _lesen(_kuesten_text([rand, aussen]))
	assert_int(d.kuesten().size()).is_equal(1)
	assert_int(d.kuesten_protokoll().size()).is_equal(1)
	assert_str(d.kuesten_protokoll()[0].kennung).is_equal("aussen")


# Getrennte Protokolle (wie die Hausfarben): Ohne Küsten-Parameter bleibt das Protokoll der Weltkarte unverändert.
func test_kuesten_stehen_nicht_im_protokoll_der_weltkarte() -> void:
	var d: Darstellung = Darstellung.aus_text("", _welt())
	assert_int(d.kuesten_protokoll().size()).is_equal(1)
	for v: Verstoss in d.protokoll():
		assert_str(String(v.feld)).is_not_equal("kuesten")
