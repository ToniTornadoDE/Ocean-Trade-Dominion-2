## Prüft den Zustandsabschnitt `engpass` (Engpass Story 006; GDD Regel 17, AC-31).
extends GdUnitTestSuite


func _haus() -> Engpass:
	return Engpass.new(KernEinstellungen.new(), null, null)


# Füllt zwei Paare; die Wartenden gehen in der übergebenen Reihenfolge der Quellen ein.
func _fuellen(haus: Engpass, quellen: Array[int]) -> void:
	var z: EngpassZustand = haus.zustand()
	var p: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	p.belegt = 2
	p.stau_seit = 900
	for q: int in quellen:
		p.warteschlange.append(EngpassZustand.EngpassAnfrage.neu(q * 10, q, 1000 + q))
	var p2: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	p2.belegt = 1
	var p3: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	p3.belegt = 1
	z.paar_setzen(2, 3, p)
	z.paar_setzen(1, 5, p2)
	z.paar_setzen(1, 2, p3)
	p.kais = 4
	p2.kais = 2
	z.grundsaetze(2).bei_stau = &"kurz_laden"


func _werte(haus: Engpass) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(s)
	return s.werte()


# AC-31: Einreihfolge ändert den Schlüssel nicht.
func test_ac31_einreihfolge_bitgleich() -> void:
	var a: Engpass = _haus()
	var b: Engpass = _haus()
	_fuellen(a, [3, 1, 2])
	_fuellen(b, [1, 2, 3])
	var wa: Array = _werte(a)
	assert_array(wa).is_equal(_werte(b))
	assert_int(Engpass.new(KernEinstellungen.new(), null, null).version()).is_equal(1)
	assert_that(a.schluessel()).is_equal(&"engpass")
	# Grundsätze: nur Besitzer 2 weicht ab.
	assert_int(wa[0] as int).is_equal(1)
	assert_int(wa[1] as int).is_equal(2)
	assert_that(wa[4]).is_equal("kurz_laden")
	# Paare aufsteigend nach (Besitzer, Hafen): (1,2), (1,5), (2,3).
	assert_int(wa[5] as int).is_equal(3)
	assert_int(wa[6] as int).is_equal(1)
	assert_int(wa[7] as int).is_equal(2)
	assert_int(wa[12] as int).is_equal(1)
	assert_int(wa[13] as int).is_equal(5)
	assert_int(wa[18] as int).is_equal(2)
	assert_int(wa[19] as int).is_equal(3)
	# Warteschlange (2,3): Länge 3, Quellen 1, 2, 3 mit Schiff und anfrage_t.
	assert_int(wa[23] as int).is_equal(3)
	assert_int(wa[24] as int).is_equal(1)
	assert_int(wa[25] as int).is_equal(10)
	assert_int(wa[26] as int).is_equal(1001)
	assert_int(wa[27] as int).is_equal(2)


# Lesen und erneut schreiben ist bitgleich; gespeicherte Werte bleiben.
func test_rundlauf_bitgleich() -> void:
	var a: Engpass = _haus()
	_fuellen(a, [3, 1, 2])
	var w: Array = _werte(a)
	var b: Engpass = _haus()
	assert_bool(b.abschnitt_lesen(AbschnittLeser.new(w), 1)).is_true()
	assert_array(_werte(b)).is_equal(w)
	var p: EngpassZustand.EngpassPaar = b.zustand().paar(2, 3)
	assert_int(p.stau_seit).is_equal(900)
	assert_int(p.belegt).is_equal(2)
	assert_int(p.kais).is_equal(4)
	assert_int(b.zustand().paar(1, 2).kais).is_equal(EngpassZustand.KEINE)
	assert_that(b.zustand().grundsaetze(2).bei_stau).is_equal(&"kurz_laden")


# Leerer Zustand: Rundlauf.
func test_leerer_zustand() -> void:
	var a: Engpass = _haus()
	var w: Array = _werte(a)
	assert_array(w).is_equal([0, 0])
	assert_bool(_haus().abschnitt_lesen(AbschnittLeser.new(w), 1)).is_true()


# Unbekannte Version, abgeschnitten, Rest übrig, Unordnung, schlechter Name: false, Zustand bleibt.
func test_fehlerfaelle_lassen_zustand_unveraendert() -> void:
	var a: Engpass = _haus()
	_fuellen(a, [3, 1, 2])
	var w: Array = _werte(a)
	var ziel: Engpass = _haus()
	_fuellen(ziel, [1])
	var vorher: Array = _werte(ziel)
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(w), 2)).is_false()
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(w.slice(0, w.size() - 1)), 1)).is_false()
	var rest: Array = w.duplicate()
	rest.append(7)
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(rest), 1)).is_false()
	var name: Array = w.duplicate()
	name[4] = "zufall"
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(name), 1)).is_false()
	var ordnung: Array = w.duplicate()
	ordnung[27] = 9
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(ordnung), 1)).is_false()
	var paare: Array = w.duplicate()
	paare[6] = 2
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(paare), 1)).is_false()
	var riesig: Array = [0, 1000000000]
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(riesig), 1)).is_false()
	assert_array(_werte(ziel)).is_equal(vorher)


# Kopie: tiefe Kopie des Zustands.
func test_kopie_ist_tief() -> void:
	var a: Engpass = _haus()
	_fuellen(a, [3, 1, 2])
	var k: Engpass = a.kopieren() as Engpass
	assert_array(_werte(k)).is_equal(_werte(a))
	a.zustand().paar(2, 3).belegt = 0
	assert_int(k.zustand().paar(2, 3).belegt).is_equal(2)
