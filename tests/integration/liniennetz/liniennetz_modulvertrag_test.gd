## Prüft die Modulhülle des Liniennetzes am echten Kern (Liniennetz Story 005, ADR-0005 §1):
## Anmeldung, Kommando- und Ereignisarten, Startzustand, [LiniennetzApi] sowie AC-B1 und AC-B2
## (aus Story 004 verschoben: Laden und Speichern über den Kern mit Fake-Speicher).
extends GdUnitTestSuite

const ABWESENHEIT_S: int = 60
const WEITER_S: int = 30
const STUFEN_R1: Array[int] = [86400, 43200, 28800, 21600]
const STUFEN_R3: Array[int] = [86400, 43200, 28800]
const FrachtFake: GDScript = preload("res://tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd")
const SchiffeFake: GDScript = preload("res://tests/fixtures/liniennetz-und-takt/schiffe_api_fake.gd")
const QUELLEN: Array[int] = [20971520, 8388609, 8388608]


## Ein gebauter Kern mit Modulhülle.
class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: Liniennetz


func _regeln(stufen: Array[int]) -> LiniennetzRegeldaten:
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(stufen, 4, 12, 6, 250)
	assert_bool(p.ok()).is_true()
	return p.regeldaten


func _haus(stufen: Array[int] = STUFEN_R1) -> Liniennetz:
	return Liniennetz.new(KernEinstellungen.new(), _regeln(stufen), WeltLeser.aus_abschnitt(WeltMini.daten()))


# Baut einen Kern über [param sz] (neu oder bestehend) mit [param haus] an der Stelle liniennetz.
func _bauen(haus: Liniennetz, sz: SzFabrik.SzAufbau = null, starten: bool = true) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.sz = sz if sz != null else SzFabrik.sz_bauen()
	a.haus = haus
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.sz.regeln, null, KernEinstellungen.new())
	var klasse_b: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	a.kern.rueckstand_max_setzen(klasse_b[&"live_rueckstand_max_s"] as int)
	a.kern.nachhol_sicherung_setzen(klasse_b[&"nachhol_sicherung_s"] as int)
	a.kern.ereignisse_je_sekunde_setzen(7000)
	a.kern.api_anmelden(&"fracht", &"FrachtApi", FrachtFake.new())
	a.kern.api_anmelden(&"schiffe", &"SchiffeApi", SchiffeFake.new())
	var vorgaben: Dictionary = {&"liniennetz": haus, a.sz.termine.schluessel(): a.sz.termine}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	if starten:
		assert_bool(a.kern.starten()).is_true()
	return a


func _fuellen(haus: Liniennetz) -> void:
	for q: int in QUELLEN:
		var l: Linie = Linie.new(q, 1, [1, 2, 3] as Array[int], 3)
		l.zaehler_abfahrt = 2
		l.hin.abstaende = [10, 20, 30] as Array[int]
		haus.zustand().setzen(l)


# Prüfsumme über die Modulabschnitte; der Abschnitt `kern` (mit E) bleibt außen vor, E prüfen die Tests selbst.
func _summe(a: Aufbau) -> String:
	var module: Array[AbschnittSchreiber] = []
	for s: AbschnittSchreiber in a.kern.abschnitte_schreiben():
		if s.schluessel != KernAbschnitt.SCHLUESSEL:
			module.append(s)
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(module)
	assert_bool(e.ok).is_true()
	return e.als_text()


func _abschnitt_bytes(a: Aufbau) -> PackedByteArray:
	for s: AbschnittSchreiber in a.kern.abschnitte_schreiben():
		if s.schluessel == &"liniennetz":
			var e: WertbaumKodierer.Ergebnis = s.kodieren()
			assert_bool(e.ok).is_true()
			return e.bytes
	fail("Abschnitt liniennetz fehlt")
	return PackedByteArray()


# Stand mit den Abschnitten der Module von [param quelle]; alle anderen Werte kommen aus ihnen.
func _stand(quelle: Aufbau, spielzeit_s: int) -> LadeStand:
	var stand: LadeStand = LadeStand.new()
	for s: AbschnittSchreiber in quelle.kern.abschnitte_schreiben():
		stand.abschnitte[String(s.schluessel)] = LadeStand.Abschnitt.new(s.version, s.werte())
	stand.kopf.spielzeit_s = spielzeit_s
	stand.kopf.journal_basis = 1
	stand.log_ende = 0
	return stand


