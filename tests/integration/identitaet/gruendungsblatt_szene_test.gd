## Prüft die Szene des Gründungsblatts headless (Reederei-Identität Story 009, Geometrie von AC-1 und AC-2): Knoten, Texte aus
## der Datei, Tupfenzahl, Reihen, Trefferflächen, Knopf und Lage unter `daumen_oben`. Pixel, Screenshot und Bewegung
## belegt der Chromium-Lauf (`?szene=gruendungsblatt`). Datei-I/O, deshalb unter `tests/integration/`.
extends GdUnitTestSuite

const SZENE: String = "res://tests/web/gruendungsblatt_test.tscn"
const WebGeruest: GDScript = preload("res://tests/web/testgeruest_web.gd")


# Baut die Testszene in einem Fenster der Größe [param groesse] und wartet auf das Layout.
func _oeffnen(groesse: Vector2i, fall: GruendungsblattZustand.Fall = GruendungsblattZustand.Fall.LEER) -> Node:
	var fenster: SubViewport = SubViewport.new()
	fenster.size = groesse
	add_child(fenster)
	auto_free(fenster)
	var szene: Node = (load(SZENE) as PackedScene).instantiate()
	szene.fall = fall
	szene.bewegung_reduziert = true
	fenster.add_child(szene)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	return szene


func test_texte_stammen_aus_der_datei() -> void:
	var szene: Node = await _oeffnen(Vector2i(390, 844))
	var texte: GruendungsblattTexte = GruendungsblattTexte.laden()
	var z: Dictionary = szene.blatt().zeilen()
	assert_str(z["titel"]).is_equal(texte.text(GruendungsblattTexte.TITEL))
	assert_str(z["platzhalter"]).is_equal(texte.text(GruendungsblattTexte.PLATZHALTER))
	assert_str(z["satz"]).is_equal(texte.text(GruendungsblattTexte.ENDGUELTIG))
	assert_str(z["knopf"]).is_equal(texte.text(GruendungsblattTexte.KNOPF_GRUENDEN))
	assert_str(z["hausfarbe"]).is_equal(szene.zustand().hausfarbe_zeile())
	assert_str(z["zaehler"]).is_equal("0 / 24")
	assert_str(z["heimathafen"]).is_equal("Heimathafen: Hamburg")


func test_ac1_sieben_tupfen_in_einer_reihe_bei_390() -> void:
	var szene: Node = await _oeffnen(Vector2i(390, 844))
	var l: Dictionary = szene.blatt().lage()
	var tupfen: Array[Rect2] = l["tupfen"]
	assert_int(tupfen.size()).is_equal(7)
	assert_int(l["spalten"]).is_equal(7)
	for r: Rect2 in tupfen:
		assert_float(r.position.y).is_equal(tupfen[0].position.y)
		assert_float(r.size.x).is_greater_equal(48.0)
		assert_float(r.size.y).is_greater_equal(48.0)
	# Lage aus den Maßen der UX-Spec (Layout Zones); die Szene hat `safe_u` 0, der Host liefert es später.
	var h: float = 844.0
	assert_float((l["blatt"] as Rect2).position.y).is_equal_approx(h - _bedienbereich(true) - _kopf(), 2.0)
	assert_float(tupfen[0].position.y).is_equal_approx(h - _bedienbereich(true), 2.0)
	assert_float((l["knopf"] as Rect2).position.y).is_equal_approx(h - Gruendungsblatt.H_KNOPF - Gruendungsblatt.ABSTAND_LINK - Gruendungsblatt.H_LINK, 2.0)
	assert_float((l["knopf"] as Rect2).size.y).is_equal(48.0)
	assert_float((l["blatt"] as Rect2).position.y).is_greater_equal(0.0)


