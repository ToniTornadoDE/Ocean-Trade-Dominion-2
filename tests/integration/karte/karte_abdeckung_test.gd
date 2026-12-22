## Karte Story 012: Abdeckung für Hafenauswahl, Hafenwahl und Linienfilter; der letzte Ruf gilt (AC-37, States „Hafenwahl“,
## „Linienfilter“). KN_M-artige Lage: Hamburg, Rotterdam, Dakar; eigene Linien 10 (Hamburg–Rotterdam), 11 (Rotterdam–Dakar),
## 12 (Hamburg–Dakar), fremde Linie 20 (Rotterdam–Dakar), ein fahrender eigener Rumpf. Die Rufe kommen wie von `FAKE_17`.
extends GdUnitTestSuite

const SPIELER: int = 1
const HAMBURG: int = 1
const ROTTERDAM: int = 2
const DAKAR: int = 6
const L_HR: int = 10
const L_RD: int = 11
const L_HD: int = 12
const L_FREMD: int = 20
const SCHIFF: int = 5
const BILD_S: float = 0.05
const TOL: float = 0.01

var _reduziert: bool = false


func before_test() -> void:
	_reduziert = false


func _karte() -> Karte:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(L_HR, SPIELER, [HAMBURG, ROTTERDAM])
	netz.linie_dazu(L_RD, SPIELER, [ROTTERDAM, DAKAR])
	netz.linie_dazu(L_HD, SPIELER, [HAMBURG, DAKAR])
	netz.linie_dazu(L_FREMD, 2, [ROTTERDAM, DAKAR])
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	schiffe.fahrend_dazu(SCHIFF, SPIELER, HAMBURG, ROTTERDAM)
	schiffe.liste[0].linie = L_HR
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe}
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), func() -> bool: return _reduziert,
			KarteSeams.new(), KarteHostPort.new(), KarteFakes.werte())
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteFakes.weltdaten({HAMBURG: Vector2(190, 100), ROTTERDAM: Vector2(150, 250),
			DAKAR: Vector2(120, 600)}))
	karte.zeit_quelle_setzen(func() -> int: return 0)
	karte.platzwahl_messgeraet_setzen(func() -> int: return 0)
	_bilder(karte, 5)
	return karte


func _bilder(karte: Karte, n: int, delta: float = BILD_S) -> void:
	for i: int in n:
		karte._process(delta)


# Abdeckung des ersten Eintrags je (Ebene, Quelle, Form).
func _abd(karte: Karte, ebene: int, quelle: int, form: StringName = &"") -> float:
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == ebene and (e.quelle & (EbeneRumpf.EIGENE_OBEN - 1)) == quelle and (form == &"" or e.form == form):
			return e.abdeckung
	return -1.0


func _eintraege(karte: Karte, ebene: int, quelle: int, form: StringName) -> Array[Zeichenliste.Eintrag]:
	var aus: Array[Zeichenliste.Eintrag] = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == ebene and e.quelle == quelle and e.form == form:
			aus.append(e)
	return aus


func test_ac37_hafenauswahl_rotterdam_laesst_hafen_und_eigene_anlaufende_routen_frei() -> void:
	var karte: Karte = _karte()
	karte.hafenauswahl(ROTTERDAM)
	_bilder(karte, 3)
	assert_float(_abd(karte, Zeichenliste.EBENE_FREMDE_LINIEN, L_FREMD)).is_between(0.1, 0.6)
	_bilder(karte, 3)
	assert_float(_abd(karte, Zeichenliste.EBENE_HAFEN, ROTTERDAM)).is_equal(0.0)
	assert_float(_abd(karte, Zeichenliste.EBENE_BESCHRIFTUNG, ROTTERDAM)).is_equal(0.0)
	assert_float(_abd(karte, Zeichenliste.EBENE_EIGENE_ROUTEN, L_HR)).is_equal(0.0)
	assert_float(_abd(karte, Zeichenliste.EBENE_EIGENE_ROUTEN, L_RD)).is_equal(0.0)
	assert_float(_abd(karte, Zeichenliste.EBENE_EIGENE_ROUTEN, L_HD)).is_equal_approx(0.7, TOL)
	assert_float(_abd(karte, Zeichenliste.EBENE_FREMDE_LINIEN, L_FREMD)).is_equal_approx(0.7, TOL)
	assert_float(_abd(karte, Zeichenliste.EBENE_HAFEN, HAMBURG)).is_equal_approx(0.7, TOL)
	assert_float(_abd(karte, Zeichenliste.EBENE_FAHRENDE_EIGENE, SCHIFF, Zeichenliste.FORM_RUMPF)).is_equal_approx(0.7, TOL)


