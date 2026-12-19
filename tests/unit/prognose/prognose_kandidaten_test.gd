## Prognose Story 007: die reine Funktion [PrognoseKandidaten] (GDD prognose.md Regeln 1 und 2). AC-1 bis AC-4 gegen die
## echte Prognose und den echten Kern stehen in `tests/integration/prognose/prognose_kandidaten_lauf_test.gd`.
extends GdUnitTestSuite

const OBERFLAECHE: GDScript = preload("res://tests/fixtures/prognose/prognose_oberflaechen_double.gd")
const P0: GDScript = preload("res://tests/fixtures/prognose/prognose_p0.gd")

const TAKT: StringName = &"takt_setzen"
const SCHIFFSZAHL: StringName = &"schiffszahl_setzen"
const GRUNDSATZ: StringName = &"grundsatz_setzen"
const SPIELER: int = 1
const KI: int = 2


func _filtern(geliefert: Array[Kommando]) -> Array[Kommando]:
	return PrognoseKandidaten.filtern(geliefert, P0.MASSNAHMEN_JE_BRENNPUNKT)


func test_filtern_zwei_massnahmen_bleiben_in_lieferreihenfolge_und_unveraendert() -> void:
	var b: Kommando = OBERFLAECHE.kommando(TAKT, SPIELER, 2)
	var a: Kommando = OBERFLAECHE.kommando(SCHIFFSZAHL, SPIELER, 3)
	var rechnet: Array[Kommando] = _filtern([b, a] as Array[Kommando])
	assert_int(rechnet.size()).is_equal(2)
	assert_bool(rechnet[0] == b and rechnet[1] == a).is_true()


func test_filtern_sheet_mit_einer_gesperrten_massnahme_ergibt_zwei_kandidaten() -> void:
	var angeboten: Array[Kommando] = [OBERFLAECHE.kommando(TAKT, SPIELER, 1), OBERFLAECHE.kommando(SCHIFFSZAHL, SPIELER, 2),
			OBERFLAECHE.kommando(GRUNDSATZ, SPIELER, 3)]
	var rechnet: Array[Kommando] = _filtern(OBERFLAECHE.brennpunkt_sheet(angeboten, [false, true, false] as Array[bool]))
	assert_int(rechnet.size()).is_equal(2)
	assert_bool(rechnet[0] == angeboten[0] and rechnet[1] == angeboten[2]).is_true()


func test_filtern_vier_kandidaten_rechnet_die_ersten_drei_in_lieferreihenfolge() -> void:
	var geliefert: Array[Kommando] = []
	for i: int in 4:
		geliefert.append(OBERFLAECHE.kommando(TAKT, SPIELER, i))
	var rechnet: Array[Kommando] = _filtern(geliefert)
	assert_int(rechnet.size()).is_equal(3)
	for i: int in 3:
		assert_bool(rechnet[i] == geliefert[i]).is_true()
	assert_bool(rechnet.has(geliefert[3])).is_false()


# Das Begrenzen zählt nach dem Verwerfen: ohne Prognose zählt nicht mit.
func test_filtern_verwirft_zuerst_und_begrenzt_danach() -> void:
	var geliefert: Array[Kommando] = [OBERFLAECHE.kommando(&"schiff_kaufen"), OBERFLAECHE.kommando(TAKT),
			OBERFLAECHE.kommando(SCHIFFSZAHL), OBERFLAECHE.kommando(GRUNDSATZ), OBERFLAECHE.kommando(TAKT, SPIELER, 9)]
	var rechnet: Array[Kommando] = PrognoseKandidaten.filtern(geliefert, 3)
	assert_int(rechnet.size()).is_equal(3)
	assert_bool(rechnet[0] == geliefert[1] and rechnet[2] == geliefert[3]).is_true()


func test_filtern_massnahmenarten_ergeben_je_einen_kandidaten() -> void:
	for art: StringName in [GRUNDSATZ, TAKT, SCHIFFSZAHL]:
		assert_int(_filtern(OBERFLAECHE.einzelne_aenderung(OBERFLAECHE.kommando(art))).size()).override_failure_message(String(art)).is_equal(1)


