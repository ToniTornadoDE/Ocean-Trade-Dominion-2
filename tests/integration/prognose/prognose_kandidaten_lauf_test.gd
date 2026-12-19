## Prognose Story 007: AC-1 bis AC-4 gegen die echte Prognose und den echten Kern ([EchterKernAufbau]).
## Die Oberfläche (Oberflächen-Double) liefert geprüfte Kandidaten an `lauf_anfordern`; `anforderungen_verarbeiten(kern)`
## legt die Forks an.
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")
const OBERFLAECHE: GDScript = preload("res://tests/fixtures/prognose/prognose_oberflaechen_double.gd")

const TAKT: StringName = &"takt_setzen"
const SCHIFFSZAHL: StringName = &"schiffszahl_setzen"
const GRUNDSATZ: StringName = &"grundsatz_setzen"
const SPIELER: int = 1
const KI: int = 2
const PROGNOSE_PFAD: String = "res://src/systeme/prognose/"

var _a: EchterKernAufbau
var _p: Prognose


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()
	_p = _a.kern.prognose as Prognose
	EINSTELLUNGEN.verdrahten(_p)


func _starten(quelle: StringName, geliefert: Array[Kommando]) -> int:
	var nummer: int = _p.lauf_anfordern(quelle, geliefert, &"oeffnen")
	_p.anforderungen_verarbeiten(_a.kern)
	return nummer


# Der Quelltext der Prognose ruft `kommando_pruefen` nirgends (Kommentarzeilen zählen nicht).
func _quelltexte_pruefen_nie(pfad: String) -> bool:
	for datei: String in DirAccess.get_files_at(pfad):
		if datei.ends_with(".gd"):
			for zeile: String in FileAccess.get_file_as_string(pfad + datei).split("\n"):
				if not zeile.strip_edges().begins_with("#") and zeile.contains("kommando_pruefen"):
					return false
	for ordner: String in DirAccess.get_directories_at(pfad):
		if not _quelltexte_pruefen_nie(pfad + ordner + "/"):
			return false
	return true


# AC-1 (GDD AC-1)
func test_oberflaeche_mit_zwei_massnahmen_rechnet_genau_diese_ohne_eigene_pruefung() -> void:
	var b: Kommando = OBERFLAECHE.kommando(TAKT, SPIELER, 2)
	var a: Kommando = OBERFLAECHE.kommando(SCHIFFSZAHL, SPIELER, 3)
	var summe: String = _a.summe()
	var fehler: int = _a.kern.fehler_wert()
	_starten(&"brennpunkt", [b, a] as Array[Kommando])
	assert_int(_p.laeufe().size()).is_equal(1)
	var rechnet: Array[Kommando] = _p.laeufe()[0].kandidaten
	assert_int(rechnet.size()).is_equal(2)
	assert_bool(rechnet[0] == b and rechnet[1] == a).is_true()
	assert_bool(_quelltexte_pruefen_nie(PROGNOSE_PFAD)).override_failure_message("kommando_pruefen im Quelltext der Prognose").is_true()
	assert_str(_a.summe()).is_equal(summe)
	assert_int(_a.kern.fehler_wert()).is_equal(fehler)


# AC-2 (GDD AC-2)
func test_sheet_mit_einer_gesperrten_massnahme_rechnet_zwei_kandidaten() -> void:
	var angeboten: Array[Kommando] = [OBERFLAECHE.kommando(TAKT, SPIELER, 1), OBERFLAECHE.kommando(SCHIFFSZAHL, SPIELER, 2),
			OBERFLAECHE.kommando(GRUNDSATZ, SPIELER, 3)]
	_starten(&"brennpunkt", OBERFLAECHE.brennpunkt_sheet(angeboten, [false, true, false] as Array[bool]))
	var rechnet: Array[Kommando] = _p.laeufe()[0].kandidaten
	assert_int(rechnet.size()).is_equal(2)
	assert_bool(rechnet[0] == angeboten[0] and rechnet[1] == angeboten[2]).is_true()


func test_vier_gelieferte_kandidaten_rechnen_die_ersten_drei_in_lieferreihenfolge() -> void:
	var geliefert: Array[Kommando] = []
	for i: int in 4:
		geliefert.append(OBERFLAECHE.kommando(TAKT, SPIELER, i))
	_starten(&"brennpunkt", geliefert)
	var rechnet: Array[Kommando] = _p.laeufe()[0].kandidaten
	assert_int(rechnet.size()).is_equal(Prognose.MASSNAHMEN_JE_BRENNPUNKT_VORLAEUFIG)
	for i: int in rechnet.size():
		assert_bool(rechnet[i] == geliefert[i]).is_true()
	assert_bool(rechnet.has(geliefert[3])).is_false()


# AC-3 (GDD AC-3)
func test_einzelne_aenderung_rechnet_genau_einen_kandidaten() -> void:
	for art: StringName in [GRUNDSATZ, TAKT, SCHIFFSZAHL]:
		before_test()
		_starten(&"grundsaetze", OBERFLAECHE.einzelne_aenderung(OBERFLAECHE.kommando(art)))
		assert_int(_p.laeufe()[0].kandidaten.size()).override_failure_message(String(art)).is_equal(1)


func test_nach_dem_schiffskauf_startet_der_kauf_keinen_lauf_die_schiffszahl_einen() -> void:
	var anforderungen: Array[Array] = OBERFLAECHE.nach_schiffskauf(OBERFLAECHE.kommando(&"schiff_kaufen"),
			OBERFLAECHE.kommando(SCHIFFSZAHL, SPIELER, 4))
	var kauf: Array[Kommando] = []
	kauf.assign(anforderungen[0])
	var zahl: Array[Kommando] = []
	zahl.assign(anforderungen[1])
	var nummer_kauf: int = _starten(&"nach_schiffskauf", kauf)
	assert_int(_p.forks_angelegt()).is_equal(0)
	assert_array(_p.laeufe()).is_empty()
	var nummer_zahl: int = _starten(&"nach_schiffskauf", zahl)
	assert_int(nummer_zahl).is_greater(nummer_kauf)
	assert_int(_p.forks_angelegt()).is_equal(2)
	assert_int(_p.laeufe()[0].kandidaten.size()).is_equal(1)


# AC-4 (GDD AC-4)
func test_kommandos_ohne_prognose_starten_keinen_lauf_und_keinen_fork() -> void:
	var nummern: Array[int] = []
	for art: StringName in [&"schiff_kaufen", &"linie_kaufen", &"kai_kaufen", &"region_erschliessen", &"linie_aufloesen"]:
		nummern.append(_starten(&"brennpunkt", [OBERFLAECHE.kommando(art)] as Array[Kommando]))
	nummern.append(_starten(&"brennpunkt", [OBERFLAECHE.kommando(TAKT, KI)] as Array[Kommando]))
	assert_int(_p.forks_angelegt()).is_equal(0)
	assert_array(_p.laeufe()).is_empty()
	assert_bool(_p.anforderungen_offen()).is_false()
	# Die Nummer wird trotzdem vergeben, streng steigend (ADR-0006 §2).
	assert_array(nummern).is_equal([1, 2, 3, 4, 5, 6] as Array[int])


func test_ohne_kandidaten_vergibt_die_prognose_eine_nummer_und_rechnet_nichts() -> void:
	assert_int(_starten(&"brennpunkt", [] as Array[Kommando])).is_equal(1)
	assert_int(_p.forks_angelegt()).is_equal(0)
