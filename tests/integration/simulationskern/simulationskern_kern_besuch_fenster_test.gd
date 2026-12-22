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
	var sichten_angenommen: Array[LesesichtRegister] = []
	var kern: Kern = null
	var oeffnen_bei_besuch: int = -1

	func besuch_begonnen(spielzeit_s: int) -> void:
		if kern != null:
			oeffnen_bei_besuch = kern.fenster().oeffnen_aufrufe()
		super.besuch_begonnen(spielzeit_s)

	var zielzeiten: Array[int] = []

	func zielzeit_bestaetigt(t_ziel: int) -> void:
		zielzeiten.append(t_ziel)
		reihenfolge.append(&"zielzeit_bestaetigt")

	func kommando_angenommen(kommando: Kommando, log_index: int, zeit: int, wirkung: Wirkung, sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
		sichten_angenommen.append(sichten)
		angenommen.append({&"kommando": kommando, &"log_index": log_index, &"zeit": zeit, &"wirkung": wirkung})
		var auftrag: KontrollAuftrag = KontrollAuftrag.new()
		auftrag.t_z = zeit
		auftrag.eingriff_id = log_index + 1
		return [auftrag]


## Double mit einem Kontrollauftrag je Eingriff; protokolliert über [TestNachweis].
class AuftragNachweis extends TestNachweis:
	func kommando_angenommen(_kommando: Kommando, log_index: int, zeit: int, _wirkung: Wirkung, _sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
		var auftrag: KontrollAuftrag = KontrollAuftrag.new()
		auftrag.t_z = zeit
		auftrag.eingriff_id = log_index + 1
		return [auftrag]


## Double ohne Protokoll: die drei Aufrufe von Story 069 tun nichts.
class StillerNachweis extends AuftragNachweis:
	func kontrolle_gestartet(_t_z: int, _ohne_eingriff: int, _versuch: int) -> void:
		return

	func besuch_begonnen(_spielzeit_s: int) -> void:
		return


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
		spion.kern = aufbau.kern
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


# Story 069 AC-1: Live und Wiedergabe reichen das Register des Hauptverlaufs durch.
func test_story069_ac1_kommando_angenommen_erhaelt_das_register_des_hauptverlaufs_live_und_in_der_wiedergabe() -> void:
	var ablauf: ZwischenstandAblauf = _kern.zwischenstand_ablauf()
	assert_bool(ablauf.senden(_eingriff(), _sz.uhr.jetzt_s()).angenommen).is_true()
	var lauf: EreignisLauf = _kern._lauf
	var k: Kommando = _eingriff()
	k.zeitstempel = _kern.spielzeit_s()
	assert_bool(lauf.kommando_einreihen(k, 5)).is_true()
	lauf.bis(k.zeitstempel)

	assert_int(_spion.sichten_angenommen.size()).is_equal(2)
	assert_object(ablauf._sichten).is_not_null()
	assert_object(_spion.sichten_angenommen[0]).is_same(ablauf._sichten)
	assert_object(_spion.sichten_angenommen[1]).is_same(ablauf._sichten)


# Story 069 AC-4: Das Öffnen aus Pausiert meldet genau einen Besuch, vor der Zielzeit-Meldung des Fensters.
func test_story069_ac4_oeffnen_meldet_besuch_begonnen_vor_der_fenstermeldung() -> void:
	_fenster_oeffnen()

	assert_array(_spion.besuch_aufrufe).is_equal([_kern.spielzeit_s()])
	assert_array(_spion.reihenfolge).is_equal([&"besuch_begonnen", &"zielzeit_bestaetigt"])
	assert_int(_spion.oeffnen_bei_besuch).is_equal(0)


# Story 069 AC-6: Protokollierendes und stilles Double ergeben dieselbe Prüfsumme und dieselben Fehlerzähler.
func test_story069_ac6_protokoll_des_doubles_aendert_pruefsumme_und_fehlerzaehler_nicht() -> void:
	var laeufe: Array[Kern] = []
	for still: bool in [false, true]:
		var aufbau: SzFabrik.SzAufbau = (_bauen(true, false)[0] as SzFabrik.SzAufbau)
		var nachweis: TestNachweis = StillerNachweis.new() if still else AuftragNachweis.new()
		aufbau.kern.nachweis_anmelden(nachweis)
		assert_bool(aufbau.kern.zwischenstand_ablauf().senden(_eingriff(), aufbau.uhr.jetzt_s()).angenommen).is_true()
		# Ein Kontrollversuch mit Halt im Lauf, damit kontrolle_gestartet mitläuft.
		var auftrag: KontrollAuftrag = aufbau.kern.kontroll_verwaltung().offene_in_reihenfolge()[0]
		auftrag.halt = HaltMarke.new()
		auftrag.halt.t_s = aufbau.kern.spielzeit_s()
		auftrag.halt.vor_log_index = -1
		aufbau.kern.rechen_planer().prognose_setzen(null)
		aufbau.kern.bild()
		assert_int(auftrag.versuche).is_equal(1)
		aufbau.kern.sichtbarkeit_setzen(false)
		aufbau.uhr.vorwaerts(500)
		aufbau.kern.sichtbarkeit_setzen(true)
		aufbau.kern.auf_zielzeit_vorruecken()
		laeufe.append(aufbau.kern)
		if not still:
			assert_array(nachweis.besuch_aufrufe).is_not_empty()
			assert_array(nachweis.gestartet_aufrufe).has_size(1)

	assert_str(Pruefsumme.ueber_abschnitte(laeufe[0].abschnitte_schreiben()).als_text()).is_equal(
			Pruefsumme.ueber_abschnitte(laeufe[1].abschnitte_schreiben()).als_text())
	assert_int(laeufe[0].fehler_wert()).is_equal(laeufe[1].fehler_wert())


# Zeitraffer Story 004 (TR-zeitraffer-001): Der Kern meldet das Öffnen über KernStatus.oeffnen_seit; eine kurze
# Rückkehr im selben Besuch meldet kein neues Öffnen, das Verstecken setzt -1.
func test_zeitraffer004_oeffnen_setzt_oeffnen_seit_und_verstecken_setzt_minus_eins() -> void:
	assert_int(_kern.kern_status().oeffnen_seit).is_equal(-1)
	_fenster_oeffnen()
	assert_array(_spion.besuch_aufrufe).has_size(1)
	assert_int(_kern.kern_status().oeffnen_seit).is_equal(_sz.uhr.jetzt_s())
	_kern.sichtbarkeit_setzen(false)
	assert_int(_kern.kern_status().oeffnen_seit).is_equal(-1)
	_sz.uhr.vorwaerts(1)
	_kern.sichtbarkeit_setzen(true)
	assert_array(_spion.besuch_aufrufe).has_size(1)
	assert_int(_kern.kern_status().oeffnen_seit).is_equal(-1)


# Regel 17: Auch der Übergang Live → Nachholen wegen Rückstand ist ein Öffnen, wenn mindestens `besuch_pause_s` ohne
# Rechnen vergingen (Gerät schlief ohne Sichtbarkeitssignal). Der Takt von `zuletzt_aktiv` darf es nicht verdecken.
func test_regel17_luecke_in_live_ohne_sichtbarkeitssignal_ist_beim_naechsten_bild_ein_oeffnen() -> void:
	_kern.bild()
	_sz.uhr.vorwaerts(_b(&"besuch_pause_s"))
	_kern.bild()
	assert_array(_spion.besuch_aufrufe).has_size(1)
	assert_int(_kern.kern_status().oeffnen_seit).is_equal(_sz.uhr.jetzt_s())
	# Das folgende Verstecken und Zeigen gehört zum selben Besuch.
	_kern.sichtbarkeit_setzen(false)
	_kern.sichtbarkeit_setzen(true)
	assert_array(_spion.besuch_aufrufe).has_size(1)


func test_regel17_kurze_luecke_in_live_setzt_den_besuch_fort() -> void:
	_kern.bild()
	_sz.uhr.vorwaerts(_b(&"besuch_pause_s") - 1)
	_kern.bild()
	assert_array(_spion.besuch_aufrufe).is_empty()
	assert_int(_kern.kern_status().oeffnen_seit).is_equal(-1)


func test_regel17_takt_schreibt_zuletzt_aktiv_in_live_und_haelt_den_besuch() -> void:
	var takt_s: int = _b(&"zuletzt_aktiv_takt_s")
	_kern.bild()
	_speicher.klein_spur.clear()
	for _i: int in _b(&"besuch_pause_s") + takt_s:
		_sz.uhr.vorwaerts(1)
		_kern.bild()
	assert_int(_speicher.klein_spur.count(Besuch.SCHLUESSEL)).is_equal((_b(&"besuch_pause_s") + takt_s) / takt_s)
	_kern.sichtbarkeit_setzen(false)
	_kern.sichtbarkeit_setzen(true)
	assert_array(_spion.besuch_aufrufe).is_empty()


# Gedrosselter Tab oder lange Ruckler: Kommt vor Ablauf von `besuch_pause_s` je ein Bild, bleibt es derselbe Besuch, auch
# wenn jeder Sprung nach Nachholen führt und die Lücken zusammen weit über `besuch_pause_s` liegen.
func test_regel17_gedrosselte_bilder_unter_der_pause_beenden_den_besuch_nie() -> void:
	_kern.bild()
	assert_bool(_kern.zwischenstand_ablauf().senden(_eingriff(), _sz.uhr.jetzt_s()).angenommen).is_true()
	var beginn: int = _kern.lesesicht_register().besuch_log_beginn()
	for luecke_s: int in [_b(&"zuletzt_aktiv_takt_s"), _b(&"besuch_pause_s") - 1]:
		for _i: int in 20:
			_sz.uhr.vorwaerts(luecke_s)
			_kern.bild()
	assert_array(_spion.besuch_aufrufe).is_empty()
	assert_int(_kern.lesesicht_register().besuch_log_beginn()).is_equal(beginn)
