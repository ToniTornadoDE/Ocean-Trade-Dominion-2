## Prüft die reine Logik des Rollback-Spikes (Spielstand-Story 001): die Datenprüfsumme
## des Testblocks (GDD spielstand, Formel `daten_pruefsumme`), Bau und Prüfung des
## alten Blocks für Platz A, die Auswahl der Szene über den Startparameter und die
## Zeile des Versuchsprotokolls. Der IndexedDB-Teil läuft nur im Browser und ist hier
## nicht prüfbar (Nachweis: production/qa/evidence/spielstand-webkit-rollback-aufbau.md).
extends GdUnitTestSuite

const Block := preload("res://tests/web/rollback_block.gd")
const WebEinstieg := preload("res://tests/web/testgeruest_web.gd")
const RollbackSzene: String = "res://tests/web/testgeruest_rollback.tscn"


func test_pruefsumme_der_beispielbytes_stimmt_mit_unabhaengiger_rechnung() -> void:
	# Arrange — GDD spielstand AC-06: Bytes 01 00 00 00 FF, n = 5, w = [5, 0, 1, 255].
	# Der Sollwert stammt aus einer getrennten Python-Rechnung mit den Konstanten des Kerns.
	var bytes: PackedByteArray = PackedByteArray([1, 0, 0, 0, 255])

	# Act
	var summe: int = Block.daten_pruefsumme(bytes)

	# Assert
	assert_int(summe).is_equal(882454672761064278)


func test_pruefsumme_eines_leeren_blocks_ist_gueltig() -> void:
	# Arrange — leerer Block: w = [0, 0].
	var bytes: PackedByteArray = PackedByteArray()

	# Act
	var summe: int = Block.daten_pruefsumme(bytes)

	# Assert
	assert_int(summe).is_equal(3062535352545987396)


func test_pruefsumme_trennt_aufgefuellte_von_echten_nullbytes() -> void:
	# Arrange — gleiche Wörter nach dem Auffüllen, aber andere Länge.
	var kurz: PackedByteArray = PackedByteArray([7])
	var lang: PackedByteArray = PackedByteArray([7, 0])

	# Act / Assert — das vorangestellte Längenwort unterscheidet beide.
	assert_int(Block.daten_pruefsumme(kurz)).is_not_equal(Block.daten_pruefsumme(lang))


func test_pruefsumme_bleibt_unter_2_hoch_62() -> void:
	# Arrange — ein größerer Block mit allen Bytewerten.
	var bytes: PackedByteArray = Block.baue_block(4096, 7)

	# Act
	var summe: int = Block.daten_pruefsumme(bytes)

	# Assert
	assert_int(summe).is_between(0, (1 << 62) - 1)


func test_gebauter_block_ist_gueltig_und_hat_die_geforderte_laenge() -> void:
	# Arrange / Act
	var block: PackedByteArray = Block.baue_block(1000, 3)

	# Assert
	assert_int(block.size()).is_equal(Block.KOPF_BYTES + 1000)
	assert_bool(Block.ist_gueltig(block)).is_true()


func test_gleiches_muster_ergibt_gleiche_bytes_anderes_muster_andere() -> void:
	# Arrange / Act
	var a1: PackedByteArray = Block.baue_block(256, 1)
	var a2: PackedByteArray = Block.baue_block(256, 1)
	var b: PackedByteArray = Block.baue_block(256, 2)

	# Assert — bytegleich vergleichbar, und ein anderes Muster ist unterscheidbar.
	assert_array(a1).is_equal(a2)
	assert_array(a1).is_not_equal(b)


func test_ein_geaendertes_bit_macht_den_block_ungueltig() -> void:
	# Arrange
	var block: PackedByteArray = Block.baue_block(512, 5)
	block[Block.KOPF_BYTES + 100] = block[Block.KOPF_BYTES + 100] ^ 1

	# Act / Assert
	assert_bool(Block.ist_gueltig(block)).is_false()


