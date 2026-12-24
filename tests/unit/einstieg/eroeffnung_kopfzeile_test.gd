## Kopfzeile der Eröffnung (einstieg/024; UX-Spec `einstieg.md`, Layout Zones; EI-UX-AC-20, -31, -32).
extends GdUnitTestSuite

const ZEITZEILE: String = "res://assets/data/darstellung/zeitzeile.json"
const LUECKE: float = 12.0
const RAND: float = 16.0
## Bildbreite, Safe Area oben, Unterkante des Hinweisbands.
const BILDER: Array[Vector3] = [Vector3(390, 47, 79), Vector3(375, 20, 52), Vector3(320, 20, 52)]
const TAGE: Array[String] = ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"]

var _zeile: EroeffnungKopfzeile


func before_test() -> void:
	_zeile = auto_free(EroeffnungKopfzeile.new())
	add_child(_zeile)
	_zeile.einrichten(EoZeitzeile.Werte.aus_text(FileAccess.get_file_as_string(ZEITZEILE)),
			EroeffnungWerte.aus_text(FileAccess.get_file_as_string(EinstiegTexte.DATEI)))
	_zeile.lage_setzen(390.0, 47.0, false)


func _inhalt(szene: StringName, kasse: String = "100 000") -> EroeffnungKopfzeile.Inhalt:
	var i: EroeffnungKopfzeile.Inhalt = EroeffnungKopfzeile.Inhalt.new()
	i.kasse = kasse
	i.zeit = "Mi 22:37"
	match szene:
		&"fahrt":
			i.zeit = "Do 00:02"
			i.zeitraffer = true
		&"ankunft":
			i.zeit = "Do 01:20"
			i.erloes = "6 300"
			i.erloes_steht = true
	i.zeit_von = "Mi 22:37" if szene == &"fahrt" else i.zeit
	i.zeit_bis = "Do 01:20" if szene == &"fahrt" else i.zeit
	return i


# Welche Teile weggefallen sind: 0 nichts, 1 „ · Zeitraffer“, 2 dazu „Kasse“, 3 dazu die Zeit.
func _stufe(i: EroeffnungKopfzeile.Inhalt) -> int:
	if _zeile.links_text() == "":
		return 3
	if not _zeile.rechts_text().begins_with("Kasse "):
		return 2
	return 1 if i.zeitraffer and not _zeile.links_text().ends_with(" · Zeitraffer") else 0


func test_ac1_die_zeile_ist_ueberall_einzeilig_und_ganz_im_bild() -> void:
	var schrift: Font = ThemeDB.fallback_font
	for bild: Vector3 in BILDER:
		for band: bool in [false, true]:
			for pm: int in [1000, 1300, 2000]:
				for kasse: String in ["100 000", "9 999 999"]:
					for szene: StringName in [&"bereit", &"fahrt", &"ankunft"]:
						var fall: String = "%s Band %s, %d ‰, %s, %s" % [bild, band, pm, kasse, szene]
						_zeile.schrift_setzen(pm)
						_zeile.lage_setzen(bild.x, bild.z if band else bild.y, band)
						var i: EroeffnungKopfzeile.Inhalt = _inhalt(szene, kasse)
						_zeile.zeigen(i)
						var links: Rect2 = _zeile.links_rechteck()
						var rechts: Rect2 = _zeile.rechts_rechteck()
						var flaeche: Rect2 = Rect2(Vector2.ZERO, _zeile.size)
						assert_bool(flaeche.encloses(rechts)).override_failure_message(fall).is_true()
						assert_float(rechts.end.x).override_failure_message(fall).is_equal_approx(bild.x - RAND, 0.01)
						assert_float(rechts.position.x).override_failure_message(fall).is_greater_equal(RAND)
						assert_float(rechts.size.y).override_failure_message(fall).is_equal_approx(
								schrift.get_height(roundi(13.0 * pm / 1000.0)), 0.01)
						assert_str(_zeile.rechts_text()).override_failure_message(fall).contains(kasse)
						if links.size.x > 0.0:
							assert_bool(flaeche.encloses(links)).override_failure_message(fall).is_true()
							assert_float(rechts.position.x - links.end.x).override_failure_message(fall) \
									.is_greater_equal(LUECKE)


