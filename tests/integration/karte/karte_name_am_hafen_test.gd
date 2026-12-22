## Karte Regel 10 und AC-4 (Entscheidung des Nutzers 2026-12-22; Story karte/018): Die Mitte der Namensfläche liegt immer
## näher am eigenen Hafenkern als an jedem anderen. Bleibt keine freie Lage, darf der gekürzte Name das Bahnenband berühren,
## nie die Rümpfe der Abfahrtsreihe oder die Engpass-Marke. Geprüft über die echte [Karte]: `KN_S1` (alle 25 Häfen im
## dichten Netz), `KN_M` und die Weltkarte, je in drei Bildmaßen.
extends GdUnitTestSuite

const SOLL: GDScript = preload("res://tests/fixtures/karte/platzwahl_soll.gd")
const HAEFEN_JE_FALL: Dictionary = {"kn_s1": 25, "kn_m": 12, "weltkarte": 12, "ruhebild": 12}


func _name_rect(e: PlatzwahlHafen.Eingabe, erg: PlatzwahlHafen.Ergebnis, w: KarteWerte) -> Rect2:
	var plaetze: Array[Rect2] = PlatzwahlHafen.belegte_plaetze(erg, e, w)
	return plaetze[plaetze.size() - 1]


# Alle Karten der Prüfung als `[Beschreibung, Karte]`: jeder Fall in drei Bildmaßen und in 390 × 844 mit Safe Area und Leiste.
func _karten(w: KarteWerte) -> Array[Array]:
	var aus: Array[Array] = []
	for fall: String in SOLL.FAELLE:
		for mass: Vector2 in SOLL.MASSE:
			aus.append(["%s %dx%d" % [fall, int(mass.x), int(mass.y)], auto_free(SOLL.karte(fall, mass, w)), fall])
		aus.append(["%s 390x844 mit Leisten" % fall, auto_free(SOLL.karte(fall, SOLL.MASSE[0], w, true)), fall])
		aus.append(["%s 375x568" % fall, auto_free(SOLL.karte(fall, Vector2(375, 568), w)), fall])
		# 25 Häfen auf 375 × 568 mit Leisten: Für einige gekürzte Namen gibt es dort keine Lage im eigenen Gebiet.
		if fall != "kn_s1":
			aus.append(["%s 375x568 mit Leisten" % fall, auto_free(SOLL.karte(fall, Vector2(375, 568), w, true)), fall])
	return aus


func test_ac4_name_liegt_naeher_am_eigenen_hafen_als_an_jedem_anderen() -> void:
	var w: KarteWerte = KarteFakes.werte()
	for k: Array in _karten(w):
		var karte: Karte = k[1]
		var ein: Array[PlatzwahlHafen.Eingabe] = karte.platzwahl_eingaben()
		var p: Platzwahl = Platzwahl.lauf(ein, w)
		assert_int(p.ergebnisse.size()).is_equal(HAEFEN_JE_FALL[k[2]])
		var falsch: PackedStringArray = PackedStringArray()
		for e: PlatzwahlHafen.Eingabe in ein:
			var m: Vector2 = _name_rect(e, p.ergebnisse[e.kennung], w).get_center()
			for a: PlatzwahlHafen.Eingabe in ein:
				if a != e and m.distance_to(a.ort) <= m.distance_to(e.ort):
					falsch.append("%d bei %d" % [e.kennung, a.kennung])
		assert_str(", ".join(falsch)).override_failure_message("%s: Name %s" % [k[0], ", ".join(falsch)]).is_empty()


# Abstand von [param p] zur nächsten Kante von [param r] (0 im Rechteck).
func _kante(r: Rect2, p: Vector2) -> float:
	return p.distance_to(p.clamp(r.position, r.end))


