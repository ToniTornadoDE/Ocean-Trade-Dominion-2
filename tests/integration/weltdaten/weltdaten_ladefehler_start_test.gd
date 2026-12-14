## Weltdaten Story 023: ungültige Regeldaten stoppen den Start (GDD weltdaten AC-22, AC-27).
## AC-22 läuft über [method Host.starten] mit zwei gefüllten Plätzen im [FakeSpeicher]; AC-27 über dieselbe
## Verdrahtung mit fehlenden und fehlerhaften Darstellungsdaten. Der Screenshot der Meldung ist nicht Teil
## dieser Story (Übertrag an host/009 AC-B1); der Test prüft den Wortlaut als Daten.
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/host/scheiben_werte.json"
const HOST_SZENE: String = "res://src/host/host.tscn"
const MELDUNG: String = "Spieldaten beschädigt. Dein Spielstand ist unberührt. Hilft neu laden nicht, behebt es ein Update."
const UHR_START_S: int = 1_700_000_000
## Region, die es in `M` nicht gibt: Verweis des Hafens 1 geht ins Leere.
const FALSCHE_REGION: String = "99"
## Kennung des Eintrags mit dem Verstoß: Hafen 1.
const VERSTOSS_KENNUNG: String = "1"


func _werte() -> HostScheiben.Werte:
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var b: Dictionary = roh["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	return HostScheiben.Werte.aus_dictionary(d)


func _eingaben(regeldaten_roh: String, darstellung_roh: String, speicher: FakeSpeicher) -> Host.Eingaben:
	var e: Host.Eingaben = Host.Eingaben.new()
	e.regeldaten_roh = regeldaten_roh
	e.darstellung_roh = darstellung_roh
	e.scheiben_werte = _werte()
	e.speicher = speicher
	e.uhr_quelle = func() -> float: return UHR_START_S
	e.tag_quelle = func(_name: StringName) -> bool: return false
	return e


func _host() -> Host:
	return auto_free(load(HOST_SZENE).instantiate())


## Regeldaten `R1_M`, deren Hafen 1 auf eine unbekannte Region verweist; der Abdruck stimmt, der Verstoß ist der Verweis.
func _regeldaten_mit_verstoss() -> String:
	var welt: Dictionary = RegeldatenVarianten.welt_abschnitt(RegeldatenVarianten.R1_M)
	welt.erase("abdruck")
	for h: Dictionary in welt["haefen"] as Array:
		if h["id"] == "1":
			h["region_id"] = FALSCHE_REGION
	return JSON.stringify({"regeldaten_version": "1", "welt": AbdruckHelfer.mit_abdruck(welt)})


## Speicher mit zwei gefüllten Plätzen A und B (Spielzeit 1 und 2).
func _speicher_mit_zwei_plaetzen() -> FakeSpeicher:
	var s: FakeSpeicher = FakeSpeicher.new()
	for nummer: int in [1, 2]:
		var kopf: PlatzKopf = PlatzKopf.new()
		kopf.spielzeit_s = nummer
		s.platz_schreiben({"x": [nummer]}, kopf)
	return s


# AC-22
func test_verstoss_klasse_a_startet_nicht_meldet_wortlaut_und_laesst_plaetze_bytegleich() -> void:
	# Arrange: zwei gefüllte Plätze, Regeldaten mit Verstoß
	var speicher: FakeSpeicher = _speicher_mit_zwei_plaetzen()
	var a_vorher: PackedByteArray = speicher.platz_bytes(&"A")
	var b_vorher: PackedByteArray = speicher.platz_bytes(&"B")
	assert_bool(a_vorher.is_empty() or b_vorher.is_empty()).is_false()
	assert_bool(a_vorher == b_vorher).is_false()
	var aufrufe_vorher: int = speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)
	var host: Host = _host()
	# Act
	var ergebnis: Host.Ergebnis = host.starten(_eingaben(_regeldaten_mit_verstoss(),
			RegeldatenVarianten.darstellung_roh(), speicher))
	# Assert: kein Start, kein Kern, kein Spielstand, wörtliche Meldung
	assert_str(String(ergebnis.fehler)).is_equal(String(Host.FEHLER_DATEN))
	assert_object(ergebnis.kern).is_null()
	assert_object(ergebnis.spielstand).is_null()
	assert_object(ergebnis.befund.regeln).is_null()
	assert_str(ergebnis.meldung).is_equal(MELDUNG)
	assert_str(host.startmeldung()).is_equal(MELDUNG)
	host._process(0.016)
	# Assert: Protokoll trägt Art und Kennung des Verstoßes
	assert_object(ergebnis.verstoss).is_not_null()
	assert_str(String(ergebnis.verstoss.art)).is_equal(String(Verstoss.ART_VERWEIS))
	assert_str(String(ergebnis.verstoss.feld)).is_equal("region_id")
	assert_str(ergebnis.verstoss.kennung).is_equal(VERSTOSS_KENNUNG)
	# Assert: beide Plätze bytegleich, kein Schreibaufruf
	assert_bool(speicher.platz_bytes(&"A") == a_vorher).is_true()
	assert_bool(speicher.platz_bytes(&"B") == b_vorher).is_true()
	assert_int(speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(aufrufe_vorher)
	# Assert: Export bleibt erreichbar. Die Plätze des Fakes sind keine gültigen Spielstände, also bietet der
	# Export den Rohexport `LWRO` an: beide Plätze unverändert hintereinander.
	var export: SpielstandExport = SpielstandExport.new()
	export.platz_merken(&"A", speicher.platz_bytes(&"A"), 0)
	export.platz_merken(&"B", speicher.platz_bytes(&"B"), 0)
	var block: PackedByteArray = export.exportieren()
	assert_array(block.slice(0, 4)).is_equal(Array(SpielstandExport.KENNUNG_ROH))
	var rumpf: PackedByteArray = block.slice(SpielstandExport.KOPF_ROH_BYTES)
	assert_bool(rumpf.slice(0, a_vorher.size()) == a_vorher).is_true()
	assert_bool(rumpf.slice(a_vorher.size(), a_vorher.size() + b_vorher.size()) == b_vorher).is_true()
	assert_bool(speicher.platz_bytes(&"A") == a_vorher).is_true()
	assert_bool(speicher.platz_bytes(&"B") == b_vorher).is_true()


# AC-22 Gegenprobe: dieselben Plätze mit gültigen Regeldaten starten.
func test_gegenprobe_gueltige_regeldaten_starten() -> void:
	var speicher: FakeSpeicher = _speicher_mit_zwei_plaetzen()
	var ergebnis: Host.Ergebnis = _host().starten(_eingaben(RegeldatenVarianten.roh(RegeldatenVarianten.R1_M),
			RegeldatenVarianten.darstellung_roh(), speicher))
	assert_str(String(ergebnis.fehler)).is_empty()
	assert_object(ergebnis.kern).is_not_null()
	assert_str(ergebnis.meldung).is_empty()


## Darstellungsdaten mit einem Bogen außerhalb des Bereichs für das erste Paar.
func _darstellung_fehlerhaft(paar: Vector2i) -> String:
	var d: Dictionary = JSON.parse_string(RegeldatenVarianten.darstellung_roh())
	for z: Dictionary in d["distanzen"] as Array:
		if z["hafen_a"] == str(paar.x) and z["hafen_b"] == str(paar.y):
			var p: Dictionary = {"x": "99999", "y": "10"}
			z["boegen"] = [{"a": p, "k": p, "b": p}]
	return JSON.stringify(d)


func _pruefsumme(ergebnis: Host.Ergebnis) -> int:
	return Pruefsumme.ueber_abschnitte(ergebnis.kern.abschnitte_schreiben()).wert


func _start(darstellung_roh: String) -> Host.Ergebnis:
	return _host().starten(_eingaben(RegeldatenVarianten.roh(RegeldatenVarianten.R1_M), darstellung_roh,
			FakeSpeicher.new()))


# AC-27
func test_fehlende_darstellung_gleiche_pruefsumme_gerade_protokoll_und_start() -> void:
	var mit: Host.Ergebnis = _start(RegeldatenVarianten.darstellung_roh())
	var ohne: Host.Ergebnis = _start("")
	assert_str(String(ohne.fehler)).is_empty()
	assert_object(ohne.kern).is_not_null()
	assert_int(_pruefsumme(ohne)).is_equal(_pruefsumme(mit))
	assert_int(mit.darstellung.protokoll().size()).is_equal(0)
	assert_int(mit.darstellung.darstellungsfehler().size()).is_equal(0)
	var paare: Array[Vector2i] = ohne.befund.regeln.welt.distanz_paare()
	assert_array(ohne.darstellung.darstellungsfehler()).contains_exactly_in_any_order(paare)
	for paar: Vector2i in paare:
		assert_array(ohne.darstellung.boegen(paar.x, paar.y)).is_empty()
	assert_int(ohne.darstellung.protokoll().size()).is_equal(1)
	assert_str(String(ohne.darstellung.protokoll()[0].art)).is_equal(String(Darstellung.ART_FEHLT))


# AC-27
func test_fehlerhafter_bogen_gleiche_pruefsumme_leere_bogenliste_protokoll_und_start() -> void:
	var mit: Host.Ergebnis = _start(RegeldatenVarianten.darstellung_roh())
	var paar: Vector2i = mit.befund.regeln.welt.distanz_paare()[0]
	var kaputt: Host.Ergebnis = _start(_darstellung_fehlerhaft(paar))
	assert_str(String(kaputt.fehler)).is_empty()
	assert_object(kaputt.kern).is_not_null()
	assert_int(_pruefsumme(kaputt)).is_equal(_pruefsumme(mit))
	assert_array(kaputt.darstellung.boegen(paar.x, paar.y)).is_empty()
	assert_array(kaputt.darstellung.darstellungsfehler()).contains_exactly([paar])
	assert_int(kaputt.darstellung.protokoll().size()).is_equal(1)
	var eintrag: Verstoss = kaputt.darstellung.protokoll()[0]
	assert_str(String(eintrag.art)).is_equal(String(Darstellung.ART_FEHLERHAFT))
	assert_str(eintrag.kennung).is_equal("%d:%d" % [paar.x, paar.y])
