## Maßnahme erkennen und Hinweis „Ohne eigenen Nachweis“ (Brennpunkte Story 015; GDD Regeln 1, 2, 4, 14,
## AC-7, AC-9; TR-brennpunkte-005, TR-brennpunkte-001). Echter Kern über [SzFabrik]; das einzige Testsystem
## nimmt die drei Maßnahmenarten und die beiden Käufe an und zählt seine Wirkungen.
extends GdUnitTestSuite

const SCHLUESSEL: StringName = &"wirtschaft"
const KI: int = 2
const SPIELER: int = KommandoDienst.BESITZER_SPIELER
const NUTZ_LINIE: String = "linie"


## Nimmt jede Art an, die dieses System erkennt, und zählt die angewendeten Kommandos.
class AnnahmeSystem extends TestSystemKommandos:
	const ARTEN: Array[StringName] = [&"takt_setzen", &"schiffszahl_setzen", &"grundsatz_setzen",
			&"linie_kaufen", &"kai_kaufen"]

	func kommandoarten() -> Array[StringName]:
		return ARTEN

	func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
		var ergebnis: PruefErgebnis = PruefErgebnis.new()
		ergebnis.angenommen = ARTEN.has(kommando.art)
		if not ergebnis.angenommen:
			ergebnis.grund = GRUND_UNBEKANNT
		return ergebnis

	func kopieren() -> Fachsystem:
		var kopie: AnnahmeSystem = AnnahmeSystem.new(_schluessel, _betrag, _version)
		kopie.angewendet_anzahl = angewendet_anzahl
		kopie.zustandswert = zustandswert
		kopie._fehler = _fehler
		return kopie


class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var system: AnnahmeSystem
	var pause_s: int = 0
	## Höchste Zahl Maßnahmen mit Kontrollverlauf, so wie sie der Kern aus seinen Regeldaten hält.
	var nachweis_max: int = 0


func _bauen() -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.sz.regeln, null, KernEinstellungen.new())
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	assert_bool(a.kern.klasse_b_uebernehmen(daten["klasse_b"] as Dictionary)).is_true()
	a.pause_s = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)[&"besuch_pause_s"] as int
	a.nachweis_max = a.kern.kontroll_planer().eingriffe_nachweis_max
	a.kern.ereignisse_je_sekunde_setzen(7000)
	a.system = AnnahmeSystem.new(SCHLUESSEL)
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle({SCHLUESSEL: a.system}):
		a.kern.modul_registrieren(system)
	assert_bool(a.kern.starten()).is_true()
	a.kern.stand_uebernehmen(a.sz.uhr.jetzt_s())
	a.kern.zeit_pruefen()
	assert_str(String(a.kern.zustand())).is_equal("live")
	return a


# Neuer Besuch: Pause, Öffnen, Nachholen bis live.
func _neuer_besuch(a: Aufbau) -> void:
	a.kern.sichtbarkeit_setzen(false)
	a.sz.speicher.ausliefern()
	a.sz.uhr.vorwaerts(a.pause_s + 10)
	a.kern.sichtbarkeit_setzen(true)
	a.sz.speicher.ausliefern()
	a.kern.zeit_pruefen()
	var n: int = 0
	while a.kern.arbeit_offen() and n < 10000:
		a.kern.bild()
		n += 1
	a.sz.speicher.ausliefern()


func _senden(a: Aufbau, art: StringName, besitzer: int, nutzdaten: Dictionary, eingriff: bool) -> PruefErgebnis:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = besitzer
	k.nutzdaten = nutzdaten.duplicate()
	if eingriff:
		k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	var e: PruefErgebnis = a.kern.kommando_dienst().kommando_senden(k)
	a.sz.speicher.ausliefern()
	return e


func _massnahme(a: Aufbau, linie: int = 11) -> PruefErgebnis:
	return _senden(a, &"takt_setzen", SPIELER, {NUTZ_LINIE: linie}, true)