func test_filtern_kommandos_ohne_prognose_ergeben_keinen_kandidaten() -> void:
	for art: StringName in [&"schiff_kaufen", &"linie_kaufen", &"kai_kaufen", &"region_erschliessen", &"linie_aufloesen"]:
		assert_int(_filtern([OBERFLAECHE.kommando(art)] as Array[Kommando]).size()).override_failure_message(String(art)).is_equal(0)


func test_filtern_ki_kommando_einer_massnahmenart_wird_verworfen() -> void:
	for art: StringName in [TAKT, SCHIFFSZAHL, GRUNDSATZ]:
		assert_int(_filtern([OBERFLAECHE.kommando(art, KI)] as Array[Kommando]).size()).is_equal(0)


func test_filtern_ohne_kandidaten_und_null_eintrag_ergibt_leere_liste() -> void:
	assert_int(_filtern([] as Array[Kommando]).size()).is_equal(0)
	assert_int(_filtern([null] as Array[Kommando]).size()).is_equal(0)
	assert_int(PrognoseKandidaten.fork_anzahl([] as Array[Kommando], 3)).is_equal(0)


func test_filtern_gibt_eine_kopie_und_laesst_die_eingabe_unveraendert() -> void:
	var geliefert: Array[Kommando] = [OBERFLAECHE.kommando(&"schiff_kaufen"), OBERFLAECHE.kommando(TAKT)]
	var rechnet: Array[Kommando] = _filtern(geliefert)
	assert_int(geliefert.size()).is_equal(2)
	rechnet.clear()
	assert_int(geliefert.size()).is_equal(2)


func test_filtern_massnahmen_je_brennpunkt_null_oder_weniger_ergibt_keine_kandidaten() -> void:
	var geliefert: Array[Kommando] = [OBERFLAECHE.kommando(TAKT)]
	assert_int(PrognoseKandidaten.filtern(geliefert, 0).size()).is_equal(0)
	assert_int(PrognoseKandidaten.filtern(geliefert, -1).size()).is_equal(0)


func test_fork_anzahl_ist_null_ohne_kandidat_sonst_kandidaten_plus_basis() -> void:
	var drei: Array[Kommando] = [OBERFLAECHE.kommando(TAKT), OBERFLAECHE.kommando(SCHIFFSZAHL), OBERFLAECHE.kommando(GRUNDSATZ)]
	assert_int(PrognoseKandidaten.fork_anzahl(drei, 3)).is_equal(4)
	assert_int(PrognoseKandidaten.fork_anzahl([OBERFLAECHE.kommando(&"schiff_kaufen")] as Array[Kommando], 3)).is_equal(0)


# Die Art-Literale der Prognose stimmen mit den Arten der Besitzer-Systeme überein (die Prognose selbst nennt die
# Klassen nicht, ADR-0005 §8; der Test darf sie nennen).
func test_arten_mit_prognose_gleichen_den_arten_der_besitzer_systeme() -> void:
	var erwartet: Array[StringName] = [Liniennetz.ART_TAKT_SETZEN, SchiffeSystem.ART_SCHIFFSZAHL_SETZEN, Engpass.ART_GRUNDSATZ_SETZEN]
	assert_array(PrognoseKandidaten.ARTEN_MIT_PROGNOSE).contains_exactly_in_any_order(erwartet)


# Sperrfilterung: Dieser Test deckt sie nicht ab. Der Oberflächen-Double lässt gesperrte Maßnahmen weg; ob die Oberfläche
# oder die Prognose sie verwirft, regelt der Katalog von Brennpunkte (brennpunkte/013).
func test_oberflaechen_double_prueft_die_laenge_der_sperrliste() -> void:
	var angeboten: Array[Kommando] = [OBERFLAECHE.kommando(TAKT)]
	assert_int(OBERFLAECHE.brennpunkt_sheet(angeboten, [false] as Array[bool]).size()).is_equal(1)
	assert_int(OBERFLAECHE.brennpunkt_sheet(angeboten, [true] as Array[bool]).size()).is_equal(0)
