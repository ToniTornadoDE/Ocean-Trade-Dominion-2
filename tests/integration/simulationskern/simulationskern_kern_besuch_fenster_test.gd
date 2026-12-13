## Story 052: Der [Kern] verdrahtet [Besuch], [Fenster] und [ZwischenstandAblauf] selbst, sperrt das Rechnen bei
## offener oder hängender Journal-Frist und gibt dem Nachweis die echte [Wirkung] (ADR-0001 Nachweis-Schritt 5,
## ADR-0003 §6; GDD Regeln 11 und 17).
extends GdUnitTestSuite

const ART: StringName = TestSystemKommandos.ART_B
const BETRAG: int = 77

## Speicher, der die Schlüssel der kleinen Einträge in Aufrufreihenfolge festhält.
class SpurSpeicher extends FakeSpeicher:
	var klein_spur: Array[StringName] = []
	var klein_werte: Dictionary = {}

	func klein_schreiben(schluessel: StringName, wert: int) -> int:
		klein_spur.append(schluessel)
		klein_werte[schluessel] = wert
		return super.klein_schreiben(schluessel, wert)


## Nachweis-Spion: hält jede Annahme samt Wirkung fest und gibt einen Kontrollauftrag zurück.
class Spion extends TestNachweis:
	var angenommen: Array[Dictionary] = []
	var zielzeiten: Array[int] = []

	func zielzeit_bestaetigt(t_ziel: int) -> void:
		zielzeiten.append(t_ziel)

	func kommando_angenommen(kommando: Kommando, log_index: int, zeit: int, wirkung: Wirkung) -> Array[KontrollAuftrag]:
		angenommen.append({&"kommando": kommando, &"log_index": log_index, &"zeit": zeit, &"wirkung": wirkung})
		var auftrag: KontrollAuftrag = KontrollAuftrag.new()
		auftrag.t_z = zeit
		auftrag.eingriff_id = log_index + 1
		return [auftrag]


var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _spion: Spion
var _speicher: SpurSpeicher


func before_test() -> void:
	var gebaut: Array = _bauen(true)
	_sz = gebaut[0]
	_kern = _sz.kern
	_spion = gebaut[1]
	_speicher = _sz.speicher as SpurSpeicher


# Baut einen Kern mit Klasse-B-Werten (bei [param mit_klasse_b]) und lässt ihn live gehen.
func _bauen(mit_klasse_b: bool, mit_nachweis: bool = true) -> Array:
	var aufbau: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	aufbau.speicher = SpurSpeicher.new()
	aufbau.kern = Kern.new(aufbau.uhr, aufbau.scheibe, aufbau.speicher, aufbau.regeln, null, KernEinstellungen.new())
	var spion: Spion = Spion.new() if mit_nachweis else null
	if spion != null:
		aufbau.kern.nachweis_anmelden(spion)
	if mit_klasse_b:
		var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
				SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
		assert_bool(aufbau.kern.klasse_b_uebernehmen(daten["klasse_b"] as Dictionary)).is_true()
		var a: Dictionary = daten["klasse_a"] as Dictionary
		aufbau.kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
				Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	var vorgaben: Dictionary = {&"wirtschaft": TestSystemKommandos.new(&"wirtschaft", BETRAG)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		aufbau.kern.modul_registrieren(system)
	assert_bool(aufbau.kern.starten()).is_true()
	aufbau.kern.stand_uebernehmen(aufbau.uhr.jetzt_s())
	aufbau.kern.zeit_pruefen()
	return [aufbau, spion]


func _b(name: StringName) -> int:
	return SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)[name]


func _eingriff() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	return k


# Eingriff, Verstecken und Öffnen nach fenster_min_s: das Fenster endet, die Zielzeit geht in den kleinen Eintrag.
func _fenster_oeffnen() -> void:
	assert_bool(_kern.zwischenstand_ablauf().senden(_eingriff(), _sz.uhr.jetzt_s()).angenommen).is_true()
	_kern.sichtbarkeit_setzen(false)
	_sz.uhr.vorwaerts(_b(&"fenster_min_s") + 10)
	_kern.sichtbarkeit_setzen(true)


