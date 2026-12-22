## Karte Story 016: Land und Küste (Ebene 2, Regel 8: Petrol-Hoch, Küstenlinie) nur aus `Darstellung.kuesten()` über die
## Quelle in [KarteWeltdaten] (Nachtrag 2026-12-22 zu ADR-0004 Abschnitt 1). Die Abdeckung im Fokus liegt nur über den
## Ebenen 3 bis 12; Land und Küste bleiben unverändert (Regel 12, AC-29, Brennpunkte AC-35).
extends GdUnitTestSuite

const SPIELER: int = 1
const HAMBURG: int = 1
const ROTTERDAM: int = 2
const DAKAR: int = 6
const L_HR: int = 10
const L_FREMD: int = 20
const BILD_S: float = 0.05


# Ein Umriss wie aus `Darstellung.kuesten()`: Viereck mit geraden Kanten (Kontrollpunkt in der Mitte).
func _viereck(name: String, ecke: Vector2i, kante: int) -> Dictionary:
	var e: Array[Vector2i] = [ecke, ecke + Vector2i(kante, 0), ecke + Vector2i(kante, kante), ecke + Vector2i(0, kante)]
	var stuecke: Array = []
	for i: int in 4:
		var a: Vector2i = e[i]
		var b: Vector2i = e[(i + 1) % 4]
		var stueck: Array[Vector2i] = [a, (a + b) / 2, b]
		stuecke.append(stueck)
	return {Darstellung.UMRISS_NAME: name, Darstellung.UMRISS_STUECKE: stuecke}


func _umrisse() -> Array:
	return [_viereck("westland", Vector2i(-40, 300), 100), _viereck("ostland", Vector2i(250, 400), 80)]


func _weltdaten(kuesten: Callable) -> KarteWeltdaten:
	var lagen: Dictionary = {HAMBURG: Vector2(190, 100), ROTTERDAM: Vector2(150, 250), DAKAR: Vector2(120, 600)}
	var haefen: PackedInt64Array = PackedInt64Array(lagen.keys())
	return KarteWeltdaten.neu(haefen, func(h: int) -> Variant: return lagen.get(h),
			func(_a: int, _b: int) -> Array: return [], func(_h: int) -> StringName: return &"see",
			func(h: int) -> String: return "H%d" % h, SPIELER, kuesten)


func _karte(kuesten: Callable) -> Karte:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(L_HR, SPIELER, [HAMBURG, ROTTERDAM])
	netz.linie_dazu(L_FREMD, 2, [ROTTERDAM, DAKAR])
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz}
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), func() -> bool: return true,
			KarteSeams.new(), KarteHostPort.new(), KarteFakes.werte())
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(_weltdaten(kuesten))
	karte.zeit_quelle_setzen(func() -> int: return 0)
	karte.platzwahl_messgeraet_setzen(func() -> int: return 0)
	for i: int in 5:
		karte._process(BILD_S)
	return karte


func _ebene(karte: Karte, ebene: int) -> Array[Zeichenliste.Eintrag]:
	var aus: Array[Zeichenliste.Eintrag] = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == ebene:
			aus.append(e)
	return aus


func test_land_umrisse_sind_geschlossene_polygone_ohne_doppelte_punkte() -> void:
	var w: KarteWeltdaten = _weltdaten(func() -> Array: return _umrisse())
	var flaechen: Array[PackedVector2Array] = w.land_umrisse()
	assert_int(flaechen.size()).is_equal(2)
	for f: PackedVector2Array in flaechen:
		# Vier Stücke zu je KarteBogen.SEGMENTE Strecken; der Schlusspunkt (gleich dem ersten) fehlt.
		assert_int(f.size()).is_equal(4 * KarteBogen.SEGMENTE)
		for i: int in f.size():
			assert_bool(f[i].is_equal_approx(f[(i + 1) % f.size()])).override_failure_message("doppelt bei %d" % i).is_false()
		assert_bool(Geometry2D.triangulate_polygon(f).is_empty()).is_false()
	assert_that(flaechen[0][0]).is_equal(Vector2(-40, 300))
	assert_array(w.land_fuellbar()).contains_exactly([true, true])


func test_land_umrisse_werden_einmal_gerechnet() -> void:
	var aufrufe: Array[int] = [0]
	var w: KarteWeltdaten = _weltdaten(func() -> Array:
		aufrufe[0] += 1
		return _umrisse())
	w.land_umrisse()
	w.land_umrisse()
	w.land_fuellbar()
	assert_int(aufrufe[0]).is_equal(1)


func test_ohne_kuesten_quelle_kein_land() -> void:
	var w: KarteWeltdaten = _weltdaten(Callable())
	assert_array(w.land_umrisse()).is_empty()
	var karte: Karte = _karte(Callable())
	assert_array(_ebene(karte, Zeichenliste.EBENE_LAND)).is_empty()


