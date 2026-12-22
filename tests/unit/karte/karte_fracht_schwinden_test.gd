## Frachtpunkte in Bewegung (Story karte/020; Fracht AC-62, AC-63, Logik-Teil): Schwinden in 200 ms nur, wenn ein eigenes
## Schiff am Kai lädt; fremdes Schiff, steigende Ladung und reduzierte Bewegung wechseln die Stufe ohne Übergang; im Lauf
## keine Punkte, nach `ende()` der Endstand ohne Schwinden.
extends GdUnitTestSuite

const SPIELER: int = 1
const FREMD: int = 2
const HAFEN: int = 3
const LAGEN: Dictionary = {1: Vector2(100, 150), 3: Vector2(200, 400), 4: Vector2(300, 650)}

var _w: KarteWerte
var _reduziert: bool = false
var _ms: int = 0
var _fracht: KarteFakes.FakeFracht
var _schiffe: KarteFakes.FakeSchiffe


func before_test() -> void:
	_w = KarteFakes.werte()
	_reduziert = false
	_ms = 0


# Fracht AC-62: 600 TEU, ein eigenes Schiff lädt 240: 000 ms 5 Punkte, 100 ms Zwischenstand, 200 ms 3 Punkte.
func test_ac62_eigenes_schiff_schwindet_in_200_ms() -> void:
	var karte: Karte = _karte(SPIELER)
	assert_array(_alphas(karte)).is_equal([1.0, 1.0, 1.0, 1.0, 1.0])
	_teu(360)
	karte._process(0.0)
	var a0: Array = _alphas(karte)
	assert_int(a0.size()).is_equal(5)
	_ms += 100
	karte._process(0.1)
	var a1: Array = _alphas(karte)
	assert_int(a1.size()).is_equal(5)
	assert_float(a1[4]).is_between(0.3, 0.7)
	assert_float(a1[0]).is_equal(1.0)
	_ms += 100
	karte._process(0.1)
	assert_array(_alphas(karte)).is_equal([1.0, 1.0, 1.0])


# Fracht AC-62: lädt ein fremdes Schiff, wechselt die Stufe ohne Übergang.
func test_ac62_fremdes_schiff_ohne_uebergang() -> void:
	var karte: Karte = _karte(FREMD)
	_teu(360)
	karte._process(0.0)
	assert_array(_alphas(karte)).is_equal([1.0, 1.0, 1.0])


# Fracht AC-62: neue Ladung über eine Stufe erscheint ohne Übergang.
func test_ac62_steigende_ladung_ohne_uebergang() -> void:
	var karte: Karte = _karte(SPIELER)
	_teu(360)
	_ms += 300
	karte._process(0.0)
	_ms += 300
	karte._process(0.0)
	_teu(600)
	karte._process(0.0)
	assert_array(_alphas(karte)).is_equal([1.0, 1.0, 1.0, 1.0, 1.0])


# Fracht AC-63: bei reduzierter Bewegung wechselt die Stufe ohne Übergang.
func test_ac63_reduzierte_bewegung_ohne_uebergang() -> void:
	_reduziert = true
	var karte: Karte = _karte(SPIELER)
	_teu(360)
	karte._process(0.0)
	assert_array(_alphas(karte)).is_equal([1.0, 1.0, 1.0])


# Fracht AC-63: im Lauf keine Punkte; nach `ende()` der Endstand ohne Schwinden.
func test_ac63_lauf_ohne_punkte_rueckkehr_mit_endstand() -> void:
	_reduziert = true
	var karte: Karte = _karte(SPIELER)
	karte.lauf(true)
	_teu(360)
	karte._process(0.0)
	assert_array(_alphas(karte)).is_empty()
	karte.ende()
	karte._process(0.0)
	assert_array(_alphas(karte)).is_equal([1.0, 1.0, 1.0])


func _karte(besitzer: int) -> Karte:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, SPIELER, [1, 3, 4])
	_fracht = KarteFakes.FakeFracht.new()
	_fracht.wege[Vector2i(HAFEN, 4)] = true
	_teu(600)
	_schiffe = KarteFakes.FakeSchiffe.new()
	var s: SchiffeLesesicht.SchiffSicht = SchiffeLesesicht.SchiffSicht.new()
	s.quelle = 1
	s.besitzer = besitzer
	s.zustand = SchiffeLesesicht.ZUSTAND_AM_KAI
	s.hafen = HAFEN
	s.ladung_teu = 240
	_schiffe.liste.append(s)
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: _schiffe, Karte.SICHT_FRACHT: _fracht}
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), func() -> bool: return _reduziert,
			KarteSeams.new(), KarteHostPort.new(), _w)
	karte.zeit_quelle_setzen(func() -> int: return _ms)
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteFakes.weltdaten(LAGEN))
	karte._process(0.0)
	var n: int = 0
	while karte.platzwahl_laeuft() and n < 50:
		karte._process(0.0)
		n += 1
	return karte


func _teu(menge: int) -> void:
	_fracht.je_ziel[HAFEN] = {4: menge}


# Deckkraft der Punkte (Kreise) am Prüfhafen, gerundet auf 0,01.
func _alphas(karte: Karte) -> Array:
	var aus: Array = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_FRACHTPUNKTE and e.form == Zeichenliste.FORM_KREIS and e.quelle == HAFEN:
			aus.append(snappedf(e.farbe.a, 0.01))
	return aus