# AC-1
func test_ac1_kern_baut_besuch_fenster_ablauf_mit_derselben_frist() -> void:
	assert_object(_kern.zwischenstand_ablauf()).is_not_null()
	assert_object(_kern.besuch()).is_not_null()
	assert_object(_kern.fenster()).is_same(_kern.zwischenstand_ablauf().fenster())
	var frist: JournalFrist = _kern._journal_frist
	assert_object(frist).is_not_null()
	assert_object(_kern.fenster()._frist).is_same(frist)
	assert_object(_kern.zwischenstand_ablauf()._frist).is_same(frist)


func test_ac1_ohne_klasse_b_gibt_es_weder_frist_noch_ablauf() -> void:
	var gebaut: Array = _bauen(false)
	var kern: Kern = (gebaut[0] as SzFabrik.SzAufbau).kern
	assert_object(kern.zwischenstand_ablauf()).is_null()
	assert_object(kern.fenster()).is_null()
	assert_object(kern._journal_frist).is_null()
	assert_bool(kern.auf_zielzeit_vorruecken()).is_false()


func test_ac1_unvollstaendige_klasse_b_ist_startfehler() -> void:
	var kern: Kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	assert_bool(kern.klasse_b_uebernehmen({"journal_frist_ms": "2000"})).is_false()
	assert_str(kern.startfehler()).contains("besuch_pause_s")


# AC-2
func test_ac2_oeffnen_schreibt_zielzeit_einmal_ueber_die_frist_und_wartet_auf_bestaetigung() -> void:
	_speicher.modus_setzen(FakeSpeicher.Aufruf.KLEIN, FakeSpeicher.Modus.VERSPAETET)
	_fenster_oeffnen()
	var ende: int = _kern.fenster().t_ende()
	assert_int(ende).is_greater(0)
	assert_int(_speicher.klein_spur.count(Fenster.SCHLUESSEL_ZIELZEIT)).is_equal(1)
	assert_int(_speicher.klein_werte[Fenster.SCHLUESSEL_ZIELZEIT]).is_equal(ende)
	assert_bool(_kern._journal_frist.offen()).is_true()
	assert_array(_spion.zielzeiten).is_empty()
	_speicher.ausliefern()
	assert_bool(_kern._journal_frist.offen()).is_false()
	assert_array(_spion.zielzeiten).contains_exactly([ende])


# AC-3
func test_ac3_offene_frist_sperrt_das_rechnen_bis_zur_bestaetigung() -> void:
	_speicher.modus_setzen(FakeSpeicher.Aufruf.KLEIN, FakeSpeicher.Modus.VERSPAETET)
	_fenster_oeffnen()
	var zeit: int = _kern.spielzeit_s()
	var gemeldet: int = _spion.angenommen.size()
	assert_bool(_kern._journal_frist.offen()).is_true()
	assert_bool(_kern.auf_zielzeit_vorruecken()).is_false()
	assert_int(_kern.nachholen_scheibe()).is_equal(0)
	assert_int(_kern.spielzeit_s()).is_equal(zeit)
	assert_int(_spion.angenommen.size()).is_equal(gemeldet)
	_speicher.ausliefern()
	assert_bool(_kern.auf_zielzeit_vorruecken()).is_true()
	assert_int(_kern.spielzeit_s()).is_equal(_kern.zielzeit_s())


# AC-4
func test_ac4_sichern_haengt_sperrt_beide_wege_und_eine_spaete_bestaetigung_loest_nicht() -> void:
	_kern.sichtbare_zeit_setzen(0)
	_speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.VERSPAETET)
	var ergebnis: PruefErgebnis = _kern.kommando_dienst().kommando_senden(_eingriff())
	assert_bool(ergebnis.offen).is_true()
	_kern.sichtbare_zeit_setzen(_b(&"journal_frist_ms") + 1)
	assert_str(String(_kern.kern_status().grund)).is_equal("sichern_haengt")
	_sz.uhr.vorwaerts(100)
	_kern.zeit_pruefen()
	var zeit: int = _kern.spielzeit_s()
	assert_bool(_kern.auf_zielzeit_vorruecken()).is_false()
	assert_int(_kern.nachholen_scheibe()).is_equal(0)
	assert_bool(_kern.zwischenstand_ablauf().rechnen_bis(_sz.uhr.jetzt_s())).is_false()
	assert_int(_kern.spielzeit_s()).is_equal(zeit)
	_speicher.ausliefern()
	assert_bool(_kern.auf_zielzeit_vorruecken()).is_false()
	assert_int(_kern.spielzeit_s()).is_equal(zeit)
	assert_str(String(_kern.kern_status().grund)).is_equal("sichern_haengt")


