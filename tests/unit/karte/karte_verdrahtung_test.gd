## Karte, Verdrahtung der Stories 004/005: Häfen, Routen, Rümpfe und Namen aus Weltdaten und Lesesichten.
extends GdUnitTestSuite

const SPIELER: int = 1
const FREMD: int = 2


func _karte(port: LesesichtPort, wd: KarteWeltdaten) -> Karte:
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), Callable(), KarteSeams.new(),
			KarteHostPort.new(), KarteFakes.werte())
	karte.size = Vector2(390, 844)
	if wd != null:
		karte.weltdaten_setzen(wd)
	return karte


func _lagen() -> Dictionary:
	return {1: Vector2(100, 100), 2: Vector2(300, 100), 4: Vector2(100, 600)}


func _port(netz: Lesesicht, schiffe: Lesesicht) -> KarteFakes.FakePort:
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe}
	return port


func _je_ebene(karte: Karte, ebene: int) -> Array[Zeichenliste.Eintrag]:
	var aus: Array[Zeichenliste.Eintrag] = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == ebene:
			aus.append(e)
	return aus


# Bilder, bis der Platzwahl-Lauf in Schritten (Story 006) fertig ist.
func _bilder(karte: Karte) -> void:
	karte._process(0.0)
	var n: int = 0
	while karte.platzwahl_laeuft() and n < 50:
		karte._process(0.0)
		n += 1


func _netz_und_schiffe() -> Array[Lesesicht]:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, SPIELER, [1, 2])
	netz.linie_dazu(20, FREMD, [1, 4])
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	schiffe.fahrend_dazu(5, SPIELER, 1, 2)
	return [netz, schiffe]


func test_ohne_weltdaten_nur_das_meer() -> void:
	var s: Array[Lesesicht] = _netz_und_schiffe()
	var karte: Karte = _karte(_port(s[0], s[1]), null)
	karte._process(0.0)
	assert_int(karte.bild().zeichenliste.anzahl()).is_equal(1)


func test_haefen_routen_ruempfe_und_namen_im_bild() -> void:
	var s: Array[Lesesicht] = _netz_und_schiffe()
	# Hafen 3 hat keine Lage: weder Kern noch Name (Edge Cases „Daten“, AC-19).
	var karte: Karte = _karte(_port(s[0], s[1]), KarteFakes.weltdaten(_lagen(), {}, PackedInt64Array([1, 2, 3, 4])))
	_bilder(karte)
	# Ebene 5 trägt seit Story 017 auch Taktringe: hier zählen nur die Kerne.
	var kerne: Array = _je_ebene(karte, Zeichenliste.EBENE_HAFEN).filter(
			func(e: Zeichenliste.Eintrag) -> bool: return e.form == Zeichenliste.FORM_KREIS)
	assert_int(kerne.size()).is_equal(3)
	for k: Zeichenliste.Eintrag in kerne:
		assert_bool(k.quelle == 3).is_false()
	assert_int(_je_ebene(karte, Zeichenliste.EBENE_EIGENE_ROUTEN).size()).is_equal(1)
	assert_int(_je_ebene(karte, Zeichenliste.EBENE_FREMDE_LINIEN).size()).is_equal(1)
	var ruempfe: Array[Zeichenliste.Eintrag] = _je_ebene(karte, Zeichenliste.EBENE_FAHRENDE_EIGENE)
	assert_bool(ruempfe.is_empty()).is_false()
	# Mitte der Geraden 1–2 (ohne Bögen), im Bild über die Transformation.
	var mitte: Vector2 = karte.bild().transform.nach_bild(Vector2(200, 100))
	assert_float(ruempfe[ruempfe.size() - 1].punkte[0].distance_to(mitte)).is_less(0.01)
	var namen: Array[Zeichenliste.Eintrag] = _je_ebene(karte, Zeichenliste.EBENE_BESCHRIFTUNG)
	assert_int(namen.size()).is_equal(3)
	assert_str(namen[0].text).is_equal("H1")


func test_sicht_kommt_aus_der_quelle_wenn_der_snapshot_keine_bietet() -> void:
	var s: Array[Lesesicht] = _netz_und_schiffe()
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.mit_sicht = false
	var karte: Karte = _karte(port, KarteFakes.weltdaten(_lagen()))
	var sichten: Dictionary = {Karte.SICHT_LINIENNETZ: s[0], Karte.SICHT_SCHIFFE: s[1]}
	karte.sicht_quelle_setzen(func(_sn: Snapshot, k: StringName) -> Lesesicht: return sichten.get(k) as Lesesicht)
	karte._process(0.0)
	assert_int(_je_ebene(karte, Zeichenliste.EBENE_EIGENE_ROUTEN).size()).is_equal(1)