func test_ac1_lage_wie_die_zeitzeile_und_unter_dem_band() -> void:
	_zeile.zeigen(_inhalt(&"bereit"))
	assert_that(Rect2(_zeile.position, _zeile.size)).is_equal(Rect2(0, 0, 390, 71))
	_zeile.lage_setzen(390.0, 79.0, true)
	assert_that(Rect2(_zeile.position, _zeile.size)).is_equal(Rect2(0, 79, 390, 24))
	_zeile.lage_setzen(320.0, 52.0, true)
	assert_that(Rect2(_zeile.position, _zeile.size)).is_equal(Rect2(0, 52, 320, 24))


func test_ac2_teile_entfallen_nur_in_der_reihenfolge_der_spec() -> void:
	var voll: EroeffnungKopfzeile.Inhalt = _inhalt(&"fahrt", "9 999 999")
	var stufen: Array[int] = []
	for b: int in range(390, 120, -1):
		_zeile.lage_setzen(b, 47.0, false)
		_zeile.zeigen(voll)
		var stufe: int = _stufe(voll)
		if stufen.is_empty() or stufen.back() != stufe:
			stufen.append(stufe)
	assert_array(stufen).is_equal([0, 1, 2, 3])


func test_ac2_in_einer_szene_aendert_sich_die_auswahl_nicht() -> void:
	for tag: int in TAGE.size():
		var morgen: String = TAGE[(tag + 1) % TAGE.size()]
		for b: int in range(150, 391, 5):
			_zeile.lage_setzen(b, 47.0, false)
			var stufe: int = -1
			for zeit: String in [TAGE[tag] + " 22:37", TAGE[tag] + " 23:58", morgen + " 00:00", morgen + " 01:11", morgen + " 01:20"]:
				var i: EroeffnungKopfzeile.Inhalt = _inhalt(&"fahrt")
				i.zeit = zeit
				i.zeit_von = TAGE[tag] + " 22:37"
				i.zeit_bis = morgen + " 01:20"
				_zeile.zeigen(i)
				assert_int(_stufe(i)).override_failure_message("%s bei %d dp" % [zeit, b]).is_equal(
						stufe if stufe >= 0 else _stufe(i))
				stufe = _stufe(i)


func test_ac2_der_erloes_zaehlt_schon_bevor_er_steht() -> void:
	for b: int in range(150, 391, 5):
		_zeile.lage_setzen(b, 47.0, false)
		var i: EroeffnungKopfzeile.Inhalt = _inhalt(&"ankunft")
		i.erloes_steht = false
		_zeile.zeigen(i)
		var links: String = _zeile.links_text()
		var vorher: String = _zeile.rechts_text()
		i.erloes_steht = true
		_zeile.zeigen(i)
		assert_str(_zeile.links_text()).is_equal(links)
		assert_str(_zeile.rechts_text()).is_equal(vorher + " + 6 300")


func test_ac3_werte_je_szene() -> void:
	_zeile.zeigen(_inhalt(&"bereit"))
	assert_str(_zeile.links_text()).is_equal("Mi 22:37")
	assert_str(_zeile.rechts_text()).is_equal("Kasse 100 000")
	_zeile.zeigen(_inhalt(&"fahrt"))
	assert_str(_zeile.links_text()).is_equal("Do 00:02 · Zeitraffer")
	assert_str(_zeile.rechts_text()).is_equal("Kasse 100 000")
	_zeile.zeigen(_inhalt(&"ankunft"))
	assert_str(_zeile.links_text()).is_equal("Do 01:20")
	assert_str(_zeile.rechts_text()).is_equal("Kasse 100 000 + 6 300")


func test_ac3_ohne_erloes_fehlt_das_plus() -> void:
	var i: EroeffnungKopfzeile.Inhalt = _inhalt(&"ankunft")
	i.erloes = ""
	_zeile.zeigen(i)

	assert_str(_zeile.rechts_text()).is_equal("Kasse 100 000")


func test_ac3_im_rueckblick_steht_nur_das_wort() -> void:
	var i: EroeffnungKopfzeile.Inhalt = _inhalt(&"ankunft")
	i.rueckblick = true
	_zeile.zeigen(i)

	assert_str(_zeile.links_text()).is_equal("Rückblick")
	assert_str(_zeile.rechts_text()).is_equal("")


func test_die_zeile_nimmt_keine_eingabe_an_und_laesst_sich_verbergen() -> void:
	assert_int(_zeile.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
	_zeile.zeigen(_inhalt(&"bereit"))
	assert_bool(_zeile.visible).is_true()
	_zeile.zeigen(null)
	assert_bool(_zeile.visible).is_false()
