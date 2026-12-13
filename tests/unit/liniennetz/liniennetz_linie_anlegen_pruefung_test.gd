## Prüft die Prüfkette von `linie_anlegen` (Liniennetz Story 006, AC-5, AC-37 Zeilen `linie_anlegen`,
## ADR-0005 §4, TR-liniennetz-004).
extends GdUnitTestSuite

const R1_PFAD: String = "res://tests/fixtures/liniennetz-und-takt/regeldaten_r1.json"
const SPIELER: int = 1
const ANDERER: int = 2


func _pruefung(ohne_hafen: int = 0) -> LinieAnlegenPruefung:
	var wurzel: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(R1_PFAD))
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.aus_abschnitt(wurzel["liniennetz"])
	assert_bool(p.ok()).is_true()
	return LinieAnlegenPruefung.new(p.regeldaten, _welt(ohne_hafen))


func _welt(_ohne: int) -> WeltLeser:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = (daten["haefen"] as Array).duplicate()
	for i: int in [5, 6]:
		haefen.append({"id": str(i), "name_key": "hafen.t%d" % i, "region_id": "1", "start_kais": "1"})
	daten["haefen"] = haefen
	return WeltLeser.aus_abschnitt(daten)


func _ids(werte: Array) -> Array[int]:
	var ergebnis: Array[int] = []
	for w: int in werte:
		ergebnis.append(w)
	return ergebnis


func _zustand_mit(besitzer: int, folge: Array[int], anzahl: int = 1) -> LiniennetzZustand:
	var z: LiniennetzZustand = LiniennetzZustand.new()
	for i: int in anzahl:
		z.setzen(Linie.new(100 + i, besitzer, folge, 0))
	return z


func _zwoelf(besitzer: int) -> LiniennetzZustand:
	var z: LiniennetzZustand = LiniennetzZustand.new()
	for i: int in 12:
		z.setzen(Linie.new(100 + i, besitzer, _ids([5, 6]), 0))
	return z


func test_ac37_haefen_zahl() -> void:
	var p: LinieAnlegenPruefung = _pruefung()
	var z: LiniennetzZustand = LiniennetzZustand.new()
	assert_str(p.pruefen(z, SPIELER, _ids([1]), 0)).is_equal("haefen_zahl")
	assert_str(p.pruefen(z, SPIELER, _ids([1, 2, 3, 4, 5]), 0)).is_equal("haefen_zahl")


func test_ac37_hafen_unbekannt() -> void:
	assert_str(_pruefung().pruefen(LiniennetzZustand.new(), SPIELER, _ids([1, 99]), 0)).is_equal("hafen_unbekannt")


func test_ac37_hafen_doppelt() -> void:
	assert_str(_pruefung().pruefen(LiniennetzZustand.new(), SPIELER, _ids([1, 2, 1]), 0)).is_equal("hafen_doppelt")


func test_ac37_linie_doppelt_auch_umgekehrt() -> void:
	var p: LinieAnlegenPruefung = _pruefung()
	var z: LiniennetzZustand = _zustand_mit(SPIELER, _ids([1, 2]))
	assert_str(p.pruefen(z, SPIELER, _ids([1, 2]), 0)).is_equal("linie_doppelt")
	assert_str(p.pruefen(z, SPIELER, _ids([2, 1]), 0)).is_equal("linie_doppelt")


func test_ac37_linien_max() -> void:
	assert_str(_pruefung().pruefen(_zwoelf(SPIELER), SPIELER, _ids([1, 2]), 0)).is_equal("linien_max")


func test_ac37_takt_ungueltig() -> void:
	var p: LinieAnlegenPruefung = _pruefung()
	var z: LiniennetzZustand = LiniennetzZustand.new()
	assert_str(p.pruefen(z, SPIELER, _ids([1, 2]), 4)).is_equal("takt_ungueltig")
	assert_str(p.pruefen(z, SPIELER, _ids([1, 2]), -1)).is_equal("takt_ungueltig")