func test_sicht_des_snapshots_geht_der_quelle_vor() -> void:
	var s: Array[Lesesicht] = _netz_und_schiffe()
	var karte: Karte = _karte(_port(s[0], s[1]), KarteFakes.weltdaten(_lagen()))
	var leer: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	karte.sicht_quelle_setzen(func(_sn: Snapshot, _k: StringName) -> Lesesicht: return leer)
	karte._process(0.0)
	assert_int(_je_ebene(karte, Zeichenliste.EBENE_EIGENE_ROUTEN).size()).is_equal(1)


# Regel 11: Platzwahl nur bei geänderter Geometrie, nie je Bild.
func test_platzwahl_nur_bei_geaenderter_geometrie() -> void:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, SPIELER, [1, 2])
	var port: KarteFakes.FakePort = _port(netz, KarteFakes.FakeSchiffe.new())
	port.ids = [1, 2, 3, 4]
	var karte: Karte = _karte(port, KarteFakes.weltdaten(_lagen()))
	_bilder(karte)
	var erster: Platzwahl = karte.platzwahl()
	assert_object(erster).is_not_null()
	_bilder(karte)
	assert_object(karte.platzwahl()).is_same(erster)
	netz.linie_dazu(11, SPIELER, [2, 4])
	_bilder(karte)
	assert_object(karte.platzwahl()).is_not_same(erster)


func test_bogen_beginnt_beim_starthafen() -> void:
	var boegen: Dictionary = {Vector2i(1, 2): [[Vector2i(100, 100), Vector2i(200, 50), Vector2i(300, 100)]]}
	var wd: KarteWeltdaten = KarteFakes.weltdaten(_lagen(), boegen)
	var hin: PackedVector2Array = wd.bogen(1, 2)
	var zurueck: PackedVector2Array = wd.bogen(2, 1)
	assert_int(hin.size()).is_equal(KarteBogen.SEGMENTE + 1)
	assert_vector(hin[0]).is_equal(Vector2(100, 100))
	assert_vector(zurueck[0]).is_equal(Vector2(300, 100))
	assert_vector(zurueck[zurueck.size() - 1]).is_equal(Vector2(100, 100))


# Weltdaten Regel 11: zwei aneinandergesetzte Bögen, in der Datei in beliebiger Lage, ergeben eine Kette ab `von`.
func test_zwei_boegen_werden_verkettet() -> void:
	var boegen: Dictionary = {Vector2i(1, 4): [
			[Vector2i(100, 600), Vector2i(150, 450), Vector2i(150, 350)],
			[Vector2i(150, 350), Vector2i(150, 200), Vector2i(100, 100)]]}
	var wd: KarteWeltdaten = KarteFakes.weltdaten(_lagen(), boegen)
	var p: PackedVector2Array = wd.bogen(1, 4)
	assert_int(p.size()).is_equal(2 * KarteBogen.SEGMENTE + 1)
	assert_vector(p[0]).is_equal(Vector2(100, 100))
	assert_vector(p[KarteBogen.SEGMENTE]).is_equal(Vector2(150, 350))
	assert_vector(p[p.size() - 1]).is_equal(Vector2(100, 600))


func test_hafen_ohne_lage_fehlt_in_den_weltdaten() -> void:
	var wd: KarteWeltdaten = KarteFakes.weltdaten(_lagen(), {}, PackedInt64Array([4, 3, 2, 1]))
	assert_array(Array(wd.haefen)).is_equal([1, 2, 4])
	assert_object(wd.hafen_lage(3)).is_null()
	assert_bool(wd.bogen(1, 3).is_empty()).is_true()


func test_szene_der_karte_nimmt_beruehrungen_an() -> void:
	var karte: Control = auto_free((load("res://src/anzeige/karte/karte.tscn") as PackedScene).instantiate()) as Control
	assert_int(karte.mouse_filter).is_equal(Control.MOUSE_FILTER_STOP)


func test_benoetigte_sichten_nennen_alle_gelesenen_schluessel() -> void:
	assert_array(Karte.benoetigte_sichten()).contains_exactly_in_any_order([&"identitaet", &"liniennetz", &"schiffe", &"fracht", &"engpass"])


func test_hausfarbe_aus_der_sicht_des_snapshots() -> void:
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_IDENTITAET: KarteFakes.identitaet("#E070C0")}
	var karte: Karte = _karte(port, null)
	karte._process(0.0)
	assert_object(karte.bild().hausfarbe).is_equal(Color.html("#E070C0"))
