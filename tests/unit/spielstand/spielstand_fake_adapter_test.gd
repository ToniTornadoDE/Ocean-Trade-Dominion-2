## Prüft FakeAdapter und die Schnittstelle SpeicherAdapter (Spielstand-Story 004,
## ADR-0002 §2, §4, §14, §18): Stores, Journal-Schlüssel, Beanspruchen, Wächter, Protokoll.
extends GdUnitTestSuite

const KLEIN: StringName = &"klein"
const JOURNAL: StringName = &"journal"
const PLAETZE: StringName = &"plaetze"

var _adapter: FakeAdapter
var _ergebnisse: Array[Array]


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_ergebnisse = []
	_adapter.fertig.connect(
		func(id: int, ergebnis: StringName, daten: PackedByteArray) -> void:
			_ergebnisse.append([id, ergebnis, daten]))


func _letztes() -> Array:
	return _ergebnisse[_ergebnisse.size() - 1]


func _wert(zahl: int) -> PackedByteArray:
	return AdapterFormat.int_zu_bytes(zahl)


func _eintrag(log_index: int, generation: int, inhalt: int) -> void:
	_adapter.schreiben(100 + log_index, JOURNAL,
			AdapterFormat.journal_schluessel(log_index, generation), PackedByteArray([inhalt]), generation)


# AC1: Schnittstelle

func test_adapter_ist_ref_counted_und_ein_speicher_adapter() -> void:
	# Assert — läuft ohne Szenenbaum.
	assert_bool(_adapter is SpeicherAdapter).is_true()
	assert_bool(_adapter is RefCounted).is_true()
	assert_bool(_adapter.is_class("Node")).is_false()


func test_schnittstelle_hat_signal_fertig_und_die_elf_funktionen() -> void:
	# Arrange
	var basis: Script = (_adapter.get_script() as Script).get_base_script()
	var signale: Array[String] = []
	for s: Dictionary in basis.get_script_signal_list():
		signale.append(s["name"] as String)
	var funktionen: Array[String] = []
	for f: Dictionary in basis.get_script_method_list():
		funktionen.append(f["name"] as String)

	# Assert
	assert_array(signale).is_equal(["fertig"])
	for name: String in ["oeffnen", "schliessen", "beanspruchen", "schreiben", "loeschen", "loeschen_bis", "journal_ersetzen", "lesen_alle", "anzeigeart_abfragen", "persist_anfragen", "speicher_schaetzen"]:
		assert_array(funktionen).contains([name])
	assert_int(funktionen.size()).is_equal(11)


func test_fertig_meldet_id_ergebnis_und_daten_im_aufruf() -> void:
	# Act
	_adapter.schreiben(7, KLEIN, _wert(0) , PackedByteArray([1]), 0)

	# Assert
	assert_int(_ergebnisse.size()).is_equal(1)
	assert_int(_letztes()[0] as int).is_equal(7)
	assert_str(String(_letztes()[1] as StringName)).is_equal("ok")


# AC2: Stores, Schlüssel, lesen_alle

func test_journal_schluessel_sind_16_byte_big_endian_aus_log_index_und_generation() -> void:
	# Act
	var schluessel: PackedByteArray = AdapterFormat.journal_schluessel(0x0102, 0x0A0B)

	# Assert
	assert_array(schluessel).is_equal(PackedByteArray(
			[0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0x0A, 0x0B]))


func test_drei_stores_halten_ihre_werte_getrennt() -> void:
	# Act
	_adapter.schreiben(1, KLEIN, "zielzeit".to_utf8_buffer(), PackedByteArray([1]), 0)
	_adapter.schreiben(2, PLAETZE, "A".to_utf8_buffer(), PackedByteArray([2]), 0)
	_eintrag(1, 0, 3)

	# Assert
	assert_array(_adapter.wert_lesen(KLEIN, "zielzeit".to_utf8_buffer())).is_equal(PackedByteArray([1]))
	assert_array(_adapter.wert_lesen(PLAETZE, "A".to_utf8_buffer())).is_equal(PackedByteArray([2]))
	assert_bool(_adapter.hat_schluessel(PLAETZE, "zielzeit".to_utf8_buffer())).is_false()
	assert_bool(_adapter.hat_schluessel(JOURNAL, "A".to_utf8_buffer())).is_false()


func test_lesen_alle_liefert_texte_getrennt_und_eintraege_in_schluesselreihenfolge() -> void:
	# Arrange — absichtlich nicht in Reihenfolge geschrieben.
	_adapter.beanspruchen(1, true)
	_eintrag(2, 1, 22)
	_eintrag(1, 2, 12)
	_eintrag(1, 1, 11)

	# Act
	_adapter.lesen_alle(9, JOURNAL)
	var antwort: AdapterFormat.LesenAntwort = AdapterFormat.antwort_lesen(_letztes()[2] as PackedByteArray)

	# Assert
	assert_array(antwort.texte.keys()).contains_exactly_in_any_order(["waechter", "ersetzen_offen"])
	assert_array(antwort.werte).is_equal([
			PackedByteArray([11]), PackedByteArray([12]), PackedByteArray([22])])
	assert_array(antwort.schluessel[0]).is_equal(AdapterFormat.journal_schluessel(1, 1))
	assert_array(antwort.schluessel[2]).is_equal(AdapterFormat.journal_schluessel(2, 1))


