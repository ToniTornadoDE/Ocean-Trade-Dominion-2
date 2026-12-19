## Prüft die Modulhülle `Identitaet` (Reederei-Identität Story 001, ADR-0005 §1, §3, §8; GDD Regeln 6, 8, 10):
## Schlüssel und Arten, Startzustand, Rundlauf, Lesesicht und Scan des Quelltexts.
extends GdUnitTestSuite

const WURZEL: String = "res://src/systeme/identitaet"
## Konkrete Klassen anderer Fachsysteme; im Quelltext von Identität verboten (ADR-0005 §8).
const FREMDE_KLASSEN: Array[String] = ["Liniennetz", "Fracht", "Engpass", "Wirtschaft", "Schiffe",
		"SchiffeSystem", "Investitionen", "Ki", "Ereignisse", "Brennpunkte"]


func _regeldaten(hafen: int = 1) -> IdentitaetRegeldaten:
	var haefen: Array[int] = [1, 2, 3]
	var p: IdentitaetRegeldaten.Pruefung = IdentitaetRegeldaten.pruefen(hafen, haefen, [&"minze"] as Array[StringName])
	assert_bool(p.ok()).is_true()
	return p.regeldaten


func _haus(hafen: int = 1) -> Identitaet:
	return Identitaet.new(_regeldaten(hafen), WeltLeser.aus_abschnitt(WeltMini.daten()), _tabellen())


# Die Unicode-Tabellen der Namenslänge (ADR-0011); Identität misst damit beim Laden.
func _tabellen() -> UnicodeTabellen:
	var p: UnicodeTabellen.Pruefung = UnicodeTabellen.aus_text(
			FileAccess.get_file_as_string("res://assets/data/text/unicode_namen.json"))
	assert_bool(p.ok()).is_true()
	return p.tabellen



func _gruendung(name: String = "Nordlicht", farbe: StringName = &"violett") -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = name
	g.hausfarbe = farbe
	return g


func _angelegt(hafen: int = 1) -> Identitaet:
	var haus: Identitaet = _haus(hafen)
	haus.startzustand_anlegen(_gruendung(), LesesichtRegister.new())
	return haus


# AC-1
func test_ac1_schluessel_version_und_leere_arten() -> void:
	var haus: Identitaet = _haus()
	assert_bool(haus is Fachsystem).is_true()
	assert_str(String(haus.schluessel())).is_equal("identitaet")
	assert_int(haus.version()).is_equal(1)
	assert_array(haus.kommandoarten()).is_empty()
	assert_array(haus.ereignisarten()).is_empty()
	assert_bool(Kern.SYSTEMORDNUNG.has(haus.schluessel())).is_true()


# AC-2
func test_ac2_startzustand_nimmt_gruendung_und_regeldaten_hafen() -> void:
	var haus: Identitaet = _angelegt(3)
	assert_str(haus.name).is_equal("Nordlicht")
	assert_str(String(haus.hausfarbe)).is_equal("violett")
	assert_int(haus.heimathafen).is_equal(3)


# AC-2: der Hafen der Gründung zählt nicht, nur der Regeldaten-Wert.
func test_ac2_heimathafen_der_gruendung_wird_ignoriert() -> void:
	var haus: Identitaet = _haus(2)
	var g: Gruendung = _gruendung()
	g.heimathafen = 3
	haus.startzustand_anlegen(g, LesesichtRegister.new())
	assert_int(haus.heimathafen).is_equal(2)


# AC-2: ohne Gründungsparameter ein Fehler, kein stiller Vorgabewert.
func test_ac2_ohne_gruendungsparameter_ein_fehler() -> void:
	var port: FehlerPort = FehlerPort.new()
	var faelle: Array[Gruendung] = [null, _gruendung("", &"violett"), _gruendung("Nordlicht", &"")]
	for g: Gruendung in faelle:
		var haus: Identitaet = _haus()
		haus.fehler_port_setzen(port)
		var vorher: int = port.wert()
		haus.startzustand_anlegen(g, LesesichtRegister.new())
		assert_int(port.wert()).is_equal(vorher + 1)
		assert_bool(haus.ist_angelegt()).is_false()
		assert_int(haus.heimathafen).is_equal(0)
		assert_str(haus.name).is_equal("")


# AC-3
func test_ac3_rundlauf_ist_bitgleich() -> void:
	var haus: Identitaet = _angelegt()
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(schreiber)
	var geladen: Identitaet = _haus(2)
	assert_bool(geladen.abschnitt_lesen(AbschnittLeser.new(schreiber.werte()), 1)).is_true()
	assert_str(geladen.name).is_equal("Nordlicht")
	assert_str(String(geladen.hausfarbe)).is_equal("violett")
	assert_int(geladen.heimathafen).is_equal(1)
	var zweiter: AbschnittSchreiber = AbschnittSchreiber.new()
	geladen.abschnitt_schreiben(zweiter)
	assert_array(zweiter.werte()).is_equal(schreiber.werte())
	assert_array(schreiber.werte()).is_equal(["Nordlicht", "violett", 1])


