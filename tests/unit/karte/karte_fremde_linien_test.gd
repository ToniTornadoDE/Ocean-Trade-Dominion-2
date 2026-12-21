## Karte Story 004: fremde und KI-Linien auf Ebene 3 in Fremd 1 mit 2 dp, ohne Zeichen einer Entscheidung (AC-26).
extends GdUnitTestSuite

const SPIELER: int = 1
const KI: int = 2
const EIGENE: int = (SPIELER << 23) + 1
const KI_LINIE: int = (KI << 23) + 1
const HAUSFARBE: Color = Color("#E0A030")
## Ebenen der Zeichen einer Entscheidung: Hafen (Ringe, Stundenmarken), Bahnen (Messing, Nachweis), Engpass-Marke.
const EBENEN_ENTSCHEIDUNG: Array[int] = [5, 6, 12]

var _w: KarteWerte = null


func before_test() -> void:
	_w = KarteFakes.werte()


func _linie(quelle: int, besitzer: int, haefen: Array[int]) -> EbeneLinien.Route:
	var l: EbeneLinien.Route = EbeneLinien.Route.new()
	l.quelle = quelle
	l.besitzer = besitzer
	l.haefen = haefen
	return l


func _lage(hafen: int) -> Variant:
	return {1: Vector2(100, 100), 2: Vector2(200, 160), 3: Vector2(150, 300)}.get(hafen)


func _ohne_bogen(_von: int, _nach: int) -> PackedVector2Array:
	return PackedVector2Array()


# AC-26: KI-Linie mit Stau und eigene Linie: die KI-Linie ist 2 dp in #9C9888, ohne Ringe, Stundenmarken, Messing,
# Nachweis und Engpass-Marke.
func test_ac26_ki_linie_ist_2_dp_fremd_1_ohne_zeichen_einer_entscheidung() -> void:
	var linien: Array[EbeneLinien.Route] = [_linie(EIGENE, SPIELER, [1, 2]), _linie(KI_LINIE, KI, [2, 3])]
	var liste: Zeichenliste = Zeichenliste.bauen(
			EbeneLinien.bauen(linien, SPIELER, HAUSFARBE, _w, _ohne_bogen, _lage), KarteTransform.new(), 7)
	var ki: Array[Zeichenliste.Eintrag] = []
	var eigen: Array[Zeichenliste.Eintrag] = []
	for e: Zeichenliste.Eintrag in liste.eintraege():
		if e.quelle == KI_LINIE:
			ki.append(e)
		elif e.quelle == EIGENE:
			eigen.append(e)
	assert_int(ki.size()).is_equal(1)
	assert_int(ki[0].ebene).is_equal(Zeichenliste.EBENE_FREMDE_LINIEN)
	assert_str(ki[0].farbe.to_html(false).to_upper()).is_equal("9C9888")
	assert_float(ki[0].strich).is_equal(2.0)
	for e: Zeichenliste.Eintrag in ki:
		assert_bool(EBENEN_ENTSCHEIDUNG.has(e.ebene)).is_false()
	assert_int(eigen.size()).is_equal(1)
	assert_int(eigen[0].ebene).is_equal(Zeichenliste.EBENE_EIGENE_ROUTEN)
	assert_object(eigen[0].farbe).is_equal(HAUSFARBE)
	# Regel 1: Engpass, Prognose und Nachweis nur für den Besitzer des Spielers.
	assert_bool(EbeneLinien.zeichen_erlaubt(KI, SPIELER)).is_false()
	assert_bool(EbeneLinien.zeichen_erlaubt(SPIELER, SPIELER)).is_true()


# Bogen aus den Darstellungsdaten wird übernommen; ohne Hafenlage entfällt der Abschnitt.
func test_bogen_und_fehlende_hafenlage() -> void:
	var bogen: PackedVector2Array = KarteBogen.polylinie(Vector2(100, 100), Vector2(160, 90), Vector2(200, 160))
	var quelle: Callable = func(von: int, nach: int) -> PackedVector2Array:
		return bogen if von == 1 and nach == 2 else PackedVector2Array()
	var linien: Array[EbeneLinien.Route] = [_linie(KI_LINIE, KI, [1, 2, 9])]
	var el: Array[Zeichenliste.Element] = EbeneLinien.bauen(linien, SPIELER, HAUSFARBE, _w, quelle, _lage)
	assert_int(el.size()).is_equal(1)
	assert_int(el[0].punkte.size()).is_equal(KarteBogen.SEGMENTE + 1)
