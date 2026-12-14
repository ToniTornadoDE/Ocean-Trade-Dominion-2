## Prüft Teilprüfung und Teilwirkung `schiff_anlegen` (Schiffe und Reisen Story 010,
## TR-schiffe-001 und 004; GDD AC-7, AC-8, AC-41, Startzustand ohne Kommando-Log).
extends GdUnitTestSuite

const LiniennetzFake: GDScript = preload("res://tests/fixtures/schiffe/liniennetz_api_fake.gd")
const FrachtFake: GDScript = preload("res://tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd")
const HAFEN_4: int = 4


class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: SchiffeSystem


func _bauen(flotte_max: int = 150) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	var p: SchiffeRegeldaten.Pruefung = SchiffeRegeldaten.pruefen(500, 1200, 6, 500, flotte_max, 700)
	assert_bool(p.ok()).is_true()
	a.haus = SchiffeSystem.new(KernEinstellungen.new(), p.regeldaten, SchiffeFixture.welt_leser())
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.sz.regeln, null, KernEinstellungen.new())
	a.kern.api_anmelden(&"liniennetz", &"LiniennetzApi", LiniennetzFake.new())
	a.kern.api_anmelden(&"fracht", &"FrachtApi", FrachtFake.new())
	a.kern.api_anmelden(&"engpass", &"EngpassApi", EngpassDouble.new())
	var vorgaben: Dictionary = {&"schiffe": a.haus, a.sz.termine.schluessel(): a.sz.termine}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	assert_bool(a.kern.starten()).is_true()
	return a


# Alle Abschnitte samt Log-Grenzen (Zähler, E, Besitz, Warteschlange, Log) als Werte.
func _stand(a: Aufbau) -> Array:
	var r: Array = []
	for s: AbschnittSchreiber in a.kern.abschnitte_schreiben(true):
		r.append([s.schluessel, s.werte()])
	return r


# Legt [param anzahl] Schiffe von [param besitzer] mit vorgemerkten Quellen an.
func _fuellen(a: Aufbau, besitzer: int, anzahl: int) -> void:
	var bereich: int = Kennungen.BEREICH_SPIELER if besitzer == SchiffeFixture.BESITZER_SPIELER \
			else Kennungen.BEREICH_ANDERE
	for i: int in anzahl:
		var q: int = a.kern.besitz().stammobjekt_vergeben(besitzer, bereich, Fehlerzaehler.new())
		a.haus.api().schiff_anlegen(q, besitzer, HAFEN_4, SchiffeFixture.KLASSE_K)


func _pruefen(a: Aufbau, besitzer: int, hafen: int, klasse: int) -> PruefErgebnis:
	return a.haus.api().schiff_anlegen_pruefen(besitzer, hafen, klasse)


# AC-7
func test_ac7_quelle_und_startfelder_fuer_spieler_und_ki() -> void:
	var a: Aufbau = _bauen()
	var q1: int = a.kern.besitz().stammobjekt_vormerken(1, Kennungen.BEREICH_SPIELER)
	var q2: int = a.kern.besitz().stammobjekt_vormerken(2, Kennungen.BEREICH_ANDERE)
	assert_int(q1).is_equal(8388608)
	assert_int(q2).is_equal(20971520)
	a.haus.api().schiff_anlegen(q1, 1, HAFEN_4, SchiffeFixture.KLASSE_K)
	a.haus.api().schiff_anlegen(q2, 2, HAFEN_4, SchiffeFixture.KLASSE_K)
	var s1: Schiff = a.haus.zustand().schiff(8388608)
	var s2: Schiff = a.haus.zustand().schiff(20971520)
	assert_object(s1).is_not_null()
	assert_object(s2).is_not_null()
	assert_int(s1.besitzer).is_equal(1)
	assert_int(s2.besitzer).is_equal(2)
	assert_int(s1.linie).is_equal(0)
	assert_int(s1.hafen).is_equal(HAFEN_4)
	assert_str(String(s1.klasse)).is_equal("1")
	assert_int(s1.zustand).is_equal(SchiffZustand.Wert.UNZUGETEILT)
	assert_bool(s1.ausscheidend).is_false()
	assert_int(s1.posten.size()).is_equal(0)
	assert_int(s1.abschnitt).is_equal(0)
	assert_int(s1.t_start).is_equal(Linie.KEINE)
	assert_int(s1.t_ankunft).is_equal(Linie.KEINE)
	assert_int(s1.t_abfahrt).is_equal(Linie.KEINE)
	assert_int(s1.planungsnummer).is_equal(0)
	assert_int(s1.reisezaehler).is_equal(0)
	assert_int(a.kern.fehler_wert()).is_equal(0)