# AC-5
func test_ac5_nachweis_erhaelt_die_wirkung_des_systems_mit_kopie_index_und_zeit() -> void:
	var ergebnis: PruefErgebnis = _kern.zwischenstand_ablauf().senden(_eingriff(), _sz.uhr.jetzt_s())
	assert_bool(ergebnis.angenommen).is_true()
	assert_int(_spion.angenommen.size()).is_equal(1)
	var aufruf: Dictionary = _spion.angenommen[0]
	assert_int((aufruf[&"wirkung"] as Wirkung).betrag).is_equal(BETRAG)
	assert_int(aufruf[&"log_index"]).is_equal(ergebnis.log_index)
	assert_int(aufruf[&"zeit"]).is_equal(_kern.spielzeit_s())
	assert_str(String((aufruf[&"kommando"] as Kommando).art)).is_equal(String(ART))


func test_ac5_lauf_gibt_wirkung_zurueck_und_null_ohne_kommando() -> void:
	_kern.zwischenstand_ablauf()
	var lauf: EreignisLauf = _kern._lauf
	var ereignis: Ereignis = Ereignis.new()
	ereignis.nummer = 99
	var fehler: int = _kern.fehler_wert()
	assert_object(lauf._kommando_ausfuehren(ereignis)).is_null()
	assert_int(_kern.fehler_wert()).is_equal(fehler + 1)


func test_ac5_wiedergabe_meldet_ebenfalls_mit_wirkung() -> void:
	_kern.zwischenstand_ablauf()
	var lauf: EreignisLauf = _kern._lauf
	var k: Kommando = _eingriff()
	k.zeitstempel = _kern.spielzeit_s()
	assert_bool(lauf.kommando_einreihen(k, 5)).is_true()
	lauf.bis(k.zeitstempel)
	assert_int(_spion.angenommen.size()).is_equal(1)
	assert_int((_spion.angenommen[0][&"wirkung"] as Wirkung).betrag).is_equal(BETRAG)
	assert_int(_spion.angenommen[0][&"log_index"]).is_equal(5)


func test_ac5_platzhalter_wirkung_ist_aus_dem_ablauf_entfernt() -> void:
	var text: String = FileAccess.get_file_as_string("res://src/kern/zwischenstand_ablauf.gd")
	assert_bool(text.contains("Wirkung.new()")).is_false()


# AC-6
func test_ac6_nachweis_und_fenster_aendern_den_hauptverlauf_nicht() -> void:
	var mit: Array = _bauen(true, true)
	var ohne: Array = _bauen(true, false)
	for gebaut: Array in [mit, ohne]:
		var kern: Kern = (gebaut[0] as SzFabrik.SzAufbau).kern
		var uhr: FakeUhr = (gebaut[0] as SzFabrik.SzAufbau).uhr
		assert_bool(kern.zwischenstand_ablauf().senden(_eingriff(), uhr.jetzt_s()).angenommen).is_true()
		kern.sichtbarkeit_setzen(false)
		uhr.vorwaerts(500)
		kern.sichtbarkeit_setzen(true)
		kern.auf_zielzeit_vorruecken()
	var k_mit: Kern = (mit[0] as SzFabrik.SzAufbau).kern
	var k_ohne: Kern = (ohne[0] as SzFabrik.SzAufbau).kern
	assert_int(k_mit.spielzeit_s()).is_equal(k_ohne.spielzeit_s())
	assert_str(Pruefsumme.ueber_abschnitte(k_mit.abschnitte_schreiben()).als_text()).is_equal(
			Pruefsumme.ueber_abschnitte(k_ohne.abschnitte_schreiben()).als_text())
	assert_int(k_mit.kontroll_verwaltung().offene_in_reihenfolge().size()).is_equal(1)
	assert_int(k_ohne.kontroll_verwaltung().offene_in_reihenfolge().size()).is_equal(0)
