## Prüft die Ladepipeline, Schritte 1 bis 3 (Spielstand-Story 010; ADR-0002 §9; Spielstand
## AC-22, AC-37, AC-45) gegen den FakeAdapter mit Stub-Systemen und Stub-Pruefer.
extends GdUnitTestSuite


class StubPruefer extends RegeldatenPruefer:
	var gueltig: bool = true
	var aufrufe: int = 0

	func klasse_a_gueltig() -> bool:
		aufrufe += 1
		return gueltig


class ZaehlQuelle extends EigenabschnittQuelle:
	var aufrufe: int = 0

	func schluessel() -> StringName:
		return &"einstieg"

	func version() -> int:
		return 1

	func wert_lesen() -> Variant:
		aufrufe += 1
		return null

	func migrieren(_von: int, w: Variant) -> Variant:
		aufrufe += 1
		return w

	func leer() -> Variant:
		aufrufe += 1
		return null

	func neue_welt_wert() -> Variant:
		aufrufe += 1
		return null

	func laden(_w: Variant) -> void:
		aufrufe += 1


var _adapter: FakeAdapter
var _pruefer: StubPruefer
var _quelle: ZaehlQuelle
var _spielstand: Spielstand
var _schreib_id: int = 1000


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_pruefer = StubPruefer.new()
	_quelle = ZaehlQuelle.new()
	_spielstand = Spielstand.new()
	_spielstand.eigenabschnitt_anmelden(_quelle)
	_schreib_id = 1000


func _platz(nummer: int, generation: int) -> PackedByteArray:
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	kopf.sicherungsnummer = nummer
	kopf.generation = generation
	var abschnitte: Dictionary = {"x": PlatzFormat.Abschnitt.new(1, {"a": nummer})}
	return PlatzFormat.bauen(kopf, abschnitte, StFixture.uhr()).bytes


func _ablegen(name: String, bytes: PackedByteArray, plan: FakeAdapter.Fehlerplan = null) -> void:
	_schreib_id += 1
	if plan != null:
		_adapter.plan_setzen(_schreib_id, plan)
	_adapter.schreiben(_schreib_id, AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer(), bytes, 0)


func _laden() -> LadePipeline.Ergebnis:
	var pipeline: LadePipeline = _spielstand.lade_pipeline_bauen(_adapter, _pruefer)
	pipeline.starten()
	return pipeline.ergebnis()


func _ordnung(art: StringName) -> Array[int]:
	var indizes: Array[int] = []
	var p: Array[FakeAdapter.ProtokollEintrag] = _adapter.protokoll()
	for i: int in p.size():
		if p[i].art == art:
			indizes.append(i)
	return indizes


# AC-22: Beanspruchen vor dem ersten Lesen, Systeme unberührt

func test_beanspruchen_steht_im_protokoll_vor_dem_ersten_lesen() -> void:
	# Arrange: falsche Kennung in A, falsche Länge in B
	var falsch: PackedByteArray = _platz(1, 1)
	falsch[0] = 0x58
	_ablegen("A", falsch)
	_ablegen("B", _platz(2, 1).slice(0, 100))
	var geschrieben_vorher: int = _adapter.protokoll().size()

	# Act
	var e: LadePipeline.Ergebnis = _laden()

	# Assert
	var p: Array[FakeAdapter.ProtokollEintrag] = _adapter.protokoll()
	assert_str(p[geschrieben_vorher].art).is_equal(FakeAdapter.ART_BEANSPRUCHEN)
	var lesen: Array[int] = _ordnung(FakeAdapter.ART_LESEN_ALLE)
	assert_int(lesen[0]).is_greater(geschrieben_vorher)
	assert_int(e.status).is_equal(LadePipeline.Status.BESCHAEDIGT)
	assert_int(e.generation).is_equal(1)
	assert_int(_quelle.aufrufe).is_equal(0)


func test_ungueltige_regeldaten_beenden_ohne_beanspruchen_und_ohne_schreiben() -> void:
	# Arrange
	_pruefer.gueltig = false
	var vorher: int = _adapter.protokoll().size()

	# Act
	var e: LadePipeline.Ergebnis = _laden()

	# Assert
	assert_int(e.status).is_equal(LadePipeline.Status.REGELDATEN_UNGUELTIG)
	assert_int(_adapter.protokoll().size()).is_equal(vorher)
	assert_int(_adapter.schreibvorgaenge()).is_equal(0)


func test_pruefer_laeuft_vor_dem_ersten_adapterauftrag() -> void:
	_laden()
	assert_int(_pruefer.aufrufe).is_equal(1)
	assert_str(_adapter.protokoll()[0].art).is_equal(FakeAdapter.ART_BEANSPRUCHEN)


func test_leerer_speicher_ergibt_leer_mit_generation_1_und_ohne_klein_eintraege() -> void:
	var e: LadePipeline.Ergebnis = _laden()
	assert_int(e.status).is_equal(LadePipeline.Status.LEER)
	assert_int(e.generation).is_equal(1)
	assert_int(e.zuletzt_aktiv).is_equal(-1)
	assert_int(e.zielzeit).is_equal(-1)
	assert_int(e.marke_generation).is_equal(-1)