func test_gueltige_eingabe_besteht() -> void:
	assert_str(_pruefung().pruefen(LiniennetzZustand.new(), SPIELER, _ids([1, 2, 3]), 3)).is_equal("")


# Je benachbartes Paar der Tabelle ein Fall mit zwei Verstößen: der frühere Grund gilt.
func test_zwei_verstoesse_frueherer_grund_gewinnt() -> void:
	var p: LinieAnlegenPruefung = _pruefung()
	var doppelt: LiniennetzZustand = _zustand_mit(SPIELER, _ids([1, 2]))
	# haefen_zahl vor hafen_unbekannt
	assert_str(p.pruefen(LiniennetzZustand.new(), SPIELER, _ids([99]), 0)).is_equal("haefen_zahl")
	# hafen_unbekannt vor hafen_doppelt
	assert_str(p.pruefen(LiniennetzZustand.new(), SPIELER, _ids([99, 1, 1]), 0)).is_equal("hafen_unbekannt")
	# hafen_doppelt vor linie_doppelt: [1,1] kann keine Linie sein, daher mit gebauter Linie [1,1]
	var z: LiniennetzZustand = _zustand_mit(SPIELER, _ids([1, 1]))
	assert_str(p.pruefen(z, SPIELER, _ids([1, 1]), 0)).is_equal("hafen_doppelt")
	# linie_doppelt vor linien_max
	var voll: LiniennetzZustand = _zwoelf(SPIELER)
	assert_str(p.pruefen(voll, SPIELER, _ids([5, 6]), 0)).is_equal("linie_doppelt")
	# linien_max vor takt_ungueltig
	assert_str(p.pruefen(voll, SPIELER, _ids([1, 2]), 9)).is_equal("linien_max")
	assert_str(p.pruefen(doppelt, SPIELER, _ids([1, 2]), 9)).is_equal("linie_doppelt")


func test_ac5_besitzer_getrennt_und_laengere_folge() -> void:
	var p: LinieAnlegenPruefung = _pruefung()
	var z: LiniennetzZustand = _zustand_mit(SPIELER, _ids([1, 2]))
	assert_str(p.pruefen(z, SPIELER, _ids([1, 2, 3]), 0)).is_equal("")
	assert_str(p.pruefen(z, ANDERER, _ids([1, 2]), 0)).is_equal("")


func test_ac5_aufgeloeste_linie_zaehlt_nicht() -> void:
	var p: LinieAnlegenPruefung = _pruefung()
	var z: LiniennetzZustand = _zwoelf(SPIELER)
	z.linie(100).status = Linie.Status.AUFGELOEST
	assert_str(p.pruefen(z, SPIELER, _ids([1, 2]), 0)).is_equal("")
	# aufgelöste Linie zählt auch nicht als Doppel
	assert_str(p.pruefen(z, SPIELER, _ids([5, 6]), 0)).is_equal("linie_doppelt")
	var einzeln: LiniennetzZustand = _zustand_mit(SPIELER, _ids([1, 2]))
	einzeln.linie(100).status = Linie.Status.AUFGELOEST
	assert_str(p.pruefen(einzeln, SPIELER, _ids([1, 2]), 0)).is_equal("")


func test_pruefung_aendert_zustand_nicht() -> void:
	var p: LinieAnlegenPruefung = _pruefung()
	var z: LiniennetzZustand = _zwoelf(SPIELER)
	var vorher: String = var_to_str([z.anzahl(), z.quellen(), z.linie(100).haefen, z.linie(100).status])
	for folge: Array in [[1], [1, 99], [1, 2, 1], [5, 6], [1, 2]]:
		p.pruefen(z, SPIELER, _ids(folge), 4)
	var nachher: String = var_to_str([z.anzahl(), z.quellen(), z.linie(100).haefen, z.linie(100).status])
	assert_str(nachher).is_equal(vorher)