func _linie_kaufen(a: Aufbau) -> PruefErgebnis:
	return _senden(a, &"linie_kaufen", SPIELER, {"haefen": [1, 2]}, true)


func _hinweis(a: Aufbau) -> bool:
	return BrennpunkteBearbeitet.ohne_eigenen_nachweis(a.kern.lesesicht_port(), a.nachweis_max)


func _zahl(a: Aufbau) -> int:
	return BrennpunkteBearbeitet.massnahmen_im_fenster(a.kern.lesesicht_port())


func test_ac7_ki_kommando_traegt_id_null_und_ist_keine_massnahme() -> void:
	var a: Aufbau = _bauen()
	var ki: PruefErgebnis = _senden(a, &"schiffszahl_setzen", KI, {NUTZ_LINIE: 21, "anzahl": 3}, false)
	var kauf: PruefErgebnis = _linie_kaufen(a)
	assert_bool(ki.angenommen).is_true()
	assert_bool(kauf.angenommen).is_true()
	var eintraege: Array[LogEintrag] = a.kern.lesesicht_port().log_lesen(0, 10)
	assert_int(eintraege.size()).is_equal(2)
	assert_int(eintraege[0].eingriff_id).is_equal(0)
	assert_bool(BrennpunkteBearbeitet.ist_massnahme(eintraege[0])).is_false()
	assert_int(eintraege[1].eingriff_id).is_not_equal(0)
	assert_bool(BrennpunkteBearbeitet.ist_massnahme(eintraege[1])).is_false()
	assert_int(_zahl(a)).is_equal(0)
	assert_array(BrennpunkteBearbeitet.massnahmen_lesen(a.kern.lesesicht_port())).is_empty()


func test_ac7_ki_kommando_mit_id_wuerde_trotzdem_nicht_zaehlen() -> void:
	var e: LogEintrag = LogEintrag.new()
	e.art = &"takt_setzen"
	e.besitzer = KI
	e.eingriff_id = 5
	assert_bool(BrennpunkteBearbeitet.ist_massnahme(e)).is_false()
	e.besitzer = SPIELER
	assert_bool(BrennpunkteBearbeitet.ist_massnahme(e)).is_true()
	e.eingriff_id = 0
	assert_bool(BrennpunkteBearbeitet.ist_massnahme(e)).is_false()


func test_ac7_nur_die_drei_arten_sind_massnahmen() -> void:
	for art: StringName in [&"takt_setzen", &"schiffszahl_setzen", &"grundsatz_setzen"]:
		var e: LogEintrag = LogEintrag.new()
		e.art = art
		e.besitzer = SPIELER
		e.eingriff_id = 1
		assert_bool(BrennpunkteBearbeitet.ist_massnahme(e)).is_true()
	for art: StringName in [&"linie_kaufen", &"kai_kaufen", &"linie_aufloesen", &"schiff_kaufen",
			&"region_erschliessen"]:
		var e: LogEintrag = LogEintrag.new()
		e.art = art
		e.besitzer = SPIELER
		e.eingriff_id = 1
		assert_bool(BrennpunkteBearbeitet.ist_massnahme(e)).is_false()