func test_ac7_kein_kai_anfragen_im_quelltext() -> void:
	for pfad: String in ["res://src/systeme/schiffe/schiff_anlegen.gd", "res://src/systeme/schiffe/api/schiffe_api.gd"]:
		for zeile: String in FileAccess.get_file_as_string(pfad).split("\n"):
			assert_bool(zeile.split("#")[0].contains("kai_anfragen")).is_false()


# AC-8
func test_ac8_einzelgruende_und_grenze_149_150() -> void:
	var a: Aufbau = _bauen()
	var k: int = SchiffeFixture.KLASSE_K
	assert_str(String(_pruefen(a, 1, 99, k).grund)).is_equal("hafen_unbekannt")
	assert_str(String(_pruefen(a, 1, 1, 99).grund)).is_equal("klasse_unbekannt")
	_fuellen(a, 1, 149)
	var ok: PruefErgebnis = _pruefen(a, 1, 1, k)
	assert_bool(ok.angenommen).is_true()
	assert_str(String(ok.grund)).is_equal("")
	_fuellen(a, 1, 1)
	assert_int(SchiffAnlegen.bestand(a.haus.zustand(), 1)).is_equal(150)
	var voll: PruefErgebnis = _pruefen(a, 1, 1, k)
	assert_bool(voll.angenommen).is_false()
	assert_str(String(voll.grund)).is_equal("flotte_max")


func test_ac8_zwei_verstoesse_nennen_den_ersten_grund() -> void:
	var a: Aufbau = _bauen()
	_fuellen(a, 1, 150)
	assert_str(String(_pruefen(a, 1, 99, 99).grund)).is_equal("hafen_unbekannt")
	assert_str(String(_pruefen(a, 1, 1, 99).grund)).is_equal("klasse_unbekannt")
	assert_str(String(_pruefen(a, 1, 99, SchiffeFixture.KLASSE_K).grund)).is_equal("hafen_unbekannt")


func test_ac8_ablehnung_laesst_log_p_und_e_unveraendert() -> void:
	var a: Aufbau = _bauen()
	_fuellen(a, 1, 150)
	var vorher: Array = _stand(a)
	var fehler: int = a.kern.fehler_wert()
	var k: int = SchiffeFixture.KLASSE_K
	for fall: Array in [[1, 99, k], [1, 1, 99], [1, 1, k], [1, 99, 99], [1, 1, k]]:
		_pruefen(a, fall[0], fall[1], fall[2])
	assert_array(_stand(a)).is_equal(vorher)
	assert_int(a.kern.fehler_wert()).is_equal(fehler)


func test_ac8_annahme_ist_ebenfalls_wirkungsfrei() -> void:
	var a: Aufbau = _bauen()
	_fuellen(a, 1, 3)
	var vorher: Array = _stand(a)
	assert_bool(_pruefen(a, 1, 1, SchiffeFixture.KLASSE_K).angenommen).is_true()
	assert_array(_stand(a)).is_equal(vorher)


