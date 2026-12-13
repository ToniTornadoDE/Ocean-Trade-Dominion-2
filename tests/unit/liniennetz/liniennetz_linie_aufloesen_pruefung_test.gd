## Prüft die Prüfkette von `linie_aufloesen` (Liniennetz Story 009, AC-37 Zeilen `linie_aufloesen`,
## ADR-0005 §4, TR-liniennetz-004).
extends GdUnitTestSuite

const SPIELER: int = 1
const ANDERER: int = 2
const QUELLE: int = 100


func _pruefung() -> LinieAufloesenPruefung:
	return LinieAufloesenPruefung.new()


func _zustand(status: Linie.Status = Linie.Status.AKTIV) -> LiniennetzZustand:
	var z: LiniennetzZustand = LiniennetzZustand.new()
	var haefen: Array[int] = [1, 2]
	var linie: Linie = Linie.new(QUELLE, SPIELER, haefen, 2)
	linie.status = status
	z.setzen(linie)
	return z


func test_ac37_gueltig() -> void:
	assert_str(_pruefung().pruefen(_zustand(), SPIELER, QUELLE)).is_equal("")


func test_ac37_linie_unbekannt() -> void:
	assert_str(_pruefung().pruefen(_zustand(), SPIELER, 999)).is_equal("linie_unbekannt")
	assert_str(_pruefung().pruefen(LiniennetzZustand.new(), SPIELER, QUELLE)).is_equal("linie_unbekannt")


func test_ac37_nicht_besitzer() -> void:
	assert_str(_pruefung().pruefen(_zustand(), ANDERER, QUELLE)).is_equal("nicht_besitzer")


func test_ac37_linie_aufgeloest() -> void:
	var z: LiniennetzZustand = _zustand(Linie.Status.AUFGELOEST)
	assert_str(_pruefung().pruefen(z, SPIELER, QUELLE)).is_equal("linie_aufgeloest")


func test_doppelverstoss_nicht_besitzer_vor_aufgeloest() -> void:
	var z: LiniennetzZustand = _zustand(Linie.Status.AUFGELOEST)
	assert_str(_pruefung().pruefen(z, ANDERER, QUELLE)).is_equal("nicht_besitzer")


func test_doppelverstoss_unbekannt_vor_fremdem_besitzer() -> void:
	assert_str(_pruefung().pruefen(_zustand(), ANDERER, 999)).is_equal("linie_unbekannt")


func test_gruende_reihenfolge() -> void:
	var erwartet: Array[StringName] = [&"linie_unbekannt", &"nicht_besitzer", &"linie_aufgeloest"]
	assert_array(LinieAufloesenPruefung.GRUENDE).is_equal(erwartet)


func test_wartende_schiffe_sind_keine_bedingung() -> void:
	var z: LiniennetzZustand = _zustand()
	var linie: Linie = z.linie(QUELLE)
	linie.zaehler_abfahrt = 5
	assert_str(_pruefung().pruefen(z, SPIELER, QUELLE)).is_equal("")


func test_pruefung_aendert_zustand_nicht() -> void:
	var z: LiniennetzZustand = _zustand()
	var linie: Linie = z.linie(QUELLE)
	var vorher_stufe: int = linie.takt_stufe
	var vorher_zaehler: int = linie.zaehler_abfahrt
	_pruefung().pruefen(z, SPIELER, QUELLE)
	_pruefung().pruefen(z, ANDERER, QUELLE)
	_pruefung().pruefen(z, SPIELER, 999)
	assert_int(z.linien().size()).is_equal(1)
	assert_int(linie.status).is_equal(Linie.Status.AKTIV)
	assert_int(linie.takt_stufe).is_equal(vorher_stufe)
	assert_int(linie.zaehler_abfahrt).is_equal(vorher_zaehler)


func test_pruefung_ruft_fehler_melden_nicht() -> void:
	var quelltext: String = FileAccess.get_file_as_string(
		"res://src/systeme/liniennetz/pruefung/linie_aufloesen_pruefung.gd")
	assert_bool(quelltext.contains("fehler_melden(")).is_false()
	var suche: String = FileAccess.get_file_as_string(
		"res://src/systeme/liniennetz/pruefung/linien_suche.gd")
	assert_bool(suche.contains("fehler_melden(")).is_false()


func test_api_linie_aufloesen_pruefen_ruft_die_kette_ohne_fehler() -> void:
	var regeln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(
			[86400, 43200, 28800, 21600] as Array[int], 4, 12, 6, 250)
	var haus: Liniennetz = Liniennetz.new(
			KernEinstellungen.new(), regeln.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	var fehler: FehlerPort = FehlerPort.new()
	haus.fehler_port_setzen(fehler)
	haus.zustand().setzen(Linie.new(QUELLE, SPIELER, [1, 2] as Array[int], 0))
	assert_bool(haus.api().linie_aufloesen_pruefen(QUELLE, SPIELER).angenommen).is_true()
	assert_str(haus.api().linie_aufloesen_pruefen(QUELLE, ANDERER).grund).is_equal("nicht_besitzer")
	assert_str(haus.api().linie_aufloesen_pruefen(999, SPIELER).grund).is_equal("linie_unbekannt")
	assert_int(fehler.wert()).is_equal(0)
	assert_int(haus.zustand().linie(QUELLE).status).is_equal(Linie.Status.AKTIV)