# Der Fake-Speicher meldet L1 nur, wenn ein gültiger Platz liegt; der Stand selbst kommt aus der Quelle.
func _laden(a: Aufbau, stand: LadeStand) -> void:
	if a.sz.speicher.platz_nummer(&"A") == 0 and a.sz.speicher.platz_nummer(&"B") == 0:
		Laden.new(a.sz.speicher).platz_sichern({"x": [1]}, PlatzKopf.new(), 0)
	assert_bool(a.kern.laden_starten(func() -> LadeStand: return stand)).is_true()


func _vorruecken(a: Aufbau) -> void:
	var scheiben: int = 0
	while a.kern.zustand() == &"nachholen" and scheiben < 100:
		a.kern.nachholen_scheibe()
		scheiben += 1
	assert_str(String(a.kern.zustand())).is_equal("live")


func test_kommandoarten_nur_takt_setzen_und_linie_aufloesen() -> void:
	var haus: Liniennetz = _haus()
	assert_array(haus.kommandoarten()).is_equal([&"takt_setzen", &"linie_aufloesen"])
	assert_bool(haus.kommandoarten().has(&"linie_anlegen")).is_false()


func test_ereignisarten_leer() -> void:
	assert_array(_bauen(_haus()).haus.ereignisarten()).is_empty()


func test_start_gelingt_mit_modul_an_stelle_liniennetz() -> void:
	var a: Aufbau = _bauen(_haus())
	assert_str(a.kern.startfehler()).is_empty()
	assert_bool(a.kern.module_in_ordnung()[1] == a.haus).is_true()


func test_start_scheitert_bei_zweitem_modul_mit_demselben_schluessel() -> void:
	var a: Aufbau = _bauen(_haus(), null, false)
	a.kern.modul_registrieren(_haus())
	assert_bool(a.kern.starten()).is_false()
	assert_str(a.kern.startfehler()).is_not_empty()


func test_start_scheitert_ohne_modul_liniennetz() -> void:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, sz.regeln, null, KernEinstellungen.new())
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle({sz.termine.schluessel(): sz.termine}):
		if system.schluessel() != &"liniennetz":
			kern.modul_registrieren(system)
	assert_bool(kern.starten()).is_false()
	assert_str(kern.startfehler()).is_not_empty()


func test_startzustand_anlegen_enthaelt_keine_linien() -> void:
	var haus: Liniennetz = _haus()
	_fuellen(haus)
	haus.startzustand_anlegen(Gruendung.new(), null)
	assert_int(haus.zustand().anzahl()).is_equal(0)


func test_api_ist_abstrakt_und_hat_die_signaturen() -> void:
	var skript: GDScript = load("res://src/systeme/liniennetz/api/liniennetz_api.gd") as GDScript
	assert_bool(skript.is_abstract()).is_true()
	var namen: Array[String] = []
	for m: Dictionary in skript.get_script_method_list():
		namen.append(str(m["name"]))
	for erwartet: String in ["abfahrt_reservieren", "abfahrt_erfolgt", "abfahrten_neu", "abfahrt_storniert",
			"linie_anlegen_pruefen", "linie_anlegen", "linie_aufloesen_pruefen", "linie_aufloesen"]:
		assert_bool(namen.has(erwartet)).is_true()
	assert_bool(_haus().api() is LiniennetzApi).is_true()


func test_fremdes_kommando_wird_abgelehnt_und_pruefung_bleibt_wirkungsfrei() -> void:
	var a: Aufbau = _bauen(_haus())
	var k: Kommando = Kommando.new()
	k.art = &"linie_anlegen"
	var summe: String = _summe(a)
	assert_bool(a.haus.kommando_pruefen(k).angenommen).is_false()
	assert_int(a.kern.fehler_wert()).is_equal(0)
	assert_str(_summe(a)).is_equal(summe)


func test_api_fehlaufruf_unbekannter_linie_meldet_und_aendert_nichts() -> void:
	var a: Aufbau = _bauen(_haus())
	var summe: String = _summe(a)
	var r: LiniennetzApi.Reservierung = a.haus.api().abfahrt_reservieren(99, Linie.Richtung.HIN, 1794090000)
	assert_int(r.t_abfahrt).is_equal(1794090000)
	assert_int(r.kennung).is_equal(0)
	assert_int(a.kern.fehler_wert()).is_equal(1)
	assert_str(_summe(a)).is_equal(summe)


