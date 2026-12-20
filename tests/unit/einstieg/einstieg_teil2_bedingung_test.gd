## Prüft [Teil2Bedingung] (einstieg/009, AC-1 bis AC-3; GDD Einstieg AC-9, AC-10; ADR-0013 V3, V4).
## Reine Zustandslogik über [FakeTeil2Quellen]; ohne Host, ohne Datei, mit injizierter Zeitquelle.
extends GdUnitTestSuite

const FakeQuellen: GDScript = preload("res://tests/support/fakes/fake_teil2_quellen.gd")

var _quellen: FakeTeil2Quellen
var _fortschritt: EinstiegFortschritt
var _bereit: bool
var _treffer: Array[int]


func before_test() -> void:
	_bereit = true
	_treffer = []
	_quellen = FakeQuellen.new()
	_quellen.liste([false] as Array[bool], [true] as Array[bool])
	_fortschritt = EinstiegFortschritt.new()
	_fortschritt.teil1_setzen(true)


const TEXTE_FIXTURE: String = """{"hinweisband_ohne_speicher": "a", "anleitung_titel": "b", "anleitung_sicherheit": "c",
"anleitung_haltbarkeit": "d", "anleitung_knopf": "e", "anleitung_schritte_ios": ["1", "2", "3"],
"anleitung_schritte_allgemein": ["1", "2", "3"]}"""


## Schließzeiten der Startwerte (ADR-0013): halten 400, ein Fenster 1 000, zwei Fenster 1 600.
func _start_zeiten() -> NachweisSchliesszeiten:
	return NachweisSchliesszeiten.new(400, 1000, 1600)


## Schließzeiten mit anderen Werten (Summe 2 500).
func _andere_zeiten() -> NachweisSchliesszeiten:
	return NachweisSchliesszeiten.new(500, 1000, 2000)


func _bedingung(zeiten: NachweisSchliesszeiten = null) -> Teil2Bedingung:
	var z: NachweisSchliesszeiten = zeiten if zeiten != null else _start_zeiten()
	var b: Teil2Bedingung = Teil2Bedingung.new(_fortschritt, z, _quellen, func() -> bool: return _bereit)
	b.teil2_beginnt.connect(func(i: int) -> void: _treffer.append(i))
	return b


# AC-1: alle wahr
func test_alle_bedingungen_wahr_beginnt_teil2() -> void:
	var b: Teil2Bedingung = _bedingung()
	b.ruhe_betreten()
	assert_array(_treffer).is_equal([0])
	assert_bool(b.ist_begonnen()).is_true()


func test_beginn_nur_einmal_bis_zuruecksetzen() -> void:
	var b: Teil2Bedingung = _bedingung()
	b.ruhe_betreten()
	b.brennpunktliste_geaendert()
	assert_array(_treffer).has_size(1)
	b.zuruecksetzen()
	b.teil1_beendet()
	assert_array(_treffer).has_size(2)


# AC-1: je eine Bedingung einzeln falsch
func test_je_eine_falsche_bedingung_verhindert_teil2() -> void:
	var faelle: Dictionary = {
		"teil1_fertig false": func() -> void: _fortschritt.teil1_setzen(false),
		"teil2_fertig true": func() -> void: _fortschritt.teil2_setzen(true),
		"17 in Folge": func() -> void: _quellen.ruhe = false,
		"Lauf": func() -> void: _quellen.lauf = true,
		"Einstieg in Teil 1": func() -> void: _bereit = false,
		"Nachweis in Bereit": func() -> void: _quellen.nachweis = true,
		"Nachholen": func() -> void: _quellen.live = false,
		"kein Brennpunkt": func() -> void: _quellen.liste([] as Array[bool], [] as Array[bool]),
		"bearbeitet": func() -> void: _quellen.liste([true] as Array[bool], [true] as Array[bool]),
		"keine Massnahme": func() -> void: _quellen.liste([false] as Array[bool], [false] as Array[bool]),
	}
	for name: String in faelle:
		before_test()
		(faelle[name] as Callable).call()
		var b: Teil2Bedingung = _bedingung()
		b.ruhe_betreten()
		b.brennpunktliste_geaendert()
		b.teil1_beendet()
		assert_bool(b.ist_begonnen()).override_failure_message("beginnt trotz: " + name).is_false()
		assert_bool(b.bedingung_gilt()).override_failure_message("gilt trotz: " + name).is_false()


func test_ohne_fortschritt_oder_bereit_quelle_beginnt_nichts() -> void:
	var b: Teil2Bedingung = Teil2Bedingung.new(null, _start_zeiten(), _quellen, Callable())
	b.ruhe_betreten()
	assert_bool(b.ist_begonnen()).is_false()


# AC-2: Formel
func test_warten_ms_summe_und_reduzierte_bewegung() -> void:
	var b: Teil2Bedingung = _bedingung(_start_zeiten())
	assert_int(b.warten_ms(false)).is_equal(2000)
	assert_int(b.warten_ms(true)).is_equal(0)
	assert_int(_bedingung(_andere_zeiten()).warten_ms(false)).is_equal(2500)