# AC-3
func test_ac3_unbekannte_version_und_beschaedigter_abschnitt_liefern_false() -> void:
	var haus: Identitaet = _angelegt()
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(schreiber)
	var ziel: Identitaet = _haus()
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(schreiber.werte()), 2)).is_false()
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(["Nordlicht", "violett"]), 1)).is_false()
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(["Nordlicht", "violett", 1, 5]), 1)).is_false()
	assert_bool(ziel.ist_angelegt()).is_false()


func test_kopie_ist_unabhaengig() -> void:
	var haus: Identitaet = _angelegt()
	var kopie: Identitaet = haus.kopieren() as Identitaet
	assert_str(kopie.name).is_equal("Nordlicht")
	assert_int(kopie.heimathafen).is_equal(1)
	kopie.name = "Anders"
	assert_str(haus.name).is_equal("Nordlicht")


# AC-4
func test_ac4_lesesicht_liefert_felder_und_heimatregion() -> void:
	var haus: Identitaet = _angelegt(3)
	var sicht: IdentitaetLesesicht = haus.api().identitaet_lesen()
	assert_str(sicht.name).is_equal("Nordlicht")
	assert_str(String(sicht.hausfarbe_schluessel)).is_equal("violett")
	assert_int(sicht.heimathafen).is_equal(3)
	assert_int(sicht.heimatregion).is_equal(2)


# AC-4: Rückgabe ist eine Kopie; ein Schreibversuch ändert den Zustand nicht.
func test_ac4_lesesicht_ist_kopie() -> void:
	var haus: Identitaet = _angelegt()
	var sicht: IdentitaetLesesicht = haus.api().identitaet_lesen()
	sicht.name = "Fremd"
	sicht.heimathafen = 99
	assert_str(haus.api().identitaet_lesen().name).is_equal("Nordlicht")
	assert_int(haus.api().identitaet_lesen().heimathafen).is_equal(1)
	assert_bool(haus.api().identitaet_lesen() != sicht).is_true()


# AC-4: Hafen ohne Eintrag in den Weltdaten: Region 0, Hafen bleibt im Zustand (GDD Edge Case).
func test_ac4_hafen_entfernt_liefert_region_null() -> void:
	var haus: Identitaet = _haus(1)
	haus.startzustand_anlegen(_gruendung(), LesesichtRegister.new())
	haus.heimathafen = 77
	var sicht: IdentitaetLesesicht = haus.api().identitaet_lesen()
	assert_int(sicht.heimathafen).is_equal(77)
	assert_int(sicht.heimatregion).is_equal(0)


func test_api_ist_dieselbe_instanz_und_eine_identitaet_api() -> void:
	var haus: Identitaet = _haus()
	assert_bool(haus.api() is IdentitaetApi).is_true()
	assert_bool(haus.api() == haus.api()).is_true()


func test_unbekannte_kommandos_und_ereignisse_sind_fehlaufrufe() -> void:
	var haus: Identitaet = _angelegt()
	var port: FehlerPort = FehlerPort.new()
	haus.fehler_port_setzen(port)
	var k: Kommando = Kommando.new()
	k.art = &"x"
	assert_bool(haus.kommando_pruefen(k).angenommen).is_false()
	haus.kommando_anwenden(k)
	var e: Ereignis = Ereignis.new()
	e.art = &"x"
	haus.ereignis_behandeln(e)
	assert_int(port.wert()).is_equal(2)


# AC-6: kein Bezug auf eine konkrete Klasse eines anderen Systems (Quelltext ohne Kommentar und Zeichenketten).
func test_ac6_quelltext_nennt_keine_fremde_klasse() -> void:
	var regex: RegEx = RegEx.create_from_string("\\b[A-Z][A-Za-z0-9]*\\b")
	var dateien: Array[String] = []
	_sammeln(WURZEL, dateien)
	assert_int(dateien.size()).is_greater_equal(4)
	for datei: String in dateien:
		var code: String = _ohne_kommentar(FileAccess.get_file_as_string(datei))
		for treffer: RegExMatch in regex.search_all(code):
			assert_bool(FREMDE_KLASSEN.has(treffer.get_string())).is_false()


func _sammeln(ordner: String, ziel: Array[String]) -> void:
	for f: String in DirAccess.get_files_at(ordner):
		if f.ends_with(".gd"):
			ziel.append(ordner.path_join(f))
	for d: String in DirAccess.get_directories_at(ordner):
		_sammeln(ordner.path_join(d), ziel)


func _ohne_kommentar(text: String) -> String:
	var zeilen: PackedStringArray = PackedStringArray()
	for zeile: String in text.split("\n"):
		var i: int = zeile.find("#")
		zeilen.append(zeile if i < 0 else zeile.substr(0, i))
	return "\n".join(zeilen)