# AC-B1
func test_ac_b1_stufe_ausserhalb_der_regeldaten_haelt_den_kern_in_laden_und_plaetze_bytegleich() -> void:
	var quelle: Aufbau = _bauen(_haus(STUFEN_R1))
	_fuellen(quelle.haus)
	var stand: LadeStand = _stand(quelle, ABWESENHEIT_S)
	var a: Aufbau = _bauen(_haus(STUFEN_R3))
	var vorlage: Laden = Laden.new(a.sz.speicher)
	vorlage.platz_sichern({"x": [1]}, PlatzKopf.new(), 0)
	vorlage.platz_sichern({"x": [2]}, PlatzKopf.new(), 0)
	var platz_a: PackedByteArray = a.sz.speicher.platz_bytes(&"A")
	var platz_b: PackedByteArray = a.sz.speicher.platz_bytes(&"B")
	var summe: String = _summe(a)
	var schreibaufrufe: int = a.sz.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)
	a.sz.uhr.vorwaerts(ABWESENHEIT_S)
	_laden(a, stand)
	assert_str(String(a.kern.zustand())).is_equal("laden")
	assert_str(String(a.kern.lade_grund())).is_equal("abschnitt_unlesbar")
	assert_int(a.haus.zustand().anzahl()).is_equal(0)
	assert_str(_summe(a)).is_equal(summe)
	assert_bool(a.sz.speicher.platz_bytes(&"A") == platz_a).is_true()
	assert_bool(a.sz.speicher.platz_bytes(&"B") == platz_b).is_true()
	assert_int(a.sz.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(schreibaufrufe)


# AC-B1, Gegenprobe: dieselben Daten mit R1 laden.
func test_ac_b1_gegenprobe_mit_passenden_regeldaten_laedt() -> void:
	var quelle: Aufbau = _bauen(_haus(STUFEN_R1))
	_fuellen(quelle.haus)
	var a: Aufbau = _bauen(_haus(STUFEN_R1))
	a.sz.uhr.vorwaerts(ABWESENHEIT_S)
	_laden(a, _stand(quelle, ABWESENHEIT_S))
	assert_str(String(a.kern.zustand())).is_not_equal("laden")
	assert_int(a.haus.zustand().anzahl()).is_equal(3)


# Bringt einen Kern in Live bei Spielzeit ABWESENHEIT_S, Linien in der Anlegereihenfolge der Story.
func _live_mit_linien() -> Aufbau:
	var a: Aufbau = _bauen(_haus())
	var leer: LadeStand = _stand(a, 0)
	a.sz.uhr.vorwaerts(ABWESENHEIT_S)
	_laden(a, leer)
	_vorruecken(a)
	_fuellen(a.haus)
	return a


# AC-B2
func test_ac_b2_speichern_laden_weiterrechnen_gleicht_dem_ununterbrochenen_lauf() -> void:
	# Ununterbrochen.
	var u: Aufbau = _live_mit_linien()
	u.sz.uhr.vorwaerts(WEITER_S)
	u.kern.zeit_pruefen()
	assert_bool(u.kern.auf_zielzeit_vorruecken()).is_true()
	# Mit Speichern über den Fake-Speicher und Laden in einem neuen Kern.
	var s1: Aufbau = _live_mit_linien()
	var vorher: int = s1.sz.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)
	s1.kern.sichtbarkeit_setzen(false)
	assert_int(s1.sz.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(vorher + 1)
	var stand: LadeStand = _stand_aus_platz(s1)
	var s2: Aufbau = _bauen(_haus(), s1.sz)
	s2.sz.uhr.vorwaerts(WEITER_S)
	_laden(s2, stand)
	_vorruecken(s2)
	assert_int(s2.kern.spielzeit_s()).is_equal(u.kern.spielzeit_s())
	assert_bool(_abschnitt_bytes(s2) == _abschnitt_bytes(u)).is_true()
	assert_str(_summe(s2)).is_equal(_summe(u))
	assert_int(s2.haus.zustand().anzahl()).is_equal(3)


# Liest den zuletzt geschriebenen Platz aus dem Fake-Speicher zurück.
func _stand_aus_platz(a: Aufbau) -> LadeStand:
	var name: StringName = &"A"
	if a.sz.speicher.platz_nummer(&"B") > a.sz.speicher.platz_nummer(&"A"):
		name = &"B"
	var inhalt: Array = bytes_to_var(a.sz.speicher.platz_bytes(name)) as Array
	var abschnitte: Dictionary = inhalt[0] as Dictionary
	var kopf: Dictionary = inhalt[1] as Dictionary
	var stand: LadeStand = LadeStand.new()
	for modul: Fachsystem in a.kern.module_in_ordnung():
		var werte: Array = abschnitte[String(modul.schluessel())] as Array
		stand.abschnitte[String(modul.schluessel())] = LadeStand.Abschnitt.new(modul.version(), werte)
	stand.kopf.spielzeit_s = kopf[&"spielzeit_s"] as int
	stand.kopf.journal_basis = kopf[&"journal_basis"] as int
	stand.log_ende = 0
	return stand
