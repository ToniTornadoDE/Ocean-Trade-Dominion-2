## Karte Story 016: Die echten Küstenlinien des Exports (`assets/data/darstellung/kuesten.json`, Nachtrag 2026-12-22 zu
## ADR-0004 Abschnitt 1) gehen über `Darstellung.kuesten()` in [KarteWeltdaten]; jede der fünf Landmassen ergibt ein
## füllbares Polygon (Triangulierung gelingt), damit im Bild keine Fläche fehlt.
extends GdUnitTestSuite


func _lesen(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func test_echte_kuesten_ergeben_fuenf_fuellbare_landflaechen() -> void:
	var befund: LadeBefund = RegeldatenLader.new().laden(_lesen("res://assets/data/regeldaten/regeldaten.json"), "", "", "")
	var welt: WeltLeser = befund.regeln.welt
	var d: Darstellung = Darstellung.aus_text(_lesen("res://assets/data/darstellung/weltkarte.json"), welt, "", _lesen("res://assets/data/darstellung/kuesten.json"))
	assert_array(d.kuesten_protokoll()).is_empty()
	var w: KarteWeltdaten = KarteWeltdaten.neu(welt.haefen(),
			func(h: int) -> Variant: return Vector2(d.lage(h)) if d.hat_lage(h) else null, d.boegen, d.namen_seite,
			func(h: int) -> String: return str(h), 1, d.kuesten)
	var flaechen: Array[PackedVector2Array] = w.land_umrisse()
	assert_int(flaechen.size()).is_equal(5)
	assert_array(w.land_fuellbar()).contains_exactly([true, true, true, true, true])
	for f: PackedVector2Array in flaechen:
		assert_bool(Geometry2D.triangulate_polygon(f).is_empty()).is_false()
	# Die Dreiecke aus dem Referenzraum gelten für jeden Ausschnitt; ihre Fläche gleicht der des Polygons.
	for i: int in flaechen.size():
		var f: PackedVector2Array = flaechen[i]
		var d3: PackedInt32Array = w.land_dreiecke()[i]
		assert_int(d3.size()).is_equal(3 * (f.size() - 2))
		var summe: float = 0.0
		for k: int in range(0, d3.size(), 3):
			summe += absf((f[d3[k + 1]] - f[d3[k]]).cross(f[d3[k + 2]] - f[d3[k]])) * 0.5
		var soll: float = 0.0
		for k: int in f.size():
			soll += f[k].cross(f[(k + 1) % f.size()]) * 0.5
		assert_float(summe).is_equal_approx(absf(soll), absf(soll) * 0.001)
	# Kein Hafen liegt im Inneren einer Landfläche (Häfen an der Küste, Routen über dem Meer).
	for h: int in w.haefen:
		for f: PackedVector2Array in flaechen:
			var lage: Vector2 = w.hafen_lage(h) as Vector2
			if Geometry2D.is_point_in_polygon(lage, f):
				# An der Küste zählt ein Hafen höchstens bis `hafen_freiraum` (8 bis 20 dp) ins Land.
				var abstand: float = INF
				for i: int in f.size():
					var p: Vector2 = Geometry2D.get_closest_point_to_segment(lage, f[i], f[(i + 1) % f.size()])
					abstand = minf(abstand, p.distance_to(lage))
				assert_float(abstand).override_failure_message("Hafen %d %.1f dp im Land" % [h, abstand]).is_less_equal(20.0)