func test_ac2_vier_plus_drei_bei_320_unter_daumen_oben() -> void:
	var szene: Node = await _oeffnen(Vector2i(320, 568))
	var l: Dictionary = szene.blatt().lage()
	var tupfen: Array[Rect2] = l["tupfen"]
	assert_int(l["spalten"]).is_equal(4)
	var reihen: Dictionary = {}
	for r: Rect2 in tupfen:
		reihen[r.position.y] = int(reihen.get(r.position.y, 0)) + 1
		assert_float(r.size.x).is_greater_equal(48.0)
		assert_float(r.size.y).is_greater_equal(48.0)
	assert_int(reihen.size()).is_equal(2)
	var zahlen: Array = reihen.values()
	zahlen.sort()
	assert_array(zahlen).is_equal([3, 4])
	# daumen_oben des Blatts auf 320 x 568: 297 (Bedienbereich 271 dp); Tupfen und Knopf liegen darunter.
	assert_float(tupfen[0].position.y).is_greater_equal(297.0 - 2.0)
	assert_float((l["knopf"] as Rect2).position.y).is_greater_equal(297.0)
	assert_float((l["knopf"] as Rect2).size.y).is_equal(48.0)
	# Volle Breite: Blatt minus 2 x 16.
	assert_float((l["knopf"] as Rect2).size.x).is_equal_approx(320.0 - 32.0, 1.0)


func test_tupfen_wechselt_wahl_ueber_den_zustand() -> void:
	var szene: Node = await _oeffnen(Vector2i(390, 844))
	var blatt: Gruendungsblatt = szene.blatt()
	var ziel: StringName = szene.zustand().tupfen_schluessel()[4]
	blatt.tupfen_tippen(ziel)
	assert_str(String(szene.zustand().gewaehlter_tupfen())).is_equal(String(ziel))
	assert_str(blatt.zeilen()["hausfarbe"]).is_equal(szene.zustand().hausfarbe_zeile())
	var gewaehlt: int = 0
	for t: Gruendungsblatt.Tupfen in blatt.tupfen():
		gewaehlt += 1 if t.gewaehlt else 0
	assert_int(gewaehlt).is_equal(1)


func test_gruenden_einmal_dann_gesperrt_ohne_abbrechen_im_leeren_fall() -> void:
	var szene: Node = await _oeffnen(Vector2i(390, 844))
	var blatt: Gruendungsblatt = szene.blatt()
	assert_object(blatt.abbrechen_knopf()).is_null()
	assert_bool(blatt.gruenden_knopf().disabled).is_true()
	blatt.namensfeld().text = "Südwind"
	blatt.namensfeld().text_changed.emit("Südwind")
	assert_bool(blatt.gruenden_knopf().disabled).is_false()
	var gezaehlt: Array[int] = [0]
	blatt.gruenden_getippt.connect(func(_p: GruendungsblattZustand.Parameter) -> void: gezaehlt[0] += 1)
	blatt.gruenden_tippen()
	blatt.gruenden_tippen()
	assert_int(gezaehlt[0]).is_equal(1)
	assert_bool(blatt.gruenden_knopf().disabled).is_true()
	assert_str(blatt.zeilen()["knopf"]).is_equal(GruendungsblattTexte.laden().text(GruendungsblattTexte.KNOPF_WIRD_GEGRUENDET))


func test_abbrechen_steht_links_vor_gruenden_bei_bestehender_welt() -> void:
	var szene: Node = await _oeffnen(Vector2i(390, 844), GruendungsblattZustand.Fall.BESTEHENDE_WELT)
	var blatt: Gruendungsblatt = szene.blatt()
	assert_object(blatt.abbrechen_knopf()).is_not_null()
	assert_float(blatt.abbrechen_knopf().global_position.x).is_less(blatt.gruenden_knopf().global_position.x)


func test_gruenden_text_passt_in_den_knopf_auch_mit_abbrechen_bei_320() -> void:
	var szene: Node = await _oeffnen(Vector2i(320, 568), GruendungsblattZustand.Fall.BESTEHENDE_WELT)
	var blatt: Gruendungsblatt = szene.blatt()
	for k: Button in [blatt.gruenden_knopf(), blatt.abbrechen_knopf()]:
		assert_float(k.get_minimum_size().x).is_less_equal(k.size.x)
		assert_float(k.size.x).is_greater_equal(k.get_minimum_size().x)
	assert_float(blatt.gruenden_knopf().size.x).is_greater(blatt.abbrechen_knopf().size.x)


