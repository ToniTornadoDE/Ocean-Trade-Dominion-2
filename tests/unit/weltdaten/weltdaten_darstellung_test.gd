## Prüft den Leser `Darstellung` und den nicht blockierenden Fehlerpfad (Weltdaten Story 012,
## GDD Edge Cases „Darstellungsdaten fehlen“, AC-27 auf Einheitenebene).
extends GdUnitTestSuite

const _PAAR_12: Vector2i = Vector2i(1, 2)
const _PAAR_13: Vector2i = Vector2i(1, 3)


func _welt() -> WeltLeser:
	return WeltLeser.aus_abschnitt(WeltMini.daten())


# Punkt als Objekt mit Zahlen-Strings.
func _p(x: Variant, y: Variant) -> Dictionary:
	return {"x": x, "y": y}


func _gerade(a: Dictionary, b: Dictionary) -> Dictionary:
	return {"a": a, "k": a, "b": b}


# Gültige Darstellungsdaten zu Fixture `M`: Lagen der Häfen 1 bis 4, gerade Bögen für alle Paare.
func _gueltig() -> Dictionary:
	var lagen: Dictionary = {
		"1": [100, 100], "2": [160, 100], "3": [100, 180], "4": [160, 180],
	}
	var haefen: Array = []
	for id: String in ["1", "2", "3", "4"]:
		var l: Array = lagen[id]
		haefen.append({"id": id, "karte_x": str(l[0]), "karte_y": str(l[1]), "namen_seite": "see"})
	var distanzen: Array = []
	for paar: Vector2i in _welt().distanz_paare():
		var a: Array = lagen[str(paar.x)]
		var b: Array = lagen[str(paar.y)]
		distanzen.append({
			"hafen_a": str(paar.x), "hafen_b": str(paar.y),
			"boegen": [_gerade(_p(str(a[0]), str(a[1])), _p(str(b[0]), str(b[1])))],
		})
	return {"haefen": haefen, "distanzen": distanzen}


func _lesen(daten: Dictionary) -> Darstellung:
	return Darstellung.aus_text(JSON.stringify(daten), _welt())


func _distanz(daten: Dictionary, a: int, b: int) -> Dictionary:
	for z: Dictionary in daten["distanzen"] as Array:
		if z["hafen_a"] == str(a) and z["hafen_b"] == str(b):
			return z
	return {}


func _hat_eintrag(d: Darstellung, art: StringName, kennung: String) -> bool:
	for v: Verstoss in d.protokoll():
		if v.art == art and v.kennung == kennung:
			return true
	return false


# Gültige Daten: Lage, Namensseite und Bögen werden gelesen, kein Fehler.
func test_gueltige_daten_werden_gelesen() -> void:
	var d: Darstellung = _lesen(_gueltig())
	assert_bool(d.hat_lage(2)).is_true()
	assert_object(d.lage(2)).is_equal(Vector2i(160, 100))
	assert_str(String(d.namen_seite(2))).is_equal("see")
	assert_int(d.boegen(1, 2).size()).is_equal(1)
	var bogen: Array = d.boegen(1, 2)[0]
	assert_array(bogen).is_equal([Vector2i(100, 100), Vector2i(100, 100), Vector2i(160, 100)])
	assert_array(d.darstellungsfehler()).is_empty()
	assert_array(d.protokoll()).is_empty()


# Umgekehrte Paarangabe liefert denselben Bogen.
func test_paar_in_umgekehrter_reihenfolge() -> void:
	var d: Darstellung = _lesen(_gueltig())
	assert_array(d.boegen(2, 1)).is_equal(d.boegen(1, 2))


# AC 1: Darstellungsdaten fehlen ganz (leerer Text, kein JSON, kein Objekt).
func test_fehlende_daten_geben_leere_bogenliste_fuer_jedes_paar() -> void:
	for roh: String in ["", "{", "[]", "null"]:
		var d: Darstellung = Darstellung.aus_text(roh, _welt())
		assert_array(d.boegen(1, 2)).is_empty()
		assert_array(d.darstellungsfehler()).is_equal(_welt().distanz_paare())
		assert_bool(_hat_eintrag(d, Darstellung.ART_FEHLT, "")).is_true()
		assert_bool(d.hat_lage(1)).is_false()


