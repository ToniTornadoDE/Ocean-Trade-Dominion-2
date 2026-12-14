## Prüft den Wegplan von Fracht und Nachfrage (Fracht Story 014, GDD Regel 8, AC-25, AC-26, AC-71;
## TR-fracht-006). Netze `WP` und `WG`; die Linien stehen als Daten, `quelle` folgt der
## Anlegereihenfolge (ab 1). Der Test reicht dem Wegplan nur die aktiven, bedienten Linien eines
## Besitzers; der Filter selbst gehört zu Story 015.
extends GdUnitTestSuite


# Sichten der Linien von [param besitzer] in Anlegereihenfolge; [param unbedient] fehlt (Regel 8).
func _sichten(defs: Array[NetzWp.LinienDef], besitzer: int,
		unbedient: Array[StringName] = []) -> Array[LiniennetzLesesicht.LinienSicht]:
	var r: Array[LiniennetzLesesicht.LinienSicht] = []
	for i: int in defs.size():
		var d: NetzWp.LinienDef = defs[i]
		if d.besitzer != besitzer or unbedient.has(d.name):
			continue
		var s: LiniennetzLesesicht.LinienSicht = LiniennetzLesesicht.LinienSicht.new()
		s.quelle = i + 1
		s.besitzer = d.besitzer
		s.haefen = d.haefen.duplicate()
		r.append(s)
	return r


func _plan_wp(besitzer: int, unbedient: Array[StringName] = []) -> Wegplan:
	var leser: WeltLeser = WeltLeser.aus_abschnitt(NetzWp.welt_abschnitt())
	return Wegplan.rechnen(_sichten(NetzWp.linien(), besitzer, unbedient), leser)


func _plan_wg(vertauscht: bool) -> Wegplan:
	var leser: WeltLeser = WeltLeser.aus_abschnitt(NetzWg.welt_abschnitt())
	return Wegplan.rechnen(_sichten(NetzWg.linien(vertauscht), 1), leser)


# quelle der Linie `name` in der Anlegereihenfolge von WP.
func _q(name: StringName) -> int:
	var defs: Array[NetzWp.LinienDef] = NetzWp.linien()
	for i: int in defs.size():
		if defs[i].name == name:
			return i + 1
	return -1


func _pruefen(plan: Wegplan, von: int, nach: int, linie: StringName, richtung: Linie.Richtung,
		ausstieg: int, linien: int, sm: int) -> void:
	var e: Wegplan.Eintrag = plan.erste_linie(von, nach)
	assert_object(e).is_not_null()
	if e == null:
		return
	assert_int(e.linie).is_equal(_q(linie))
	assert_int(e.richtung).is_equal(richtung)
	assert_int(e.ausstieg).is_equal(ausstieg)
	assert_int(e.linien).is_equal(linien)
	assert_int(e.distanz_sm).is_equal(sm)


# AC-25: Tabelle für Besitzer 1.
func test_ac25_tabelle() -> void:
	var p: Wegplan = _plan_wp(1)
	_pruefen(p, 1, 5, &"Q", Linie.Richtung.HIN, 5, 1, 660)
	_pruefen(p, 3, 5, &"M", Linie.Richtung.HIN, 5, 1, 250)
	_pruefen(p, 1, 3, &"L", Linie.Richtung.HIN, 3, 1, 300)
	_pruefen(p, 2, 5, &"L", Linie.Richtung.HIN, 3, 2, 450)
	_pruefen(p, 2, 6, &"L", Linie.Richtung.HIN, 3, 2, 440)
	_pruefen(p, 5, 1, &"Q", Linie.Richtung.ZURUECK, 1, 1, 660)
	_pruefen(p, 4, 1, &"M", Linie.Richtung.ZURUECK, 3, 2, 450)


# AC-26: Besitzer 2 und unbediente Linie.
func test_ac26_besitzer_2_und_kein_weg() -> void:
	var p: Wegplan = _plan_wp(2)
	var n: int = 0
	for l: NetzWp.LinienDef in NetzWp.linien():
		n += 1
		if l.name == &"N":
			break
	var e: Wegplan.Eintrag = p.erste_linie(5, 6)
	assert_object(e).is_not_null()
	assert_int(e.linie).is_equal(n)
	assert_int(e.richtung).is_equal(Linie.Richtung.HIN)
	assert_int(e.ausstieg).is_equal(6)
	assert_object(p.erste_linie(1, 3)).is_null()


func test_ac26_ohne_bediente_linie_m() -> void:
	var p: Wegplan = _plan_wp(1, [&"M"] as Array[StringName])
	_pruefen(p, 3, 5, &"Q", Linie.Richtung.HIN, 5, 1, 360)
	assert_object(p.erste_linie(4, 1)).is_null()