# AC-2: Wartezeit, dann ohne neuen Eintritt in Ruhe
func test_nach_gesehen_wartet_teil2_und_beginnt_dann_ohne_neuen_eintritt() -> void:
	var b: Teil2Bedingung = _bedingung()
	_quellen.nachweis = true
	b.ruhe_betreten()
	assert_bool(b.ist_begonnen()).is_false()
	_quellen.zeit_ms = 10_000
	_quellen.nachweis = false
	b.nachweis_gesehen()
	assert_bool(b.ist_schliessen_aktiv()).is_true()
	b.ruhe_betreten()
	_quellen.zeit_ms = 11_999
	b.tick()
	assert_bool(b.ist_begonnen()).is_false()
	_quellen.zeit_ms = 12_000
	b.tick()
	assert_array(_treffer).is_equal([0])
	assert_bool(b.ist_schliessen_aktiv()).is_false()


func test_wartezeit_folgt_den_schliesszeiten() -> void:
	var b: Teil2Bedingung = _bedingung(_andere_zeiten())
	b.nachweis_gesehen()
	_quellen.zeit_ms = 2499
	b.tick()
	assert_bool(b.ist_begonnen()).is_false()
	_quellen.zeit_ms = 2500
	b.tick()
	assert_bool(b.ist_begonnen()).is_true()


func test_reduzierte_bewegung_beginnt_sofort() -> void:
	var b: Teil2Bedingung = _bedingung()
	_quellen.reduziert = true
	b.nachweis_gesehen()
	assert_array(_treffer).is_equal([0])


# AC-3
func test_zweiter_brennpunkt_wenn_erster_ohne_massnahme() -> void:
	_quellen.liste([false, false] as Array[bool], [false, true] as Array[bool])
	var b: Teil2Bedingung = _bedingung()
	b.ruhe_betreten()
	assert_array(_treffer).is_equal([1])


func test_passender_brennpunkt_in_ruhe_beginnt_ohne_wechsel_von_17() -> void:
	_quellen.liste([] as Array[bool], [] as Array[bool])
	var b: Teil2Bedingung = _bedingung()
	b.ruhe_betreten()
	assert_bool(b.ist_begonnen()).is_false()
	_quellen.liste([false] as Array[bool], [true] as Array[bool])
	b.brennpunktliste_geaendert()
	assert_array(_treffer).is_equal([0])
	assert_bool(_quellen.ruhe).is_true()


# Einstieg reicht die Schließzeiten durch
func test_einstieg_baut_bedingung_mit_seinen_schliesszeiten() -> void:
	var e: Einstieg = Einstieg.new(EinstiegTexte.aus_text(TEXTE_FIXTURE))
	assert_object(e.teil2_bedingung_bauen(_quellen)).is_null()
	e.fortschritt = _fortschritt
	e.nachweis_schliesszeiten = _andere_zeiten()
	var b: Teil2Bedingung = e.teil2_bedingung_bauen(_quellen)
	assert_int(b.warten_ms(false)).is_equal(2500)


func test_einstieg_haelt_die_instanz_und_baut_sie_nur_einmal() -> void:
	var e: Einstieg = Einstieg.new(EinstiegTexte.aus_text(TEXTE_FIXTURE))
	e.fortschritt = _fortschritt
	e.nachweis_schliesszeiten = _start_zeiten()
	assert_object(e.teil2_bedingung_bauen(_quellen)).is_same(e.teil2_bedingung_bauen(_quellen))


# GDD AC-9: Nachweis wird während Teil 1 Bereit
func test_nachweis_bereit_waehrend_teil1_beendet_wartet_dann_auf_schliessen() -> void:
	var b: Teil2Bedingung = _bedingung()
	_bereit = false
	_quellen.nachweis = true
	b.ruhe_betreten()
	_bereit = true
	b.teil1_beendet()
	assert_bool(b.ist_begonnen()).is_false()
	_quellen.nachweis = false
	_quellen.zeit_ms = 5000
	b.nachweis_gesehen()
	b.teil1_beendet()
	assert_bool(b.ist_begonnen()).is_false()
	_quellen.zeit_ms = 5000 + b.warten_ms(false) - 1
	b.tick()
	assert_bool(b.ist_begonnen()).is_false()
	_quellen.zeit_ms = 5000 + b.warten_ms(false)
	b.tick()
	assert_array(_treffer).is_equal([0])


# GDD AC-9: passender Brennpunkt entsteht während Teil 1
func test_brennpunkt_waehrend_teil1_loest_beim_ende_von_teil1_den_start_aus() -> void:
	var b: Teil2Bedingung = _bedingung()
	_bereit = false
	_quellen.liste([] as Array[bool], [] as Array[bool])
	b.ruhe_betreten()
	_quellen.liste([false] as Array[bool], [true] as Array[bool])
	assert_bool(b.ist_begonnen()).is_false()
	_bereit = true
	b.teil1_beendet()
	assert_array(_treffer).is_equal([0])


# Entscheidung: ein zweiter Wechsel während der Wartezeit startet sie nicht neu
func test_zweiter_wechsel_nach_gesehen_startet_die_wartezeit_nicht_neu() -> void:
	var b: Teil2Bedingung = _bedingung()
	_quellen.zeit_ms = 1000
	b.nachweis_gesehen()
	_quellen.zeit_ms = 2000
	b.nachweis_gesehen()
	_quellen.zeit_ms = 1000 + b.warten_ms(false)
	b.tick()
	assert_array(_treffer).is_equal([0])