# Höhe des Kopfs über dem Bedienbereich: Titel, Feld, Abstand, Hinweis, Hausfarbe (UX: 148 dp).
func _kopf() -> float:
	return Gruendungsblatt.H_TITEL + Gruendungsblatt.H_FELD + Gruendungsblatt.ABSTAND_FELD + 2 * Gruendungsblatt.H_ZEILE


# Bedienbereich von der Oberkante der Tupfen bis zum unteren Rand; [param link]: mit Link-Zeile.
func _bedienbereich(link: bool) -> float:
	var unten: int = (Gruendungsblatt.ABSTAND_LINK + Gruendungsblatt.H_LINK) if link else Gruendungsblatt.RAND_UNTEN
	return Gruendungsblatt.TUPFEN_TREFFER + Gruendungsblatt.H_ZEILE + Gruendungsblatt.H_SATZ \
			+ Gruendungsblatt.ABSTAND_KNOPF + Gruendungsblatt.H_KNOPF + unten


# Link „Spielstand importieren“ (GDD Regel 2; UX, Layout Zones): 44 dp, 8 dp unter dem Knopf, ohne das Blatt zu ändern.
func test_import_link_steht_44_dp_hoch_unter_gruenden_und_meldet_den_tipp() -> void:
	for groesse: Vector2i in [Vector2i(390, 844), Vector2i(320, 568)]:
		var szene: Node = await _oeffnen(groesse)
		var blatt: Gruendungsblatt = szene.blatt()
		var vorher: Rect2 = blatt.lage()["blatt"]
		var gezaehlt: Array[int] = [0]
		blatt.import_getippt.connect(func() -> void: gezaehlt[0] += 1)

		blatt.import_link_setzen("Spielstand importieren")
		await get_tree().process_frame
		blatt.import_link().pressed.emit()

		var link: Rect2 = blatt.import_link().get_global_rect()
		var knopf: Rect2 = blatt.gruenden_knopf().get_global_rect()
		assert_float(link.size.y).is_equal(float(Gruendungsblatt.H_LINK))
		assert_float(link.size.x).is_equal(knopf.size.x)
		assert_float(link.position.y - knopf.end.y).is_equal(float(Gruendungsblatt.ABSTAND_LINK))
		assert_that(blatt.lage()["blatt"]).is_equal(vorher)
		assert_int(gezaehlt[0]).is_equal(1)


func test_import_link_mit_grund_passt_in_die_zeile_und_meldet_nichts() -> void:
	var szene: Node = await _oeffnen(Vector2i(320, 568))
	var blatt: Gruendungsblatt = szene.blatt()
	var gezaehlt: Array[int] = [0]
	blatt.import_getippt.connect(func() -> void: gezaehlt[0] += 1)

	blatt.import_link_setzen("Spielstand importieren", "In diesem Fenster wird nichts gesichert.")
	await get_tree().process_frame
	blatt.import_tippen()

	var spalte: Control = blatt.import_link().get_child(0)
	assert_float(spalte.get_combined_minimum_size().y).is_less_equal(float(Gruendungsblatt.H_LINK))
	assert_float(spalte.get_combined_minimum_size().x).is_less_equal(blatt.import_link().size.x)
	assert_int(gezaehlt[0]).is_equal(0)


func test_import_link_fehlt_mit_abbrechen() -> void:
	var szene: Node = await _oeffnen(Vector2i(390, 844), GruendungsblattZustand.Fall.BESTEHENDE_WELT)
	var blatt: Gruendungsblatt = szene.blatt()
	blatt.import_link_setzen("Spielstand importieren")
	assert_object(blatt.import_link()).is_null()
