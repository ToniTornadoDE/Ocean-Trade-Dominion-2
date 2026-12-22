## Prognose Story 023: [method Nachweis.hat_eigenen_nachweis] (GDD nachweis.md Regel 2, prognose.md Regel 12). Die Abfrage
## kommt vor der Annahme-Meldung an den Nachweis und muss dasselbe sagen wie danach der Eintrag.
extends GdUnitTestSuite

const SPIELER: int = 1
const T_Z: int = 100

var _n: Nachweis = null


func before_test() -> void:
	_n = Nachweis.new(KontrollPlaner.new())
	_n.zwischenstand_angelegt(T_Z, 1, null)


func _kommando(id: int, art: StringName = &"takt_setzen") -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = SPIELER
	k.eingriff_id = id
	k.nutzdaten = {"linie": 1, "stufe": 0}
	return k


# Fragt vor der Meldung, meldet dann und prüft die Antwort gegen den Eintrag; liefert die Antwort.
func _annehmen(k: Kommando) -> bool:
	var vorher: bool = _n.hat_eigenen_nachweis(k)
	_n.kommando_angenommen(k, k.eingriff_id, T_Z, Wirkung.new(), null)
	assert_bool(_n.eintrag_finden(k.eingriff_id).platz).is_equal(vorher)
	assert_bool(_n.hat_eigenen_nachweis(k)).is_equal(vorher)
	return vorher


func test_plaetze_wie_der_eintrag_und_investitionen_zaehlen_getrennt() -> void:
	var antworten: Array[bool] = []
	for k: Kommando in [_kommando(1), _kommando(2, &"kai_kaufen"), _kommando(3), _kommando(4), _kommando(5)]:
		antworten.append(_annehmen(k))

	assert_array(antworten).is_equal([true, true, true, true, false])


func test_abfrage_belegt_keinen_platz() -> void:
	for id: int in range(1, 10):
		assert_bool(_n.hat_eigenen_nachweis(_kommando(id))).is_true()

	assert_array(_n.eintraege()).is_empty()


func test_neues_fenster_zaehlt_neu() -> void:
	for id: int in range(1, 5):
		_annehmen(_kommando(id))
	assert_bool(_n.hat_eigenen_nachweis(_kommando(5))).is_false()

	_n.zwischenstand_angelegt(T_Z + 500, 5, null)

	assert_bool(_n.hat_eigenen_nachweis(_kommando(5))).is_true()


func test_ohne_eingriffs_id_ki_und_unwirksame_haben_keinen() -> void:
	var ki: Kommando = _kommando(1)
	ki.besitzer = SPIELER + 1
	var platzhalter: Kommando = _kommando(1)
	platzhalter.platzhalter = true
	var verworfen: Kommando = _kommando(1)
	verworfen.verworfen = true

	for k: Kommando in [null, _kommando(0), ki, platzhalter, verworfen]:
		assert_bool(_n.hat_eigenen_nachweis(k)).is_false()