func test_lesen_alle_der_plaetze_liefert_nur_texte() -> void:
	# Arrange
	_adapter.beanspruchen(1, false)
	_adapter.schreiben(2, PLAETZE, "B".to_utf8_buffer(), PackedByteArray([5]), 1)

	# Act
	_adapter.lesen_alle(3, PLAETZE)
	var antwort: AdapterFormat.LesenAntwort = AdapterFormat.antwort_lesen(_letztes()[2] as PackedByteArray)

	# Assert
	assert_array(antwort.texte.keys()).contains_exactly_in_any_order(["waechter", "B"])
	assert_int(antwort.schluessel.size()).is_equal(0)


func test_lesen_alle_unbekannter_store_scheitert() -> void:
	# Act
	_adapter.lesen_alle(1, &"unbekannt")

	# Assert
	assert_str(String(_letztes()[1] as StringName)).is_equal("gescheitert")


func test_loeschen_bis_entfernt_eintraege_bis_einschliesslich_grenze_und_laesst_texte_stehen() -> void:
	# Arrange
	_adapter.beanspruchen(1, true)
	_eintrag(1, 1, 11)
	_eintrag(2, 1, 22)
	_eintrag(3, 1, 33)

	# Act
	_adapter.loeschen_bis(5, JOURNAL, AdapterFormat.journal_schluessel(2, 1), 1)

	# Assert
	assert_str(String(_letztes()[1] as StringName)).is_equal("ok")
	assert_bool(_adapter.hat_schluessel(JOURNAL, AdapterFormat.journal_schluessel(1, 1))).is_false()
	assert_bool(_adapter.hat_schluessel(JOURNAL, AdapterFormat.journal_schluessel(2, 1))).is_false()
	assert_bool(_adapter.hat_schluessel(JOURNAL, AdapterFormat.journal_schluessel(3, 1))).is_true()
	assert_bool(_adapter.hat_schluessel(JOURNAL, "waechter".to_utf8_buffer())).is_true()
	assert_bool(_adapter.hat_schluessel(JOURNAL, "ersetzen_offen".to_utf8_buffer())).is_true()


func test_loeschen_bis_auf_anderem_store_scheitert() -> void:
	# Act
	_adapter.loeschen_bis(1, PLAETZE, PackedByteArray([0xFF]), 0)

	# Assert
	assert_str(String(_letztes()[1] as StringName)).is_equal("gescheitert")


# AC3: Beanspruchen

func test_beanspruchen_erhoeht_generation_und_schreibt_alle_drei_stores() -> void:
	# Act
	_adapter.beanspruchen(1, false)
	_adapter.beanspruchen(2, false)

	# Assert
	var daten: PackedByteArray = _letztes()[2] as PackedByteArray
	assert_int(AdapterFormat.bytes_zu_int(daten)).is_equal(2)
	assert_int(daten.size()).is_equal(8)
	for paar: Array in [[KLEIN, "generation"], [JOURNAL, "waechter"], [PLAETZE, "waechter"]]:
		var wert: PackedByteArray = _adapter.wert_lesen(paar[0] as StringName, (paar[1] as String).to_utf8_buffer())
		assert_int(AdapterFormat.bytes_zu_int(wert)).is_equal(2)


func test_beanspruchen_ohne_marke_schreibt_keine_marke() -> void:
	# Act
	_adapter.beanspruchen(1, false)

	# Assert
	assert_bool(_adapter.hat_schluessel(JOURNAL, "ersetzen_offen".to_utf8_buffer())).is_false()


func test_beanspruchen_mit_ersetzen_marke_schreibt_neue_generation_als_marke() -> void:
	# Act
	_adapter.beanspruchen(1, false)
	_adapter.beanspruchen(2, true)

	# Assert
	var marke: PackedByteArray = _adapter.wert_lesen(JOURNAL, "ersetzen_offen".to_utf8_buffer())
	assert_int(AdapterFormat.bytes_zu_int(marke)).is_equal(2)
	assert_int((_letztes()[2] as PackedByteArray).size()).is_equal(8)


func test_beanspruchen_liefert_gelesene_marke_und_loescht_sie() -> void:
	# Arrange
	_adapter.beanspruchen(1, true)

	# Act
	_adapter.beanspruchen(2, false)

	# Assert — Daten: neue Generation, dann der Wert der alten Marke.
	var daten: PackedByteArray = _letztes()[2] as PackedByteArray
	assert_int(daten.size()).is_equal(16)
	assert_int(AdapterFormat.bytes_zu_int(daten, 0)).is_equal(2)
	assert_int(AdapterFormat.bytes_zu_int(daten, 8)).is_equal(1)
	assert_bool(_adapter.hat_schluessel(JOURNAL, "ersetzen_offen".to_utf8_buffer())).is_false()