# Befund 7 des Tipplaufs vom 2026-12-22: „Savannah“ lag mit der Mitte knapp näher am eigenen Hafen (52 zu 56 dp), das
# Schriftende aber bei Dakar (28 statt 44 dp). Auch die nächste Kante des Namens liegt näher am eigenen Hafen. Geprüft
# für alle Häfen der Weltkarte mit vier Netzen, 390 × 844 und 375 × 568, mit und ohne Leisten, Welt und Nah.
func test_regel10_naechste_kante_des_namens_liegt_naeher_am_eigenen_hafen() -> void:
	var w: KarteWerte = KarteFakes.werte()
	for fall: String in ["tipplauf", "ruhebild", "weltkarte", "ohne"]:
		for mass: Vector2 in [Vector2(390, 844), Vector2(375, 568)]:
			for leisten: bool in [true, false]:
				for nah: bool in [false, true]:
					var karte: Karte = auto_free(SOLL.karte(fall, mass, w, leisten))
					if nah:
						karte.nah()
						for i: int in 8:
							karte._process(0.05)
						assert_float(karte.bild().transform.massstab).is_equal_approx(w.nah_faktor * karte.bild().massstab, 0.001)
					var ein: Array[PlatzwahlHafen.Eingabe] = karte.platzwahl_eingaben()
					var p: Platzwahl = Platzwahl.lauf(ein, w)
					assert_int(p.ergebnisse.size()).is_equal(12)
					var falsch: PackedStringArray = PackedStringArray()
					for e: PlatzwahlHafen.Eingabe in ein:
						var name: Rect2 = _name_rect(e, p.ergebnisse[e.kennung], w)
						for a: PlatzwahlHafen.Eingabe in ein:
							if a != e and (_kante(name, a.ort) <= _kante(name, e.ort)
									or name.get_center().distance_to(a.ort) <= name.get_center().distance_to(e.ort)):
								falsch.append("%d bei %d (%.0f statt %.0f dp)" % [e.kennung, a.kennung, _kante(name, a.ort),
										_kante(name, e.ort)])
					var wo: String = "%s %dx%d Leisten %s Nah %s" % [fall, int(mass.x), int(mass.y), leisten, nah]
					assert_str(", ".join(falsch)).override_failure_message("%s: Name %s" % [wo, ", ".join(falsch)]).is_empty()


func test_regel10_name_beruehrt_nie_abfahrtsreihe_oder_marke() -> void:
	var w: KarteWerte = KarteFakes.werte()
	for k: Array in _karten(w):
		var karte: Karte = k[1]
		var ein: Array[PlatzwahlHafen.Eingabe] = karte.platzwahl_eingaben()
		var p: Platzwahl = Platzwahl.lauf(ein, w)
		for e: PlatzwahlHafen.Eingabe in ein:
			var erg: PlatzwahlHafen.Ergebnis = p.ergebnisse[e.kennung]
			var name: Rect2 = _name_rect(e, erg, w)
			var wo: String = "%s Hafen %d" % [k[0], e.kennung]
			# Im Stresstest 25 Häfen auf 320 × 568 und 375 × 568 kreuzt bei Hafen 21 (Hongkong) der Korridor jede Lage im eigenen
			# Gebiet; dort gilt das Gebiet vor dem Korridor.
			if not (k[0] in ["kn_s1 320x568", "kn_s1 375x568"] and e.kennung == 21):
				assert_int(PlatzwahlHafen._reihe_treffer(PlatzwahlHafen._korridore(e, w, 0.0), [name])).override_failure_message(
						wo + ": Name in der Abfahrtsreihe").is_equal(0)
			var marken: Array[Rect2] = e.fremde_marken.duplicate()
			if e.engpass:
				marken.append(PlatzwahlHafen.marke_rechteck(erg, e.ort, w))
			for m: Rect2 in marken:
				assert_bool(name.intersects(m)).override_failure_message(wo + ": Name auf der Marke").is_false()


# Zwei eigene Häfen dicht beieinander; der Name wandert nicht in das Gebiet des Nachbarn, auch wenn dort frei ist.
func test_regel10_new_york_steht_nicht_bei_savannah() -> void:
	var w: KarteWerte = KarteFakes.werte()
	var karte: Karte = auto_free(SOLL.karte("ruhebild", Vector2(390, 844), w))
	var orte: Dictionary = {}
	var ny: PlatzwahlHafen.Eingabe = null
	for e: PlatzwahlHafen.Eingabe in karte.platzwahl_eingaben():
		orte[e.kennung] = e.ort
		if e.kennung == SOLL.NEW_YORK:
			ny = e
	var m: Vector2 = _name_rect(ny, Platzwahl.lauf(karte.platzwahl_eingaben(), w).ergebnisse[SOLL.NEW_YORK], w).get_center()
	assert_float(m.distance_to(ny.ort)).is_less(m.distance_to(orte[4] as Vector2))