func test_ac9_hinweis_fehlt_bei_zwei_massnahmen_und_einem_kauf_und_erscheint_bei_der_vierten() -> void:
	var a: Aufbau = _bauen()
	assert_int(a.nachweis_max).is_equal(3)
	assert_bool(_hinweis(a)).is_false()
	var ids: Array[int] = []
	ids.append(_massnahme(a, 11).eingriff_id)
	ids.append(_linie_kaufen(a).eingriff_id)
	ids.append(_massnahme(a, 12).eingriff_id)
	# 2 Maßnahmen und 1 Kauf: eine dritte Maßnahme hat noch Platz, kein Hinweis.
	assert_int(_zahl(a)).is_equal(2)
	assert_bool(_hinweis(a)).is_false()
	var dritte: PruefErgebnis = _massnahme(a, 13)
	assert_bool(dritte.angenommen).is_true()
	ids.append(dritte.eingriff_id)
	# 3 Maßnahmen: die vierte trägt den Hinweis.
	assert_int(_zahl(a)).is_equal(3)
	assert_bool(_hinweis(a)).is_true()
	var vierte: PruefErgebnis = _massnahme(a, 14)
	assert_bool(vierte.angenommen).is_true()
	assert_int(vierte.eingriff_id).is_not_equal(0)
	assert_int(_zahl(a)).is_equal(4)
	assert_bool(_hinweis(a)).is_true()
	# Der Kern plant für die vierte keinen Kontrollverlauf; die ersten drei und den Kauf schon.
	var arten: Array[StringName] = [&"takt_setzen", &"linie_kaufen", &"takt_setzen", &"takt_setzen", &"takt_setzen"]
	ids.append(vierte.eingriff_id)
	var plan: Array[int] = a.kern.kontroll_planer().plaene(ids, arten)
	assert_bool(plan.has(vierte.eingriff_id)).is_false()
	for i: int in 4:
		assert_bool(plan.has(ids[i])).is_true()


func test_ac9_vierte_massnahme_wirkt() -> void:
	var a: Aufbau = _bauen()
	for linie: int in [11, 12, 13, 14]:
		assert_bool(_massnahme(a, linie).angenommen).is_true()
	var n: int = 0
	while a.system.angewendet_anzahl < 4 and n < 1000:
		a.kern.bild()
		a.sz.uhr.vorwaerts(1)
		a.kern.zeit_pruefen()
		n += 1
	assert_int(a.system.angewendet_anzahl).is_equal(4)


func test_ac9_neuer_besuch_nimmt_den_hinweis_wieder_weg() -> void:
	var a: Aufbau = _bauen()
	for linie: int in [11, 12, 13, 14]:
		_massnahme(a, linie)
	assert_bool(_hinweis(a)).is_true()
	_neuer_besuch(a)
	assert_int(_zahl(a)).is_equal(0)
	assert_bool(_hinweis(a)).is_false()
	# Das alte Fenster ist zu; im neuen zählt wieder von vorn.
	for linie: int in [11, 12, 13]:
		_massnahme(a, linie)
	assert_bool(_hinweis(a)).is_true()
	assert_int(_zahl(a)).is_equal(3)


func test_ac9_nichts_wird_gesperrt() -> void:
	var a: Aufbau = _bauen()
	for i: int in 8:
		var e: PruefErgebnis = _massnahme(a, 11 + (i % 4))
		assert_bool(e.angenommen).is_true()
		assert_str(String(e.grund)).is_equal("")
	assert_bool(_hinweis(a)).is_true()


func test_viele_kleine_massnahmen_katalog_bleibt_angeboten_ohne_kosten() -> void:
	var a: Aufbau = _bauen()
	var betrag_vorher: int = 0
	for i: int in 10:
		var e: PruefErgebnis = _massnahme(a, 11)
		assert_bool(e.angenommen).is_true()
	for e: LogEintrag in a.kern.lesesicht_port().log_lesen(0, 20):
		assert_int(e.betrag).is_equal(betrag_vorher)
	assert_int(_zahl(a)).is_equal(10)
	# Der Hinweis ist nur ein Flag der Lesung; er ändert weder Log noch Kern und sperrt nicht.
	assert_bool(_hinweis(a)).is_true()
	assert_bool(_massnahme(a, 12).angenommen).is_true()
	var vorschau: PruefErgebnis = a.kern.kommando_dienst().kommando_pruefen(_kommando_takt(12))
	assert_bool(vorschau.angenommen).is_true()


func _kommando_takt(linie: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = &"takt_setzen"
	k.besitzer = SPIELER
	k.nutzdaten = {NUTZ_LINIE: linie}
	return k