# AC-71: Gleichstand auf WG; die Anlegereihenfolge von B und C ändert nichts.
func test_ac71_gleichstand_kleinerer_ausstieg() -> void:
	for vertauscht: bool in [false, true]:
		var e: Wegplan.Eintrag = _plan_wg(vertauscht).erste_linie(1, 4)
		assert_object(e).is_not_null()
		assert_int(e.linie).is_equal(1)  # A, in beiden Reihenfolgen zuerst angelegt
		assert_int(e.richtung).is_equal(Linie.Richtung.ZURUECK)
		assert_int(e.ausstieg).is_equal(2)
		assert_int(e.linien).is_equal(2)
		assert_int(e.distanz_sm).is_equal(200)


# Gleicher Hafen, unbekannter Hafen und leere Eingabe liefern "kein Weg".
func test_kein_weg_randfaelle() -> void:
	var p: Wegplan = _plan_wp(1)
	assert_object(p.erste_linie(1, 1)).is_null()
	assert_object(p.erste_linie(1, 99)).is_null()
	assert_object(p.erste_linie(99, 1)).is_null()
	var leer: Wegplan = Wegplan.rechnen([] as Array[LiniennetzLesesicht.LinienSicht],
			WeltLeser.aus_abschnitt(NetzWp.welt_abschnitt()))
	assert_object(leer.erste_linie(1, 3)).is_null()


# Die Abfrage liefert Kopien: Ändern der Rückgabe verändert den Plan nicht.
func test_abfrage_liefert_kopie() -> void:
	var p: Wegplan = _plan_wp(1)
	var e: Wegplan.Eintrag = p.erste_linie(1, 3)
	e.ausstieg = 99
	assert_int(p.erste_linie(1, 3).ausstieg).is_equal(3)


# Die Reihenfolge der Eingabe ändert nichts: nur `quelle`, Hafenfolge und Distanzen zählen.
func test_eingabereihenfolge_egal() -> void:
	var leser: WeltLeser = WeltLeser.aus_abschnitt(NetzWp.welt_abschnitt())
	var sichten: Array[LiniennetzLesesicht.LinienSicht] = _sichten(NetzWp.linien(), 1)
	var umgekehrt: Array[LiniennetzLesesicht.LinienSicht] = sichten.duplicate()
	umgekehrt.reverse()
	var a: Wegplan = Wegplan.rechnen(sichten, leser)
	var b: Wegplan = Wegplan.rechnen(umgekehrt, leser)
	assert_int(a.anzahl()).is_equal(b.anzahl())
	for von: int in NetzWp.HAEFEN:
		for nach: int in NetzWp.HAEFEN:
			var ea: Wegplan.Eintrag = a.erste_linie(von, nach)
			var eb: Wegplan.Eintrag = b.erste_linie(von, nach)
			assert_bool(ea == null).is_equal(eb == null)
			if ea != null:
				assert_int(ea.linie).is_equal(eb.linie)
				assert_int(ea.richtung).is_equal(eb.richtung)
				assert_int(ea.ausstieg).is_equal(eb.ausstieg)
				assert_int(ea.distanz_sm).is_equal(eb.distanz_sm)


# TD 2026-12-14: Ein Abschnitt über ein Hafenpaar ohne Distanz entfällt; der Plan nimmt die Strecke
# ohne Eintrag nicht, auch wenn sie mit der 0 am billigsten wäre. M (3, 4, 5) verliert Paar (3, 4).
func test_unbekannte_distanz_kante_entfaellt() -> void:
	var distanzen: Array[Vector3i] = []
	for d: Vector3i in NetzWp.DISTANZEN:
		if not (d.x == 3 and d.y == 4):
			distanzen.append(d)
	var abschnitt: Dictionary = NetzWp.welt_abschnitt_aus(NetzWp.HAEFEN, NetzWp.REGIONEN, distanzen)
	var leser: WeltLeser = WeltLeser.aus_abschnitt(abschnitt)
	assert_bool(leser.hat_distanz(3, 4)).is_false()
	assert_bool(leser.hat_distanz(4, 3)).is_false()
	assert_bool(leser.hat_distanz(4, 5)).is_true()
	var plan: Wegplan = Wegplan.rechnen(_sichten(NetzWp.linien(), 1), leser)
	# 3 -> 4: nicht direkt über M (Lücke), sondern über Q nach 5 und M zurück.
	var umweg: Wegplan.Eintrag = plan.erste_linie(3, 4)
	assert_object(umweg).is_not_null()
	assert_int(umweg.linie).is_equal(_q(&"Q"))
	assert_int(umweg.linien).is_equal(2)
	# 3 -> 5: M wäre ohne Eintrag am billigsten; der Plan nimmt Q.
	var e: Wegplan.Eintrag = plan.erste_linie(3, 5)
	assert_object(e).is_not_null()
	assert_int(e.linie).is_equal(_q(&"Q"))
	assert_int(e.distanz_sm).is_equal(660 - NetzWp.distanz(1, 3))
	# Der bekannte Teil von M bleibt nutzbar.
	var teil: Wegplan.Eintrag = plan.erste_linie(4, 5)
	assert_object(teil).is_not_null()
	assert_int(teil.linie).is_equal(_q(&"M"))
	assert_int(teil.distanz_sm).is_equal(NetzWp.distanz(4, 5))
