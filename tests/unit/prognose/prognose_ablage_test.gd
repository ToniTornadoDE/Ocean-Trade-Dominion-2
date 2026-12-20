## Prognose Story 015: Inhalt, Überlauf und Größe der Ablage (GDD prognose.md, Regel 13, AC-35 bis AC-37, Formel `ablage_groesse`).
## Nur Werte im Speicher, keine Datei.
extends GdUnitTestSuite

const P0: GDScript = preload("res://tests/fixtures/prognose/prognose_p0.gd")
const VOLL: GDScript = preload("res://tests/fixtures/prognose/prognose_ablage_voll_128.gd")

const ART_TAKT: int = 3


func _ids(a: PrognoseAblage) -> Array[int]:
	var r: Array[int] = []
	for e: PrognoseAblage.Eintrag in a.eintraege():
		r.append(e.eingriffs_id)
	return r


## AC-1 (AC-35): Eintrag 9 wächst um genau 1 Messpunkt je Messpunkt und trägt alle Felder.
func test_eintrag_waechst_je_messpunkt() -> void:
	var a: PrognoseAblage = PrognoseAblage.new(P0.ABLAGE_MAX)
	assert_bool(a.anlegen(9, ART_TAKT, true)).is_true()
	assert_int(a.eintrag(9).erreicht).is_equal(0)
	assert_bool(a.eintrag(9).vollstaendig).is_false()
	var deltas: Array[int] = [100, -250, 400, 900, -1200]
	var erlose: Array[int] = [1000, 2000, 3000, 4000, 5000]
	var stufen: Array[int] = [0, -1, 1, 2, -2]
	for i: int in 5:
		assert_bool(a.messpunkt_anfuegen(9, deltas[i], erlose[i], stufen[i], 0)).is_true()
		var e: PrognoseAblage.Eintrag = a.eintrag(9)
		assert_int(e.erreicht).is_equal(i + 1)
		assert_array(e.delta).is_equal(deltas.slice(0, i + 1))
		assert_array(e.erl_basis).is_equal(erlose.slice(0, i + 1))
		assert_int(e.stufe_idx).is_equal(stufen[i])
		assert_int(e.lohnt_ab_idx).is_equal(0)
		assert_int(e.art).is_equal(ART_TAKT)
		assert_bool(e.eigener_nachweis).is_true()
	a.vollstaendig_setzen(9, true)
	assert_bool(a.eintrag(9).vollstaendig).is_true()
	assert_bool(a.eintrag(9).ungueltig).is_false()
	assert_int(a.groesse()).is_equal(1)


func test_sechster_messpunkt_und_ungueltige_werte_abgelehnt() -> void:
	var a: PrognoseAblage = PrognoseAblage.new(P0.ABLAGE_MAX_128)
	a.anlegen(1, 1, false)
	for i: int in 5:
		a.messpunkt_anfuegen(1, i, i, 0, -1)
	assert_bool(a.messpunkt_anfuegen(1, 1, 1, 0, -1)).is_false()
	a.anlegen(2, 1, false)
	assert_bool(a.messpunkt_anfuegen(2, 1, 1, 4, -1)).is_false()
	assert_bool(a.messpunkt_anfuegen(2, 1, 1, 0, 5)).is_false()
	assert_bool(a.messpunkt_anfuegen(2, 1, 1, 0, 1)).is_false()
	assert_bool(a.messpunkt_anfuegen(2, PrognoseAblage.JSON_GRENZE, 1, 0, 0)).is_false()
	assert_bool(a.messpunkt_anfuegen(99, 1, 1, 0, 0)).is_false()
	assert_int(a.eintrag(2).erreicht).is_equal(0)
	assert_bool(a.anlegen(2, 1, true)).is_false()
	assert_bool(a.anlegen(3, 256, true)).is_false()
	assert_bool(a.anlegen(-1, 1, true)).is_false()