func test_ac8_schiffe_der_ki_sperren_den_spieler_nicht() -> void:
	var a: Aufbau = _bauen()
	_fuellen(a, 2, 150)
	assert_bool(_pruefen(a, 2, 1, SchiffeFixture.KLASSE_K).angenommen).is_false()
	assert_bool(_pruefen(a, 1, 1, SchiffeFixture.KLASSE_K).angenommen).is_true()


func test_bestand_zaehlt_unzugeteilte_und_ausscheidende() -> void:
	var a: Aufbau = _bauen(3)
	_fuellen(a, 1, 3)
	a.haus.zustand().schiffe()[0].linie = 7
	a.haus.zustand().schiffe()[1].ausscheidend = true
	assert_int(SchiffAnlegen.bestand(a.haus.zustand(), 1)).is_equal(3)
	assert_str(String(_pruefen(a, 1, 1, SchiffeFixture.KLASSE_K).grund)).is_equal("flotte_max")


# AC-41
func test_ac41_flotte_max_sinkt_bestand_bleibt() -> void:
	var a: Aufbau = _bauen(10)
	_fuellen(a, 1, 5)
	var alle: Array[Schiff] = a.haus.zustand().schiffe()
	for anzahl: int in [5, 3, 2]:
		var haus: SchiffeSystem = SchiffeSystem.new(KernEinstellungen.new(),
				SchiffeRegeldaten.pruefen(500, 1200, 6, 500, 3, 700).regeldaten, SchiffeFixture.welt_leser())
		for i: int in anzahl:
			haus.zustand().schiff_setzen(alle[i])
		var ergebnis: PruefErgebnis = haus.api().schiff_anlegen_pruefen(1, 1, SchiffeFixture.KLASSE_K)
		assert_bool(ergebnis.angenommen).is_equal(anzahl < 3)
		assert_str(String(ergebnis.grund)).is_equal("" if anzahl < 3 else "flotte_max")
		assert_int(SchiffAnlegen.bestand(haus.zustand(), 1)).is_equal(anzahl)
	# Der Bestand 5 bleibt, wenn flotte_max sinkt: die Prüfung ändert ihn nicht.
	assert_int(SchiffAnlegen.bestand(a.haus.zustand(), 1)).is_equal(5)


# Startzustand
func test_startzustand_ruft_wirkung_ohne_eintrag_im_kommando_log() -> void:
	var a: Aufbau = _bauen()
	# Der erste Abschnitt ist `kern` samt `log_ende`: er bleibt gleich, bis auf den Besitz-Zähler,
	# den die Vergabe der `quelle` erhöht (das Log wächst nicht).
	var vorher: AbschnittSchreiber = a.kern.abschnitte_schreiben(true)[0]
	var q: int = Kennungen.quelle_bilden(1, 7)
	a.haus.api().schiff_anlegen(q, 1, HAFEN_4, SchiffeFixture.KLASSE_K)
	var nachher: AbschnittSchreiber = a.kern.abschnitte_schreiben(true)[0]
	assert_int(a.haus.zustand().schiffe_anzahl()).is_equal(1)
	assert_array(nachher.werte()).is_equal(vorher.werte())


# Fehlaufrufe der Wirkung
func test_fehlaufruf_legt_nichts_an_und_zaehlt_fehler() -> void:
	var a: Aufbau = _bauen()
	var q: int = Kennungen.quelle_bilden(1, 5)
	a.haus.api().schiff_anlegen(q, 1, 99, 1)
	a.haus.api().schiff_anlegen(q, 1, 1, 99)
	a.haus.api().schiff_anlegen(q, 2, 1, 1)
	assert_int(a.haus.zustand().schiffe_anzahl()).is_equal(0)
	assert_int(a.kern.fehler_wert()).is_equal(3)
	a.haus.api().schiff_anlegen(q, 1, 1, 1)
	a.haus.api().schiff_anlegen(q, 1, 1, 1)
	assert_int(a.haus.zustand().schiffe_anzahl()).is_equal(1)
	assert_int(a.kern.fehler_wert()).is_equal(4)