func test_fehlgeschlagenes_beanspruchen_meldet_den_adapterwert_und_liest_nichts() -> void:
	# Arrange
	_adapter = FakeAdapter.ohne_datenbank()

	# Act
	var e: LadePipeline.Ergebnis = _laden()

	# Assert
	assert_int(e.status).is_equal(LadePipeline.Status.BEANSPRUCHEN_GESCHEITERT)
	assert_str(e.adapter_ergebnis).is_equal("gescheitert")


func test_fertig_signal_kommt_genau_einmal() -> void:
	# Arrange
	var pipeline: LadePipeline = _spielstand.lade_pipeline_bauen(_adapter, _pruefer)
	var zaehler: Array[int] = [0]
	pipeline.fertig.connect(func(_e: LadePipeline.Ergebnis) -> void: zaehler[0] += 1)

	# Act
	pipeline.starten()
	pipeline.starten()

	# Assert
	assert_int(zaehler[0]).is_equal(1)


# AC-45: Platzwahl

func test_gleiche_nummer_hoehere_generation_gewinnt() -> void:
	_ablegen("A", _platz(4, 5))
	_ablegen("B", _platz(4, 6))
	var e: LadePipeline.Ergebnis = _laden()
	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_str(e.platz.name).is_equal("B")
	assert_int(e.platz.generation).is_equal(6)


func test_gleiche_nummer_gleiche_generation_gilt_platz_a() -> void:
	_ablegen("B", _platz(4, 5))
	_ablegen("A", _platz(4, 5))
	assert_str(_laden().platz.name).is_equal("A")


func test_hoechste_sicherungsnummer_schlaegt_hoehere_generation() -> void:
	_ablegen("A", _platz(9, 1))
	_ablegen("B", _platz(8, 7))
	assert_str(_laden().platz.name).is_equal("A")


func test_einziger_gueltiger_platz_gilt() -> void:
	_ablegen("B", _platz(3, 1))
	var e: LadePipeline.Ergebnis = _laden()
	assert_str(e.platz.name).is_equal("B")
	assert_int(e.platz.sicherungsnummer).is_equal(3)


func test_zuletzt_aktiv_und_zielzeit_kommen_aus_klein() -> void:
	# Arrange
	_adapter.schreiben(2000, AdapterFormat.STORE_KLEIN, "zuletzt_aktiv".to_utf8_buffer(),
			AdapterFormat.int_zu_bytes(777), 0)
	_adapter.schreiben(2001, AdapterFormat.STORE_KLEIN, "zielzeit".to_utf8_buffer(),
			AdapterFormat.int_zu_bytes(888), 0)
	# Act
	var e: LadePipeline.Ergebnis = _laden()
	# Assert
	assert_int(e.zuletzt_aktiv).is_equal(777)
	assert_int(e.zielzeit).is_equal(888)


# Prüfung eines Platzes

func test_pruefung_lehnt_falsche_formatversion_und_falsche_summe_ab() -> void:
	var neu: PackedByteArray = _platz(1, 1)
	var summe_falsch: PackedByteArray = neu.duplicate()
	summe_falsch[PlatzFormat.KOPF_BYTES + 2] ^= 0xFF
	assert_object(LadePipeline.platz_pruefen(&"A", neu)).is_not_null()
	assert_object(LadePipeline.platz_pruefen(&"A", summe_falsch)).is_null()
	var version_neu: PackedByteArray = neu.duplicate()
	version_neu.encode_s64(4, PlatzFormat.FORMAT_VERSION + 1)
	assert_object(LadePipeline.platz_pruefen(&"A", version_neu)).is_null()
	assert_object(LadePipeline.platz_pruefen(&"A", PackedByteArray())).is_null()


# AC-37: abgebrochenes und halbes Schreiben

func test_abgebrochenes_schreiben_laesst_den_anderen_platz_gelten() -> void:
	# Arrange: A (Nummer 5) gültig; B hatte Nummer 4, der Versuch Nummer 6 bricht ab
	_ablegen("A", _platz(5, 1))
	_ablegen("B", _platz(4, 1))
	_ablegen("B", _platz(6, 1), FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONABORT))

	# Act
	var e: LadePipeline.Ergebnis = _laden()

	# Assert
	assert_str(e.platz.name).is_equal("A")
	assert_int(e.platz.sicherungsnummer).is_equal(5)


func test_halb_geschriebener_platz_faellt_durch_und_der_andere_gilt() -> void:
	# Arrange: B hatte Nummer 4; der Versuch mit Nummer 6 landet nur zur Hälfte
	_ablegen("A", _platz(5, 1))
	_ablegen("B", _platz(4, 1))
	_ablegen("B", _platz(6, 1), FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.HALB))
	assert_object(LadePipeline.platz_pruefen(&"B",
			_adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "B".to_utf8_buffer()))).is_null()

	# Act
	var e: LadePipeline.Ergebnis = _laden()

	# Assert
	assert_str(e.platz.name).is_equal("A")
