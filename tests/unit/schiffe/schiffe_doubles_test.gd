## Prüft die Doubles `EG-Double` und `FN-Double` und die Fixtures von Schiffe und Reisen
## (Story 006, ADR-0008 §3): Kai-Antworten und Zuweisung in Anfragereihenfolge, Protokolle,
## voreingestellte Posten, Häfen 1 bis 6, Klassen K und H, `W1`, `S1`, Gleichheit zweier Bauten.
extends GdUnitTestSuite

const S_A: int = 8388608
const S_B: int = 8388609
const S_C: int = 8388610
const KI_S: int = 20971520


## Zeichnet `kai_zugewiesen` auf.
class SchiffeSpion extends SchiffeApi:
	var gerufen: Array[int] = []

	func kai_zugewiesen(schiff: int) -> void:
		gerufen.append(schiff)

	func takt_geaendert(_linie: int) -> void:
		return

	func linie_aufgeloest(_linie: int) -> void:
		return

	func schiff_anlegen_pruefen(_besitzer: int, _hafen: int, _klasse: int) -> PruefErgebnis:
		return PruefErgebnis.new()

	func schiff_anlegen(_quelle: int, _besitzer: int, _hafen: int, _klasse: int) -> void:
		return


func test_ac1_antworten_in_anfragereihenfolge_und_zuweisung() -> void:
	var eg: EngpassDouble = EngpassDouble.new()
	var spion: SchiffeSpion = SchiffeSpion.new()
	eg.schiffe_setzen(spion)
	assert_int(eg.kais(2)).is_equal(1)
	assert_int(eg.kai_anfragen(S_A, 2)).is_equal(EngpassApi.Antwort.AM_KAI)
	assert_int(eg.kai_anfragen(S_B, 2)).is_equal(EngpassApi.Antwort.WARTEN)
	assert_int(eg.kai_anfragen(S_C, 2)).is_equal(EngpassApi.Antwort.WARTEN)
	assert_array(eg.wartende(2)).is_equal([S_B, S_C])
	eg.kai_freigeben(S_A, 2)
	assert_array(spion.gerufen).is_equal([S_B])
	assert_int(eg.belegt(2)).is_equal(1)
	eg.kai_freigeben(S_B, 2)
	assert_array(spion.gerufen).is_equal([S_B, S_C])
	assert_array(eg.zuweisungen).is_equal([S_B, S_C])


func test_ac1_kaizahl_je_hafen_und_standard() -> void:
	var kais: Dictionary[int, int] = {5: 2}
	var eg: EngpassDouble = EngpassDouble.new(kais)
	assert_int(eg.kais(5)).is_equal(2)
	assert_int(eg.kais(1)).is_equal(1)
	assert_int(eg.kai_anfragen(S_A, 5)).is_equal(EngpassApi.Antwort.AM_KAI)
	assert_int(eg.kai_anfragen(S_B, 5)).is_equal(EngpassApi.Antwort.AM_KAI)
	assert_int(eg.kai_anfragen(S_C, 5)).is_equal(EngpassApi.Antwort.WARTEN)
	assert_int(eg.kai_anfragen(S_A, 1)).is_equal(EngpassApi.Antwort.AM_KAI)


func test_ac1_protokoll_mit_besitzer_hafen_schiff() -> void:
	var eg: EngpassDouble = EngpassDouble.new()
	eg.kai_anfragen(S_A, 2)
	eg.kai_anfragen(KI_S, 2)
	eg.kai_verlassen(KI_S, 2)
	eg.kai_freigeben(S_A, 2)
	assert_int(eg.protokoll.size()).is_equal(4)
	assert_dict(eg.protokoll[0]).is_equal({"aufruf": &"kai_anfragen", "besitzer": 1, "hafen": 2, "schiff": S_A})
	assert_dict(eg.protokoll[1]).is_equal({"aufruf": &"kai_anfragen", "besitzer": 2, "hafen": 2, "schiff": KI_S})
	assert_dict(eg.protokoll[2]).is_equal({"aufruf": &"kai_verlassen", "besitzer": 2, "hafen": 2, "schiff": KI_S})
	assert_dict(eg.protokoll[3]).is_equal({"aufruf": &"kai_freigeben", "besitzer": 1, "hafen": 2, "schiff": S_A})
	assert_array(eg.wartende(2)).is_empty()
	assert_int(eg.anzahl(&"kai_anfragen")).is_equal(2)


func test_ac2_voreingestellte_posten_und_protokoll() -> void:
	var fn: FrachtDouble = FrachtDouble.new()
	var posten: Array[Posten] = [Posten.neu(7, 20, 3), Posten.neu(8, 5, 4)]
	fn.posten_setzen(2, 11, Linie.Richtung.HIN, 25, posten)
	var geholt: Array[Posten] = fn.ladung_holen(2, 11, Linie.Richtung.HIN, 25)
	assert_int(geholt.size()).is_equal(2)
	assert_int(geholt[0].kennung).is_equal(7)
	assert_int(geholt[0].menge_teu).is_equal(20)
	assert_int(geholt[1].ausstieg_hafen).is_equal(4)
	assert_array(fn.ladung_holen(2, 11, Linie.Richtung.ZURUECK, 25)).is_empty()
	assert_array(fn.ladung_holen(2, 11, Linie.Richtung.HIN, 24)).is_empty()
	assert_array(fn.ladung_holen(1, 11, Linie.Richtung.HIN, 25)).is_empty()
	assert_dict(fn.protokoll[0]).is_equal({"aufruf": &"ladung_holen", "hafen": 2, "linie": 11,
			"richtung": Linie.Richtung.HIN, "frei": 25})


