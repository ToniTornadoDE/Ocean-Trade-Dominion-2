## Prüft die Ladeprüfung des Abschnitts `identitaet` (Reederei-Identität Story 002, TR-identitaet-008;
## ADR-0005 §2, ADR-0011 Entscheidung 1; GDD Edge Case „Laden und Versionen“): Länge in Codepunkten nach NFC,
## Felder, Version, Typen und Determinismus des Lesens. Den Weg über die `LadePipeline` prüft
## `tests/integration/identitaet/identitaet_ladepruefung_pipeline_test.gd`.
extends GdUnitTestSuite

const DATEI: String = "res://assets/data/text/unicode_namen.json"
const COMBINING_DIAERESIS: String = "̈"


func _tabellen() -> UnicodeTabellen:
	var p: UnicodeTabellen.Pruefung = UnicodeTabellen.aus_text(FileAccess.get_file_as_string(DATEI))
	assert_bool(p.ok()).is_true()
	return p.tabellen


func _haus() -> Identitaet:
	var haefen: Array[int] = [1, 2, 3]
	var p: IdentitaetRegeldaten.Pruefung = IdentitaetRegeldaten.pruefen(1, haefen, [&"minze"] as Array[StringName])
	assert_bool(p.ok()).is_true()
	return Identitaet.new(p.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()), _tabellen())


func _angelegt(name_: String = "Nordlicht") -> Identitaet:
	var haus: Identitaet = _haus()
	var g: Gruendung = Gruendung.new()
	g.name = name_
	g.hausfarbe = &"violett"
	haus.startzustand_anlegen(g, LesesichtRegister.new())
	return haus


func _lesen(ziel: Identitaet, werte: Array, version_: int = Identitaet.VERSION) -> bool:
	return ziel.abschnitt_lesen(AbschnittLeser.new(werte), version_)


func _zeichen(anzahl: int) -> String:
	return "a".repeat(anzahl)


func _zerlegt(anzahl: int) -> String:
	return ("a" + COMBINING_DIAERESIS).repeat(anzahl)


func _unveraendert(ziel: Identitaet) -> void:
	assert_str(ziel.name).is_equal("Nordlicht")
	assert_str(String(ziel.hausfarbe)).is_equal("violett")
	assert_int(ziel.heimathafen).is_equal(1)


# Anker: Die Grenze der Ladeprüfung ist 32 (GDD, Obergrenze der Spanne von name_max).
func test_grenze_der_ladepruefung_ist_32() -> void:
	assert_int(Identitaet.NAME_LAENGE_LADEN_MAX).is_equal(32)


# AC-2: leerer Name wird abgelehnt, der Zustand bleibt.
func test_ac2_leerer_name_liefert_false_und_zustand_bleibt() -> void:
	var ziel: Identitaet = _angelegt()

	assert_bool(_lesen(ziel, ["", "violett", 1])).is_false()

	_unveraendert(ziel)


# AC-2: eine Codepunkt mehr als die Grenze wird abgelehnt, der Zustand bleibt.
func test_ac2_name_ueber_der_grenze_liefert_false_und_zustand_bleibt() -> void:
	var ziel: Identitaet = _angelegt()

	assert_bool(_lesen(ziel, [_zeichen(Identitaet.NAME_LAENGE_LADEN_MAX + 1), "blau", 2])).is_false()

	_unveraendert(ziel)


# AC-2: Codepunkte zählen, nicht Bytes: ein Umlaut mehr als die Grenze scheitert, die Grenze selbst lädt.
func test_ac2_codepunkte_zaehlen_nicht_bytes() -> void:
	var ziel: Identitaet = _haus()
	var grenze: int = Identitaet.NAME_LAENGE_LADEN_MAX

	assert_bool(_lesen(ziel, ["ä".repeat(grenze + 1), "blau", 2])).is_false()
	assert_bool(ziel.ist_angelegt()).is_false()
	assert_bool(_lesen(ziel, ["ä".repeat(grenze), "blau", 2])).is_true()
	assert_int(ziel.name.length()).is_equal(grenze)


# AC-2, ADR-0011: Die Länge zählt nach NFC. 32 mal „a“ + U+0308 sind 32 Codepunkte und laden unverändert zerlegt.
func test_ac2_zerlegter_name_mit_32_zeichen_laedt_unveraendert() -> void:
	var ziel: Identitaet = _haus()
	var name_: String = _zerlegt(Identitaet.NAME_LAENGE_LADEN_MAX)
	assert_int(name_.length()).is_equal(2 * Identitaet.NAME_LAENGE_LADEN_MAX)

	assert_bool(_lesen(ziel, [name_, "violett", 1])).is_true()

	assert_str(ziel.name).is_equal(name_)
	assert_str(ziel.api().identitaet_lesen().name).is_equal(name_)


# AC-2, ADR-0011: 33 mal „a“ + U+0308 sind 33 Codepunkte nach NFC und scheitern; der Zustand bleibt.
func test_ac2_zerlegter_name_mit_33_zeichen_scheitert_und_zustand_bleibt() -> void:
	var ziel: Identitaet = _angelegt()

	assert_bool(_lesen(ziel, [_zerlegt(Identitaet.NAME_LAENGE_LADEN_MAX + 1), "blau", 2])).is_false()

	_unveraendert(ziel)