func test_ac37_folgender_fokus_ersetzt_die_hafenauswahl() -> void:
	var karte: Karte = _karte()
	karte.hafenauswahl(ROTTERDAM)
	_bilder(karte, 6)
	karte.fokus([PackedInt64Array([HAMBURG, Karte.BRENNPUNKT_ORT_HAFEN])])
	_bilder(karte, 6)
	assert_str(String(karte.abdeckung().art)).is_equal("fokus")
	assert_float(_abd(karte, Zeichenliste.EBENE_HAFEN, HAMBURG)).is_equal(0.0)
	assert_float(_abd(karte, Zeichenliste.EBENE_HAFEN, ROTTERDAM)).is_equal_approx(0.7, TOL)
	# Das Schließen des alten Panels beendet den neuen Fokus nicht (der letzte Ruf gilt).
	karte.hafenauswahl(-1)
	_bilder(karte, 6)
	assert_str(String(karte.abdeckung().art)).is_equal("fokus")
	karte.fokus([])
	_bilder(karte, 6)
	assert_str(String(karte.abdeckung().art)).is_empty()


func test_hafenwahl_waehlen_ziffern_in_reihenfolge_hohl_und_alle_haefen_frei() -> void:
	var karte: Karte = _karte()
	karte.hafenwahl(PackedInt64Array([DAKAR, HAMBURG]), &"waehlen", PackedInt64Array([ROTTERDAM]))
	_bilder(karte, 6)
	for h: int in [HAMBURG, ROTTERDAM, DAKAR]:
		assert_float(_abd(karte, Zeichenliste.EBENE_HAFEN, h)).is_equal(0.0)
	assert_float(_abd(karte, Zeichenliste.EBENE_EIGENE_ROUTEN, L_HR)).is_equal_approx(0.7, TOL)
	assert_int(_eintraege(karte, Zeichenliste.EBENE_BESCHRIFTUNG, DAKAR, Zeichenliste.FORM_TEXT)
			.filter(func(e: Zeichenliste.Eintrag) -> bool: return e.text == "1").size()).is_equal(1)
	assert_int(_eintraege(karte, Zeichenliste.EBENE_BESCHRIFTUNG, HAMBURG, Zeichenliste.FORM_TEXT)
			.filter(func(e: Zeichenliste.Eintrag) -> bool: return e.text == "2").size()).is_equal(1)
	assert_int(_eintraege(karte, Zeichenliste.EBENE_BESCHRIFTUNG, ROTTERDAM, Zeichenliste.FORM_RING).size()).is_equal(1)
	assert_int(_eintraege(karte, Zeichenliste.EBENE_BESCHRIFTUNG, HAMBURG, Zeichenliste.FORM_RING).size()).is_equal(0)
	# Die Kennzeichnung ändert keine Platzwahl.
	var laeufe: int = karte.platzwahl_laeufe()
	karte.hafenwahl(PackedInt64Array([DAKAR, HAMBURG, ROTTERDAM]), &"waehlen", PackedInt64Array())
	_bilder(karte, 6)
	assert_int(karte.platzwahl_laeufe()).is_equal(laeufe)


