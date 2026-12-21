## Test-Messung Story 004: Build-Liste und Listengrenzen (TR-messung-004, TR-messung-005; GDD `test-messung.md` Regeln
## 9 und 10, Edge Case „Build-Kennung leer“, States and Transitions „Voll“; ADR-0002 §15, ADR-0004).
extends GdUnitTestSuite

const T: int = 1_795_000_000
const PERSON: int = 0x01020304

var _quelle: MessungQuelle
var _besuche: MessungBesuche


func before_test() -> void:
	_quelle = MessungQuelle.new(MessungFixture.grenzen_start())
	_besuche = MessungBesuche.new(_quelle, Callable(), func() -> int: return PERSON)


func _besuch(kennung: String, t: int = T) -> void:
	assert_bool(_besuche.besuch_beginnen(t, 60, kennung, 500, 3)).is_true()


# --- AC-10 -------------------------------------------------------------------------------------------------------

func test_ac10_build_liste_mit_unbekannt_15_echten_und_ueberzaehlig() -> void:
	# Arrange
	var g: MessungGrenzen = _quelle.grenzen()
	assert_int(g.builds_max).is_equal(16)

	# Act: leere Kennung, dann 17 weitere verschiedene Builds
	_besuch("")
	for i: int in 17:
		_besuch("0.%d.0" % (i + 1))

	# Assert
	var s: MessungStand = _quelle.stand()
	assert_int(s.builds.size()).is_equal(16)
	assert_str(s.builds[0]).is_equal(MessungStand.BUILD_UNBEKANNT)
	assert_str(s.builds[15]).is_equal(MessungStand.BUILD_UEBERZAEHLIG)
	for i: int in range(1, 15):
		assert_str(s.builds[i]).is_equal("0.%d.0" % i)
	assert_int(s.besuch(0).build).is_equal(0)
	for i: int in range(1, 15):
		assert_int(s.besuch(i).build).is_equal(i)
	for i: int in range(15, 18):
		assert_int(s.besuch(i).build).override_failure_message("Satz %d" % i).is_equal(15)
	assert_int(s.builds_verworfen).is_equal(3)


func test_ac10_bekannter_build_behaelt_seinen_index_und_zaehlt_nicht() -> void:
	_besuch("0.3.1")
	_besuch("0.4.0")

	_besuch("0.3.1")

	var s: MessungStand = _quelle.stand()
	assert_int(s.builds.size()).is_equal(2)
	assert_int(s.besuch(2).build).is_equal(0)
	assert_int(s.builds_verworfen).is_equal(0)


func test_regel9_kennung_ueber_32_byte_wird_an_der_zeichengrenze_gekuerzt() -> void:
	# Arrange: 31 ASCII-Zeichen und ein „ä“ (2 Byte) ergeben 33 Byte
	var lang: String = "a".repeat(31) + "ä"

	# Act
	_besuch(lang)

	# Assert
	var k: String = _quelle.stand().builds[0]
	assert_str(k).is_equal("a".repeat(31))
	assert_int(k.to_utf8_buffer().size()).is_less_equal(MessungStand.KENNUNG_BYTES_MAX)


func test_regel9_gekuerzte_kennung_trifft_denselben_eintrag() -> void:
	var lang: String = "b".repeat(40)
	_besuch(lang)

	_besuch(lang)

	var s: MessungStand = _quelle.stand()
	assert_int(s.builds.size()).is_equal(1)
	assert_int(s.besuch(1).build).is_equal(0)


func test_regel9_kennung_von_genau_32_byte_bleibt_unveraendert() -> void:
	var k: String = "c".repeat(30) + "é"

	_besuch(k)

	assert_str(_quelle.stand().builds[0]).is_equal(k)


# --- AC-11 -------------------------------------------------------------------------------------------------------

func test_ac11_volle_besuchsliste_haelt_512_saetze_und_zaehlt_den_513() -> void:
	# Arrange
	var g: MessungGrenzen = _quelle.grenzen()
	assert_int(g.besuche_max).is_equal(512)
	for i: int in g.besuche_max:
		_besuch("0.3.1", T + i)

	# Act
	assert_bool(_besuche.besuch_beginnen(T + 9999, 60, "0.3.1", 500, 3)).is_true()

	# Assert
	var s: MessungStand = _quelle.stand()
	assert_int(s.besuche_anzahl()).is_equal(512)
	assert_int(s.besuch(0).wand_utc_s).is_equal(T)
	assert_int(s.besuch(511).wand_utc_s).is_equal(T + 511)
	assert_int(s.besuche_verworfen).is_equal(1)


func test_ac11_volle_eingriffsliste_nimmt_den_ersten_von_drei_und_zaehlt_zwei() -> void:
	# Arrange
	var g: MessungGrenzen = _quelle.grenzen()
	assert_int(g.eingriffe_max).is_equal(512)
	_quelle.aendern(func(s: MessungStand) -> void:
		for i: int in g.eingriffe_max - 1:
			assert_bool(s.eingriff_aufnehmen(MessungStand.EingriffsSatz.new(i + 1), g)).is_true())

	# Act: ein Fenster mit drei Eingriffen in Log-Reihenfolge
	var aufgenommen: Array[bool] = []
	_quelle.aendern(func(s: MessungStand) -> void:
		for id: int in [1001, 1002, 1003]:
			aufgenommen.append(s.eingriff_aufnehmen(MessungStand.EingriffsSatz.new(id), g)))

	# Assert
	var st: MessungStand = _quelle.stand()
	assert_array(aufgenommen).is_equal([true, false, false])
	assert_int(st.eingriffe_anzahl()).is_equal(512)
	assert_int(st.eingriff(511).eingriffs_id).is_equal(1001)
	assert_int(st.eingriff(0).eingriffs_id).is_equal(1)
	assert_int(st.eingriffe_verworfen).is_equal(2)


func test_voll_gilt_je_liste_einzeln() -> void:
	# Arrange: Besuchsliste voll
	var g: MessungGrenzen = _quelle.grenzen()
	for i: int in g.besuche_max:
		_besuch("0.3.1", T + i)

	# Act
	var ok: Array[bool] = []
	_quelle.aendern(func(s: MessungStand) -> void:
		ok.append(s.eingriff_aufnehmen(MessungStand.EingriffsSatz.new(7), g)))

	# Assert
	assert_array(ok).is_equal([true])
	assert_int(_quelle.stand().eingriffe_anzahl()).is_equal(1)
	assert_int(_quelle.stand().eingriffe_verworfen).is_equal(0)
