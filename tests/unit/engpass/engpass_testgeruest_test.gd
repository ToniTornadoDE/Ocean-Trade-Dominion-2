## Prüft das Testgerüst von Engpass (Engpass Story 004, GDD "Testvoraussetzungen"): Fixture `EG-Netz`,
## Regeldaten `E0`, `SR-Double`, `FN-Double` und das Wirtschaft-Double für `erloes_je_teu`.
extends GdUnitTestSuite

const NETZ: String = "res://tests/fixtures/engpass_und_grundsaetze/eg_netz.json"
const E0: String = "res://tests/fixtures/engpass_und_grundsaetze/regeldaten_e0.json"

const S_A: int = 8388608
const S_B: int = 8388609
const S_C: int = 8388610
const KI_S: int = 20971520


func _json(pfad: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(pfad)) as Dictionary


func _zahl(roh: Variant) -> int:
	var e: GanzzahlErgebnis = Ganzzahl.lesen(roh)
	assert_bool(e.ok).is_true()
	return e.wert


func _zahlen(roh: Array) -> Array[int]:
	var ergebnis: Array[int] = []
	for r: Variant in roh:
		ergebnis.append(_zahl(r))
	return ergebnis


func _linie(netz: Dictionary, besitzer: int, name: String) -> Dictionary:
	for b: Dictionary in netz["besitzer"]:
		if _zahl(b["id"]) != besitzer:
			continue
		for l: Dictionary in b["linien"]:
			if l["name"] == name:
				return l
	return {}


# AC-1: E0 besteht die Prüfung aus Story 001.
func test_ac1_regeldaten_e0_bestehen_die_pruefung() -> void:
	var daten: Dictionary = _json(E0)
	var bezug: Dictionary = daten["bezug"]
	var p: EngpassRegeldaten.Pruefung = EngpassRegeldaten.aus_abschnitt(
		daten["engpass"] as Dictionary,
		_zahl(bezug["grund_s"]), _zahl(bezug["je_teu_s"]),
		_zahl(bezug["kapazitaet_max"]), _zahl(bezug["kapazitaet_min"]))
	assert_bool(p.ok()).is_true()
	assert_array(p.warnungen).is_empty()


# AC-1: Häfen 1 bis 6, Distanzen W1, Kennung 99, Klassen K und H.
func test_ac1_netz_haefen_distanzen_unbekannt_und_klassen() -> void:
	var netz: Dictionary = _json(NETZ)
	assert_array(_zahlen(netz["haefen"] as Array)).is_equal([1, 2, 3, 4, 5, 6])
	assert_array(_zahlen(netz["haefen"] as Array)).is_equal(SchiffeFixture.HAEFEN)
	assert_str(netz["distanzen"] as String).is_equal("W1")
	assert_int(SchiffeFixture.W1.size()).is_equal(15)
	assert_int(_zahl(netz["unbekannt"])).is_equal(99)
	assert_int(_zahl(netz["unbekannt"])).is_equal(SchiffeFixture.UNBEKANNT)
	var klassen: Array = netz["klassen"]
	assert_int(klassen.size()).is_equal(2)
	var k: Dictionary = klassen[0]
	var h: Dictionary = klassen[1]
	assert_str(k["name"] as String).is_equal("K")
	assert_int(_zahl(k["id"])).is_equal(SchiffeFixture.KLASSE_K)
	assert_int(_zahl(k["kapazitaet"])).is_equal(120)
	assert_str(h["name"] as String).is_equal("H")
	assert_int(_zahl(h["id"])).is_equal(SchiffeFixture.KLASSE_H)
	assert_int(_zahl(h["kapazitaet"])).is_equal(300)


# AC-1: Besitzer 1 mit X, Y, Z (takt_s 21600), Besitzer 2 mit N; Umsteigehäfen.
func test_ac1_netz_besitzer_und_linien() -> void:
	var netz: Dictionary = _json(NETZ)
	var erwartet: Dictionary = {"X": [1, 2], "Y": [2, 3], "Z": [3, 4]}
	for name: String in erwartet:
		var l: Dictionary = _linie(netz, SchiffeFixture.BESITZER_SPIELER, name)
		assert_array(_zahlen(l["haefen"] as Array)).is_equal(erwartet[name] as Array)
		assert_int(_zahl(l["takt_s"])).is_equal(21600)
	var n: Dictionary = _linie(netz, SchiffeFixture.BESITZER_KI, "N")
	assert_array(_zahlen(n["haefen"] as Array)).is_equal([5, 6])
	assert_int(_zahl(n["takt_s"])).is_equal(21600)
	assert_dict(_linie(netz, SchiffeFixture.BESITZER_KI, "X")).is_empty()
	var besitzer: Array = netz["besitzer"]
	assert_array(_zahlen((besitzer[0] as Dictionary)["umsteigehaefen"] as Array)).is_equal([2, 3])