func test_mischblock_aus_neu_und_alt_ist_ungueltig() -> void:
	# Arrange — erste Hälfte neu, zweite Hälfte alt: genau das, was ein Teilrollback ergäbe.
	var alt: PackedByteArray = Block.baue_block(512, 5)
	var neu: PackedByteArray = Block.baue_block(512, 6)
	var misch: PackedByteArray = neu.slice(0, 300) + alt.slice(300)

	# Act / Assert
	assert_bool(Block.ist_gueltig(misch)).is_false()


func test_falsche_kennung_und_zu_kurzer_block_sind_ungueltig() -> void:
	# Arrange
	var falsch: PackedByteArray = Block.baue_block(64, 1)
	falsch[0] = 0x58
	var kurz: PackedByteArray = PackedByteArray([0x4C, 0x57, 0x53, 0x53])

	# Act / Assert
	assert_bool(Block.ist_gueltig(falsch)).is_false()
	assert_bool(Block.ist_gueltig(kurz)).is_false()
	assert_bool(Block.ist_gueltig(PackedByteArray())).is_false()


func test_base64_rundweg_liefert_denselben_block() -> void:
	# Arrange — so geht der Block von GDScript zur Brücke (ADR-0002, Verification 2: kein PackedByteArray-Weg belegt).
	var block: PackedByteArray = Block.baue_block(777, 9)

	# Act
	var zurueck: PackedByteArray = Marshalls.base64_to_raw(Marshalls.raw_to_base64(block))

	# Assert
	assert_array(zurueck).is_equal(block)
	assert_bool(Block.ist_gueltig(zurueck)).is_true()


func test_startparameter_rollback_waehlt_die_rollback_szene() -> void:
	# Arrange / Act / Assert
	assert_str(WebEinstieg.waehle_szene("?szene=rollback")).is_equal(RollbackSzene)
	assert_str(WebEinstieg.waehle_szene("?x=1&szene=rollback")).is_equal(RollbackSzene)
	assert_str(WebEinstieg.waehle_szene("szene=rollback&x=1")).is_equal(RollbackSzene)


func test_ohne_oder_mit_fremdem_startparameter_bleibt_der_platzhalter() -> void:
	# Arrange / Act / Assert — leer heißt: keine Umleitung.
	assert_str(WebEinstieg.waehle_szene("")).is_equal("")
	assert_str(WebEinstieg.waehle_szene("?szene=andere")).is_equal("")
	assert_str(WebEinstieg.waehle_szene("?szene=rollbackx")).is_equal("")
	assert_str(WebEinstieg.waehle_szene("?versuch=rollback")).is_equal("")


func test_rollback_szene_laesst_sich_laden_und_instanziieren() -> void:
	# Arrange
	var szene: PackedScene = load(RollbackSzene)

	# Act / Assert
	assert_object(szene).is_not_null()
	assert_bool(szene.can_instantiate()).is_true()


func test_protokollzeile_traegt_versuch_zaehler_und_block_pruefung() -> void:
	# Arrange
	var block: PackedByteArray = Block.baue_block(128, 1)

	# Act
	var zeile: Dictionary = Block.protokollzeile("v-1", "aufbau", 3, block, "ua")

	# Assert — der Zähler aus IndexedDB und die Versuchs-ID stehen beide in der Zeile;
	# so ist ein verlorener Zähler von einem verlorenen Eintrag unterscheidbar.
	assert_str(zeile["versuch"]).is_equal("v-1")
	assert_str(zeile["art"]).is_equal("aufbau")
	assert_int(zeile["zaehler"]).is_equal(3)
	assert_bool(zeile["platz_a_gueltig"]).is_true()
	assert_int(zeile["platz_a_bytes"]).is_equal(block.size())
	assert_int(zeile["platz_a_pruefsumme"]).is_equal(Block.gespeicherte_pruefsumme(block))