func test_beanspruchen_mit_marke_ersetzt_alte_marke_durch_neue() -> void:
	# Arrange
	_adapter.beanspruchen(1, true)

	# Act
	_adapter.beanspruchen(2, true)

	# Assert
	var daten: PackedByteArray = _letztes()[2] as PackedByteArray
	assert_int(AdapterFormat.bytes_zu_int(daten, 8)).is_equal(1)
	var marke: PackedByteArray = _adapter.wert_lesen(JOURNAL, "ersetzen_offen".to_utf8_buffer())
	assert_int(AdapterFormat.bytes_zu_int(marke)).is_equal(2)


# AC4: Wächter

func test_schreiben_mit_kleinerer_generation_bricht_ab_in_allen_stores() -> void:
	# Arrange — Generation 2 beansprucht.
	_adapter.beanspruchen(1, false)
	_adapter.beanspruchen(2, false)
	var cases: Array = [
		[KLEIN, "zielzeit"], [PLAETZE, "A"],
	]

	# Act / Assert
	for fall: Array in cases:
		var nr: int = _ergebnisse.size() + 10
		_adapter.schreiben(nr, fall[0] as StringName, (fall[1] as String).to_utf8_buffer(), PackedByteArray([9]), 1)
		assert_str(String(_letztes()[1] as StringName)).is_equal("woanders_geoeffnet")
		assert_bool(_adapter.hat_schluessel(fall[0] as StringName, (fall[1] as String).to_utf8_buffer())).is_false()
	_adapter.schreiben(50, JOURNAL, AdapterFormat.journal_schluessel(1, 1), PackedByteArray([9]), 1)
	assert_str(String(_letztes()[1] as StringName)).is_equal("woanders_geoeffnet")
	assert_bool(_adapter.hat_schluessel(JOURNAL, AdapterFormat.journal_schluessel(1, 1))).is_false()


func test_loeschen_bis_mit_kleinerer_generation_bricht_ab_ohne_zu_loeschen() -> void:
	# Arrange
	_adapter.beanspruchen(1, false)
	_eintrag(1, 1, 11)
	_adapter.beanspruchen(2, false)

	# Act
	_adapter.loeschen_bis(3, JOURNAL, AdapterFormat.journal_schluessel(9, 9), 1)

	# Assert
	assert_str(String(_letztes()[1] as StringName)).is_equal("woanders_geoeffnet")
	assert_bool(_adapter.hat_schluessel(JOURNAL, AdapterFormat.journal_schluessel(1, 1))).is_true()


func test_schreiben_mit_gleicher_oder_hoeherer_generation_gelingt() -> void:
	# Arrange
	_adapter.beanspruchen(1, false)

	# Act
	_adapter.schreiben(2, PLAETZE, "A".to_utf8_buffer(), PackedByteArray([1]), 1)
	_adapter.schreiben(3, PLAETZE, "B".to_utf8_buffer(), PackedByteArray([2]), 5)

	# Assert
	assert_str(String(_ergebnisse[1][1] as StringName)).is_equal("ok")
	assert_str(String(_ergebnisse[2][1] as StringName)).is_equal("ok")


func test_stores_ohne_waechter_nehmen_jede_generation_an() -> void:
	# Act
	_adapter.schreiben(1, PLAETZE, "A".to_utf8_buffer(), PackedByteArray([1]), 0)

	# Assert
	assert_str(String(_letztes()[1] as StringName)).is_equal("ok")


# AC5: Protokoll

func test_protokoll_nennt_je_transaktion_store_art_und_ausgang() -> void:
	# Act
	_adapter.beanspruchen(1, false)
	_adapter.schreiben(2, PLAETZE, "A".to_utf8_buffer(), PackedByteArray([1]), 1)
	_adapter.schreiben(3, PLAETZE, "B".to_utf8_buffer(), PackedByteArray([1]), 0)
	_adapter.lesen_alle(4, JOURNAL)
	_adapter.loeschen_bis(5, JOURNAL, PackedByteArray(), 1)

	# Assert
	var zeilen: Array[String] = []
	for e: FakeAdapter.ProtokollEintrag in _adapter.protokoll():
		zeilen.append("%d %s %s %s" % [e.auftrag_id, e.store, e.art, e.ausgang])
	assert_array(zeilen).is_equal([
		"1 alle beanspruchen ok",
		"2 plaetze schreiben ok",
		"3 plaetze schreiben woanders_geoeffnet",
		"4 journal lesen_alle ok",
		"5 journal loeschen_bis ok",
	])


func test_protokoll_ist_eine_kopie() -> void:
	# Arrange
	_adapter.beanspruchen(1, false)

	# Act
	_adapter.protokoll().clear()

	# Assert
	assert_int(_adapter.protokoll().size()).is_equal(1)