func test_hafenwahl_ein_hafen_ring_statt_ziffer() -> void:
	var karte: Karte = _karte()
	karte.hafenwahl(PackedInt64Array([ROTTERDAM]), &"ein_hafen", PackedInt64Array([DAKAR]))
	_bilder(karte, 6)
	var ringe: Array[Zeichenliste.Eintrag] = _eintraege(karte, Zeichenliste.EBENE_BESCHRIFTUNG, ROTTERDAM, Zeichenliste.FORM_RING)
	assert_int(ringe.size()).is_equal(1)
	assert_float(ringe[0].groesse).is_equal(KarteFakes.werte().wahl_ring_d)
	assert_int(_eintraege(karte, Zeichenliste.EBENE_BESCHRIFTUNG, DAKAR, Zeichenliste.FORM_RING).size()).is_equal(1)
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		assert_bool(e.ebene == Zeichenliste.EBENE_BESCHRIFTUNG and e.text in ["1", "2", "3", "4"]).is_false()
	assert_float(_abd(karte, Zeichenliste.EBENE_HAFEN, HAMBURG)).is_equal(0.0)


func test_hafenwahl_nur_zeigen_nur_die_region_frei_hohl_mit_namen() -> void:
	var karte: Karte = _karte()
	var region: PackedInt64Array = PackedInt64Array([HAMBURG, DAKAR])
	karte.hafenwahl(region, &"nur_zeigen", region)
	_bilder(karte, 6)
	assert_float(_abd(karte, Zeichenliste.EBENE_HAFEN, HAMBURG)).is_equal(0.0)
	assert_float(_abd(karte, Zeichenliste.EBENE_HAFEN, DAKAR)).is_equal(0.0)
	assert_float(_abd(karte, Zeichenliste.EBENE_HAFEN, ROTTERDAM)).is_equal_approx(0.7, TOL)
	for h: int in region:
		assert_int(_eintraege(karte, Zeichenliste.EBENE_BESCHRIFTUNG, h, Zeichenliste.FORM_RING).size()).is_equal(1)
		var namen: Array[Zeichenliste.Eintrag] = _eintraege(karte, Zeichenliste.EBENE_BESCHRIFTUNG, h, Zeichenliste.FORM_TEXT)
		assert_array(namen.map(func(e: Zeichenliste.Eintrag) -> String: return e.text)).is_equal(["H%d" % h])
		assert_float(namen[0].abdeckung).is_equal(0.0)


# Ende ist nur die Form `&""` (Hafenwahl.FORM_KEINE). „Wählen“ ohne Startfolge und ohne nicht erschlossene Häfen beginnt
# eine Hafenwahl (Review vor dem Push 2026-12-22, Befund a; Story 012).
func test_waehlen_ohne_folge_und_ohne_hohl_beginnt_die_hafenwahl() -> void:
	var karte: Karte = _karte()
	karte.hafenwahl(PackedInt64Array(), &"waehlen", PackedInt64Array())
	_bilder(karte, 6)
	assert_str(String(karte.abdeckung().art)).is_equal("hafenwahl")
	karte.hafenwahl(PackedInt64Array())
	_bilder(karte, 6)
	assert_str(String(karte.abdeckung().art)).is_equal("hafenwahl")
	karte.hafenwahl(PackedInt64Array(), &"")
	_bilder(karte, 6)
	assert_str(String(karte.abdeckung().art)).is_empty()


func test_hafenwahl_treffer_wie_regel_15_und_ende_in_200_ms() -> void:
	var karte: Karte = _karte()
	karte.hafenwahl(PackedInt64Array(), &"waehlen", PackedInt64Array([DAKAR]))
	_bilder(karte, 6)
	assert_str(String(karte.abdeckung().art)).is_equal("hafenwahl")
	var erg: KarteTreffer.Ergebnis = karte.treffer_bewerten(karte.bild().transform.nach_bild(Vector2(150, 250)))
	assert_array([String(erg.art), Array(erg.kennungen)]).is_equal(["hafen", [ROTTERDAM]])
	karte.hafenwahl(PackedInt64Array(), &"")
	_bilder(karte, 3)
	assert_str(String(karte.abdeckung().art)).is_equal("hafenwahl")
	_bilder(karte, 3)
	assert_str(String(karte.abdeckung().art)).is_empty()