# AC 1: Ein Bogen ist fehlerhaft -> nur dieses Paar fällt auf Gerade, Protokoll nennt Art und Kennung.
func test_fehlerhafter_bogen_betrifft_nur_sein_paar() -> void:
	var daten: Dictionary = _gueltig()
	(_distanz(daten, 1, 3)["boegen"] as Array)[0]["k"]["x"] = "abc"
	var d: Darstellung = _lesen(daten)
	assert_array(d.boegen(1, 3)).is_empty()
	assert_array(d.darstellungsfehler()).is_equal([_PAAR_13])
	assert_bool(_hat_eintrag(d, Darstellung.ART_FEHLERHAFT, "1:3")).is_true()
	assert_int(d.boegen(1, 2).size()).is_equal(1)


# AC 1: Fehlerarten laut GDD: Feld fehlt, falscher Typ, außerhalb des Bereichs, mehr als zwei Bögen.
func test_jede_fehlerart_gilt_als_fehlerhaft() -> void:
	var faelle: Dictionary = {}
	var daten: Dictionary = _gueltig()
	(_distanz(daten, 1, 2)).erase("boegen")
	faelle["feld_fehlt_boegen"] = daten
	daten = _gueltig()
	(_distanz(daten, 1, 2)["boegen"] as Array)[0].erase("k")
	faelle["feld_fehlt_kontrollpunkt"] = daten
	daten = _gueltig()
	(_distanz(daten, 1, 2)["boegen"] as Array)[0]["a"]["x"] = 100
	faelle["falscher_typ_zahl"] = daten
	daten = _gueltig()
	_distanz(daten, 1, 2)["boegen"] = "gerade"
	faelle["falscher_typ_liste"] = daten
	daten = _gueltig()
	(_distanz(daten, 1, 2)["boegen"] as Array)[0]["a"]["x"] = "391"
	faelle["bereich_endpunkt"] = daten
	daten = _gueltig()
	(_distanz(daten, 1, 2)["boegen"] as Array)[0]["k"]["y"] = "1101"
	faelle["bereich_kontrollpunkt"] = daten
	daten = _gueltig()
	var bogen: Dictionary = (_distanz(daten, 1, 2)["boegen"] as Array)[0]
	_distanz(daten, 1, 2)["boegen"] = [bogen, bogen.duplicate(true), bogen.duplicate(true)]
	faelle["drei_boegen"] = daten
	for name: String in faelle:
		var d: Darstellung = _lesen(faelle[name] as Dictionary)
		assert_array(d.boegen(1, 2)).override_failure_message(name).is_empty()
		assert_array(d.darstellungsfehler()).override_failure_message(name).is_equal([_PAAR_12])
		assert_bool(_hat_eintrag(d, Darstellung.ART_FEHLERHAFT, "1:2")).override_failure_message(name).is_true()


# Grenzwerte sind gültig und zwei Bögen sind erlaubt.
func test_grenzen_und_zwei_boegen_sind_gueltig() -> void:
	var daten: Dictionary = _gueltig()
	var z: Dictionary = _distanz(daten, 1, 2)
	z["boegen"] = [
		{"a": _p("0", "0"), "k": _p("-250", "-200"), "b": _p("390", "844")},
		{"a": _p("390", "844"), "k": _p("650", "1100"), "b": _p("160", "100")},
	]
	var d: Darstellung = _lesen(daten)
	assert_int(d.boegen(1, 2).size()).is_equal(2)
	assert_array(d.darstellungsfehler()).is_empty()
	assert_array(d.protokoll()).is_empty()


# GDD Regel 11: ein oder zwei Bögen je Paar; eine leere Liste in der Datei ist fehlerhaft.
func test_leere_bogenliste_in_der_datei_ist_fehlerhaft() -> void:
	var daten: Dictionary = _gueltig()
	_distanz(daten, 1, 3)["boegen"] = []
	var d: Darstellung = _lesen(daten)
	assert_array(d.boegen(1, 3)).is_empty()
	assert_array(d.darstellungsfehler()).is_equal([_PAAR_13])
	assert_bool(_hat_eintrag(d, Darstellung.ART_FEHLERHAFT, "1:3")).is_true()


# Eine doppelte Hafenzeile ist fehlerhaft wie eine doppelte Paarzeile; kein stiller Gewinner.
func test_doppelte_hafenzeile_ist_fehlerhaft() -> void:
	var daten: Dictionary = _gueltig()
	(daten["haefen"] as Array).append((daten["haefen"] as Array)[1].duplicate(true))
	var d: Darstellung = _lesen(daten)
	assert_bool(d.hat_lage(2)).is_false()
	assert_bool(_hat_eintrag(d, Darstellung.ART_FEHLERHAFT, "2")).is_true()
	assert_bool(d.hat_lage(1)).is_true()