# Ohne Tabellen gibt es keine Länge: das Laden lehnt ab, statt einen Rohtext zu messen.
func test_ohne_tabellen_lehnt_das_laden_ab() -> void:
	var haefen: Array[int] = [1, 2, 3]
	var p: IdentitaetRegeldaten.Pruefung = IdentitaetRegeldaten.pruefen(1, haefen, [&"minze"] as Array[StringName])
	var ziel: Identitaet = Identitaet.new(p.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))

	assert_bool(_lesen(ziel, ["Nordlicht", "violett", 1])).is_false()
	assert_bool(ziel.ist_angelegt()).is_false()


# AC-3: ein Name mit 30 Codepunkten (über name_max 24) lädt unverändert.
func test_ac3_name_ueber_name_max_aber_bis_32_laedt_unveraendert() -> void:
	var ziel: Identitaet = _haus()
	var lang: String = _zeichen(30)

	assert_bool(_lesen(ziel, [lang, "violett", 1])).is_true()

	assert_str(ziel.name).is_equal(lang)
	assert_str(ziel.api().identitaet_lesen().name).is_equal(lang)


# AC-3: genau 1 und genau die Grenze laden.
func test_ac3_grenzwerte_1_und_grenze_laden() -> void:
	assert_bool(_lesen(_haus(), [_zeichen(1), "violett", 1])).is_true()
	assert_bool(_lesen(_haus(), [_zeichen(Identitaet.NAME_LAENGE_LADEN_MAX), "violett", 1])).is_true()


# AC-3: ein Name gleich einem KI-Namen lädt; keine Namensprüfung beim Laden.
func test_ac3_name_gleich_ki_name_laedt_unveraendert() -> void:
	var ziel: Identitaet = _haus()

	assert_bool(_lesen(ziel, ["Südkreuz", "violett", 1])).is_true()
	assert_str(ziel.api().identitaet_lesen().name).is_equal("Südkreuz")


# GDD „Laden und Versionen“: leere Hausfarbe und unbekannter Heimathafen werden angenommen.
func test_leere_hausfarbe_und_unbekannter_heimathafen_werden_angenommen() -> void:
	var ziel: Identitaet = _haus()

	assert_bool(_lesen(ziel, ["Nordlicht", "", 99])).is_true()

	assert_str(String(ziel.hausfarbe)).is_equal("")
	assert_int(ziel.heimathafen).is_equal(99)


# Typen nach dem Laden: Hausfarbe ist ein StringName, Heimathafen eine Ganzzahl.
func test_typen_nach_dem_laden_sind_stringname_und_ganzzahl() -> void:
	var ziel: Identitaet = _haus()

	assert_bool(_lesen(ziel, ["Nordlicht", "violett", 2])).is_true()

	assert_int(typeof(ziel.hausfarbe)).is_equal(TYPE_STRING_NAME)
	assert_int(typeof(ziel.heimathafen)).is_equal(TYPE_INT)
	assert_int(typeof(ziel.api().identitaet_lesen().hausfarbe_schluessel)).is_equal(TYPE_STRING_NAME)


# Determinismus: dieselben Werte zweimal geladen ergeben denselben Zustand und dieselben Bytes.
func test_dieselben_werte_zweimal_geladen_ergeben_denselben_zustand() -> void:
	var werte: Array = ["Nordlicht", "violett", 2]
	var eins: Identitaet = _haus()
	var zwei: Identitaet = _haus()

	assert_bool(_lesen(eins, werte)).is_true()
	assert_bool(_lesen(zwei, werte.duplicate(true))).is_true()

	var a: AbschnittSchreiber = AbschnittSchreiber.new()
	var b: AbschnittSchreiber = AbschnittSchreiber.new()
	eins.abschnitt_schreiben(a)
	zwei.abschnitt_schreiben(b)
	assert_array(a.werte()).is_equal(b.werte())
	assert_array(a.werte()).is_equal(werte)


# Version: nur 1 ist lesbar; 0 und 2 liefern false und lassen den Zustand.
func test_version_0_und_2_liefern_false_und_zustand_bleibt() -> void:
	var ziel: Identitaet = _angelegt()

	assert_bool(_lesen(ziel, ["Anders", "blau", 2], 0)).is_false()
	assert_bool(_lesen(ziel, ["Anders", "blau", 2], 2)).is_false()

	_unveraendert(ziel)


# Felder: zu wenige und zu viele liefern false und lassen den Zustand.
func test_fehlende_und_ueberzaehlige_felder_liefern_false_und_zustand_bleibt() -> void:
	var ziel: Identitaet = _angelegt()
	var faelle: Array = [[], ["Anders"], ["Anders", "blau"], ["Anders", "blau", 2, 5], ["Anders", "blau", 2, "x"]]

	for werte: Array in faelle:
		assert_bool(_lesen(ziel, werte)).override_failure_message("Felder: %s" % [werte]).is_false()

	_unveraendert(ziel)


# Falscher Feldtyp liefert false und lässt den Zustand.
func test_falscher_feldtyp_liefert_false_und_zustand_bleibt() -> void:
	var ziel: Identitaet = _angelegt()

	assert_bool(_lesen(ziel, [5, "blau", 2])).is_false()
	assert_bool(_lesen(ziel, ["Anders", "blau", "zwei"])).is_false()

	_unveraendert(ziel)
