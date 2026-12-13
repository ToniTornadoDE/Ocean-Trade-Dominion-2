## Prüft das Journal (Spielstand-Story 013; Spielstand AC-09, AC-20; ADR-0002 §2, §6, §11;
## Befund K1) gegen den FakeAdapter. Dazu die Festlegung der Auftrags-ID (Review Story 012).
extends GdUnitTestSuite

const FRIST_MS: int = 5000
const GENERATION: int = 3

var _adapter: FakeAdapter
var _spielstand: Spielstand
var _schreiber: PlatzSchreiber
var _journal: Journal


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_schreiber = _spielstand.platz_schreiber_bauen(_adapter, StFixture.uhr(), FRIST_MS, GENERATION,
			SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	_journal = _spielstand.journal_bauen(_adapter, GENERATION, SicherungRegeln.UNGUELTIG,
			SicherungRegeln.UNGUELTIG)


func _abschnitte() -> Dictionary:
	return {"x": PlatzFormat.Abschnitt.new(1, {"a": 1})}


func _anhaengen(von: int, bis: int) -> void:
	for i: int in range(von, bis):
		_journal.anhaengen(i, JournalFixture.kommando(i))


func _im_store(log_index: int) -> bool:
	return _adapter.hat_schluessel(AdapterFormat.STORE_JOURNAL,
			AdapterFormat.journal_schluessel(log_index, GENERATION))


func _platz_schreiben(log_ende: int) -> int:
	return _schreiber.schreiben(_abschnitte(), PlatzKopf.new(), log_ende)


# AC-09: log_beginn

func test_log_beginn_mit_zwischenstaenden_und_auftrag() -> void:
	# Arrange
	var log: Array = JournalFixture.log_bauen(130)
	var z: Array[int] = [40, 95]
	var a: Array[int] = [95]

	# Act
	var beginn: int = Journal.log_beginn(false, 130, z, a)

	# Assert
	assert_int(beginn).is_equal(40)
	assert_int(Journal.log_ab(log, beginn).size()).is_equal(90)


func test_log_beginn_ohne_zwischenstand_und_auftrag() -> void:
	# Act
	var beginn: int = Journal.log_beginn(false, 130, [] as Array[int], [] as Array[int])

	# Assert
	assert_int(beginn).is_equal(130)
	assert_int(Journal.log_ab(JournalFixture.log_bauen(130), beginn).size()).is_equal(0)


func test_log_beginn_mit_log_voll_ist_null() -> void:
	# Act
	var beginn: int = Journal.log_beginn(true, 130, [40, 95] as Array[int], [95] as Array[int])

	# Assert
	assert_int(beginn).is_equal(0)
	assert_int(Journal.log_ab(JournalFixture.log_bauen(130), beginn).size()).is_equal(130)


func test_pruefsumme_des_stubzustands_ist_in_allen_drei_faellen_gleich() -> void:
	# Arrange: der Zustand am Log-Ende; dazu der Zustand am log_beginn plus das gekürzte Log
	var log: Array = JournalFixture.log_bauen(130)
	var voll: int = JournalFixture.pruefsumme(JournalFixture.zustand(130))
	var faelle: Array[int] = [
		Journal.log_beginn(false, 130, [40, 95] as Array[int], [95] as Array[int]),
		Journal.log_beginn(false, 130, [] as Array[int], [] as Array[int]),
		Journal.log_beginn(true, 130, [40, 95] as Array[int], [95] as Array[int]),
	]

	# Act / Assert
	for beginn: int in faelle:
		var start: Dictionary = JournalFixture.zustand(beginn)
		var neu: Dictionary = JournalFixture.zustand_weiter(start, Journal.log_ab(log, beginn))
		assert_int(JournalFixture.pruefsumme(neu)).is_equal(voll)


# AC-20: Kürzen erst nach zwei Bestätigungen

func test_scheitert_der_zweite_platz_bleiben_alle_eintraege() -> void:
	# Arrange
	_anhaengen(0, 5)
	_platz_schreiben(5)  # erster Platz bestätigt
	_adapter.plan_setzen(_schreiber.naechste_auftrag_id(),
			FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONERROR))

	# Act
	_platz_schreiben(5)  # zweiter scheitert

	# Assert
	assert_int(_journal.gekuerzt_bis()).is_equal(0)
	for i: int in 5:
		assert_bool(_im_store(i)).is_true()


func test_nach_zwei_bestaetigungen_fehlen_die_eintraege_bis_zum_log_ende() -> void:
	# Arrange: Eintrag 5 liegt hinter dem Log-Ende der Plätze
	_anhaengen(0, 6)
	_platz_schreiben(5)
	assert_bool(_im_store(0)).is_true()

	# Act
	_platz_schreiben(5)

	# Assert
	for i: int in 5:
		assert_bool(_im_store(i)).is_false()
	assert_bool(_im_store(5)).is_true()
	assert_int(_journal.gekuerzt_bis()).is_equal(5)
	assert_int(_journal.eintraege_zahl()).is_equal(1)


