## Story simulationskern/070 (ADR-0015 Lücke 1, Option 1a): Die besitzenden Fachsysteme setzen
## [member Wirkung.alter_wert] vor der Änderung ihres Zustands und lesen nur den eigenen Zustand.
## Aufbau ist der echte Kern ([EchterKernAufbau]); die Systeme bekommen das Kommando direkt in
## `kommando_anwenden`, wie der Haken in `EreignisLauf._kommando_ausfuehren` es tut.
extends GdUnitTestSuite

const TAG_S: int = 86400
## Takt in s der Stufe 1 und der Stufe 0 laut `regeldaten.json` (`takt_stufen_s`).
const TAKT_STUFE_1_S: int = 43200
const TAKT_STUFE_0_S: int = 86400


func _start() -> EchterKernAufbau:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(a.startfehler).is_empty()
	assert_bool(a.gruenden()).is_true()
	a.abarbeiten()
	a.bestuecken()
	return a


func _takt(stufe: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = Liniennetz.ART_TAKT_SETZEN
	k.besitzer = EchterKernAufbau.BESITZER
	k.nutzdaten = {Liniennetz.NUTZ_LINIE: EchterKernAufbau.LINIE, Liniennetz.NUTZ_STUFE: stufe}
	return k


func _schiffszahl(soll: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = SchiffeSystem.ART_SCHIFFSZAHL_SETZEN
	k.besitzer = EchterKernAufbau.BESITZER
	k.nutzdaten = {SchiffeSystem.NUTZ_LINIE: EchterKernAufbau.LINIE, SchiffeSystem.NUTZ_SOLL: soll}
	return k


func _grundsatz(fach: StringName, wahl: StringName) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = Engpass.ART_GRUNDSATZ_SETZEN
	k.besitzer = EchterKernAufbau.BESITZER
	k.nutzdaten = {Engpass.NUTZ_FACH: String(fach), Engpass.NUTZ_WAHL: String(wahl)}
	return k


func _aufloesen() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = Liniennetz.ART_LINIE_AUFLOESEN
	k.besitzer = EchterKernAufbau.BESITZER
	k.nutzdaten = {Liniennetz.NUTZ_LINIE: EchterKernAufbau.LINIE}
	return k


# AC-1: Linie mit Takt 24 h (Stufe 0), `takt_setzen` auf 12 h: alter Wert 86 400, danach 43 200.
func test_ac1_takt_setzen_traegt_den_alten_takt_in_sekunden() -> void:
	var a: EchterKernAufbau = _start()
	var netz: Liniennetz = a.system(&"liniennetz") as Liniennetz
	netz.zustand().linie(EchterKernAufbau.LINIE).takt_stufe = 0
	var wirkung: Wirkung = netz.kommando_anwenden(_takt(1))
	assert_int(wirkung.alter_wert).is_equal(86400)
	assert_int(netz.zustand().linie(EchterKernAufbau.LINIE).takt_stufe).is_equal(1)
	# Zweite Änderung: der Takt nach der ersten Wirkung war 43 200 s.
	assert_int(netz.kommando_anwenden(_takt(0)).alter_wert).is_equal(43200)


# AC-1 Rand: eine abgelehnte Wirkung (gleiche Stufe) trägt nichts ein.
func test_abgelehntes_takt_setzen_laesst_alter_wert_null() -> void:
	var a: EchterKernAufbau = _start()
	var netz: Liniennetz = a.system(&"liniennetz") as Liniennetz
	assert_int(netz.kommando_anwenden(_takt(1)).alter_wert).is_equal(0)


# AC-2: Linie mit 3 Schiffen, `schiffszahl_setzen` auf 5: alter Wert 3.
func test_ac2_schiffszahl_setzen_traegt_die_alte_schiffszahl() -> void:
	var a: EchterKernAufbau = _start()
	var schiffe: SchiffeSystem = a.system(&"schiffe") as SchiffeSystem
	# `bestuecken` legt ein Schiff an und teilt es zu; vier weitere liegen unzugeteilt am Heimathafen.
	for i: int in range(2, 6):
		schiffe.api().schiff_anlegen(EchterKernAufbau.BESITZER * 8388608 + i, EchterKernAufbau.BESITZER,
				EchterKernAufbau.HEIMATHAFEN, EchterKernAufbau.KLASSE_K)
	schiffe.schiffszahl_teilwirkung(EchterKernAufbau.BESITZER, EchterKernAufbau.LINIE, 3)
	assert_int(SchiffszahlPruefung.zugeteilt(schiffe.zustand(), EchterKernAufbau.LINIE)).is_equal(3)
	var wirkung: Wirkung = schiffe.kommando_anwenden(_schiffszahl(5))
	assert_int(wirkung.alter_wert).is_equal(3)
	assert_int(SchiffszahlPruefung.zugeteilt(schiffe.zustand(), EchterKernAufbau.LINIE)).is_equal(5)


# AC-3: Code der Wahl im Fach (Index in der Wahlliste, Standard 0).
func test_ac3_grundsatz_setzen_traegt_den_alten_code() -> void:
	var a: EchterKernAufbau = _start()
	var engpass: Engpass = a.system(&"engpass") as Engpass
	assert_int(engpass.kommando_anwenden(_grundsatz(&"am_kai", &"dichter_takt")).alter_wert).is_equal(0)
	assert_int(engpass.kommando_anwenden(_grundsatz(&"am_kai", &"wenig_arbeit")).alter_wert).is_equal(1)
	assert_int(engpass.kommando_anwenden(_grundsatz(&"am_kai", &"zuerst_da")).alter_wert).is_equal(2)
	assert_int(engpass.kommando_anwenden(_grundsatz(&"beim_laden", &"wertvoll")).alter_wert).is_equal(0)
	assert_int(engpass.kommando_anwenden(_grundsatz(&"bei_stau", &"kurz_laden")).alter_wert).is_equal(0)
	assert_int(engpass.kommando_anwenden(_grundsatz(&"bei_stau", &"voll_laden")).alter_wert).is_equal(1)


# AC-4 `linie_aufloesen`: alter Wert 0 (der Satz führt kein {alt}).
func test_ac4_linie_aufloesen_traegt_null() -> void:
	var a: EchterKernAufbau = _start()
	var netz: Liniennetz = a.system(&"liniennetz") as Liniennetz
	assert_int(netz.kommando_anwenden(_aufloesen()).alter_wert).is_equal(0)
	assert_int(netz.zustand().linie(EchterKernAufbau.LINIE).status).is_equal(Linie.Status.AUFGELOEST)


# AC-4 Käufe, PLATZHALTER: Investitionen besitzt noch keine Kaufkommandos (Stories investitionen/005 `schiff_kaufen`,
# 007 `region_erschliessen`, 008 `linie_kaufen`, 009 `kai_kaufen`, 011 Kommandoregistrierung). Der Test hält nur den
# Ist-Stand fest und bricht, sobald eine Kaufart registriert ist; dann muss er je Art `alter_wert` = 0 prüfen
# (Ersatz in der Story, die die Kaufart anlegt). Er belegt AC-4 für Käufe nicht.
# Kaufarten tragen alter_wert = 0; das belegen die Unit-Tests je Kaufart (investitionen_*_test.gd). Eine neue Art
# muss hier eingetragen werden, damit ihr Test auf alter_wert = 0 nicht vergessen wird.
func test_ac4_investitionen_kennt_nur_kaufarten_mit_belegtem_alten_wert() -> void:
	var a: EchterKernAufbau = _start()
	var inv: Investitionen = a.system(&"investitionen") as Investitionen
	var belegt: Array[StringName] = [&"schiff_kaufen", &"linie_kaufen", &"region_erschliessen", &"kai_kaufen"]
	for art: StringName in inv.kommandoarten():
		assert_bool(belegt.has(art)).override_failure_message(
				"Kaufart %s ohne Beleg für alter_wert = 0 (Story simulationskern/070 AC-4)" % art).is_true()


# AC-5: Ereignisse derselben Linie vorher (Schiff fährt, Abfahrten) ändern nichts am Wert vor der Wirkung.
func test_ac5_alter_wert_ist_der_wert_unmittelbar_vor_der_wirkung() -> void:
	var a: EchterKernAufbau = _start()
	a.live(2 * TAG_S + 5 * 3600, 3600)
	var netz: Liniennetz = a.system(&"liniennetz") as Liniennetz
	var stufe_vorher: int = netz.zustand().linie(EchterKernAufbau.LINIE).takt_stufe
	assert_int(stufe_vorher).is_equal(1)
	assert_int(netz.kommando_anwenden(_takt(2)).alter_wert).is_equal(TAKT_STUFE_1_S)
	var schiffe: SchiffeSystem = a.system(&"schiffe") as SchiffeSystem
	var zugeteilt: int = SchiffszahlPruefung.zugeteilt(schiffe.zustand(), EchterKernAufbau.LINIE)
	assert_int(schiffe.kommando_anwenden(_schiffszahl(0)).alter_wert).is_equal(zugeteilt)


# AC-5 Engpass: Der alte Wert ist der Wert unmittelbar vor der Wirkung, auch nach vorheriger Spielzeit und in
# derselben Sekunde nach einer früheren Wirkung.
func test_ac5_grundsatz_traegt_den_wert_vor_der_wirkung_nach_spielzeit_und_in_derselben_sekunde() -> void:
	var a: EchterKernAufbau = _start()
	var engpass: Engpass = a.system(&"engpass") as Engpass
	assert_int(engpass.kommando_anwenden(_grundsatz(&"beim_laden", &"direkt")).alter_wert).is_equal(0)
	a.live(TAG_S + 5 * 3600, 3600)
	assert_int(engpass.kommando_anwenden(_grundsatz(&"beim_laden", &"wertvoll")).alter_wert).is_equal(1)
	# Zweite Wirkung ohne Zeitschritt: der Wert vor ihr ist der Code der ersten.
	assert_int(engpass.kommando_anwenden(_grundsatz(&"beim_laden", &"aelteste")).alter_wert).is_equal(2)


# Die Codes sind Indizes der Wahllisten: Reihenfolge festgenagelt (nur anhängen, nie umsortieren).
func test_grundsatz_codes_sind_festgelegt() -> void:
	assert_array(EngpassZustand.AM_KAI_WAHLEN).is_equal([&"zuerst_da", &"dichter_takt", &"wenig_arbeit"])
	assert_array(EngpassZustand.BEIM_LADEN_WAHLEN).is_equal([&"aelteste", &"direkt", &"wertvoll"])
	assert_array(EngpassZustand.BEI_STAU_WAHLEN).is_equal([&"voll_laden", &"kurz_laden"])