func test_ebene_2_zeichnet_flaeche_in_petrol_hoch_und_kueste_als_geschlossene_linie() -> void:
	var karte: Karte = _karte(func() -> Array: return _umrisse())
	var werte: KarteWerte = KarteFakes.werte()
	var land: Array[Zeichenliste.Eintrag] = _ebene(karte, Zeichenliste.EBENE_LAND)
	assert_int(land.size()).is_equal(4)
	var flaechen: int = 0
	var kuesten: int = 0
	for e: Zeichenliste.Eintrag in land:
		if e.form == Zeichenliste.FORM_LAND:
			flaechen += 1
			assert_that(e.farbe).is_equal(werte.petrol_hoch)
			assert_int(e.punkte.size()).is_equal(4 * KarteBogen.SEGMENTE)
		elif e.form == Zeichenliste.FORM_LINIE:
			kuesten += 1
			assert_that(e.farbe).is_equal(werte.kueste)
			assert_float(e.strich).is_equal(werte.kueste_strich)
			assert_bool(e.punkte[0].is_equal_approx(e.punkte[e.punkte.size() - 1])).is_true()
	assert_int(flaechen).is_equal(2)
	assert_int(kuesten).is_equal(2)
	# Fläche vor der Küste derselben Landmasse, alles nach dem Meer und vor den Linien.
	assert_str(String(land[0].form)).is_equal(String(Zeichenliste.FORM_LAND))
	assert_str(String(land[1].form)).is_equal(String(Zeichenliste.FORM_LINIE))
	var eintraege: Array[Zeichenliste.Eintrag] = karte.bild().zeichenliste.eintraege()
	assert_int(eintraege[0].ebene).is_equal(Zeichenliste.EBENE_MEER)
	assert_int(eintraege[1].ebene).is_equal(Zeichenliste.EBENE_LAND)


func test_land_folgt_dem_transform_der_karte() -> void:
	var karte: Karte = _karte(func() -> Array: return _umrisse())
	var t: KarteTransform = karte.bild().transform
	var land: Array[Zeichenliste.Eintrag] = _ebene(karte, Zeichenliste.EBENE_LAND)
	assert_bool(land[0].punkte[0].is_equal_approx(t.nach_bild(Vector2(-40, 300)))).is_true()


# AC-29 und Brennpunkte AC-35: Im Fokus sind Land und Küste nicht abgedeckt; die Netz-Ebenen schon.
func test_fokus_laesst_land_und_kueste_unveraendert() -> void:
	var karte: Karte = _karte(func() -> Array: return _umrisse())
	var vorher: Array[Zeichenliste.Eintrag] = _ebene(karte, Zeichenliste.EBENE_LAND)
	karte.fokus([[ROTTERDAM, Karte.BRENNPUNKT_ORT_HAFEN]])
	for i: int in 6:
		karte._process(BILD_S)
	assert_str(String(karte.abdeckung().art)).is_not_empty()
	var nachher: Array[Zeichenliste.Eintrag] = _ebene(karte, Zeichenliste.EBENE_LAND)
	assert_int(nachher.size()).is_equal(vorher.size())
	for i: int in nachher.size():
		assert_float(nachher[i].abdeckung).is_equal(0.0)
		assert_int(nachher[i].abdeckung_punkte.size()).is_equal(0)
		assert_that(nachher[i].farbe).is_equal(vorher[i].farbe)
		assert_bool(nachher[i].punkte == vorher[i].punkte).is_true()
	var abgedeckt: bool = false
	for e: Zeichenliste.Eintrag in _ebene(karte, Zeichenliste.EBENE_HAFEN):
		abgedeckt = abgedeckt or e.abdeckung > 0.0
	assert_bool(abgedeckt).is_true()


# Darstellungswerte der Ebene 2 sind Pflicht (keine stillen Ersatzwerte): Fehlt eines, ist `KarteWerte` ungültig.
func test_werte_ohne_land_farben_oder_kuestenstrich_sind_ungueltig() -> void:
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/darstellung/karte.json"))
	assert_object(KarteWerte.aus_text(JSON.stringify(roh))).is_not_null()
	for feld: String in ["petrol_hoch", "kueste", "kueste_strich"]:
		var ohne: Dictionary = roh.duplicate()
		ohne.erase(feld)
		assert_object(KarteWerte.aus_text(JSON.stringify(ohne))).override_failure_message(feld).is_null()
	var null_strich: Dictionary = roh.duplicate()
	null_strich["kueste_strich"] = 0
	assert_object(KarteWerte.aus_text(JSON.stringify(null_strich))).is_null()
