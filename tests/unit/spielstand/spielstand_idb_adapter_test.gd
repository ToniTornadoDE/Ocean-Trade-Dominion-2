## Prüft den IdbAdapter (Spielstand-Story 027) headless: Base64-Übersetzung in beiden Richtungen,
## Abbildung der Ergebnistexte, Callbacks über die Quelle (ADR-0002 §3) und das Scheitern ohne
## Brücke. Der Lauf gegen IndexedDB läuft im Browser (tests/web/idb_adapter_smoke.gd, Beleg
## production/qa/evidence/spielstand-idb-adapter.md).
extends GdUnitTestSuite

const WebEinstieg := preload("res://tests/web/testgeruest_web.gd")
const ADAPTER_PFAD: String = "res://src/spielstand/adapter/idb_adapter.gd"
## 2^62 + 1 (Story 027, AC 3).
const ZAHL_2_62_PLUS_1: int = 4611686018427387905


func test_base64_rundweg_mit_2_hoch_62_plus_1_ist_bitgleich() -> void:
	# Arrange
	var bytes: PackedByteArray = AdapterFormat.int_zu_bytes(ZAHL_2_62_PLUS_1)

	# Act
	var zurueck: PackedByteArray = IdbAdapter.aus_base64(IdbAdapter.nach_base64(bytes))

	# Assert
	assert_array(Array(zurueck)).is_equal(Array(bytes))
	assert_int(AdapterFormat.bytes_zu_int(zurueck)).is_equal(ZAHL_2_62_PLUS_1)


func test_leerer_puffer_wird_zum_leeren_text() -> void:
	assert_str(IdbAdapter.nach_base64(PackedByteArray())).is_empty()


func test_leerer_antworttext_wird_zum_leeren_puffer() -> void:
	assert_int(IdbAdapter.aus_base64("").size()).is_equal(0)


func test_keine_datenbank_und_unbekannte_texte_werden_gescheitert() -> void:
	assert_str(String(IdbAdapter.ergebnis_uebersetzen("keine_datenbank"))).is_equal("gescheitert")
	assert_str(String(IdbAdapter.ergebnis_uebersetzen("quatsch"))).is_equal("gescheitert")
	assert_str(String(IdbAdapter.ergebnis_uebersetzen(""))).is_equal("gescheitert")


func test_bekannte_ergebnisse_gehen_unveraendert_durch() -> void:
	for text: String in ["ok", "gescheitert", "speicher_voll", "woanders_geoeffnet"]:
		assert_str(String(IdbAdapter.ergebnis_uebersetzen(text))).is_equal(text)


func test_adapter_implementiert_alle_funktionen_des_speicher_adapters() -> void:
	# Arrange
	var adapter: IdbAdapter = IdbAdapter.new()

	# Assert: eine fehlende abstrakte Methode ließe die Klasse gar nicht laden
	assert_bool(adapter is SpeicherAdapter).is_true()
	for name: String in ["oeffnen", "beanspruchen", "schreiben", "loeschen_bis", "lesen_alle", "anzeigeart_abfragen", "persist_anfragen", "speicher_schaetzen"]:
		assert_bool(adapter.has_method(name)).is_true()
	assert_bool(adapter.has_signal("fertig")).is_true()


func test_jeder_callback_liegt_in_einer_mitgliedsvariable_mit_einem_array_parameter() -> void:
	# Arrange
	var quelle: String = FileAccess.get_file_as_string(ADAPTER_PFAD)
	var aufruf: RegEx = RegEx.create_from_string("(?m)^\\t+(\\w+) = JavaScriptBridge\\.create_callback\\((\\w+)\\)")

	# Act
	var treffer: Array[RegExMatch] = aufruf.search_all(quelle)

	# Assert
	assert_int(treffer.size()).is_greater(0)
	assert_int(quelle.count("create_callback(")).is_equal(treffer.size())
	for t: RegExMatch in treffer:
		assert_bool(RegEx.create_from_string("(?m)^var %s: JavaScriptObject" % t.get_string(1)).search(quelle) != null) \
				.override_failure_message("%s ist keine Mitgliedsvariable" % t.get_string(1)).is_true()
		assert_bool(RegEx.create_from_string("(?m)^func %s\\(args: Array\\) -> void:" % t.get_string(2)).search(quelle) != null) \
				.override_failure_message("%s hat nicht genau einen Parameter args: Array" % t.get_string(2)).is_true()


func test_quelle_uebergibt_nie_puffer_an_die_bruecke() -> void:
	var quelle: String = FileAccess.get_file_as_string(ADAPTER_PFAD)
	assert_str(quelle).not_contains("js_buffer_to_packed_byte_array")
	for zeile: String in quelle.split("\n"):
		if zeile.contains("_bruecke.call(") and (zeile.contains("schluessel") or zeile.contains("daten")):
			assert_str(zeile).contains("nach_base64(")


# Zählt, wie oft der Adapter die Brücke laden will; headless gibt es sie nie.
class ZaehlAdapter extends IdbAdapter:
	var geladen: int = 0


	func _bruecke_bereit() -> bool:
		geladen += 1
		return false


# GDD Regel 18: Der Host fragt vor dem Öffnen der Datenbank. Lüde die Abfrage die Brücke nicht, gälte die App als Tab.
func test_anzeigeart_persist_und_schaetzung_laden_die_bruecke_ohne_oeffnen() -> void:
	for abfrage: String in ["anzeigeart_abfragen", "persist_anfragen", "speicher_schaetzen"]:
		var adapter: ZaehlAdapter = ZaehlAdapter.new()
		adapter.call(abfrage, 1)
		assert_int(adapter.geladen).override_failure_message("%s lädt die Brücke nicht" % abfrage).is_equal(1)


func test_ohne_bruecke_scheitern_oeffnen_und_auftraege_im_selben_aufruf() -> void:
	# Arrange
	var adapter: IdbAdapter = IdbAdapter.new()
	var meldungen: Array = []
	adapter.fertig.connect(func(id: int, ergebnis: StringName, daten: PackedByteArray) -> void:
		meldungen.append([id, String(ergebnis), daten.size()]))

	# Act
	adapter.oeffnen(1)
	adapter.schreiben(2, &"plaetze", PackedByteArray([65]), PackedByteArray([1]), 1)
	adapter.lesen_alle(3, &"klein")

	# Assert
	assert_array(meldungen).is_equal([[1, "gescheitert", 0], [2, "gescheitert", 0], [3, "gescheitert", 0]])


func test_weiche_fuehrt_zur_adapter_szene() -> void:
	assert_str(WebEinstieg.waehle_szene("?szene=idb_adapter")).is_equal("res://tests/web/idb_adapter_smoke.tscn")
	assert_str(WebEinstieg.waehle_szene("?szene=idb_adapterx")).is_equal("")
	assert_bool(ResourceLoader.exists("res://tests/web/idb_adapter_smoke.tscn")).is_true()
