## Prüft, dass Fracht Fehlaufrufe über den Kern meldet (Fracht Story 030, ADR-0005 §8 und §13).
extends GdUnitTestSuite


func _zustand() -> FrachtZustand:
	var z: FrachtZustand = FrachtZustand.new()
	z.ladung_anlegen(1, 2, 10, 3, 1, 5)
	z.ladung_anlegen(2, 1, 20, 4, 2, 6)
	z.aufkommen_setzen(1, 100)
	z.anziehung_setzen(2, 50)
	z.index_n_setzen(1, 3)
	return z


func _abbild(z: FrachtZustand) -> Array:
	var r: Array = []
	for l: Ladung in z.ladungen():
		r.append([l.kennung_quelle, l.kennung_zaehler, l.herkunft, l.ziel, l.menge, l.besitzer,
				l.hafen, l.warten_seit, l.lade_hafen])
	r.append([z.naechster_kennungszaehler(1), z.naechster_kennungszaehler(2), z.index_n(1),
			z.aufkommen(1), z.anziehung(2), z.gewichts_haefen()])
	return r


# AC-1: kein eigener Zähler im Quelltext von Fracht.
func test_ac1_kein_eigener_fehlerzaehler() -> void:
	var dir: String = "res://src/systeme/fracht"
	var treffer: Array[String] = []
	var re: RegEx = RegEx.create_from_string("(?<![\\w.])_?fehler\\w*\\s*\\+=\\s*1|\\bfehler_zaehlen\\b|\\bvar _fehler\\b")
	var stapel: Array[String] = [dir]
	while not stapel.is_empty():
		var d: String = stapel.pop_back()
		for sub: String in DirAccess.get_directories_at(d):
			stapel.append(d + "/" + sub)
		for f: String in DirAccess.get_files_at(d):
			if f.ends_with(".gd"):
				var text: String = FileAccess.get_file_as_string(d + "/" + f)
				for zeile: String in text.split("\n"):
					if re.search(zeile.split("#")[0]) != null:
						treffer.append(d + "/" + f)
	assert_array(treffer).is_empty()
	var z: FrachtZustand = _zustand()
	z.fehler_port_setzen(FehlerPort.new())
	var k: FrachtZustand = z.kopieren()
	k.fehler_melden(&"x", 1)
	assert_array(_abbild(k)).is_equal(_abbild(z))


# AC-2: E steigt, erster Fehler abfragbar, Daten unverändert.
func test_ac2_melden_erhoeht_e_und_laesst_daten() -> void:
	var z: FrachtZustand = _zustand()
	var port: FehlerPort = FehlerPort.new()
	z.fehler_port_setzen(port)
	var vorher: Array = _abbild(z)
	z.fehler_melden(&"unbekannte_kennung", 42)
	assert_int(port.wert()).is_equal(1)
	assert_bool(port.hat_ersten_fehler()).is_true()
	assert_str(String(port.erste_art())).is_equal("unbekannte_kennung")
	assert_int(port.erster_schluessel()).is_equal(42)
	assert_array(_abbild(z)).is_equal(vorher)


# AC-3: Kopie meldet in ihren eigenen Port, das Original bleibt bei 0.
func test_ac3_kopie_meldet_nur_in_eigenen_port() -> void:
	var z: FrachtZustand = _zustand()
	var port_o: FehlerPort = FehlerPort.new()
	z.fehler_port_setzen(port_o)
	var k: FrachtZustand = z.kopieren()
	var port_k: FehlerPort = FehlerPort.new()
	k.fehler_port_setzen(port_k)
	k.fehler_melden(&"unbekannte_kennung", 1)
	assert_int(port_k.wert()).is_equal(1)
	assert_int(port_o.wert()).is_equal(0)


# AC-4: ohne Port No-op.
func test_ac4_ohne_port_ist_no_op() -> void:
	var z: FrachtZustand = _zustand()
	var vorher: Array = _abbild(z)
	z.fehler_melden(&"unbekannte_kennung", 1)
	assert_array(_abbild(z)).is_equal(vorher)
	var k: FrachtZustand = z.kopieren()
	k.fehler_melden(&"unbekannte_kennung", 1)
	assert_array(_abbild(k)).is_equal(vorher)


# AC-1/AC-3: die Kopie erbt den Port des Originals nicht, sie meldet ohne eigenen Port nirgends hin.
func test_kopie_erbt_den_port_nicht() -> void:
	var z: FrachtZustand = _zustand()
	var port: FehlerPort = FehlerPort.new()
	z.fehler_port_setzen(port)
	var k: FrachtZustand = z.kopieren()
	k.fehler_melden(&"unbekannte_kennung", 1)
	assert_int(port.wert()).is_equal(0)
	assert_bool(port.hat_ersten_fehler()).is_false()