# AC-1: start_kais 1, an Hafen 5 2.
func test_ac1_netz_start_kais() -> void:
	var kais: Dictionary = (_json(NETZ))["start_kais"]
	assert_int(_zahl(kais["standard"])).is_equal(1)
	var je_hafen: Dictionary = kais["hafen"]
	assert_array(je_hafen.keys()).contains_exactly(["5"])
	assert_int(_zahl(je_hafen["5"])).is_equal(2)


# AC-2: SR-Double ruft die Folge in der vorgegebenen Reihenfolge und protokolliert die Zuweisung.
func test_ac2_sr_double_ruft_folge_und_protokolliert_zuweisung_mit_sekunde() -> void:
	var sr: EgSrDouble = EgSrDouble.new()
	var eg: EngpassDouble = EngpassDouble.new()
	eg.schiffe_setzen(sr)
	var folge: Array[EgSrDouble.Schritt] = [
		EgSrDouble.Schritt.neu(EgSrDouble.KAI_ANFRAGEN, S_A, 2, 100),
		EgSrDouble.Schritt.neu(EgSrDouble.KAI_ANFRAGEN, S_B, 2, 200),
		EgSrDouble.Schritt.neu(EgSrDouble.KAI_ANFRAGEN, S_C, 2, 300),
		EgSrDouble.Schritt.neu(EgSrDouble.KAI_VERLASSEN, S_C, 2, 400),
		EgSrDouble.Schritt.neu(EgSrDouble.KAI_FREIGEBEN, S_A, 2, 500),
	]
	var lauf: Array[EgSrDouble.Ausfuehrung] = sr.folge_ausfuehren(eg, folge)
	assert_int(lauf.size()).is_equal(5)
	assert_array(_aufrufe(eg)).is_equal([
		[&"kai_anfragen", S_A], [&"kai_anfragen", S_B], [&"kai_anfragen", S_C],
		[&"kai_verlassen", S_C], [&"kai_freigeben", S_A]])
	assert_int(lauf[0].antwort).is_equal(EngpassApi.Antwort.AM_KAI)
	assert_int(lauf[1].antwort).is_equal(EngpassApi.Antwort.WARTEN)
	assert_int(lauf[2].antwort).is_equal(EngpassApi.Antwort.WARTEN)
	assert_int(lauf[3].antwort).is_equal(EgSrDouble.OHNE_ANTWORT)
	assert_int(sr.zuweisungen.size()).is_equal(1)
	assert_int(sr.zuweisungen[0].schiff).is_equal(S_B)
	assert_int(sr.zuweisungen[0].sekunde).is_equal(500)
	assert_array(sr.zugewiesene_schiffe()).is_equal([S_B])


# AC-2: je Schiff quelle, Besitzer, Linie, takt_h und Lösch-Menge.
func test_ac2_sr_double_liefert_schiffsdaten() -> void:
	var sr: EgSrDouble = EgSrDouble.new()
	sr.schiff_eintragen(S_A, SchiffeFixture.BESITZER_SPIELER, 1, 6, 120)
	sr.schiff_eintragen(KI_S, SchiffeFixture.BESITZER_KI, 4, 12, 300)
	assert_int(sr.besitzer_von(S_A)).is_equal(1)
	assert_int(sr.linie_von(S_A)).is_equal(1)
	assert_int(sr.takt_h_von(S_A)).is_equal(6)
	assert_int(sr.loesch_menge_von(S_A)).is_equal(120)
	assert_int(sr.besitzer_von(KI_S)).is_equal(2)
	assert_int(sr.takt_h_von(KI_S)).is_equal(12)
	assert_int(sr.loesch_menge_von(KI_S)).is_equal(300)
	# Unbekanntes Schiff: alles 0.
	assert_int(sr.besitzer_von(S_C)).is_equal(0)
	assert_int(sr.loesch_menge_von(S_C)).is_equal(0)