func test_ac2_abgeben_zurueck_bedient_protokolliert() -> void:
	var fn: FrachtDouble = FrachtDouble.new()
	var posten: Array[Posten] = [Posten.neu(7, 20, 3)]
	fn.ladung_abgeben(3, posten)
	fn.ladung_zurueck(4, posten)
	fn.linie_bedient(11, true)
	assert_int(fn.protokoll.size()).is_equal(3)
	assert_int(fn.protokoll[0]["hafen"]).is_equal(3)
	assert_int((fn.protokoll[0]["posten"] as Array[Posten])[0].menge_teu).is_equal(20)
	assert_str(fn.protokoll[1]["aufruf"]).is_equal("ladung_zurueck")
	assert_dict(fn.protokoll[2]).is_equal({"aufruf": &"linie_bedient", "linie": 11, "bedient": true})
	assert_int(fn.anzahl(&"ladung_abgeben")).is_equal(1)


func test_ac2_standard_ohne_posten() -> void:
	var fn: FrachtDouble = FrachtDouble.new()
	assert_array(fn.ladung_holen(1, 1, Linie.Richtung.HIN, 100)).is_empty()


func test_modus_sr_20_teu_hoechstens_frei_naechster_hafen() -> void:
	var fn: FrachtDouble = FrachtDouble.new()
	var folge: Array[int] = [1, 4, 6]
	fn.linie_setzen(11, folge)
	fn.sr_modus_setzen(true)
	var a: Array[Posten] = fn.ladung_holen(1, 11, Linie.Richtung.HIN, 120)
	assert_int(a.size()).is_equal(1)
	assert_int(a[0].menge_teu).is_equal(20)
	assert_int(a[0].ausstieg_hafen).is_equal(4)
	var b: Array[Posten] = fn.ladung_holen(6, 11, Linie.Richtung.ZURUECK, 8)
	assert_int(b[0].menge_teu).is_equal(8)
	assert_int(b[0].ausstieg_hafen).is_equal(4)
	assert_int(b[0].kennung).is_not_equal(a[0].kennung)
	assert_array(fn.ladung_holen(6, 11, Linie.Richtung.HIN, 50)).is_empty()
	assert_array(fn.ladung_holen(1, 11, Linie.Richtung.HIN, 0)).is_empty()


func test_ac3_fixture_haefen_klassen_distanzen() -> void:
	var w: WeltLeser = SchiffeFixture.welt_leser()
	assert_array(Array(w.haefen())).is_equal([1, 2, 3, 4, 5, 6])
	assert_bool(w.hat_kennung(&"hafen", SchiffeFixture.UNBEKANNT)).is_false()
	assert_bool(w.hat_kennung(&"klasse", SchiffeFixture.UNBEKANNT)).is_false()
	assert_int(w.feld(&"klasse", SchiffeFixture.KLASSE_K, &"kapazitaet")).is_equal(120)
	assert_int(w.feld(&"klasse", SchiffeFixture.KLASSE_K, &"geschwindigkeit")).is_equal(1200)
	assert_int(w.feld(&"klasse", SchiffeFixture.KLASSE_H, &"kapazitaet")).is_equal(300)
	assert_int(w.feld(&"klasse", SchiffeFixture.KLASSE_H, &"geschwindigkeit")).is_equal(1800)
	assert_int(w.distanz_paare().size()).is_equal(15)
	assert_int(SchiffeFixture.W1.size()).is_equal(15)
	assert_int(w.distanz(1, 2)).is_equal(100)
	assert_int(w.distanz(6, 3)).is_equal(240)
	assert_int(w.distanz(5, 6)).is_equal(120)
	assert_int(w.distanz(1, 3)).is_equal(300)


func test_ac3_regeldaten_s1_wie_datei() -> void:
	var r: SchiffeRegeldaten = SchiffeFixture.regeldaten()
	assert_object(r).is_not_null()
	assert_int(r.zeit_faktor_pm).is_equal(500)
	assert_int(r.grund_s).is_equal(1200)
	assert_int(r.je_teu_s).is_equal(6)
	assert_int(r.fuell_plan_pm).is_equal(500)
	assert_int(r.flotte_max).is_equal(150)
	assert_int(r.anteil_schiffe_pm).is_equal(700)
	var roh: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/schiffe/regeldaten_s1.json"))
	var d: Dictionary = roh
	for i: int in SchiffeRegeldaten.NAMEN.size():
		assert_str(d[String(SchiffeRegeldaten.NAMEN[i])]).is_equal(str(SchiffeFixture.S1[i]))


func test_ac3_zweimal_gebaut_gleich() -> void:
	assert_dict(SchiffeFixture.welt()).is_equal(SchiffeFixture.welt())
	var a: SchiffeRegeldaten = SchiffeFixture.regeldaten()
	var b: SchiffeRegeldaten = SchiffeFixture.regeldaten()
	assert_bool(a != b).is_true()
	assert_int(a.grund_s).is_equal(b.grund_s)
	var w: Dictionary = SchiffeFixture.welt()
	(w["haefen"] as Array).clear()
	assert_int((SchiffeFixture.welt()["haefen"] as Array).size()).is_equal(6)