# Ein Paar ohne Eintrag in den Darstellungsdaten ist fehlerhaft (Feld fehlt).
func test_paar_ohne_eintrag_ist_fehlerhaft() -> void:
	var daten: Dictionary = _gueltig()
	(daten["distanzen"] as Array).erase(_distanz(daten, 3, 4))
	var d: Darstellung = _lesen(daten)
	assert_array(d.darstellungsfehler()).is_equal([Vector2i(3, 4)])
	assert_array(d.boegen(3, 4)).is_empty()


# Zahlen sind Strings der Grammatik: "100.0" gilt, "100.5" nicht.
func test_zahlen_laufen_ueber_die_ganzzahl_grammatik() -> void:
	var daten: Dictionary = _gueltig()
	(daten["haefen"] as Array)[0]["karte_x"] = "100.0"
	(daten["haefen"] as Array)[1]["karte_x"] = "160.5"
	var d: Darstellung = _lesen(daten)
	assert_object(d.lage(1)).is_equal(Vector2i(100, 100))
	assert_bool(d.hat_lage(2)).is_false()


# AC 3: Fehlt die Lage eines Hafens, liefert der Leser keine Lage, der Hafen bleibt in den Regeldaten.
func test_fehlende_lage_liefert_keine_lage_und_hafen_bleibt_in_regeldaten() -> void:
	var daten: Dictionary = _gueltig()
	(daten["haefen"] as Array)[2].erase("karte_y")
	var welt: WeltLeser = _welt()
	var d: Darstellung = Darstellung.aus_text(JSON.stringify(daten), welt)
	assert_bool(d.hat_lage(3)).is_false()
	assert_str(String(d.namen_seite(3))).is_equal("")
	assert_bool(d.hat_lage(1)).is_true()
	assert_bool(_hat_eintrag(d, Darstellung.ART_FEHLERHAFT, "3")).is_true()
	assert_array(Array(welt.haefen())).is_equal([1, 2, 3, 4])
	assert_bool(welt.hat_kennung(&"hafen", 3)).is_true()


# AC 3: Hafen ohne Eintrag und ungültige Namensseite ebenso.
func test_hafen_ohne_eintrag_und_ungueltige_seite() -> void:
	var daten: Dictionary = _gueltig()
	(daten["haefen"] as Array).remove_at(3)
	(daten["haefen"] as Array)[0]["namen_seite"] = "oben"
	var d: Darstellung = _lesen(daten)
	assert_bool(d.hat_lage(4)).is_false()
	assert_bool(d.hat_lage(1)).is_false()
	assert_bool(d.hat_lage(2)).is_true()


# AC 2: Abdruck der Regeldaten ist mit und ohne Darstellungsdaten gleich.
func test_abdruck_der_regeldaten_bleibt_gleich() -> void:
	var abschnitt: Dictionary = WeltMini.daten()
	var vorher: String = Abdruck.rechnen(abschnitt)
	var welt: WeltLeser = WeltLeser.aus_abschnitt(abschnitt)
	for roh: String in [JSON.stringify(_gueltig()), "", "{"]:
		Darstellung.aus_text(roh, welt)
		assert_str(Abdruck.rechnen(abschnitt)).is_equal(vorher)
		assert_str(Abdruck.rechnen(WeltMini.daten())).is_equal(vorher)
	assert_array(Array(welt.haefen())).is_equal([1, 2, 3, 4])
	assert_array(welt.distanz_paare()).is_equal(_welt().distanz_paare())


# Rückgaben sind Kopien: Änderung ändert den Leser nicht.
func test_rueckgaben_sind_kopien() -> void:
	var d: Darstellung = _lesen(_gueltig())
	var boegen: Array = d.boegen(1, 2)
	(boegen[0] as Array)[0] = Vector2i(9, 9)
	boegen.clear()
	assert_int(d.boegen(1, 2).size()).is_equal(1)
	assert_object((d.boegen(1, 2)[0] as Array)[0]).is_equal(Vector2i(100, 100))
	var daten: Dictionary = _gueltig()
	(_distanz(daten, 1, 2))["boegen"] = 5
	var f: Darstellung = _lesen(daten)
	var fehler: Array[Vector2i] = f.darstellungsfehler()
	fehler.clear()
	assert_int(f.darstellungsfehler().size()).is_equal(1)