# AC-2: Zuweisungen mehrerer Freigaben stehen in Reihenfolge mit je eigener Sekunde.
func test_ac2_sr_double_mehrere_zuweisungen_in_reihenfolge() -> void:
	var sr: EgSrDouble = EgSrDouble.new()
	var eg: EngpassDouble = EngpassDouble.new()
	eg.schiffe_setzen(sr)
	var folge: Array[EgSrDouble.Schritt] = [
		EgSrDouble.Schritt.neu(EgSrDouble.KAI_ANFRAGEN, S_A, 2, 10),
		EgSrDouble.Schritt.neu(EgSrDouble.KAI_ANFRAGEN, S_B, 2, 20),
		EgSrDouble.Schritt.neu(EgSrDouble.KAI_ANFRAGEN, S_C, 2, 30),
		EgSrDouble.Schritt.neu(EgSrDouble.KAI_FREIGEBEN, S_A, 2, 40),
		EgSrDouble.Schritt.neu(EgSrDouble.KAI_FREIGEBEN, S_B, 2, 50),
	]
	sr.folge_ausfuehren(eg, folge)
	assert_array(sr.zugewiesene_schiffe()).is_equal([S_B, S_C])
	assert_int(sr.zuweisungen[0].sekunde).is_equal(40)
	assert_int(sr.zuweisungen[1].sekunde).is_equal(50)


# AC-3: wartende Ladung je (Besitzer, Hafen), Standard 0.
func test_ac3_fn_double_liefert_eingestellte_ladung_standard_null() -> void:
	var fn: EgFnDouble = EgFnDouble.new()
	assert_int(fn.wartend_b(1, 2)).is_equal(0)
	fn.wartend_setzen(1, 2, 780)
	fn.wartend_setzen(2, 2, 40)
	assert_int(fn.wartend_b(1, 2)).is_equal(780)
	assert_int(fn.wartend_b(2, 2)).is_equal(40)
	assert_int(fn.wartend_b(1, 3)).is_equal(0)
	fn.wartend_setzen(1, 2, 0)
	assert_int(fn.wartend_b(1, 2)).is_equal(0)


# AC-3: jede Antwort auf lade_regeln wird protokolliert.
func test_ac3_fn_double_protokolliert_antworten_auf_lade_regeln() -> void:
	var fn: EgFnDouble = EgFnDouble.new()
	var eg: EngpassDouble = EngpassDouble.new()
	var r1: LadeRegeln = fn.lade_regeln_abfragen(eg, 1, 2)
	var r2: LadeRegeln = fn.lade_regeln_abfragen(eg, 2, 5)
	assert_int(fn.antworten.size()).is_equal(2)
	assert_int(fn.antworten[0].besitzer).is_equal(1)
	assert_int(fn.antworten[0].hafen).is_equal(2)
	assert_object(fn.antworten[0].regeln).is_same(r1)
	assert_int(fn.antworten[1].besitzer).is_equal(2)
	assert_int(fn.antworten[1].hafen).is_equal(5)
	assert_object(fn.antworten[1].regeln).is_same(r2)


# AC-4: erloes_je_teu = erloes_grund + erloes_je_sm * sm aus W1.
func test_ac4_erloes_je_teu_aus_grund_und_distanz() -> void:
	var wirtschaft: Dictionary = (_json(NETZ))["wirtschaft"]
	var wa: WaErloesDouble = WaErloesDouble.new(
		_zahl(wirtschaft["erloes_grund"]), _zahl(wirtschaft["erloes_je_sm"]))
	assert_int(wa.erloes_je_teu(1, 2)).is_equal(2000 + 50 * 100)
	assert_int(wa.erloes_je_teu(1, 3)).is_equal(2000 + 50 * 300)
	assert_int(wa.erloes_je_teu(2, 3)).is_equal(2000 + 50 * 200)
	# Symmetrisch und für jedes Paar aus W1 gleich der Formel.
	assert_int(wa.erloes_je_teu(3, 1)).is_equal(17000)
	for d: Array in SchiffeFixture.W1:
		assert_int(wa.erloes_je_teu(d[1], d[0])).is_equal(2000 + 50 * (d[2] as int))


# AC-4: Randfälle: gleicher Hafen, unbekannter Hafen.
func test_ac4_erloes_je_teu_gleicher_und_unbekannter_hafen_ist_null() -> void:
	var wa: WaErloesDouble = WaErloesDouble.new(2000, 50)
	assert_int(wa.erloes_je_teu(2, 2)).is_equal(0)
	assert_int(wa.erloes_je_teu(1, SchiffeFixture.UNBEKANNT)).is_equal(0)


func _aufrufe(eg: EngpassDouble) -> Array:
	var ergebnis: Array = []
	for e: Dictionary in eg.protokoll:
		ergebnis.append([e["aufruf"], e["schiff"]])
	return ergebnis