func test_gescheitertes_kuerzen_wird_beim_naechsten_platz_wiederholt() -> void:
	# Arrange
	_anhaengen(0, 3)
	_platz_schreiben(3)
	_adapter.plan_setzen(_schreiber.naechste_auftrag_id() + 1,
			FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONERROR))
	_platz_schreiben(3)  # Platz ok, Kürzen scheitert
	assert_int(_journal.gekuerzt_bis()).is_equal(0)
	assert_bool(_im_store(0)).is_true()

	# Act
	_platz_schreiben(3)

	# Assert
	assert_int(_journal.gekuerzt_bis()).is_equal(3)
	assert_bool(_im_store(0)).is_false()


func test_ungueltiger_platz_haelt_das_kuerzen_zurueck() -> void:
	# Arrange / Act: nur ein Platz bestätigt (Platz A), Platz B bleibt UNGUELTIG
	_anhaengen(0, 3)
	_platz_schreiben(3)

	# Assert
	assert_int(_journal.platz_ende(0)).is_equal(3)
	assert_int(_journal.platz_ende(1)).is_equal(SicherungRegeln.UNGUELTIG)
	assert_int(_journal.gekuerzt_bis()).is_equal(0)


# Kommandoart als Name (Befund K1)

func test_eintrag_traegt_die_kommandoart_als_text() -> void:
	# Arrange
	var k: Kommando = JournalFixture.kommando(0)
	assert_str(String(k.art)).is_equal("takt_setzen")

	# Act
	var bytes: PackedByteArray = Journal.eintrag_bauen(7, GENERATION, k)
	var gelesen: Journal.Eintrag = Journal.eintrag_lesen(bytes)

	# Assert
	assert_bool(gelesen.ok).is_true()
	assert_int(gelesen.log_index).is_equal(7)
	assert_int(gelesen.generation).is_equal(GENERATION)
	var art: Variant = (gelesen.kommando as Dictionary)["art"]
	assert_bool(art is String).is_true()
	assert_str(art as String).is_equal("takt_setzen")


func test_eintrag_im_store_traegt_text_und_log_traegt_text() -> void:
	# Act
	_anhaengen(0, 3)

	# Assert
	var wert: PackedByteArray = _adapter.wert_lesen(AdapterFormat.STORE_JOURNAL,
			AdapterFormat.journal_schluessel(1, GENERATION))
	var gelesen: Journal.Eintrag = Journal.eintrag_lesen(wert)
	assert_bool(gelesen.ok).is_true()
	assert_str((gelesen.kommando as Dictionary)["art"] as String).is_equal("linie_kaufen")
	for k: Kommando in JournalFixture.log_bauen(6):
		assert_bool(typeof(k.art) == TYPE_STRING_NAME).is_true()


func test_beschaedigter_eintrag_wird_nicht_gelesen() -> void:
	# Arrange
	var bytes: PackedByteArray = Journal.eintrag_bauen(0, GENERATION, JournalFixture.kommando(0))
	bytes[bytes.size() - 1] = bytes[bytes.size() - 1] ^ 0xFF

	# Act / Assert
	assert_bool(Journal.eintrag_lesen(bytes).ok).is_false()


# Anhängen, eintrag_offen, Grenze

func test_eintrag_offen_gilt_bis_zur_bestaetigung() -> void:
	# Arrange
	var id: int = _schreiber.naechste_auftrag_id()
	_adapter.plan_setzen(id, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SCHWEIGEN))

	# Act
	_journal.anhaengen(0, JournalFixture.kommando(0))

	# Assert: solange offen, beginnt kein Platzschreiben (Regel 8)
	assert_bool(_schreiber.eintrag_offen).is_true()
	assert_int(_platz_schreiben(1)).is_equal(-1)
	_adapter.schweigen_beenden(id, true)
	assert_bool(_schreiber.eintrag_offen).is_false()
	assert_int(_journal.eintraege_zahl()).is_equal(1)


func test_nicht_kodierbares_kommando_scheitert_ohne_transaktion() -> void:
	# Arrange
	var k: Kommando = JournalFixture.kommando(0)
	k.nutzdaten = {"wert": 1.5}
	var ergebnisse: Array[StringName] = []
	_journal.angehaengt.connect(func(_id: int, _i: int, e: StringName) -> void: ergebnisse.append(e))

	# Act
	_journal.anhaengen(0, k)

	# Assert
	assert_array(ergebnisse).is_equal([&"gescheitert"])
	assert_int(_adapter.protokoll().size()).is_equal(0)
	assert_bool(_journal.eintrag_offen()).is_false()