## AC-2 (AC-36): zuerst der älteste ohne eigenen Nachweis, danach der älteste überhaupt; Anzahl bleibt 128.
func test_ueberlauf_wirft_zuerst_ohne_nachweis() -> void:
	var a: PrognoseAblage = VOLL.bauen()
	assert_int(a.ablage_max()).is_equal(P0.ABLAGE_MAX_128)
	assert_int(a.groesse()).is_equal(128)
	# 64 gerade IDs (2, 4, ... 128) sind ohne Nachweis: Einträge 129 bis 192 verdrängen sie in dieser Reihenfolge.
	for neu: int in range(129, 129 + 64):
		a.anlegen(neu, 1, true)
		assert_int(a.groesse()).is_equal(128)
		var verdraengt: int = (neu - 128) * 2
		assert_bool(a.hat(verdraengt)).is_false()
		assert_bool(a.hat(verdraengt + 2) or verdraengt == 128).is_true()
	for id: int in range(1, 128, 2):
		assert_bool(a.hat(id)).is_true()
	for e: PrognoseAblage.Eintrag in a.eintraege():
		assert_bool(e.eigener_nachweis).is_true()
	# Jetzt hat keiner mehr einen fehlenden Nachweis: der älteste überhaupt fällt weg, zuerst ID 1.
	assert_int(_ids(a)[0]).is_equal(1)
	a.anlegen(1000, 1, true)
	assert_bool(a.hat(1)).is_false()
	assert_int(_ids(a)[0]).is_equal(3)
	a.anlegen(1001, 1, false)
	assert_bool(a.hat(3)).is_false()
	assert_int(a.groesse()).is_equal(128)
	# Der Eintrag 1001 ohne Nachweis ist jetzt der einzige ohne Nachweis und fällt als nächster weg.
	a.anlegen(1002, 1, true)
	assert_bool(a.hat(1001)).is_false()
	assert_int(a.groesse()).is_equal(128)


func test_ueberlauf_gemischt_ohne_nachweis_zuerst() -> void:
	var a: PrognoseAblage = VOLL.bauen()
	a.anlegen(129, 1, false)
	assert_bool(a.hat(2)).is_false()
	assert_bool(a.hat(1)).is_true()
	assert_bool(a.hat(129)).is_true()
	assert_int(a.groesse()).is_equal(128)


## AC-3 (AC-37): 89 Byte je Eintrag, 256 Einträge 22 784 Byte.
func test_groesse_binaer() -> void:
	assert_int(PrognoseAblage.EINTRAG_BYTE).is_equal(89)
	assert_int(PrognoseAblage.ablage_byte(P0.ABLAGE_MAX)).is_equal(22_784)
	var a: PrognoseAblage = PrognoseAblage.new(P0.ABLAGE_MAX)
	for id: int in range(1, P0.ABLAGE_MAX + 1):
		a.anlegen(id, ART_TAKT, true)
		for i: int in 5:
			a.messpunkt_anfuegen(id, id * 7 - i, id * 11 + i, 2, i)
		a.vollstaendig_setzen(id, true)
	assert_int(a.eintrag(1).zu_bytes().size()).is_equal(89)
	assert_int(a.zu_bytes().size()).is_equal(22_784)


func test_binaer_inhalt_eines_eintrags() -> void:
	var a: PrognoseAblage = PrognoseAblage.new(P0.ABLAGE_MAX_128)
	a.anlegen(0x01020304, 9, true)
	a.messpunkt_anfuegen(0x01020304, -5, 77, -3, 0)
	a.vollstaendig_setzen(0x01020304, true)
	var b: PackedByteArray = a.eintrag(0x01020304).zu_bytes()
	assert_int(b.decode_u32(0)).is_equal(0x01020304)
	assert_int(b.decode_u8(4)).is_equal(9)
	assert_int(b.decode_u8(5)).is_equal(1)
	assert_int(b.decode_s8(6)).is_equal(-3)
	assert_int(b.decode_s8(7)).is_equal(0)
	assert_int(b.decode_u8(8)).is_equal(PrognoseAblage.FLAG_EIGENER_NACHWEIS | PrognoseAblage.FLAG_VOLLSTAENDIG)
	assert_int(b.decode_s64(9)).is_equal(-5)
	assert_int(b.decode_s64(9 + 40)).is_equal(77)
	assert_int(b.decode_s64(9 + 8)).is_equal(0)


## AC-3: JSON-Rundlauf bitgleich, auch dicht unter 2^53.
func test_json_rundlauf_bitgleich() -> void:
	var gross: int = PrognoseAblage.JSON_GRENZE - 1
	var a: PrognoseAblage = PrognoseAblage.new(P0.ABLAGE_MAX_128)
	a.anlegen(4_000_000_000, 255, true)
	a.messpunkt_anfuegen(4_000_000_000, gross, -gross, 3, 0)
	a.messpunkt_anfuegen(4_000_000_000, -1, 123_456_789_012, -3, 1)
	a.vollstaendig_setzen(4_000_000_000, true)
	a.anlegen(5, 0, false)
	a.ungueltig_setzen(5, true)
	var text: String = JSON.stringify(a.zu_liste())
	var gelesen: Array = JSON.parse_string(text)
	assert_int(gelesen.size()).is_equal(2)
	for e: PrognoseAblage.Eintrag in a.eintraege():
		assert_bool(e.json_sicher()).is_true()
	var wieder: Array[PrognoseAblage.Eintrag] = []
	for d: Dictionary in gelesen:
		wieder.append(PrognoseAblage.eintrag_aus_dictionary(d))
	for i: int in 2:
		assert_array(wieder[i].zu_bytes()).is_equal(a.eintraege()[i].zu_bytes())