func test_linienfilter_wie_fokus_und_ende_in_200_ms() -> void:
	var karte: Karte = _karte()
	karte.linienfilter(L_HR)
	_bilder(karte, 6)
	assert_int(karte.abdeckung().filter_linie).is_equal(L_HR)
	assert_float(_abd(karte, Zeichenliste.EBENE_EIGENE_ROUTEN, L_HR)).is_equal(0.0)
	assert_float(_abd(karte, Zeichenliste.EBENE_HAFEN, HAMBURG)).is_equal(0.0)
	assert_float(_abd(karte, Zeichenliste.EBENE_HAFEN, ROTTERDAM)).is_equal(0.0)
	assert_float(_abd(karte, Zeichenliste.EBENE_FAHRENDE_EIGENE, SCHIFF, Zeichenliste.FORM_RUMPF)).is_equal(0.0)
	assert_float(_abd(karte, Zeichenliste.EBENE_HAFEN, DAKAR)).is_equal_approx(0.7, TOL)
	assert_float(_abd(karte, Zeichenliste.EBENE_EIGENE_ROUTEN, L_RD)).is_equal_approx(0.7, TOL)
	assert_bool(karte.abdeckung().frei_fracht.has(HAMBURG) and karte.abdeckung().frei_fracht.has(ROTTERDAM)).is_true()
	karte.linienfilter(-1)
	_bilder(karte, 3)
	assert_float(_abd(karte, Zeichenliste.EBENE_EIGENE_ROUTEN, L_RD)).is_between(0.05, 0.65)
	_bilder(karte, 3)
	assert_str(String(karte.abdeckung().art)).is_empty()
	assert_float(_abd(karte, Zeichenliste.EBENE_EIGENE_ROUTEN, L_RD)).is_equal(0.0)


func test_reduzierte_bewegung_schlussbild_sofort() -> void:
	_reduziert = true
	var karte: Karte = _karte()
	karte.hafenauswahl(ROTTERDAM)
	_bilder(karte, 1)
	assert_float(_abd(karte, Zeichenliste.EBENE_HAFEN, HAMBURG)).is_equal_approx(0.7, TOL)
	karte.hafenauswahl(-1)
	_bilder(karte, 1)
	assert_str(String(karte.abdeckung().art)).is_empty()


# EO ruft seit 9d24b265 `fokus([[kennung, ort]])` mit dem Treffer-Paar als untypisiertes Array.
func test_fokus_mit_paar_als_array_stellt_hafen_frei() -> void:
	var karte: Karte = _karte()
	karte.fokus([[ROTTERDAM, Karte.BRENNPUNKT_ORT_HAFEN]])
	_bilder(karte, 6)
	assert_bool(karte.abdeckung().frei_haefen.has(ROTTERDAM)).is_true()
	assert_float(_abd(karte, Zeichenliste.EBENE_HAFEN, ROTTERDAM)).is_equal(0.0)
	assert_float(_abd(karte, Zeichenliste.EBENE_HAFEN, HAMBURG)).is_equal_approx(0.7, TOL)


func test_fokus_mit_paar_ort_linie_stellt_linie_und_ihre_haefen_frei() -> void:
	var karte: Karte = _karte()
	karte.fokus([[L_HR, Karte.BRENNPUNKT_ORT_LINIE]])
	_bilder(karte, 6)
	assert_bool(karte.abdeckung().frei_linien.has(L_HR)).is_true()
	assert_bool(karte.abdeckung().frei_haefen.has(L_HR)).is_false()
	assert_float(_abd(karte, Zeichenliste.EBENE_EIGENE_ROUTEN, L_HR)).is_equal(0.0)
	assert_float(_abd(karte, Zeichenliste.EBENE_HAFEN, HAMBURG)).is_equal(0.0)
	assert_float(_abd(karte, Zeichenliste.EBENE_HAFEN, DAKAR)).is_equal_approx(0.7, TOL)


# Ende der Hafenwahl, wie die EO es seit 9d24b265 ruft.
func test_hafenwahl_ende_mit_leerer_form_beendet_die_hafenwahl() -> void:
	var karte: Karte = _karte()
	karte.hafenwahl(PackedInt64Array([HAMBURG, ROTTERDAM]))
	_bilder(karte, 6)
	assert_str(String(karte.abdeckung().art)).is_equal(String(KarteAbdeckung.ART_HAFENWAHL))
	karte.hafenwahl(PackedInt64Array(), &"")
	_bilder(karte, 6)
	assert_str(String(karte.abdeckung().art)).is_equal(String(KarteAbdeckung.ART_KEINE))