func test_ueber_der_grenze_zaehlt_und_protokolliert_aber_lehnt_nie_ab() -> void:
	# Arrange
	var journal: Journal = _spielstand.journal_bauen(_adapter, GENERATION,
			SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG, 3)

	# Act
	for i: int in 5:
		assert_int(journal.anhaengen(i, JournalFixture.kommando(i))).is_greater(0)

	# Assert
	assert_int(journal.eintraege_zahl()).is_equal(5)
	assert_bool(journal.ueber_grenze()).is_true()
	assert_int(journal.protokoll().size()).is_equal(1)
	assert_bool(_im_store(4)).is_true()


# Auftrags-ID des Platzschreibers

func test_auftrags_id_beginnt_bei_eins_und_wird_von_allen_schreibern_geteilt() -> void:
	# Arrange / Act
	var neu: Spielstand = Spielstand.new()
	var id_eintrag: int = neu.journal_bauen(_adapter, GENERATION, -1, -1).anhaengen(
			0, JournalFixture.kommando(0))
	var schreiber: PlatzSchreiber = neu.platz_schreiber_bauen(_adapter, StFixture.uhr(), FRIST_MS,
			GENERATION, -1, -1)
	var id_platz: int = schreiber.schreiben(_abschnitte(), PlatzKopf.new())

	# Assert
	assert_int(id_eintrag).is_equal(1)
	assert_int(id_platz).is_equal(2)


func test_neuer_platzschreiber_setzt_den_zaehler_nicht_zurueck() -> void:
	# Arrange
	_platz_schreiben(0)
	var vorher: int = _spielstand.auftraege().vorschau()

	# Act
	var neu: PlatzSchreiber = _spielstand.platz_schreiber_bauen(_adapter, StFixture.uhr(),
			FRIST_MS, GENERATION, -1, -1)

	# Assert
	assert_int(neu.naechste_auftrag_id()).is_equal(vorher)
	assert_int(vorher).is_greater(1)


# AC-20, Regel 9: gekürzt wird bis min(Log-Ende A, Log-Ende B)

func test_gekuerzt_wird_bis_zum_kleineren_der_beiden_log_enden() -> void:
	# Arrange
	_anhaengen(0, 6)
	_platz_schreiben(5)  # erster Platz: Log-Ende 5, Kürzen wartet auf den zweiten

	# Act
	_platz_schreiben(3)  # zweiter Platz: Log-Ende 3

	# Assert: min(5, 3) = 3, nicht 5
	assert_int(_journal.gekuerzt_bis()).is_equal(3)
	for i: int in 3:
		assert_bool(_im_store(i)).is_false()
	for i: int in range(3, 6):
		assert_bool(_im_store(i)).is_true()


func test_grenze_von_loeschen_bis_nimmt_jede_generation_unter_dem_ziel_und_keine_darueber() -> void:
	# Arrange: ein Eintrag mit größter Generation unter dem Ziel, einer mit Generation 0 darauf
	var unter: PackedByteArray = AdapterFormat.journal_schluessel(2, Journal.GENERATION_MAX)
	var auf: PackedByteArray = AdapterFormat.journal_schluessel(3, 0)
	_adapter.schreiben(900, AdapterFormat.STORE_JOURNAL, unter, PackedByteArray([1]), GENERATION)
	_adapter.schreiben(901, AdapterFormat.STORE_JOURNAL, auf, PackedByteArray([1]), GENERATION)
	_platz_schreiben(3)

	# Act
	_platz_schreiben(3)

	# Assert: Schlüssel (ziel-1, 2^63-1) liegt noch im Bereich, (ziel, 0) nicht
	assert_int(Journal.GENERATION_MAX).is_equal(9223372036854775807)
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_JOURNAL, unter)).is_false()
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_JOURNAL, auf)).is_true()


# ADR-0002 §2, V5: Schlüssel Big Endian, Eintragswert Little Endian

func test_schluessel_ist_big_endian_und_wert_ist_little_endian() -> void:
	# Act
	var schluessel: PackedByteArray = AdapterFormat.journal_schluessel(0x0102, 0x0304)
	var wert: PackedByteArray = Journal.eintrag_bauen(0x0102, 0x0304, JournalFixture.kommando(0))

	# Assert
	assert_array(schluessel).is_equal(PackedByteArray(
			[0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 3, 4]))
	assert_array(wert.slice(0, 16)).is_equal(PackedByteArray(
			[2, 1, 0, 0, 0, 0, 0, 0, 4, 3, 0, 0, 0, 0, 0, 0]))
	assert_int(wert.decode_s64(16)).is_equal(wert.size() - Journal.KOPF_BYTES)