func test_eintrag_aus_dictionary_lehnt_ungueltiges_ab() -> void:
	var a: PrognoseAblage = PrognoseAblage.new(P0.ABLAGE_MAX_128)
	a.anlegen(1, 1, true)
	var d: Dictionary = a.eintrag(1).zu_dictionary()
	d.erase("art")
	assert_object(PrognoseAblage.eintrag_aus_dictionary(d)).is_null()
	d = a.eintrag(1).zu_dictionary()
	d["delta"] = [1]
	assert_object(PrognoseAblage.eintrag_aus_dictionary(d)).is_null()
	d = a.eintrag(1).zu_dictionary()
	d["delta"] = [PrognoseAblage.JSON_GRENZE]
	d["erl_basis"] = [1]
	assert_object(PrognoseAblage.eintrag_aus_dictionary(d)).is_null()


## lohnt_ab_idx liegt unter der Zahl der Messpunkte (GDD `lohnt_ab`: j* < r).
func test_lohnt_ab_index_unter_erreichten_messpunkten() -> void:
	var a: PrognoseAblage = PrognoseAblage.new(P0.ABLAGE_MAX_128)
	a.anlegen(1, 1, true)
	assert_bool(a.messpunkt_anfuegen(1, 1, 1, 0, 1)).is_false()
	assert_bool(a.messpunkt_anfuegen(1, 1, 1, 0, 0)).is_true()
	assert_bool(a.messpunkt_anfuegen(1, 1, 1, 0, 2)).is_false()
	assert_bool(a.messpunkt_anfuegen(1, 1, 1, 0, 1)).is_true()
	assert_bool(a.messpunkt_anfuegen(1, 1, 1, 0, -1)).is_true()
	assert_int(a.eintrag(1).lohnt_ab_idx).is_equal(-1)
	assert_bool(a.messpunkt_anfuegen(1, 1, 1, 0, -2)).is_false()


func test_ablage_max_wird_auf_spanne_begrenzt() -> void:
	assert_int(PrognoseAblage.new(1).ablage_max()).is_equal(128)
	assert_int(PrognoseAblage.new(9999).ablage_max()).is_equal(512)
	assert_int(PrognoseAblage.new(256).ablage_max()).is_equal(256)


func test_eintrag_ist_kopie() -> void:
	var a: PrognoseAblage = PrognoseAblage.new(P0.ABLAGE_MAX_128)
	a.anlegen(1, 1, true)
	a.messpunkt_anfuegen(1, 5, 6, 1, 0)
	var e: PrognoseAblage.Eintrag = a.eintrag(1)
	e._art = 99
	e._delta.append(1)
	a.eintraege()[0]._eigener_nachweis = false
	assert_int(a.eintrag(1).art).is_equal(1)
	assert_int(a.eintrag(1).erreicht).is_equal(1)
	assert_bool(a.eintrag(1).eigener_nachweis).is_true()


## Die Bytes sind dekodierbar: ein Decoder im Test liest alle Felder des Eintrags zurück.
func test_bytes_rundlauf_ueber_decoder() -> void:
	var a: PrognoseAblage = PrognoseAblage.new(P0.ABLAGE_MAX_128)
	a.anlegen(77, 12, false)
	a.messpunkt_anfuegen(77, -9, 90, 3, -1)
	a.messpunkt_anfuegen(77, 1 << 52, 5, -2, 1)
	a.vollstaendig_setzen(77, true)
	var e: PrognoseAblage.Eintrag = a.eintrag(77)
	var b: PackedByteArray = e.zu_bytes()
	var n: int = b.decode_u8(5)
	assert_int(b.decode_u32(0)).is_equal(e.eingriffs_id)
	assert_int(b.decode_u8(4)).is_equal(e.art)
	assert_int(n).is_equal(e.erreicht)
	assert_int(b.decode_s8(6)).is_equal(e.stufe_idx)
	assert_int(b.decode_s8(7)).is_equal(e.lohnt_ab_idx)
	assert_int(b.decode_u8(8)).is_equal(PrognoseAblage.FLAG_VOLLSTAENDIG)
	for i: int in n:
		assert_int(b.decode_s64(9 + i * 8)).is_equal(e.delta[i])
		assert_int(b.decode_s64(49 + i * 8)).is_equal(e.erl_basis[i])
	for i: int in range(9 + n * 8, 49):
		assert_int(b.decode_u8(i)).is_equal(0)
